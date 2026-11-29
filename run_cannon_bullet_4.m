function out = run_cannon_bullet_4(opts)
%RUN_CANNON_BULLET_4 Simula el modelo 3D y ejecuta el post-proceso.
%   out = run_cannon_bullet_4() usa los valores por defecto (delta0 = 0).
%   out = run_cannon_bullet_4(Delta0=15*pi/180) lanza con azimut de 15 grados.
%   out = run_cannon_bullet_4(Drift=true, Export="gif") compara con el drift
%   empirico del paper y exporta la animacion.
%
%   Opciones (name-value):
%     V0, Theta0, Delta0  condiciones iniciales (rad para angulos)
%     Cd, Rho, D, M, G    parametros del proyectil y del aire
%     Z0                  altura inicial (m)
%     Drift, K            la animacion sigue la curva con drift (siempre
%                         se dibujan las dos: sin drift y con drift)
%     Rotate, Spin        paneo lento de la camara durante la animacion
%                         (amplitud en grados; Rotate=false lo desactiva)
%     Export              "none" | "gif" | "mp4" | "both"
%     Frames, Fps         animacion
arguments
    opts.V0     (1,1) double = 740
    opts.Theta0 (1,1) double = pi/4
    opts.Delta0 (1,1) double = 0
    opts.Cd     (1,1) double = 0.65
    opts.Rho    (1,1) double = 1.225
    opts.D      (1,1) double = 104.82e-3
    opts.M      (1,1) double = 16.556
    opts.G      (1,1) double = 9.8
    opts.Z0     (1,1) double = 20
    opts.Drift  (1,1) logical = false
    opts.K      (1,1) double = 0.65
    opts.Rotate (1,1) logical = true
    opts.Spin   (1,1) double = 25
    opts.Export (1,1) string = "none"
    opts.Frames (1,1) double = 180
    opts.Fps    (1,1) double = 20
end

si = Simulink.SimulationInput('cannon_bullet_4');
si = si.setVariable('v0', opts.V0);
si = si.setVariable('theta0', opts.Theta0);
si = si.setVariable('delta0', opts.Delta0);
si = si.setVariable('x0', 0);
si = si.setVariable('y0', 0);
si = si.setVariable('z0', opts.Z0);
si = si.setVariable('cd', opts.Cd);
si = si.setVariable('rho', opts.Rho);
si = si.setVariable('d', opts.D);
si = si.setVariable('s', pi*opts.D^2/4);
si = si.setVariable('m', opts.M);
si = si.setVariable('g', opts.G);
si = si.setVariable('K', opts.K);

pOpts = struct('V0', opts.V0, 'Theta0', opts.Theta0, 'Delta0', opts.Delta0, ...
    'Drift', opts.Drift, 'K', opts.K, 'Rotate', opts.Rotate, 'Spin', opts.Spin, ...
    'Export', opts.Export, 'Frames', opts.Frames, 'Fps', opts.Fps);

si = si.setPostSimFcn(@(o) postsim_cannon_3d(o, pOpts));
out = sim(si);
end
