classdef testGaussNewton < matlab.unittest.TestCase
%TESTGAUSSNEWTON Pruebas unitarias de optim/gaussNewton.m.
%
%   Ejecutar con:
%     runtests('optim/testGaussNewton.m')
%
%   Ver docs/optimizacion_sdo.md.

    methods (Test)
        function convergeEnUnPasoSiElResiduoEsLineal(tc)
            % r(th) = A*th - b  ->  el modelo cuadratico es exacto
            A = [1; 2; 3; 4];
            b = [1.1; 1.9; 3.2; 3.8];
            r = @(th) A*th - b;
            [th, info] = gaussNewton(r, 0, ...
                struct('Method','gn', 'FDStep', 1e-7));
            tc.verifyEqual(th, A\b, 'AbsTol', 1e-6);
            tc.verifyLessThanOrEqual(info.iterations, 2);
            % en un problema lineal el residuo minimo no es nulo:
            % se compara con el valor analitico
            rmin = norm(A*(A\b) - b)/sqrt(numel(b));
            tc.verifyEqual(info.rmse, rmin, 'RelTol', 1e-4);
        end

        function recuperaDosParametrosCorrelacionados(tc)
            % modelo y = a*exp(-b*t): parametros identificables
            t  = (0:0.1:5)';
            y  = 2.5*exp(-0.8*t);
            r  = @(th) th(1)*exp(-th(2)*t) - y;
            [th, info] = gaussNewton(r, [1; 1], ...
                struct('Method','lm', 'FDStep', 1e-7, 'MaxIter', 50));
            tc.verifyEqual(th(1), 2.5, 'RelTol', 1e-6);
            tc.verifyEqual(th(2), 0.8, 'RelTol', 1e-6);
            tc.verifyEqual(size(info.covariance), [2 2]);
        end

        function lmResuelveJacobianoSingular(tc)
            % r = th1 + th2 - 1: infinitas soluciones (J'J singular)
            r = @(th) th(1) + th(2) - 1;
            [th, info] = gaussNewton(r, [0.2; 0.2], ...
                struct('Method','lm', 'FDStep', 1e-7));
            tc.verifyTrue(all(isfinite(th)));
            tc.verifyLessThan(abs(r(th)), 1e-6);
            tc.verifyEqual(info.exitflag, 1, ...
                'El criterio esperado es TolFun.');
        end

        function respetaLasCotas(tc)
            % minimo sin cotas en 2, pero acotado a [0, 1]
            r = @(th) th - 2;
            [th, info] = gaussNewton(r, 0.5, ...
                struct('Method','lm', 'Bounds', [0 1], 'FDStep', 1e-7));
            tc.verifyEqual(th, 1, 'AbsTol', 1e-9);
            tc.verifyEqual(info.exitflag, 3, ...
                'Gradiente proyectado nulo: optimo en la cota (KKT).');
        end

        function estimaErrorEstandar(tc)
            % datos lineales con ruido conocido: stdErr ~ sigma/sqrt(sum(a.^2))
            rng(3);
            a = (1:20)';
            th0 = 0.7;
            y = a*th0 + 0.5*randn(size(a));
            r = @(th) a*th - y;
            [th, info] = gaussNewton(r, 0.2, ...
                struct('Method','gn', 'FDStep', 1e-7));
            tc.verifyEqual(th, th0, 'AbsTol', 0.05);
            % coherencia con la formula sigma^2*(A'A)^-1
            sigma2 = 2*info.cost/(numel(a) - 1);
            tc.verifyEqual(info.stdErr, sqrt(sigma2/sum(a.^2)), 'RelTol', 1e-8);
            % y orden de magnitud frente al valor poblacional
            tc.verifyLessThan(abs(info.stdErr/(0.5/sqrt(sum(a.^2))) - 1), 0.75);
        end
    end
end
