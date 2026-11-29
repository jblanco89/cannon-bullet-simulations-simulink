%% add_resultados.m - panel de resultados y boton plot3D en cannon_bullet_4
% Inserta un grupo de Display (zmax, alcance, y sin/con drift, dy final) y
% una anotacion clicable que lanza plot3d_cannon4.
%
% El script es idempotente: borra solo los bloques y anotaciones que crea.

mdl = 'cannon_bullet_4';
if ~bdIsLoaded(mdl), load_system(mdl); end

% --- limpieza de una ejecucion previa (solo lo propio) -------------------
propios = {'res_demux','res_minmax','res_drift','zmax','x alcance', ...
           'y sin drift','y con drift','dy final'};
for k = 1:numel(propios)
    b = [mdl '/' propios{k}];
    if getSimulinkBlockHandle(b) ~= -1
        delete_block(b);
    end
end
an = find_system(mdl,'FindAll','on','Type','annotation');
for k = 1:numel(an)
    try
        t = get_param(an(k),'PlainText');
        if contains(t,'RESULTADOS') || contains(t,'plot3D')
            delete(an(k));
        end
    catch
    end
end

% borrar lineas huerfanas que hayan quedado al eliminar los bloques
L = find_system(mdl,'SearchDepth',1,'FindAll','on','Type','Line');
for k = numel(L):-1:1
    try
        q = get_param(L(k),'DstPortHandle');
        if any(q == -1)
            delete_line(L(k));
        end
    catch
        % linea ya eliminada: nada que hacer
    end
end

% --- subsystem: drift final ---------------------------------------------
sys = [mdl '/res_drift'];
add_block('simulink/Ports & Subsystems/Subsystem', sys, ...
    'Position', [1000 310 1065 395]);
% quitar el contenido por defecto (si existe)
for nm = {'In1','Out1'}
    b = [sys '/' nm{1}];
    if getSimulinkBlockHandle(b) ~= -1
        delete_block(b);
    end
end

add_block('simulink/Sources/In1', [sys '/xyz'], ...
    'Position', [20 100 50 114], 'Port', '1');
add_block('simulink/Sources/Constant', [sys '/K'], ...
    'Position', [20 150 60 170], 'Value', 'K');
add_block('simulink/Sources/Clock', [sys '/t'], ...
    'Position', [20 210 50 230]);
add_block('simulink/User-Defined Functions/MATLAB Function', ...
    [sys '/driftFinal'], 'Position', [110 85 235 225]);
add_block('simulink/Sinks/Out1', [sys '/yDrift'], ...
    'Position', [290 120 320 134], 'Port', '1');
add_block('simulink/Sinks/Out1', [sys '/dy'], ...
    'Position', [290 180 320 194], 'Port', '2');

% codigo de la MATLAB Function (antes de cablear: fija el numero de puertos)
code = [ ...
    'function [yDrift, dy] = driftFinal(xyz, t, K)' newline ...
    '%#codegen' newline ...
    '% Drift empirico del paper: y_drift = K*t^2*cos(alpha), alpha = atan2(z,x)' newline ...
    'x = xyz(1);' newline ...
    'y = xyz(2);' newline ...
    'z = xyz(3);' newline ...
    'd = K*t^2*cos(atan2(z,x));' newline ...
    'yDrift = y + d;' newline ...
    'dy = abs(d);' newline];
rt = sfroot();
ch = find(rt, '-isa', 'Stateflow.EMChart');
for k = 1:numel(ch)
    if endsWith(ch(k).Path, [mdl '/res_drift/driftFinal'])
        ch(k).Script = code;
    end
end

add_line(sys, 'xyz/1', 'driftFinal/1', 'autorouting', 'on');
add_line(sys, 't/1', 'driftFinal/2', 'autorouting', 'on');
add_line(sys, 'K/1', 'driftFinal/3', 'autorouting', 'on');
add_line(sys, 'driftFinal/1', 'yDrift/1', 'autorouting', 'on');
add_line(sys, 'driftFinal/2', 'dy/1', 'autorouting', 'on');

% --- displays y calculo --------------------------------------------------
add_block('simulink/Signal Routing/Demux', [mdl '/res_demux'], ...
    'Position', [1000 165 1006 265], 'Outputs', '3');
add_block('simulink/Math Operations/MinMax', [mdl '/res_minmax'], ...
    'Position', [1020 245 1060 275], 'Function', 'max');

dsp = {'x alcance',   [1115 150 1215 172]; ...
       'y sin drift', [1115 200 1215 222]; ...
       'zmax',        [1115 255 1215 277]; ...
       'y con drift', [1115 305 1215 327]; ...
       'dy final',    [1115 355 1215 377]};
for k = 1:size(dsp,1)
    add_block('simulink/Sinks/Display', [mdl '/' dsp{k,1}], ...
        'Position', dsp{k,2}, 'Format', 'short');
end

add_line(mdl, 'Position/1',    'res_demux/1',   'autorouting', 'on');
add_line(mdl, 'res_demux/1',   'x alcance/1',   'autorouting', 'on');
add_line(mdl, 'res_demux/2',   'y sin drift/1', 'autorouting', 'on');
add_line(mdl, 'res_demux/3',   'res_minmax/1',  'autorouting', 'on');
add_line(mdl, 'res_minmax/1',  'zmax/1',        'autorouting', 'on');
add_line(mdl, 'Position/1',    'res_drift/1',   'autorouting', 'on');
add_line(mdl, 'res_drift/1',   'y con drift/1', 'autorouting', 'on');
add_line(mdl, 'res_drift/2',   'dy final/1',    'autorouting', 'on');

% --- anotaciones: titulo y boton ----------------------------------------
t = Simulink.Annotation(mdl, 'RESULTADOS AL IMPACTO  (alturas y alcance en m)');
t.Position = [1000 92 1360 114];
t.FontSize = 11;
t.FontWeight = 'bold';
t.ForegroundColor = 'black';

b = Simulink.Annotation(mdl, 'plot3D');
b.Position = [1000 420 1125 458];
b.FontSize = 13;
b.FontWeight = 'bold';
b.BackgroundColor = 'lightBlue';
b.ForegroundColor = 'blue';
b.ClickFcn = 'plot3d_cannon4';

fprintf('panel insertado. dirty=%s\n', get_param(mdl,'Dirty'));
