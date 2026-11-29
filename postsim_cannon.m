function simOut = postsim_cannon(simOut)
%POSTSIM_CANNON Post-proceso de los modelos cannon_bullet_1/2.
%   Se ejecuta como PostSimFcn de un Simulink.SimulationInput (los wrappers
%   run_cannon_bullet_1/2 lo registran). A diferencia de StopFcn, aqui la
%   salida de la corrida actual SI esta disponible (simOut.xy).
%
%   Calcula metricas, dibuja/animacion la trayectoria, deja las variables en
%   el base workspace y, para cannon_bullet_2, guarda data/cannon_bullet_2.mat.

modelName = simOut.SimulationMetadata.ModelInfo.ModelName;
xy   = simOut.xy;
x    = xy.Data(:, 1);
y    = xy.Data(:, 2);
time = xy.Time;
x = x(:); y = y(:); time = time(:);

x0 = 0;
y0 = 20;

[max_height, ~] = max(y);

impact_idx = find(y <= 0, 1);
if isempty(impact_idx)
    impact_idx = numel(y);
    impact_distance = x(end);
    impact_time = time(end);
else
    impact_distance = x(impact_idx);
    impact_time = time(impact_idx);
end

withDrag = any(strcmp(modelName, {'cannon_bullet_2','cannon_bullet_3'}));

figure('Color', 'w');
hold on; grid on;
xlabel('X Pos (m)');
ylabel('Y Pos (m)');
if withDrag
    title('Cannon Bullet dynamic with air resistance');
    stride = 5;
else
    title('Cannon Bullet dynamic with no air resistance');
    stride = 10;
end
axis([0 max(x)+5 0 max(y)+5]);

rastro = plot(NaN, NaN, 'b-', 'LineWidth', 1.5);
h = plot(x0, y0, 'o', 'MarkerFaceColor', 'r', 'MarkerSize', 10);

line([0 impact_distance], [max_height max_height], 'Color', 'g', 'LineStyle', '--');
line([impact_distance impact_distance], [0 max_height], 'Color', 'r', 'LineStyle', '--');

text(impact_distance, max_height/1.1, sprintf('H_{max}: %.2f m', max_height));
text(impact_distance, max_height/4, sprintf(' R: %.2f m', impact_distance));
text(impact_distance, max_height/2, sprintf(' T: %.2f segs', impact_time));

for i = 1:stride:impact_idx
    set(h, 'XData', x(i), 'YData', y(i));
    set(rastro, 'XData', x(1:i), 'YData', y(1:i));
    drawnow;
end

set(h, 'XData', x(impact_idx), 'YData', y(impact_idx));
set(rastro, 'XData', x(1:impact_idx), 'YData', y(1:impact_idx));

assignin('base', 'x', x);
assignin('base', 'y', y);
assignin('base', 'time', time);
assignin('base', 'max_height', max_height);
assignin('base', 'impact_distance', impact_distance);
assignin('base', 'impact_time', impact_time);
assignin('base', 'out', simOut);
assignin('base', 'h', h);
assignin('base', 'rastro', rastro);

if strcmp(modelName, 'cannon_bullet_2')
    S = struct('time', time, 'x', x, 'y', y, ...
        'impact_time', impact_time, 'impact_distance', impact_distance, ...
        'max_height', max_height, 'out', simOut, 'h', h, 'rastro', rastro);
    consts = {'v0','theta0','m','d','rho','cd','x0','y0'};
    for k = 1:numel(consts)
        nm = consts{k};
        if evalin('base', sprintf('exist(''%s'',''var'')', nm))
            S.(nm) = evalin('base', nm);
        end
    end
    dataFile = fullfile(fileparts(get_param(modelName, 'FileName')), ...
        'data', 'cannon_bullet_2.mat');
    save(dataFile, '-struct', 'S');
end
end
