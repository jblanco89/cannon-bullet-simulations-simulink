function y = ballisticPointMass(coefD, t, p)
%BALLISTICPOINTMASS Trayectoria 2D de punto-masa con arrastre cuadratico.
%
%   y = ballisticPointMass(coefD, t, p) integra el modelo de cannon_bullet_2
%   (rapidez V, angulo de trayectoria theta) con RK4 de paso fijo y devuelve
%   la altura y en los instantes t.
%
%   El modelo es el mismo de cannon_bullet_3:
%
%       dV/dt     = -coefD*rho*S/(2m)*V^2 - g*sin(theta)
%       dtheta/dt = -(g/V)*cos(theta)
%       dx/dt     = V*cos(theta)
%       dy/dt     = V*sin(theta)
%
%   p: struct con v0, theta0, m, d, rho, g, y0 y h (paso de integracion).
%   Se usa RK4 con paso fijo h para reproducir el solver ode4 del modelo;
%   si la trayectoria toca el suelo antes de t(end), se mantiene el ultimo
%   estado (el demo usa una ventana temporal anterior al impacto).
%
%   Ver gaussNewton, demo_gaussNewton_cannon.

t = t(:);
if t(1) ~= 0
    error('ballisticPointMass:t0', 'El vector t debe empezar en 0.');
end

h    = p.h;
tEnd = t(end);
N    = max(1, round(tEnd/h));
h    = tEnd/N;

z  = [0; p.y0; p.v0; p.theta0];      % [x; y; V; theta]
Z  = zeros(N+1, 4);
Z(1,:) = z.';

for k = 1:N
    z = rk4Step(z, h, p, coefD);
    if z(2) < 0
        z(2) = 0;
        Z(k+1:end,:) = repmat(z.', N+1-k, 1);
        break
    end
    Z(k+1,:) = z.';
end

tt = (0:N)'*h;
y  = interp1(tt, Z(:,2), t, 'linear');
end

% ------------------------------------------------------------------------
function z = rk4Step(z, h, p, coefD)
k1 = rhs(z, p, coefD);
k2 = rhs(z + 0.5*h*k1, p, coefD);
k3 = rhs(z + 0.5*h*k2, p, coefD);
k4 = rhs(z + h*k3,     p, coefD);
z  = z + (h/6)*(k1 + 2*k2 + 2*k3 + k4);
end

% ------------------------------------------------------------------------
function dz = rhs(z, p, coefD)
V  = max(z(3), 1e-9);                % evita la singularidad en V = 0
th = z(4);
S  = pi*p.d^2/4;
dz = [ V*cos(th); ...
       V*sin(th); ...
      -coefD*p.rho*S/(2*p.m)*V^2 - p.g*sin(th); ...
      -p.g*cos(th)/V ];
end
