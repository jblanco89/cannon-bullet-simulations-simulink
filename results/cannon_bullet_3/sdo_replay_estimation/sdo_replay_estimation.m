%% sdo_replay_estimation.m — Recrea paso a paso la estimación SDO de coefD
% (cannon_bullet_3 + experimento limpio de data/cannon_bullet_3_spesession.mat)
% Genera un PNG por cada evaluación del optimizador + selecciones en selected\

% --- localizar la raíz del repo (sube hasta encontrar cannon_bullet_3.slx) ---
scriptDir = fileparts(mfilename('fullpath'));
repoRoot  = scriptDir;
while ~isfile(fullfile(repoRoot,'cannon_bullet_3.slx')) && ~strcmp(repoRoot, fileparts(repoRoot))
    repoRoot = fileparts(repoRoot);
end
addpath(repoRoot);
sessionFile = fullfile(repoRoot,'data','cannon_bullet_3_spesession.mat');

runStamp = datestr(now,'yyyymmdd_HHMMSS');
capDir   = fullfile(tempdir, 'sdo_captures');   % fuera del repo, en el temp del sistema
selDir   = fullfile(capDir, 'selected');
doneFile = fullfile(capDir,'done.flag');

% --- limpieza de ejecuciones previas (run_*) antes de crear la nueva ---
old = dir(fullfile(capDir,'run_*'));
for i=1:numel(old)
    try, rmdir(fullfile(capDir, old(i).name), 's'); catch, end
end

% --- variables base del modelo (canónicas del repo) ---
v0 = 740; theta0 = pi/4; m = 16.556;
d = 0.10482; rho = 1.225; s = pi*(d/2)^2;
x0 = 0; y0 = 20;
coefD = 0;                              % punto de partida pedido
load_system('cannon_bullet_3');

stopFcnOrig = '';    % valor por si nunca se asigna
try
    if ~exist(selDir,'dir'), mkdir(selDir); end
    try, delete(fullfile(selDir,'*.png')); catch, end
    try, delete(fullfile(capDir,'done.flag')); catch, end
    runDir = fullfile(capDir, ['run_' runStamp]);
    mkdir(runDir);

    % --- StopFcn en blanco temporalmente (se restaura al final) ---
    stopFcnOrig = get_param('cannon_bullet_3','StopFcn');
    set_param('cannon_bullet_3','StopFcn','');
    cleanupObj = onCleanup(@() set_param('cannon_bullet_3','StopFcn',stopFcnOrig));

    % --- experimento de la sesión (limpio) ---
    S    = load(sessionFile);
    exp0 = S.SDOSessionData.Data.Workspace.LocalWorkspace.Air_Resistence_Estimation;
    exp  = exp0;
    p    = param.Continuous('coefD');
    p.Value = 0; p.Minimum = 0; p.Maximum = 1; p.Free = true;
    exp.Parameters = p;

    tsMeas = exp.OutputData(1).Values;
    tMeas  = tsMeas.Time;  yMeas = tsMeas.Data;
    csvPath = fullfile(runDir,'history.csv');
    fid = fopen(csvPath,'w'); fprintf(fid,'eval,coefD,SSE,kind\n'); fclose(fid);

    simulator = exp.createSimulator;
    simulator.Parameters = p;
    simulator = simulator.setup;

    fScale = 1.774118e11;   % SSE(coefD=0): escala de referencia

    evalFcn = @(P) sdoReplayCost(P, simulator, tMeas, yMeas, runDir, fScale);

    % --- opciones idénticas a la sesión original ---
    opt = S.SDOSessionData.Data.ToolData.ParameterEstimation.Options;

    % --- optimización ---
    [Pfin, info] = sdo.optimize(evalFcn, p, opt);
    save(fullfile(runDir,'resultados.mat'), 'Pfin','info');

    % --- capturas finales ---
    coefDfinal_local = Pfin.Value;
    fRef = 0.651205;    % valor final de la sesión original
    drawFinal(simulator, tMeas, yMeas, selDir, runDir, coefDfinal_local, fRef);

    % --- selección de capturas iniciales e intermedias ---
    pickSelected(runDir, selDir);

    % --- restauración ---
    try, simulator.restore(); catch, end
    clear cleanupObj
    try, set_param('cannon_bullet_3','StopFcn',stopFcnOrig); catch, end
    fid = fopen(fullfile(capDir,'done.flag'),'w'); fprintf(fid,'ok: coefD_recreado=%.6f\n', coefDfinal_local); fclose(fid);
    fprintf('=== TERMINADO === coefD_recreado=%.6f | sesion original=0.651205\n', coefDfinal_local);
catch ME
    % restauración garantizada aunque falle
    try, set_param('cannon_bullet_3','StopFcn',stopFcnOrig); catch, end
    try, fid=fopen(fullfile(capDir,'done.flag'),'w'); fprintf(fid,'error: %s\n', ME.message); fclose(fid); catch, end
    rethrow(ME);
end

%% ==================== funciones locales ====================
function [vals] = sdoReplayCost(P, simulator, tMeas, yMeas, runDir, fScale)
    % coste con captura por evaluación (vals.F como exige sdo.optimize)
    try
        P.Value = max(min(P.Value,1),0);
        simulator.Parameters = P;
        simO = simulator.sim;                       % fast restart
        xy   = simO.LoggedData.get('xy');
        tSim = xy.Time;  ySim = xy.Data(:,2);
        ySimOnMeas = interp1(tSim, ySim, tMeas, 'linear', 'extrap');
        F = sum((ySimOnMeas - yMeas).^2);
        vals = struct('F', F);
        plotAndSave(tMeas, yMeas, tSim, ySim, P.Value, F, runDir, 'eval');
    catch ME
        vals = struct('F', 1e15);
        csvAppend(-1, P.Value, NaN, sprintf('ERROR: %s', ME.message), runDir);
    end
end

function plotAndSave(tMeas, yMeas, tSim, ySim, coefDval, F, runDir, kind)
    nEval = numel(dir(fullfile(runDir, sprintf('%s_*.png', kind)))) + 1;
    fig = figure('Visible','on','Color','w','Position',[80 80 980 560]);
    ax = axes(fig); hold(ax,'on');
    plot(ax, tMeas, yMeas, '.', 'Color',[0.35 0.35 0.35], 'MarkerSize',3);
    plot(ax, tSim,  ySim,  '-', 'Color',[0.85 0.15 0.10], 'LineWidth',1.6);
    grid(ax,'on'); xlabel(ax,'tiempo [s]'); ylabel(ax,'altura y [m]');
    legend(ax, {'datos medidos (y de la sesión)','simulación con coefD propuesto'}, 'Location','best');
    title(ax, sprintf('%s eval %03d | coefD = %.6f | SSE = %.4g', kind, nEval, coefDval, F));
    xmax = max([tMeas(end), tSim(end)]);
    xlim(ax, [0 xmax]);
    fname = sprintf('%s/%s_%03d_coefD=%.6f.png', runDir, kind, nEval, coefDval);
    exportgraphics(fig, fname, 'Resolution', 110);
    close(fig);
    csvAppend(nEval, coefDval, F, kind, runDir);
end

function csvAppend(nEval, coefDval, F, kind, runDir)
    fid = fopen(fullfile(runDir,'history.csv'),'a');
    fprintf(fid,'%d,%.9f,%.9e,%s\n', nEval, coefDval, F, strrep(kind,',',' '));
    fclose(fid);
end

function drawFinal(simulator, tMeas, yMeas, selDir, runDir, coefDLocal, fRef)
    % (a) final con el coefD de la sesión original (0.651205)
    Pf = param.Continuous('coefD');
    Pf.Value = fRef; Pf.Minimum = 0; Pf.Maximum = 1; Pf.Free = true;
    simulator.Parameters = Pf;
    simO = simulator.sim;
    xy   = simO.LoggedData.get('xy');
    yS = xy.Data(:,2); tS = xy.Time;
    F = sum((interp1(tS, yS, tMeas, 'linear','extrap') - yMeas).^2);
    plotAndSave(tMeas, yMeas, tS, yS, fRef, F, runDir, 'final');
    d = dir(fullfile(runDir,'final_*.png'));
    if ~isempty(d)
        copyfile(fullfile(runDir, d(end).name), ...
            fullfile(selDir, '04_final_coefD_0.651205_ref_sesion.png'));
    end
    % (b) final con el coefD resultante de la recreación local
    Pf.Value = coefDLocal;
    simulator.Parameters = Pf;
    simO2 = simulator.sim;
    xy2   = simO2.LoggedData.get('xy');
    yS2 = xy2.Data(:,2); tS2 = xy2.Time;
    F2 = sum((interp1(tS2, yS2, tMeas, 'linear','extrap') - yMeas).^2);
    plotAndSave(tMeas, yMeas, tS2, yS2, coefDLocal, F2, runDir, 'final');
    d2 = dir(fullfile(runDir,'final_*.png'));
    if ~isempty(d2)
        copyfile(fullfile(runDir, d2(end).name), ...
            fullfile(selDir, sprintf('05_final_recreada_coefD=%.6f.png', coefDLocal)));
    end
end

function pickSelected(runDir, selDir)
    % 01_inicial: primera evaluación del optimizador (coefD=0)
    d0 = dir(fullfile(runDir,'eval_001_*.png'));
    if ~isempty(d0)
        copyfile(fullfile(runDir, d0(1).name), fullfile(selDir, ['01_inicial_', d0(1).name]));
    end
    % 02/03 medias: cuantiles 1/3 y 2/3 del conjunto único de iteraciones
    fid = fopen(fullfile(runDir,'history.csv'),'r');
    fgetl(fid);
    A  = textscan(fid,'%d%f%f%s', 'Delimiter',',');
    fclose(fid);
    enum = A{1}; cD = A{2}; kindk = A{4};
    good = enum > 0 & strcmp(kindk,'eval');
    uu = unique(round(cD(good)*1e6)/1e6);
    if numel(uu) >= 2
        tgt = [1/3 2/3];
        for j=1:2
            tt = uu(end)*tgt(j);
            [~, iPick] = min(abs(round(cD*1e6)/1e6 - tt));
            if good(iPick)
                coefv = cD(iPick);
                src = sprintf('%s/eval_%03d_coefD=%.6f.png', runDir, enum(iPick), coefv);
                if exist(src,'file')
                    copyfile(src, fullfile(selDir, sprintf('0%d_medio%d_coefD=%.6f.png', j+1, j, coefv)));
                end
            end
        end
    end
end
