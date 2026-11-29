%% demo_gaussNewton_cannon.m
% Acompana a docs/optimizacion_sdo.md: estima parametros del modelo
% balistico de cannon_bullet_3 con los metodos implementados en optim/.
%
%   1) GN con un parametro (coefD) y datos limpios: recuperacion exacta
%   2) LM con un parametro y datos con ruido: robustez y error estandar
%   3) Dos parametros (coefD, v0): identificables pero fuertemente
%      correlacionados (por que importa el condicionamiento de J'J)
%   4) Contraste con lsqnonlin (Optimization Toolbox), si esta disponible
%
% Uso:  demo_gaussNewton_cannon
%
% Ver gaussNewton.m, numJacobian.m y docs/optimizacion_sdo.md.

here = fileparts(mfilename('fullpath'));
addpath(here);

% --- modelo y datos ------------------------------------------------------
p = struct('v0',740, 'theta0',pi/4, 'm',16.556, 'd',0.10482, ...
           'rho',1.225, 'g',9.8, 'y0',20, 'h',0.02);
t = (0:0.02:45)';
coefTrue = 0.65;

yClean = ballisticPointMass(coefTrue, t, p);
rng(7);
yNoisy = yClean + 5*randn(size(yClean));      % sigma = 5 m

rClean = @(th) ballisticPointMass(th, t, p) - yClean;
rNoisy = @(th) ballisticPointMass(th, t, p) - yNoisy;

% --- 1) Gauss-Newton, un parametro, datos limpios ------------------------
[th1, i1] = gaussNewton(rClean, 0.45, ...
    struct('Method','gn', 'FDStep', 1e-6));

% --- 2) Levenberg-Marquardt, datos con ruido ----------------------------
[th3, i3] = gaussNewton(rNoisy, 0.45, ...
    struct('Method','lm', 'FDStep', 1e-6, 'Lambda0', 1e-2));

% --- 3) Dos parametros: coefD y v0 (correlacionados) --------------------
pv = @(v0) struct('v0',v0, 'theta0',p.theta0, 'm',p.m, 'd',p.d, ...
                  'rho',p.rho, 'g',p.g, 'y0',p.y0, 'h',p.h);
yPair = ballisticPointMass(coefTrue, t, p);
rPair = @(th) ballisticPointMass(th(1), t, pv(th(2))) - yPair;
[th4, i4] = gaussNewton(rPair, [0.5; 700], ...
    struct('Method','lm', 'FDStep', 1e-6, 'MaxIter', 30));
corr = NaN;
if ~isempty(i4.covariance)
    s = sqrt(diag(i4.covariance));
    corr = i4.covariance(1,2)/(s(1)*s(2));
end

% --- 4) Contraste con lsqnonlin ----------------------------------------
th5 = NaN; it5 = NaN;
try
    op = optimoptions('lsqnonlin', 'Display','off', ...
        'Algorithm','levenberg-marquardt');
    [th5, ~, ~, ~, out5] = lsqnonlin(rClean, 0.45, [], [], op);
    it5 = out5.iterations;
catch
    % Optimization Toolbox no disponible: se omite la comparacion
end

% --- tabla de resultados ------------------------------------------------
fprintf('\n%-38s %10s %6s %10s\n', 'Caso', 'coefD', 'iter', 'RMSE [m]');
fprintf('%s\n', repmat('-', 1, 68));
fprintf('%-38s %10.6f %6d %10.2e\n', 'GN, 1 parametro, datos limpios', th1, i1.iterations, i1.rmse);
fprintf('%-38s %10.6f %6d %10.4f\n', 'LM, 1 parametro, ruido 5 m', th3, i3.iterations, i3.rmse);
fprintf('%-38s %10.6f %6d %10.2e\n', 'LM, 2 parametros (coefD, v0)', th4(1), i4.iterations, i4.rmse);
if ~isnan(th5)
    fprintf('%-38s %10.6f %6d %10s\n', 'lsqnonlin (LM)', th5, it5, '-');
end

fprintf('\nError de coefD: %.2f %% (limpio) | %.4f %% (ruido)\n', ...
    100*(th1-coefTrue)/coefTrue, 100*(th3-coefTrue)/coefTrue);
if ~isempty(i3.stdErr)
    fprintf('Error estandar (ruido, 1 sigma): %.2e\n', i3.stdErr(1));
end
fprintf('Par (coefD, v0) estimado: [%.6f, %.3f]  (real: [0.65, 740])\n', th4(1), th4(2));
fprintf('Correlacion coefD-v0: %.4f  (1 = no identificables por separado)\n', corr);
fprintf('\nReferencia SDO (paper #3): 0.651205 sesion | 0.651611 replay | 0.650000 optimo LS\n');

% --- figura: convergencia del coste ------------------------------------
figure('Color','w','Position',[80 80 720 420]);
c1 = arrayfun(@(s) s.cost, i1.history);
c3 = arrayfun(@(s) s.cost, i3.history);
c4 = arrayfun(@(s) s.cost, i4.history);
semilogy(c1, '-o', 'LineWidth', 1.8); hold on; grid on;
semilogy(c3, '-^', 'LineWidth', 1.8);
semilogy(c4, '-s', 'LineWidth', 1.8);
xlabel('iteracion'); ylabel('J = 0.5||r||^2');
legend({'GN 1 param (limpio)','LM 1 param (ruido)','LM 2 params'}, ...
    'Location','southwest');
title('Convergencia del coste');
