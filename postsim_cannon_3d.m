function simOut = postsim_cannon_3d(simOut, opts)
%POSTSIM_CANNON_3D Post-proceso del modelo 3D (PostSimFcn de cannon_bullet_4).
%   Metricas, animacion 3D de la trayectoria y exportacion opcional a GIF/MP4.
%
%   opts (struct, opcional):
%     V0, Theta0, Delta0 : datos usados solo para titulo/nombres de archivo
%     Drift (logical)    : anade la desviacion empirica K*t^2*cos(alpha)
%     K (double)         : constante del drift (paper: 0.65)
%     Rotate (logical)   : paneo de camara durante la animacion
%     Spin (double)      : amplitud del paneo (grados; vuelve al inicio)
%     Export (string)    : "none" | "gif" | "mp4" | "both"
%     Frames (double)    : numero de fotogramas de la animacion
%     Fps (double)       : fotogramas por segundo para GIF/MP4

if nargin < 2 || isempty(opts), opts = struct(); end
opts = fillDefaults(opts);

modelName = simOut.SimulationMetadata.ModelInfo.ModelName;
t = simOut.xyz.Time;
r = simOut.xyz.Data;
x = r(:,1); y = r(:,2); z = r(:,3);

% --- metricas ---
impactTime    = t(end);
range         = x(end);
maxHeight     = max(z);
lateral       = y(end);

% angulo de mira y drift empirico del paper: y_drift = K*t^2*cos(alpha)
alpha   = atan2(z, x);
yDrift  = opts.K .* t.^2 .* cos(alpha);
if ~isempty(yDrift), yDrift(1) = 0; end
lateralDrift = lateral + yDrift(end);

metrics = struct( ...
    'v0', opts.V0, 'theta0', opts.Theta0, 'delta0', opts.Delta0, ...
    'drift', opts.Drift, 'K', opts.K, ...
    'impactTime', impactTime, 'range', range, 'maxHeight', maxHeight, ...
    'lateral', lateral, 'lateralDrift', lateralDrift, ...
    'samples', numel(t));

% --- figura y animacion ---
repoRoot = fileparts(get_param(modelName, 'FileName'));
outDir   = fullfile(repoRoot, 'results', modelName);
if ~exist(outDir, 'dir'), mkdir(outDir); end

fig = figure('Color', 'w', 'Position', [60 60 1180 720]);
ax  = axes(fig, 'Position', [0.06 0.08 0.68 0.84]);
hold(ax, 'on'); grid(ax, 'on'); box(ax, 'on'); view(ax, 3);
[az0, el0] = view(ax);
xlabel(ax, 'X: range [m]');
ylabel(ax, 'Y: lateral deviation [m]');
zlabel(ax, 'Z: altitude [m]');

deltaDeg = opts.Delta0*180/pi;
xmax = max(x)*1.05; if xmax <= 0, xmax = 1; end
ymin = min([0; y; y + yDrift]); ymax = max([0; y; y + yDrift]);
if ymax - ymin < 1, ymin = ymin - 1; ymax = ymax + 1; end
pad = 0.05*(ymax - ymin);
axis(ax, [0 xmax ymin - pad ymax + pad 0 maxHeight*1.1]);

% ground plane
patch(ax, [0 xmax xmax 0], [ymin-pad ymin-pad ymax+pad ymax+pad], ...
    [0 0 0 0], [0.93 0.94 0.96], 'EdgeColor', 'none', 'FaceAlpha', 0.65);

% both trajectories (the option only selects which one is animated)
hNo  = plot3(ax, x, y, z, '--', 'Color', [0.25 0.45 0.80], 'LineWidth', 1.9);
hYes = plot3(ax, x, y + yDrift, z, '-', 'Color', [0.82 0.35 0.05], 'LineWidth', 2.1);
legH = [hNo hYes];
leg  = {'Without drift', 'With drift'};

% impact markers
plot3(ax, x(end), y(end), z(end), 'o', 'MarkerSize', 7, ...
    'MarkerFaceColor', [0.25 0.45 0.80], 'MarkerEdgeColor', 'k', ...
    'HandleVisibility', 'off');
plot3(ax, x(end), y(end) + yDrift(end), z(end), 'o', 'MarkerSize', 7, ...
    'MarkerFaceColor', [0.82 0.35 0.05], 'MarkerEdgeColor', 'k', ...
    'HandleVisibility', 'off');

% animated projectile (short tail so the full curves stay visible)
if opts.Drift
    trailCol = [0.55 0.20 0.00];
else
    trailCol = [0.10 0.25 0.60];
end
trail  = plot3(ax, NaN, NaN, NaN, '-', 'Color', trailCol, 'LineWidth', 3.2, ...
    'HandleVisibility', 'off');
marker = plot3(ax, x(1), y(1), z(1), 'o', 'MarkerFaceColor', 'r', ...
    'MarkerEdgeColor', 'k', 'MarkerSize', 8, 'HandleVisibility', 'off');

legend(ax, legH, leg, 'Location', 'northwest', 'AutoUpdate', 'off');

title(ax, sprintf('3D trajectory  |  V_0 = %.1f m/s,  \\theta_0 = %.1f°,  \\delta_0 = %.2f°', ...
    opts.V0, opts.Theta0*180/pi, deltaDeg));

% final values panel
boxLines = { ...
    'FINAL VALUES';
    sprintf('y  (without drift)  %8.1f m', lateral);
    sprintf('y  (with drift)     %8.1f m', lateralDrift);
    sprintf('x  (range)          %8.1f m', range);
    sprintf('z  (max height)     %8.1f m', maxHeight);
    sprintf('t  (flight time)    %8.2f s', impactTime);
    '';
    sprintf('δ0 = %.1f°     K = %.2f m/s²', deltaDeg, opts.K);
    '';
    'Both curves are always shown;';
    'animation follows Drift on/off.'};
annotation(fig, 'textbox', [0.765 0.64 0.225 0.26], ...
    'String', boxLines, 'FontName', 'Consolas', 'FontSize', 10, ...
    'BackgroundColor', [0.975 0.982 1.000], ...
    'EdgeColor', [0.78 0.83 0.90], 'LineWidth', 0.8, ...
    'Interpreter', 'none', 'VerticalAlignment', 'top');

nFrames = max(2, min(opts.Frames, numel(t)));
idx = unique(round(linspace(1, numel(t), nFrames)));

doGif = any(strcmpi(opts.Export, {'gif','both'}));
doMp4 = any(strcmpi(opts.Export, {'mp4','both'}));
tag   = sprintf('delta_%05.2fdeg_drift_%d', deltaDeg, opts.Drift);

gifFile = fullfile(outDir, [tag '.gif']);
mp4File = fullfile(outDir, [tag '.mp4']);
if doGif && exist(gifFile, 'file'), delete(gifFile); end
if doMp4 && exist(mp4File, 'file'), delete(mp4File); end
vw = [];
if doMp4
    vw = VideoWriter(mp4File, 'MPEG-4');
    vw.FrameRate = opts.Fps;
    open(vw);
end

tailLen = max(10, round(0.06*numel(t)));
nF = numel(idx);
for k = 1:nF
    i = idx(k);
    yy = y;
    if opts.Drift, yy = y + yDrift; end
    i0 = max(1, i - tailLen);
    set(trail, 'XData', x(i0:i), 'YData', yy(i0:i), 'ZData', z(i0:i));
    set(marker, 'XData', x(i), 'YData', yy(i), 'ZData', z(i));
    if opts.Rotate && nF > 1
        frac = (k-1)/(nF-1);
        view(ax, az0 + opts.Spin * sin(pi*frac), el0);
    end
    drawnow;
    if doGif || doMp4
        fr = getframe(fig);
        if doGif
            [A, map] = rgb2ind(fr.cdata, 256);
            if k == 1
                imwrite(A, map, gifFile, 'gif', 'LoopCount', Inf, ...
                    'DelayTime', 1/opts.Fps);
            else
                imwrite(A, map, gifFile, 'gif', 'WriteMode', 'append', ...
                    'DelayTime', 1/opts.Fps);
            end
        end
        if doMp4, writeVideo(vw, fr.cdata); end
    end
end
if ~isempty(vw), close(vw); end

% estado final: cola corta sobre el impacto
yy = y; if opts.Drift, yy = y + yDrift; end
i0 = max(1, numel(t) - tailLen);
set(trail, 'XData', x(i0:end), 'YData', yy(i0:end), 'ZData', z(i0:end));
set(marker, 'XData', x(end), 'YData', yy(end), 'ZData', z(end));
drawnow;
exportgraphics(fig, fullfile(outDir, [tag '.png']), 'Resolution', 120);
save(fullfile(outDir, [tag '.mat']), 't', 'r', 'metrics', 'opts');

assignin('base', 'x3d', x);
assignin('base', 'y3d', y);
assignin('base', 'z3d', z);
assignin('base', 't3d', t);
assignin('base', 'yDrift3d', yDrift);
assignin('base', 'metrics3d', metrics);
assignin('base', 'out', simOut);
end

function opts = fillDefaults(opts)
%FILLDEFAULTS Completa los campos ausentes de opts.
d = struct( ...
    'V0', 740, 'Theta0', pi/4, 'Delta0', 0, ...
    'Drift', false, 'K', 0.65, ...
    'Rotate', true, 'Spin', 25, ...
    'Export', "none", 'Frames', 180, 'Fps', 20);
f = fieldnames(d);
for k = 1:numel(f)
    if ~isfield(opts, f{k})
        opts.(f{k}) = d.(f{k});
    end
end
end
