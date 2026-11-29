function make_sdo_gif(outFile, frameDir, width, delay)
%MAKE_SDO_GIF Anima la convergencia de la estimacion SDO de coefD.
%   Empaqueta los PNG de cada evaluacion del optimizador (eval_*.png y
%   final_*.png) en un GIF con bucle infinito. Antepone una portada para
%   que el primer fotograma (el que se ve en un PDF) sea informativo.
%
%   make_sdo_gif(outFile, frameDir, width, delay)
%     outFile  : ruta del GIF de salida
%     frameDir : carpeta con eval_*.png / final_*.png
%     width    : ancho de cada fotograma en pixeles (por defecto 760)
%     delay    : segundos por fotograma (por defecto 0.7)

if nargin < 1 || isempty(outFile)
    outFile = fullfile(fileparts(mfilename('fullpath')), 'sdo_convergence.gif');
end
if nargin < 2 || isempty(frameDir)
    frameDir = fullfile(fileparts(mfilename('fullpath')), ...
        'sdo_replay_estimation', 'run_20261101_171822');
end
if nargin < 3 || isempty(width), width = 760; end
if nargin < 4 || isempty(delay), delay = 0.7; end

files = [dir(fullfile(frameDir,'eval_*.png')); dir(fullfile(frameDir,'final_*.png'))];
[~, order] = sort({files.name});
files = files(order);
if isempty(files)
    error('make_sdo_gif: no se encontraron capturas en %s', frameDir);
end

% --- portada -------------------------------------------------------------
cardFile = [tempname '.png'];
f = figure('Color','w','Units','inches','Position',[1 1 7.6 4.79]);
ax = axes('Position',[0 0 1 1]); axis(ax,'off'); hold(ax,'on');
xlim(ax,[0 1]); ylim(ax,[0 1]);
text(ax,0.5,0.66,'Reproducción de la estimación SDO','FontSize',26, ...
    'FontWeight','bold','HorizontalAlignment','center');
text(ax,0.5,0.50,'coefD: 0 \rightarrow 0.6516   ·   25 evaluaciones','FontSize',17, ...
    'HorizontalAlignment','center');
text(ax,0.5,0.37,'cannon\_bullet\_3   ·   sdo\_replay\_estimation.m','FontSize',14, ...
    'Color',[0.35 0.35 0.35],'HorizontalAlignment','center');
print(f,'-dpng','-r100',cardFile); close(f);

if isfile(outFile), delete(outFile); end
frame = imread(cardFile);
frame = imresize(frame, [round(size(frame,1)*width/size(frame,2)), width]);
[imind, cm] = rgb2ind(frame, 256);
imwrite(imind, cm, outFile, 'gif', 'LoopCount', Inf, 'DelayTime', 5*delay);
delete(cardFile);

% --- fotogramas ----------------------------------------------------------
for k = 1:numel(files)
    I = imread(fullfile(frameDir, files(k).name));
    I = imresize(I, [round(size(I,1)*width/size(I,2)), width]);
    if k == numel(files)
        d = 4*delay;                 % mantener el resultado final
    else
        d = delay;
    end
    [imind, cm] = rgb2ind(I, 256);
    imwrite(imind, cm, outFile, 'gif', 'WriteMode', 'append', 'DelayTime', d);
end
d = dir(outFile);
fprintf('GIF: %s (%d fotogramas, %.1f MB)\n', outFile, numel(files)+1, d.bytes/1e6);
end
