function plot3d_cannon4()
%PLOT3D_CANNON4 Animacion 3D del modelo cannon_bullet_4 (boton "plot3D").
%
%   Repite la simulacion con los parametros que haya en el workspace base
%   (v0, theta0, delta0, K y, si existe, Drift) y lanza el post-proceso 3D:
%   trayectoria, panel FINAL VALUES, comparacion sin/con drift y paneo de
%   camara. Equivale a run_cannon_bullet_4 con esos valores.
%
%   Se invoca desde la anotacion "plot3D" del canvas del modelo.
%
%   Ver run_cannon_bullet_4, postsim_cannon_3d.

mdl = 'cannon_bullet_4';
if ~bdIsLoaded(mdl)
    load_system(mdl);
end

v0     = baseVar('v0', 740);
theta0 = baseVar('theta0', pi/4);
delta0 = baseVar('delta0', 0);
K      = baseVar('K', 0.65);
drift  = logical(baseVar('Drift', false));

run_cannon_bullet_4(V0=v0, Theta0=theta0, Delta0=delta0, ...
    K=K, Drift=drift, Export="none");
end

% ------------------------------------------------------------------------
function v = baseVar(name, default)
%BASEVAR Valor de una variable del workspace base, o un valor por defecto.
if evalin('base', sprintf('exist(''%s'',''var'')', name))
    v = evalin('base', name);
else
    v = default;
end
end
