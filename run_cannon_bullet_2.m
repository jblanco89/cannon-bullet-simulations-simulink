%% run_cannon_bullet_2 — simula el modelo 2 (con resistencia) y ejecuta el post-proceso.
% Grafica/animacion la trayectoria, deja las metricas en el base workspace y
% regenera data/cannon_bullet_2.mat (17 variables canonicas).
% El boton Run de Simulink ya no hace ese post-proceso (ver AGENTS.md).
si  = Simulink.SimulationInput('cannon_bullet_2');
si  = si.setPostSimFcn(@postsim_cannon);
out = sim(si);
