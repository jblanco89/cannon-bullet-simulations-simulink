%% run_cannon_bullet_1 — simula el modelo 1 (vacío) y ejecuta el post-proceso.
% Grafica/animacion la trayectoria y deja las metricas en el base workspace.
% El boton Run de Simulink ya no hace ese post-proceso (ver AGENTS.md).
si  = Simulink.SimulationInput('cannon_bullet_1');
si  = si.setPostSimFcn(@postsim_cannon);
out = sim(si);
