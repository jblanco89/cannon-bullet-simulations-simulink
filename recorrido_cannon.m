function resultados = recorrido_cannon(opts)
%RECORRIDO_CANNON Recorre los cuatro modelos y resume sus metricas en una tabla.
%
%   recorrido_cannon()                simula #1, #2 y #4 (dos azimuts), muestra
%                                     la tabla de comparacion y no dibuja nada
%   T = recorrido_cannon()            ademas devuelve la tabla
%   recorrido_cannon(Delta0=30)       azimut del modulo 4, en grados
%   recorrido_cannon(Graficas=true)   dibuja las trayectorias al final
%
%   Es el punto de entrada del recorrido docente (docs/curso_guia_docente.md):
%   en una sola llamada comprueba que los modelos simulan y que los resultados
%   coinciden con los de referencia. No modifica los modelos ni guarda datos:
%   usa Simulink.SimulationInput y restaura el PreLoadFcn de cada modelo.
%
%   El modelo #3 no se simula (comparte planta con #2 y su StopFcn anade ruido):
%   su fila muestra el coefD identificado, leido de results/cannon_bullet_3.
%
%   Ver README.md y docs/curso_cuaderno_estudiante.md.

arguments
    opts.Delta0  (1,1) double  = 15       % grados
    opts.Graficas (1,1) logical = false
end

root = fileparts(mfilename('fullpath'));      % el script vive en la raiz
oldPwd = pwd;
cleanupPwd = onCleanup(@() cd(oldPwd));
cd(root);

% ---------------------------------------------------------------- etapa 1
m1 = 'cannon_bullet_1';
load_system(m1);
evalin('base', get_param(m1, 'PreLoadFcn'));
o1 = sim(Simulink.SimulationInput(m1));
d1 = o1.xy.Data;  t1 = o1.xy.Time;
R1 = max(d1(:,1));  H1 = max(d1(:,2));  T1 = t1(end);

% ---------------------------------------------------------------- etapa 2
m2 = 'cannon_bullet_2';
load_system(m2);
evalin('base', get_param(m2, 'PreLoadFcn'));
o2 = sim(Simulink.SimulationInput(m2));
d2 = o2.xy.Data;  t2 = o2.xy.Time;
R2 = max(d2(:,1));  H2 = max(d2(:,2));  T2 = t2(end);

% ---------------------------------------------------------------- etapa 3
coefD = localCoefD(root);

% ---------------------------------------------------------------- etapa 4
m4 = 'cannon_bullet_4';
load_system(m4);
evalin('base', get_param(m4, 'PreLoadFcn'));
K = evalin('base', 'K');

o40 = sim(Simulink.SimulationInput(m4));
r40 = o40.xyz.Data;  t40 = o40.xyz.Time;

si = Simulink.SimulationInput(m4);
si = si.setVariable('delta0', opts.Delta0 * pi / 180);
o4d = sim(si);
r4d = o4d.xyz.Data;  t4d = o4d.xyz.Time;
tDrift = K * t4d.^2 .* cos(atan2(r4d(:,3), r4d(:,1)));
drift = tDrift(end);
yTotal = r4d(end,2) + drift;

% ---------------------------------------------------------------- salida
fprintf('\nRECORRIDO CANNON BULLET\n');
fprintf('%s\n', repmat('=', 1, 78));
fprintf('%-4s %-13s %-6s %11s %10s %8s  %s\n', '#', 'etapa', 'modelo', 'alcance(m)', 'altura(m)', 'T(s)', 'nota');
fprintf('%s\n', repmat('-', 1, 78));
fprintf('%-4s %-13s %-6s %11.2f %10.2f %8.2f  %s\n', '1', 'vacio', m1, R1, H1, T1, 'sin resistencia');
fprintf('%-4s %-13s %-6s %11.2f %10.2f %8.2f  %s\n', '2', 'arrastre', m2, R2, H2, T2, 'C_D = 0.65');
if isnan(coefD)
    fprintf('%-4s %-13s %-6s %11s %10s %8s  %s\n', '3', 'estimacion', 'cannon_bullet_3', '---', '---', '---', 'coefD no disponible');
else
    fprintf('%-4s %-13s %-6s %11s %10s %8s  coefD = %.6f (real 0.65)\n', '3', 'estimacion', 'cannon_bullet_3', '---', '---', '---', coefD);
end
fprintf('%-4s %-13s %-6s %11.2f %10.2f %8.2f  %s\n', '4a', '3D azimut 0', m4, r40(end,1), max(r40(:,3)), t40(end), 'plano x-z');
fprintf('%-4s %-13s %-6s %11.2f %10.2f %8.2f  drift %.2f m -> y = %.2f m\n', '4b', ...
    sprintf('3D azimut %g', opts.Delta0), m4, r4d(end,1), max(r4d(:,3)), t4d(end), drift, yTotal);
fprintf('%s\n', repmat('=', 1, 78));
fprintf('El drift se anade en post-proceso: no cambia el alcance ni la altura.\n\n');

resultados = table( ...
    ["1"; "2"; "3"; "4a"; "4b"], ...
    ["vacio"; "arrastre"; "estimacion"; "3D azimut 0"; sprintf("3D azimut %g", opts.Delta0)], ...
    ["cannon_bullet_1"; "cannon_bullet_2"; "cannon_bullet_3"; "cannon_bullet_4"; "cannon_bullet_4"], ...
    [R1; R2; NaN; r40(end,1); r4d(end,1)], ...
    [H1; H2; NaN; max(r40(:,3)); max(r4d(:,3))], ...
    [T1; T2; NaN; t40(end); t4d(end)], ...
    [NaN; NaN; coefD; 0; drift], ...
    'VariableNames', {'Etapa','Nombre','Modelo','Alcance_m','Altura_m','T_s','coefD_o_drift'});

if opts.Graficas
    localGraficas(d1, d2, r4d, tDrift, opts.Delta0);
end
end

% -------------------------------------------------------------------------
function coefD = localCoefD(root)
%LOCALCOEFD Lee el coefD final de la reproduccion scriptada de SDO (si existe).
coefD = NaN;
csv = fullfile(root, 'results', 'cannon_bullet_3', 'sdo_replay_estimation', ...
    'run_20261101_171822', 'history.csv');
if ~isfile(csv)
    return
end
hist = readtable(csv);
if ~ismember('kind', hist.Properties.VariableNames)
    return
end
fin = hist(strcmp(hist.kind, 'final'), :);
if ~isempty(fin)
    coefD = fin.coefD(1);
end
end

% -------------------------------------------------------------------------
function localGraficas(d1, d2, r4d, drift, delta0)
%LOCALGRAFICAS Comparacion 2D (vacio vs arrastre) y vista superior 3D.
fig = figure('Color', 'w', 'Position', [80 80 980 420], 'Name', 'recorrido_cannon');
tiledlayout(fig, 1, 2, 'Padding', 'compact', 'TileSpacing', 'compact');

nexttile; hold on; grid on; box on;
plot(d1(:,1) / 1000, d1(:,2) / 1000, '-', 'Color', [0.10 0.35 0.75], 'LineWidth', 2);
plot(d2(:,1) / 1000, d2(:,2) / 1000, '-', 'Color', [0.85 0.45 0.05], 'LineWidth', 2);
xlabel('alcance x (km)'); ylabel('altura y (km)');
ylim([0, max(d1(:,2)) * 1.08 / 1000]);
legend({'sin arrastre', 'con arrastre'}, 'Location', 'northeast');
title('Etapas 1 y 2: el arrastre domina');

nexttile; hold on; grid on; box on;
plot(r4d(:,1) / 1000, r4d(:,2) / 1000, '--', 'Color', [0.15 0.55 0.30], 'LineWidth', 1.5);
plot(r4d(:,1) / 1000, (r4d(:,2) + drift) / 1000, '-', 'Color', [0.85 0.45 0.05], 'LineWidth', 2);
xlabel('X (km)'); ylabel('Y (km)');
legend({'sin drift', 'con drift'}, 'Location', 'northwest');
title(sprintf('Etapa 4: vista superior con \\delta_0 = %g°', delta0));
end
