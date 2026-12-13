# Fundamentos matemáticos de la optimización usada en `cannon_bullet_3`

> Documento de apoyo del paper de `cannon_bullet_3`. Explica el problema de estimación, los
> métodos de mínimos cuadrados no lineales que hay detrás y cómo los resuelve el motor de
> Simulink Design Optimization (SDO). El código que acompaña está en `optim/`:
> `gaussNewton.m` (solver), `numJacobian.m` (Jacobiano numérico),
> `ballisticPointMass.m` (modelo de prueba), `demo_gaussNewton_cannon.m` (demostración) y
> `testGaussNewton.m` (pruebas unitarias).

## 1. El problema: estimar parámetros es resolver mínimos cuadrados

En `cannon_bullet_3` el coeficiente de arrastre `coefD` no se conoce y se quiere deducir de una
trayectoria medida. Para un candidato $\theta$ el modelo produce una predicción
$y(t_k;\theta)$ en los instantes $t_k$, y el desajuste se mide con el vector de residuos

$$
r_k(\theta) = y_k^{\text{sim}}(\theta) - y_k^{\text{med}},
\qquad k = 1,\dots,N .
$$

El estimador de mínimos cuadrados minimiza

$$
J(\theta) = \tfrac{1}{2}\,\|r(\theta)\|^2 = \tfrac{1}{2}\sum_{k=1}^{N} r_k(\theta)^2 .
$$

Hay dos razones para usar esta norma. La primera es estadística: si los errores de medida son
gaussianos e independientes con la misma varianza, el estimador de máxima verosimilitud es
exactamente el de mínimos cuadrados. La segunda es práctica: el cuadrado penaliza los errores
grandes, que son justo los que revelan un parámetro mal ajustado.

El modelo es no lineal en $\theta$ (la trayectoria depende del arrastre de forma no algebraica),
así que $J$ no se minimiza despejando: hay que iterar. Ese es el objeto de las secciones
siguientes.

## 2. Gradiente, Jacobiano y curvatura

Derivando $J$ se obtiene el gradiente y la matriz hessiana:

$$
\nabla J(\theta) = J_r(\theta)^{T} r(\theta),
\qquad
\nabla^2 J(\theta) = J_r^{T}J_r + \sum_{k=1}^{N} r_k\,\nabla^2 r_k ,
$$

donde $J_r = \partial r/\partial\theta$ es el **Jacobiano del residuo** (matriz $N\times P$ si
hay $P$ parámetros). En el repo esta matriz es la sensibilidad del paper:
$S_k = \partial y_k/\partial\theta$, con signo opuesto.

Dos consecuencias útiles:

- $J_r^{T}J_r$ es semidefinida positiva y coincide con la matriz de información (Fisher) cuando
  el ruido es gaussiano. Su **número de condición** mide cuánto se amplifican los errores de
  medida al estimar $\theta$: $\kappa(J_r^{T}J_r) = \kappa(J_r)^2$.
- El término $\sum r_k \nabla^2 r_k$ es caro y difícil de obtener; además desaparece si el
  residuo es pequeño. De ahí nace Gauss-Newton.

## 3. Newton y Gauss-Newton

El método de Newton minimiza una aproximación cuadrática de $J$ alrededor de $\theta_i$:

$$
\theta_{i+1} = \theta_i - \left[\nabla^2 J(\theta_i)\right]^{-1}\nabla J(\theta_i).
$$

Si se desprecia el término con las segundas derivadas del residuo, queda **Gauss-Newton**:

$$
\left(J_r^{T}J_r\right)\Delta\theta = -J_r^{T}r,
\qquad \theta_{i+1} = \theta_i + \Delta\theta .
$$

La interpretación geométrica es clara: en cada iteración se linealiza el modelo,
$r(\theta_i+\Delta\theta)\approx r(\theta_i)+J_r\Delta\theta$, y se resuelve un problema de
**mínimos cuadrados lineales**. Es decir, se sustituye el problema no lineal por una sucesión de
problemas lineales, cada uno con solución cerrada.

**Convergencia.** Si el residuo en el óptimo es nulo (*zero-residual problem*), Gauss-Newton
converge cuadráticamente: el número de dígitos correctos se duplica en cada iteración. Si el
residuo no es nulo, la convergencia es lineal, con una tasa que depende de la curvatura relativa
del residuo. Esta es la distinción clásica entre problemas de residuo pequeño y grande
(Dennis y Schnabel, 1983). En nuestro caso el residuo puede ser prácticamente nulo (datos
sintéticos) o grande (datos con ruido), y el método se comporta en ambos regímenes.

## 4. Levenberg-Marquardt: GN con amortiguamiento

Gauss-Newton falla cuando $J_r^{T}J_r$ es singular o mal condicionada, algo habitual si dos
parámetros están correlacionados o si el modelo es insensible a uno de ellos. Levenberg-Marquardt
(LM) añade un término de amortiguamiento:

$$
\left(J_r^{T}J_r + \lambda\,\mathrm{diag}(J_r^{T}J_r)\right)\Delta\theta = -J_r^{T}r,
\qquad \lambda \ge 0 .
$$

La interpretación es un **interpolador continuo** entre dos extremos:

- $\lambda \to 0$: Gauss-Newton, rápido cerca del óptimo.
- $\lambda \to \infty$: un paso de descenso por el gradiente, corto y seguro lejos del óptimo.

También admite una lectura de región de confianza: el paso de LM es, salvo detalles, la solución
de minimizar el modelo linealizado sujeto a $\|\Delta\theta\|\le \Delta$. Esa equivalencia está
demostrada en Moré (1978) y es la razón de su robustez.

La estrategia práctica es adaptativa: si el paso reduce el coste, se acepta y se reduce $\lambda$
(más confianza en GN); si lo aumenta, se rechaza y se sube $\lambda$ (más prudencia). El módulo
`optim/gaussNewton.m` implementa exactamente eso con `LambdaUp`/`LambdaDown`, y una búsqueda
lineal de Armijo opcional para el modo GN puro.

## 5. Globalización y restricciones

Un paso de GN puede alargarse demasiado y empeorar el coste. La **búsqueda lineal** prueba
longitudes decrecientes $\alpha = 1, \tfrac12, \tfrac14,\dots$ hasta cumplir la condición de
Armijo $J(\theta+\alpha\Delta) \le J(\theta) + c_1\alpha\nabla J^{T}\Delta$. Es barata y evita
divergencias.

Las **cotas** $0\le\theta\le 1$ del coeficiente se tratan de dos formas:

- **Proyección** (lo que hace el módulo): se recorta el paso al dominio factible y se comprueba
  el gradiente proyectado, que anula las componentes que apuntan fuera. Si se anula, el punto es
  un óptimo de caja (condiciones KKT) aunque el gradiente original no sea nulo.
- **Punto interior** (lo que hace `fmincon`): se añade una función de barrera que impide
  acercarse a la frontera y se resuelve una sucesión de problemas sin restricciones. Es más
  costoso por iteración pero converge mejor cuando hay muchas restricciones.

## 6. Derivadas: analíticas, numéricas y el tamaño del paso

Si el modelo es un simulador, no hay expresión de $\partial y/\partial\theta$. Se aproxima por
diferencias finitas:

$$
\frac{\partial r}{\partial\theta_j} \approx
\frac{r(\theta+h_j e_j)-r(\theta-h_j e_j)}{2h_j},
\qquad h_j = \varepsilon\max(1,|\theta_j|).
$$

El paso $\varepsilon$ equilibra dos errores: el de **truncamiento** (crece con $h^2$ en
diferencias centrales) y el de **redondeo** (decrece como $\epsilon_{\text{mach}}/h$). El óptimo
teórico es del orden de $\epsilon_{\text{mach}}^{1/3}\approx 6\cdot10^{-6}$ para funciones
suaves; por eso el valor por defecto del módulo es $\sqrt{\epsilon_{\text{mach}}}\approx
1.5\cdot10^{-8}$, que funciona bien en la práctica. Cada iteración cuesta $2P$ simulaciones con
diferencias centrales y $P+1$ con forward; con simuladores caros, ese factor importa.

Un paso demasiado grande no solo introduce error: **suaviza** el coste. Si el estencil es ancho
comparado con la escala de curvatura, el modelo cuadrático local deja de representar el valle y
el optimizador puede detenerse antes de tiempo. En el paper de `cannon_bullet_3` observamos un
patrón compatible con esto: las dos últimas evaluaciones del replay (0.6122 y 0.6911, a ±6 % del
valor corriente) tenían costes prácticamente idénticos, de modo que la parábola construida con
esas tres muestras sitúa su vértice en 0.6516. No es la única causa posible —el criterio de
parada y la estrategia de paso del solver también intervienen—, pero ilustra que el tamaño del
estencil es una decisión de diseño, no un detalle.

## 7. Identificabilidad y precisión

Estimar no es solo encontrar un número: hay que saber cuánto vale. Bajo errores gaussianos, la
covarianza asintótica del estimador es

$$
\mathrm{Cov}(\hat\theta) \approx \hat\sigma^{2}\left(J_r^{T}J_r\right)^{-1},
\qquad
\hat\sigma^{2} = \frac{\|r(\hat\theta)\|^2}{N-P},
$$

y su diagonal da los errores estándar. Dos parámetros con correlación alta aparecen como una
matriz $J_r^{T}J_r$ mal condicionada: se estiman, pero su combinación es mucho más fiable que
cada valor por separado. La demo lo muestra con `coefD` y `v0`: se recuperan exactamente, con una
correlación de 0.985.

Con datos sintéticos limpios el error estándar es despreciable; con ruido de 5 m en la altura, la
demo obtiene $\hat\sigma_\theta \approx 3.1\cdot10^{-5}$, coherente con el sesgo observado
($3.6\cdot10^{-5}$). Si el único experimento fuera el ruidoso del paper ($\sigma\approx 212$ m),
el error estándar crecería proporcionalmente hasta $\sim1.3\cdot10^{-3}$, del mismo orden que la
desviación de la sesión respecto de 0.65 ($1.2\cdot10^{-3}$). Es decir: la diferencia es
estadísticamente esperable, no un fallo del método.

## 8. Cómo funciona el motor SDO de MATLAB

`sdo.optimize` no es un optimizador nuevo: es una **capa de gestión** sobre solvers de
Optimization Toolbox. Sus piezas son:

- `param.Continuous` / `param.Discrete`: declaran la variable, su valor, sus cotas y si está
  libre (`Free`).
- `sdo.Experiment`: empaqueta los datos de entrada y salida medidos y el modelo que los produce.
- `createSimulator` + `setup`/`sim`/`restore`: preparan una simulación repetible (con *fast
  restart*) y la restauran al terminar.
- `sdo.OptimizeOptions`: elige el solver y sus opciones.

En cada iteración el motor **escribe** los parámetros candidatos en el modelo, **simula**,
**compara** la salida con la medida y devuelve un escalar de coste. La optimización es, por
tanto, sobre un simulador caja negra: el coste solo se conoce evaluándolo.

Hechos verificables de la implementación (R2024a):

- El método por defecto es `fmincon`; también admite `fminsearch`, `lsqnonlin`,
  `patternsearch` y `surrogateopt` (`help sdo.OptimizeOptions`).
- `GradFcn` vale `'off'` por defecto: si no se le da el gradiente, el solver lo calcula por
  diferencias finitas.
- `Restarts`, `StopIfFeasible` y `UseParallel` permiten reinicios, parada al alcanzar
  factibilidad y evaluaciones en paralelo.
- La sesión del repo usa `fmincon` con `interior-point`, `TolX = TolFun = 10^{-3}` y cotas
  $[0.1, 1]$; el replay scriptado usa cotas $[0, 1]$ y las mismas tolerancias.

SDO añade sobre llamar a `fmincon` a mano: gestión de experimentos, simulación reproducible,
escalado de variables, caché y el informe de progreso. No añade, en cambio, un método matemático
distinto: el corazón sigue siendo un solver de programación no lineal.

## 9. Por qué estos métodos en este repo

El problema tiene tres rasgos que orientan la elección: es de **mínimos cuadrados** (hay
residuos, no solo un escalar), tiene **pocos parámetros** (uno o dos) y el modelo es **suave pero
caro de evaluar**.

- **Gauss-Newton / LM** explota la estructura de mínimos cuadrados: usa $J_r^{T}J_r$ en lugar de
  la Hessiana completa y converge muy rápido cerca del óptimo. LM aporta la robustez que GN no
  tiene cuando $J_r^{T}J_r$ está mal condicionada. Por eso es el método de referencia para
  *data fitting*.
- **`fmincon` interior-point** es la elección de SDO porque admite cotas y restricciones
  generales, y porque el coeficiente debe quedarse en $[0,1]$. La estructura de mínimos
  cuadrados se pierde, pero se gana generalidad.
- **Alternativas descartadas**: descenso por el gradiente (fiable pero muy lento), Newton puro
  (necesita segundas derivadas del simulador, inaccesibles), búsqueda de patrones o algoritmos
  genéticos (no usan el gradiente; caros con simulaciones), y calibración bayesiana (valiosa para
  cuantificar incertidumbre, pero fuera del alcance de esta práctica).

## 10. Resultados de la demo

| Caso | iteraciones | `coefD` | RMSE |
|---|---|---|---|
| GN, 1 parámetro, datos limpios | 5 | 0.650000 | $4\cdot10^{-12}$ m |
| LM, 1 parámetro, ruido 5 m | 5 | 0.650036 | 5.05 m |
| LM, 2 parámetros (`coefD`, `v0`) | 5 | 0.650000 | $1\cdot10^{-11}$ m |
| `lsqnonlin` (LM) | 4 | 0.650000 | — |
| SDO, sesión del paper | 6 | 0.651205 | 4.41 m |
| SDO, replay scriptado | 25 eval. | 0.651611 | 5.90 m |

Los dos últimos son los del paper; los cuatro primeros se obtienen con
`demo_gaussNewton_cannon` en unos 3 s. La coincidencia entre métodos independientes
(`gaussNewton`, `lsqnonlin`, `fmincon`/SDO) es la mejor validación de que el óptimo está bien
identificado y de que la diferencia de 0.0016 es de naturaleza numérica, no física.

Conviene separar dos niveles. Las filas de `gaussNewton`, LM y `lsqnonlin` son **validación del
solver** sobre datos sintéticos generados por el propio modelo, así que el residuo nulo es
esperable por construcción. Las dos filas de SDO son las **estimaciones** sobre el experimento
del paper. Que las tres vías coincidan en 0.650000 dice que el optimizador no introduce sesgo;
la diferencia de 0.0012 de SDO es numérica y estadística (paso de diferencias finitas y peso del
experimento ruidoso), no física.

## 11. Lista de comprobación

1. Escalar los parámetros a orden unidad; un parámetro que vale $10^{-8}$ arruina el
   condicionamiento.
2. Revisar la correlación y el número de condición de $J_r^{T}J_r$ antes de interpretar cada
   parámetro por separado.
3. Usar Jacobiano analítico si existe; si no, diferencias centrales con paso relativo
   $\sim\sqrt{\epsilon_{\text{mach}}}$ y verificar el resultado con otro paso.
4. No relajar `TolFun`/`TolX` sin comprobar que el óptimo no se mueve.
5. Validar con datos no usados en el ajuste.
6. Reportar incertidumbre (error estándar o intervalo), no solo el valor puntual.

## Referencias

- J. Nocedal y S. J. Wright, *Numerical Optimization*, 2nd ed., Springer, 2006, cap. 10
  (least-squares problems).
- Å. Björck, *Numerical Methods for Least Squares Problems*, SIAM, 1996.
- J. E. Dennis y R. B. Schnabel, *Numerical Methods for Unconstrained Optimization and Nonlinear
  Equations*, Prentice Hall, 1983.
- J. J. Moré, "The Levenberg-Marquardt algorithm: implementation and theory", en *Numerical
  Analysis* (Lecture Notes in Mathematics 630), Springer, 1978, pp. 105-116.
- K. Madsen, H. B. Nielsen y O. Tingleff, *Methods for Non-Linear Least Squares Problems*,
  2nd ed., Technical University of Denmark, 2004.
- L. Ljung, *System Identification: Theory for the User*, 2nd ed., Prentice Hall, 1999.
- MathWorks, *Simulink Design Optimization*: `sdo.optimize`, `sdo.OptimizeOptions` y
  `sdo.Experiment` (documentación R2024a).
- MathWorks, *Optimization Toolbox*: "Least Squares (Model Fitting) Algorithms" y
  "Constrained Nonlinear Optimization Algorithms" (documentación R2024a).
- J. W. Lambert, "Gauss-Newton", <https://johnwlambert.github.io/gauss-newton/> (fuente
  divulgativa que inspiró la estructura de este documento).
