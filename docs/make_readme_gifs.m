function make_readme_gifs(which)
%MAKE_README_GIFS Genera los GIF animados que ilustran los README de cada modelo.
%
%   make_readme_gifs()        regenera los cuatro GIF de la portada de cada
%                             cannon_bullet_N/README.md
%   make_readme_gifs([1 2])   regenera solo los indicados
%
%   Salidas (una por modelo, dentro de su carpeta):
%     cannon_bullet_1/media/trayectoria.gif    tiro en el vacio (x-y, y vertical)
%     cannon_bullet_2/media/trayectoria.gif    con resistencia del aire
%     cannon_bullet_3/media/sdo_convergence.gif copia de results/cannon_bullet_3
%     cannon_bullet_4/media/trayectoria_3d.gif 3D con y sin drift
%
%   Requiere la raiz del repo en el path (los modelos se resuelven por nombre).
%   No modifica los modelos ni el workspace de forma permanente: usa
%   SimulationInput y restaura el PreLoadFcn de cada modelo.
%
%   Ver cannon_bullet_N/README.md.

if nargin < 1 || isempty(which)
    which = [1 2 3 4];
end

root = fileparts(fileparts(mfilename('fullpath')));   % docs/ -> raiz del repo
oldPwd = pwd;
cleanup = onCleanup(@() cd(oldPwd));
cd(root);

for k = which
    switch k
        case 1
            gif2d('cannon_bullet_1', 'Tiro en el vacio (sin resistencia)', ...
                'R = 56.1 km  ·  H_{max} = 14.0 km  ·  T = 107 s', ...
                fullfile(root, 'cannon_bullet_1', 'media', 'trayectoria.gif'));
        case 2
            gif2d('cannon_bullet_2', 'Tiro con resistencia del aire', ...
                'R = 8.0 km  ·  H_{max} = 3.6 km  ·  T = 53.2 s', ...
                fullfile(root, 'cannon_bullet_2', 'media', 'trayectoria.gif'));
        case 3
            src = fullfile(root, 'results', 'cannon_bullet_3', 'sdo_convergence.gif');
            dst = fullfile(root, 'cannon_bullet_3', 'media', 'sdo_convergence.gif');
            if exist(src, 'file')
                copyfile(src, dst);
                fprintf('#3: copiado %s (%.0f KB)\n', dst, dir(dst).bytes / 1024);
            else
                warning('make_readme_gifs:sinFuente', ...
                    'No existe %s; ejecuta results/cannon_bullet_3/make_sdo_gif.m', src);
            end
        case 4
            gif3d(fullfile(root, 'cannon_bullet_4', 'media', 'trayectoria_3d.gif'));
    end
end
end

% -------------------------------------------------------------------------
function gif2d(mdl, titulo, subtitulo, archivo)
%GIF2D Animacion 2D de la trayectoria (x horizontal, y vertical) en km.
load_system(mdl);
evalin('base', get_param(mdl, 'PreLoadFcn'));

si = Simulink.SimulationInput(mdl);
o  = sim(si);
ts = o.xy;
X  = ts.Data(:, 1) / 1000;
Y  = ts.Data(:, 2) / 1000;
T  = ts.Time;

nFrames = 60;
idx = unique(round(linspace(1, numel(T), nFrames)));

fig = figure('Color', 'w', 'Position', [80 80 640 420], 'Visible', 'on');
hold on; grid on; box on;
plot(X, Y, '-', 'Color', [0.78 0.84 0.92], 'LineWidth', 1.2);
hTraz = plot(nan, nan, '-', 'Color', [0.10 0.35 0.75], 'LineWidth', 2.2);
hPunt = plot(nan, nan, 'o', 'MarkerSize', 7, 'MarkerFaceColor', [0.88 0.45 0.05], ...
    'MarkerEdgeColor', 'k');

xlabel('alcance x (km)'); ylabel('altura y (km)');
legend([hTraz hPunt], {'trayectoria', 'proyectil'}, 'Location', 'northeast');
xlim([0, max(X) * 1.02]); ylim([0, max(Y) * 1.10]);
set(gca, 'FontSize', 11);

if exist(archivo, 'file'), delete(archivo); end
for j = 1:numel(idx)
    n = idx(j);
    set(hTraz, 'XData', X(1:n), 'YData', Y(1:n));
    set(hPunt, 'XData', X(n),   'YData', Y(n));
    title({titulo, sprintf('%s   ·   t = %.1f s', subtitulo, T(n))}, 'FontSize', 12);
    drawnow;
    frame = getframe(fig);
    [A, map] = rgb2ind(frame2im(frame), 128);
    if j == 1
        imwrite(A, map, archivo, 'gif', 'LoopCount', Inf, 'DelayTime', 1/15);
    else
        imwrite(A, map, archivo, 'gif', 'WriteMode', 'append', 'DelayTime', 1/15);
    end
end
close(fig);
fprintf('%s: %s (%.0f KB, %d fotogramas)\n', mdl, archivo, dir(archivo).bytes / 1024, numel(idx));
end

% -------------------------------------------------------------------------
function gif3d(archivo)
%GIF3D Animacion 3D con y sin drift para delta0 = 15 grados.
mdl = 'cannon_bullet_4';
load_system(mdl);
evalin('base', get_param(mdl, 'PreLoadFcn'));

si = Simulink.SimulationInput(mdl);
si = si.setVariable('delta0', 15 * pi / 180);
o  = sim(si);

R = o.xyz.Data;
T = o.xyz.Time;
K = evalin('base', 'K');

x = R(:, 1) / 1000;  y = R(:, 2) / 1000;  z = R(:, 3) / 1000;
drift = K * T.^2 .* cos(atan2(R(:, 3), R(:, 1))) / 1000;

nFrames = 70;
idx = unique(round(linspace(1, numel(T), nFrames)));

fig = figure('Color', 'w', 'Position', [80 80 660 460]);
hold on; grid on; box on; daspect([1 1 0.85]);
view([-105 18]);
hGeo = plot3(x, y, z, '--', 'Color', [0.15 0.55 0.30], 'LineWidth', 1.4);
hDri = plot3(x, y + drift, z, '-', 'Color', [0.88 0.45 0.05], 'LineWidth', 2.2);
hP1  = plot3(nan, nan, nan, 'o', 'MarkerSize', 6, 'MarkerFaceColor', [0.15 0.55 0.30], ...
    'MarkerEdgeColor', 'k');
hP2  = plot3(nan, nan, nan, 'o', 'MarkerSize', 6, 'MarkerFaceColor', [0.88 0.45 0.05], ...
    'MarkerEdgeColor', 'k');

xlabel('X (km)'); ylabel('Y (km)'); zlabel('Z (km)');
legend([hGeo hDri], {'sin drift', 'con drift'}, 'Location', 'northwest');
axis([0 max(x) * 1.05 min([0 min(y)]) max(y + drift) * 1.05 0 max(z) * 1.08]);
set(gca, 'FontSize', 10);

if exist(archivo, 'file'), delete(archivo); end
for j = 1:numel(idx)
    n = idx(j);
    set(hGeo, 'XData', x(1:n), 'YData', y(1:n), 'ZData', z(1:n));
    set(hDri, 'XData', x(1:n), 'YData', y(1:n) + drift(1:n), 'ZData', z(1:n));
    set(hP1, 'XData', x(n), 'YData', y(n), 'ZData', z(n));
    set(hP2, 'XData', x(n), 'YData', y(n) + drift(n), 'ZData', z(n));
    title({'\delta_0 = 15^\circ: plano de tiro y desplazamiento por drift', ...
        sprintf('t = %.1f s   ·   drift = %.0f m', T(n), 1000 * drift(n))}, 'FontSize', 11);
    view([-105 + 55 * j / numel(idx), 18]);   % orbita lenta: revela el drift
    drawnow;
    frame = getframe(fig);
    [A, map] = rgb2ind(frame2im(frame), 128);
    if j == 1
        imwrite(A, map, archivo, 'gif', 'LoopCount', Inf, 'DelayTime', 1/15);
    else
        imwrite(A, map, archivo, 'gif', 'WriteMode', 'append', 'DelayTime', 1/15);
    end
end
close(fig);
fprintf('%s: %s (%.0f KB, %d fotogramas)\n', mdl, archivo, dir(archivo).bytes / 1024, numel(idx));
end
