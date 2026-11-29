%% fix_panel.m - reordena el panel y arregla el maximo acumulado de z
mdl = 'cannon_bullet_4';

% --- posiciones definitivas ---------------------------------------------
pDemux  = [990 160 996 260];
pMinMax = [1010 228 1050 268];
pDelay  = [1058 275 1098 305];
pDrift  = [1000 330 1065 415];
pX      = [1110 150 1210 172];
pY      = [1110 195 1210 217];
pZ      = [1110 240 1210 262];
pYD     = [1110 330 1210 352];
pDY     = [1110 375 1210 397];

set_param([mdl '/res_demux'],  'Position', pDemux);
set_param([mdl '/res_drift'],  'Position', pDrift);
set_param([mdl '/x alcance'],  'Position', pX);
set_param([mdl '/y sin drift'],'Position', pY);
set_param([mdl '/zmax'],       'Position', pZ);
set_param([mdl '/y con drift'],'Position', pYD);
set_param([mdl '/dy final'],   'Position', pDY);

% --- maximo acumulado: MinMax(u1,u2) realimentado con Unit Delay --------
% limpiar conexiones del bloque anterior
try, delete_line(mdl,'res_demux/3'); catch, end
lh = get_param(get_param([mdl '/zmax'],'PortHandles').Inport(1),'Line');
if lh > 0, delete_line(lh); end
if getSimulinkBlockHandle([mdl '/res_minmax']) ~= -1, delete_block([mdl '/res_minmax']); end
if getSimulinkBlockHandle([mdl '/res_delay'])  ~= -1, delete_block([mdl '/res_delay']);  end

add_block('simulink/Math Operations/MinMax', [mdl '/res_minmax'], ...
    'Position', pMinMax, 'Function', 'max', 'Inputs', '2');
add_block('simulink/Discrete/Unit Delay', [mdl '/res_delay'], ...
    'Position', pDelay, 'InitialCondition', 'z0');

add_line(mdl, 'res_demux/3',  'res_minmax/1', 'autorouting', 'on');
add_line(mdl, 'res_minmax/1','res_delay/1',  'autorouting', 'on');
add_line(mdl, 'res_delay/1', 'res_minmax/2', 'autorouting', 'on');
add_line(mdl, 'res_minmax/1','zmax/1',       'autorouting', 'on');

% --- aspecto: sin nombres internos ni miniatura -------------------------
for nm = {'res_demux','res_minmax','res_delay','res_drift'}
    set_param([mdl '/' nm{1}], 'ShowName', 'off');
end
set_param([mdl '/res_drift'], 'ContentPreviewEnabled', 'off');

% --- formato de los displays -------------------------------------------
for nm = {'x alcance','y sin drift','zmax','y con drift','dy final'}
    set_param([mdl '/' nm{1}], 'Format', 'long');
end

fprintf('panel reordenado. dirty=%s\n', get_param(mdl,'Dirty'));
