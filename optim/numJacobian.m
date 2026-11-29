function [J, f0] = numJacobian(fun, x, f0, relStep)
%NUMJACOBIAN Jacobiano de una funcion vectorial por diferencias centrales.
%
%   J = numJacobian(fun, x) devuelve la matriz NxP cuyas columnas son
%   d fun / d x_j, estimadas con diferencias centrales.
%
%   [J, f0] = numJacobian(fun, x, f0) reutiliza f0 = fun(x) si se pasa
%   (ahorra una evaluacion). Si se omite o esta vacio, se calcula.
%
%   [...] = numJacobian(fun, x, f0, relStep) usa un paso relativo
%   h_j = relStep*max(1,|x_j|). Por defecto relStep = sqrt(eps), que
%   equilibra error de truncamiento y de redondeo para funciones suaves.
%   Para simuladores con ruido conviene un paso mayor (1e-6 a 1e-4).
%
%   Ver docs/optimizacion_sdo.md, seccion 6 ("Derivadas").
%
%   Ejemplo:
%     f = @(x) [x(1)^2; sin(x(2))];
%     J = numJacobian(f, [2; 0.3]);   % ~ [4 0; 0 0.955]

if nargin < 3, f0 = []; end
if nargin < 4 || isempty(relStep), relStep = sqrt(eps); end

x = x(:);
if isempty(f0), f0 = fun(x); end
f0 = f0(:);

P = numel(x);
J = zeros(numel(f0), P);
for j = 1:P
    h  = relStep * max(1, abs(x(j)));
    xp = x; xp(j) = x(j) + h;
    xm = x; xm(j) = x(j) - h;
    J(:, j) = (fun(xp) - fun(xm)) / (2*h);
end
end
