function [theta, info] = gaussNewton(residual, theta0, opts)
%GAUSSNEWTON Minimos cuadrados no lineales con Gauss-Newton o Levenberg-Marquardt.
%
%   [theta, info] = gaussNewton(residual, theta0)
%   [theta, info] = gaussNewton(residual, theta0, opts)
%
%   ENTRADAS
%     residual : handle r = residual(theta) que devuelve un vector columna
%                Nx1 con el residuo (modelo - datos).
%     theta0   : vector Px1 con el valor inicial.
%     opts     : struct opcional (ver mas abajo).
%
%   SALIDAS
%     theta : estimacion final.
%     info  : struct con
%               .iterations  iteraciones realizadas
%               .cost        coste final, J = 0.5*||r||^2
%               .rmse        sqrt(mean(r.^2))
%               .gNorm       ||J'r||_inf en el optimo
%               .exitflag    1 TolFun | 2 TolX | 3 TolGrad | 5 frontera | 0 MaxIter
%               .message     texto del criterio de parada
%               .history     struct array (iter, cost, gNorm, lambda, step)
%               .jacobian    Jacobiano final
%               .covariance  sigma^2*(J'J)^-1 (si N > P)
%               .stdErr      error estandar de cada parametro (si N > P)
%
%   OPCIONES (todas con valor por defecto)
%     Method      'lm' | 'gn'         'lm'  (LM amortiguado)
%     MaxIter     100
%     TolX        1e-8                paso relativo
%     TolFun      1e-10               mejora relativa del coste
%     TolGrad     1e-8                ||J'r||_inf
%     Lambda0     1e-3                amortiguamiento inicial (LM)
%     LambdaUp    10                  factor al rechazar un paso
%     LambdaDown  10                  factor al aceptar un paso
%     FDStep      sqrt(eps)           paso relativo del Jacobiano numerico
%     CentralDiff true                false -> diferencias forward
%     Bounds      []                  [lb ub] o []; se aplica proyeccion
%     LineSearch  true                backtracking de Armijo (solo 'gn')
%     Verbose     false
%
%   El coste es J(theta) = 0.5*sum(r.^2). En cada iteracion se resuelve
%
%       (J'J + lambda*diag(J'J)) * delta = -J'r
%
%   que es Gauss-Newton puro si lambda = 0 y Levenberg-Marquardt si
%   lambda > 0. Ver docs/optimizacion_sdo.md para el desarrollo.
%
%   Ejemplo:
%     t  = (0:0.02:45)';
%     p  = struct('v0',740,'theta0',pi/4,'m',16.556,'d',0.10482, ...
%                 'rho',1.225,'g',9.8,'y0',20,'h',0.02);
%     ym = ballisticPointMass(0.65, t, p);
%     r  = @(th) ballisticPointMass(th, t, p) - ym;
%     [th, info] = gaussNewton(r, 0.45);
%
%   Ver tambien numJacobian, ballisticPointMass, demo_gaussNewton_cannon.

if nargin < 3 || isempty(opts), opts = struct(); end
o = fillDefaults(opts);

theta = theta0(:);
lb = -inf(size(theta));  ub = inf(size(theta));
if ~isempty(o.Bounds)
    lb = o.Bounds(:,1);  ub = o.Bounds(:,2);
    if numel(lb) ~= numel(theta)
        error('gaussNewton:Bounds', 'Bounds debe ser Px2 con P = numel(theta0).');
    end
end

r = residual(theta);  r = r(:);
cost = 0.5*(r'*r);
lambda = o.Lambda0;

hist = struct('iter', {}, 'cost', {}, 'gNorm', {}, 'lambda', {}, 'step', {});

exitflag = 0;
message  = 'Se alcanzo MaxIter.';
J = [];

for k = 1:o.MaxIter
    % --- Jacobiano y gradiente del coste --------------------------------
    if o.CentralDiff
        J = numJacobian(residual, theta, r, o.FDStep);
    else
        J = forwardJacobian(residual, theta, r, o.FDStep);
    end
    g  = J'*r;
    gN = norm(projectedGradient(g, theta, lb, ub), inf);   % KKT con cotas

    hist(end+1) = struct('iter', k, 'cost', cost, 'gNorm', gN, ...
        'lambda', lambda, 'step', NaN); %#ok<AGROW>

    if o.Verbose
        fprintf('  it %2d  cost=%12.4e  |J''r|=%9.2e  lambda=%.1e\n', k, cost, gN, lambda);
    end
    if gN < o.TolGrad
        exitflag = 3;  message = 'Gradiente despreciable (TolGrad).';  break
    end

    % --- paso -----------------------------------------------------------
    H = J'*J;
    d = diag(H);  d(d <= 0) = 1;          % evita dividir por cero
    if strcmpi(o.Method, 'lm')
        A = H + lambda*diag(d);
        delta = solveDamped(A, g);
    else
        delta = solveDamped(H, g);        % lambda = 0
    end
    if any(~isfinite(delta))
        exitflag = -1;  message = 'Sistema singular: use Method = ''lm''.';  break
    end

    % --- aceptacion del paso --------------------------------------------
    thetaOld = theta;
    improved = false;
    for trial = 1:2
        thetaNew = project(theta + delta, lb, ub);
        rNew = residual(thetaNew);  rNew = rNew(:);
        costNew = 0.5*(rNew'*rNew);

        if costNew < cost
            improved = true;
            break
        end

        if strcmpi(o.Method, 'lm')
            lambda = min(lambda*o.LambdaUp, 1e16);     % mas amortiguamiento
            A = H + lambda*diag(d);
            delta = solveDamped(A, g);
        elseif o.LineSearch
            delta = 0.5*delta;                          % backtracking
        else
            break
        end
    end

    if ~improved
        if norm(projectedGradient(g, theta, lb, ub), inf) < o.TolGrad
            exitflag = 5;  message = 'Optimo sobre una cota (KKT).';
        else
            exitflag = 4;  message = 'No se encontro un paso que reduzca el coste.';
        end
        break
    end

    if strcmpi(o.Method, 'lm')
        lambda = max(lambda/o.LambdaDown, 1e-12);
    end

    stepNorm = norm(thetaNew - thetaOld);
    hist(end).step = stepNorm;
    costOld = cost;
    theta = thetaNew;  r = rNew;  cost = costNew;

    % --- criterios de parada --------------------------------------------
    if abs(costOld - cost) <= o.TolFun*max(1, costOld)
        exitflag = 1;  message = 'Mejora del coste por debajo de TolFun.';  break
    end
    if stepNorm <= o.TolX*(norm(theta) + o.TolX)
        exitflag = 2;  message = 'Paso relativo por debajo de TolX.';  break
    end
end

% --- salida -------------------------------------------------------------
info = struct();
info.iterations = k;
info.cost   = cost;
info.rmse   = sqrt(mean(r.^2));
info.gNorm  = norm(J'*r, inf);
info.exitflag = exitflag;
info.message  = message;
info.history  = hist;
info.jacobian = J;
info.covariance = [];
info.stdErr     = [];
N = numel(r);  P = numel(theta);
if N > P && ~isempty(J)
    sigma2 = 2*cost/(N - P);                 % cost = 0.5*SSE
    H = J'*J;
    if rcond(H) > eps
        info.covariance = sigma2*(H\eye(P));
        info.stdErr     = sqrt(diag(info.covariance));
    end
end
end

% ------------------------------------------------------------------------
function o = fillDefaults(opts)
d = struct( ...
    'Method', 'lm', 'MaxIter', 100, ...
    'TolX', 1e-8, 'TolFun', 1e-10, 'TolGrad', 1e-8, ...
    'Lambda0', 1e-3, 'LambdaUp', 10, 'LambdaDown', 10, ...
    'FDStep', sqrt(eps), 'CentralDiff', true, 'Bounds', [], ...
    'LineSearch', true, 'Verbose', false);
f = fieldnames(d);
o = d;
for i = 1:numel(f)
    if isfield(opts, f{i})
        o.(f{i}) = opts.(f{i});
    end
end
% 'gn' puro no usa amortiguamiento
if strcmpi(o.Method, 'gn')
    o.Lambda0 = 0;
end
end

% ------------------------------------------------------------------------
function delta = solveDamped(A, g)
% Resuelve A*delta = -g con respaldo pseudo-inverso si A es singular.
warning('off', 'MATLAB:nearlySingularMatrix');
warning('off', 'MATLAB:singularMatrix');
delta = -(A\g);
if any(~isfinite(delta)) || any(abs(delta) > 1e12)
    delta = -pinv(A)*g;
end
warning('on', 'MATLAB:nearlySingularMatrix');
warning('on', 'MATLAB:singularMatrix');
end

% ------------------------------------------------------------------------
function gP = projectedGradient(g, theta, lb, ub)
% Gradiente proyectado: se anulan las componentes que apuntan fuera del
% dominio factible (condiciones KKT de caja).
gP = g;
gP(theta <= lb & g >= 0) = 0;
gP(theta >= ub & g <= 0) = 0;
end

% ------------------------------------------------------------------------
function theta = project(theta, lb, ub)
theta = min(max(theta, lb), ub);
end

% ------------------------------------------------------------------------
function J = forwardJacobian(fun, x, f0, relStep)
% Diferencias forward (P+1 evaluaciones). Util con simuladores caros.
P = numel(x);
J = zeros(numel(f0), P);
for j = 1:P
    h  = relStep*max(1, abs(x(j)));
    xp = x;  xp(j) = x(j) + h;
    J(:, j) = (fun(xp) - f0)/h;
end
end
