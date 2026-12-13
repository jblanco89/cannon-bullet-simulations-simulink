# CannonBullet — balística de un proyectil de cañón en Simulink

Cuatro modelos de Simulink (R2024a) que cuentan la misma historia en cuatro pasos: del
tiro ideal en el vacío al vuelo tridimensional con drift giroscópico. Cada modelo tiene su
propio README con la explicación, la animación y los resultados.

![Trayectoria 3D con y sin drift](cannon_bullet_4/media/trayectoria_3d.gif)

## El recorrido en cuatro pasos

| Paso | Modelo | Qué añade | Resultado de referencia |
|:---:|---|---|---|
| 1 | [`cannon_bullet_1`](cannon_bullet_1/README.md) | Tiro en el vacío: solo gravedad | 56.14 km · 14.05 km de altura · 107 s |
| 2 | [`cannon_bullet_2`](cannon_bullet_2/README.md) | Resistencia del aire cuadrática `−k·|v|·v` | 8.02 km · 3.61 km · 53.2 s |
| 3 | [`cannon_bullet_3`](cannon_bullet_3/README.md) | Estimación de `C_D` con Simulink Design Optimization | `C_D = 0.6512` (real 0.65) |
| 4 | [`cannon_bullet_4`](cannon_bullet_4/README.md) | Estado vectorial 3D, azimut `δ` y drift empírico | 1.84 km de drift lateral |

Los cuatro comparten planta, parámetros y solver a propósito: así cada paso se puede comparar
con el anterior y las diferencias se deben solo al efecto que se acaba de añadir.

## El paper de referencia: Chand & Panda (2007)

El repo **reproduce y extiende** un artículo concreto: K. K. Chand y H. S. Panda,
«Mathematical Model to Simulate the Trajectory Elements of an Artillery Projectile Proof
Shot», *Defence Science Journal* 57(1), 139–148 (2007), escrito en el *Proof & Experimental
Establishment* de Chandipur (India). El PDF está en
[`docs/Chand and H.S. Panda.pdf`](docs/Chand%20and%20H.S.%20Panda.pdf).

**El problema.** Un proyectil de artillería de 105 mm de cabeza plana (*proof shot*) no tiene
tablas de tiro publicadas: su forma y tamaño no encajan en las tablas convencionales. Sin
tablas, el equipo de tiro no sabe dónde va a caer el proyectil y los equipos de recuperación no
pueden situarse con seguridad. El paper propone un modelo matemático sencillo para predecir
alcance, desviación, tiempo de vuelo y **zonas de seguridad**, y lo contrasta con disparos
reales medidos con radar Doppler DR-5000.

**El modelo.** Un punto material en 2D (3 GDL) con solo dos fuerzas, gravedad y arrastre
cuadrático, integrado con Runge-Kutta de cuarto orden y paso de 0.01 s:

```
dV/dt = −D/m − g·sin θ ,    dθ/dt = −g·cos θ / V ,    dx/dt = V·cos θ ,    dy/dt = V·sin θ
D = ½·ρ·S·V²·C_D
```

Los supuestos son explícitos: Tierra plana, sin viento, sin rotación terrestre, sin fuerzas de
Magnus ni de Coriolis, y `ρ` y `C_D` constantes. El drift no se modela como fuerza: se añade a
posteriori con la ley empírica `D_ft = K·t²·cos α`, con `K ≈ C_D = 0.65`.

**Resultados.** Cinco disparos entre 30° y 45° con 740 ± 5 m/s. Alcances simulados de 7968 a
8512 m, con errores frente a lo medido de 0.3 % a 6.5 %; el drift, entre 1.7 % y 7.3 %. Para el
disparo S-1 (741.6 m/s, 45°): 7997.3 m simulados y 7973.4 m medidos, 53.06 s de vuelo y
1406.5 m de drift. Con esos números construye las zonas de seguridad (50 % y 100 % de error
probable, zona de seguridad absoluta y normal).

**Por qué importa en este repo.** De su Tabla 1 salen todos los parámetros que usamos
(`m = 16.556 kg`, `d = 104.82 mm`, `C_D = 0.65`, `ρ = 1.225 kg/m³`, `K = 0.65`, `v0 = 740 m/s`,
45°), y cada modelo comprueba una parte distinta:

| Modelo | Qué comprueba del paper |
|---|---|
| #1 | El límite sin arrastre que el paper no incluye: 56.14 km frente a 8.02 km con arrastre |
| #2 | Reproduce el disparo S-1: **8015.2 m / 53.20 s** frente a 7997.3 m / 53.06 s del paper (0.22 %), y 7973.4 m medidos por radar |
| #3 | Identifica `C_D` a partir de la trayectoria: **0.6512** frente al 0.65 de la Tabla 1 |
| #4 | Saca el modelo del plano y cuantifica el drift que el paper solo añade a mano |

> El repo dispara desde 20 m de altura y con `g = 9.8`; el paper parte del suelo y usa
> `g = 9.80665`. Aun así, la diferencia de 22 m queda dentro de la banda de ±5 m/s de velocidad
> en boca del disparo, que mueve el alcance unos ±28 m.

**Dos diferencias documentadas.** El valor de drift del paper (1406.5 m) no cuadra con su propia
fórmula evaluada con `K = 0.65` y `t = 53 s`, que daría unos 1830 m: corresponde a un `K`
efectivo de 0.50. Y el modelo es plano, así que el drift entra como corrección y no como fuerza
(ver [`docs/modelo_3d.md`](docs/modelo_3d.md) y
[`docs/drift_estriado_yaw.html`](docs/drift_estriado_yaw.html)).

## Inicio rápido

Requisitos: MATLAB R2024a con Simulink. El paso 3 necesita además Simulink Design Optimization, y
el contraste de `optim/` con `lsqnonlin`, Optimization Toolbox. No hay nada que instalar: clona o
descarga el repositorio y abre MATLAB **en la carpeta raíz** (basta con que sea la carpeta actual,
no hace falta `addpath`; los modelos se cargan por nombre).

Ejecuta:

```matlab
run_cannon_bullet_1          % script: simula, grafica y deja las métricas en el workspace
run_cannon_bullet_2          % script: ídem + guarda data/cannon_bullet_2.mat
out = run_cannon_bullet_4();                    % función: 3D sin azimut
out = run_cannon_bullet_4(Delta0=15*pi/180, Drift=true);
```

**Qué mirar al terminar.** Se abre una figura con la trayectoria animada y en el workspace quedan
`impact_distance`, `max_height` e `impact_time` (m, m, s), además de `x`, `y`, `time` y `out`. El
3D devuelve `out` y deja `metrics3d` (`range`, `maxHeight`, `lateralDrift`, …); cada corrida
guarda su PNG y su MAT en `results/cannon_bullet_4/`.

> `run_cannon_bullet_1` y `run_cannon_bullet_2` son **scripts**: se invocan sin paréntesis.
> `run_cannon_bullet_4` sí es función y acepta opciones (`V0`, `Theta0`, `Delta0`, `Cd`, `Rho`,
> `D`, `M`, `G`, `Z0`, `Drift`, `K`, `Rotate`, `Spin`, `Export`, `Frames`, `Fps`).

Simulación suelta, sin post-proceso:

```matlab
load_system('cannon_bullet_2')
out = sim('cannon_bullet_2');                    % solo simula: el post-proceso vive en los run_*
```

El modelo 3 es un caso de estimación de parámetros: se abre desde la app *Parameter Estimator*
con la sesión guardada en `data/cannon_bullet_3_spesession.mat` (ver
[`cannon_bullet_3/README.md`](cannon_bullet_3/README.md)).

Módulo de optimización (independiente de Simulink):

```matlab
addpath('optim')                                 % el módulo vive en optim/
runtests('optim/testGaussNewton.m')              % 5/5 PASS
demo_gaussNewton_cannon                          % tres casos + contraste con lsqnonlin
```

## Estructura del repositorio

```
CannonBullet/
├── cannon_bullet_1.slx … cannon_bullet_4.slx   modelos (en la raíz, a propósito)
├── air_resistance.slx                          subsistema por referencia: −k|v|v
├── run_cannon_bullet_{1,2,4}.m                 puntos de entrada
├── postsim_cannon.m / postsim_cannon_3d.m      post-proceso (métricas, gráficas, exportación)
├── plot3d_cannon4.m                            callback del botón «plot3D» del modelo 4
├── recorrido_cannon.m                          recorre los cuatro modelos y resume sus métricas
├── cannon_bullet_1/ … cannon_bullet_4/         README + animación de cada modelo
├── data/                                       corrida canónica y sesión SDO
├── docs/                                       papers .mlx/.pdf, notas y documentación
├── optim/                                      Gauss-Newton / Levenberg-Marquardt en MATLAB
├── results/                                    figuras, GIF/MP4 y MAT de las corridas
```

Los `.slx` viven en la raíz **a propósito**: `load_system('cannon_bullet_N')` funciona con la
raíz como *current folder*, las rutas de `data/` y `results/` se resuelven desde el propio
modelo y la sesión de estimación de #3 queda intacta. Las carpetas `cannon_bullet_N/` contienen
solo documentación y medios.

## Docencia (posgrado)

El repositorio está preparado para usarse como curso corto de **modelado y simulación de
sistemas dinámicos**: cuatro sesiones de dos horas, un modelo por sesión, del vacío al drift.

| Material | Para qué |
|---|---|
| [`docs/curso_guia_docente.md`](docs/curso_guia_docente.md) | Guía del profesor: objetivos, itinerario por sesión, resultados esperados, rúbrica y soluciones |
| [`docs/curso_cuaderno_estudiante.md`](docs/curso_cuaderno_estudiante.md) | Cuaderno del alumno: ejercicios por práctica y valores de referencia para autocorregirse |
| [`recorrido_cannon.m`](recorrido_cannon.m) | Comprobación del entorno: recorre los cuatro modelos y resume sus métricas en una tabla |

```matlab
recorrido_cannon                 % tabla de las cuatro etapas (unos 10 s)
recorrido_cannon(Graficas=true)  % + comparación 2D y vista superior del drift
recorrido_cannon(Delta0=30)      % cambia el azimut del módulo 4
```

## Documentación

| Documento | Contenido |
|---|---|
| [`docs/Chand and H.S. Panda.pdf`](docs/Chand%20and%20H.S.%20Panda.pdf) | Artículo de referencia: modelo punto-masa 2D y validación con radar Doppler |
| [`docs/cannon_bullet_1_paper.pdf`](docs/cannon_bullet_1_paper.pdf) | Artículo del modelo en el vacío |
| [`docs/cannon_bullet_2_paper.pdf`](docs/cannon_bullet_2_paper.pdf) | Artículo del modelo con resistencia |
| [`docs/cannon_bullet_3_paper.pdf`](docs/cannon_bullet_3_paper.pdf) | Artículo de la estimación con SDO |
| [`docs/cannon_bullet_4_paper.pdf`](docs/cannon_bullet_4_paper.pdf) | Artículo del modelo 3D y el drift |
| [`docs/modelo_3d.md`](docs/modelo_3d.md) | Convención de ejes, ecuaciones y criterios de validación |
| [`docs/optimizacion_sdo.md`](docs/optimizacion_sdo.md) | Mínimos cuadrados, Gauss-Newton, LM y el motor de SDO |
| [`docs/drift_estriado_yaw.html`](docs/drift_estriado_yaw.html) | Documento interactivo: estriado, yaw y drift |
| [`docs/notas_siguiente_sesion.md`](docs/notas_siguiente_sesion.md) | Plan de trabajo e historial de sesiones |
| [`docs/curso_guia_docente.md`](docs/curso_guia_docente.md) · [`docs/curso_cuaderno_estudiante.md`](docs/curso_cuaderno_estudiante.md) | Curso de posgrado: guía del profesor y cuaderno de ejercicios |
| [`docs/.mlxbuild/`](docs/.mlxbuild/) | Fuentes de los papers: figuras, tablas y `document.xml` de cada uno |
| [`AGENTS.md`](AGENTS.md) | Mapa técnico del repo, comandos y trampas conocidas |

Cada artículo tiene su `.mlx` editable junto al PDF.

El documento interactivo está publicado como sitio web:
<https://jblanco89.github.io/cannon-bullet-simulations-simulink/>.

## Regenerar las animaciones

Los GIF de los README se generan con `docs/make_readme_gifs.m`:

```matlab
addpath('docs')
make_readme_gifs()        % los cuatro
make_readme_gifs([1 2])   % solo algunos
```

El GIF de #3 se genera aparte con `results/cannon_bullet_3/make_sdo_gif.m`, que reconstruye la
animación de la estimación a partir de `results/cannon_bullet_3/sdo_replay_estimation/`.

## Contribuir

¿Un error, una errata o una etapa nueva? Abre un
[issue](https://github.com/jblanco89/cannon-bullet-simulations-simulink/issues) con la plantilla
correspondiente y sigue [`CONTRIBUTING.md`](CONTRIBUTING.md). Los issues marcados como
`good first issue` están pensados para empezar.

## Convenciones que conviene conocer

- **Ejes:** #1–#3 usan `y` vertical; #4 usa `z` vertical, `y` lateral y `x` alcance. No mezcles
  métricas entre modelos sin remapear.
- **Parámetros:** `v0 = 740` (741.60 en #1), `theta0 = π/4`, `g = 9.8`, `m = 16.556 kg`,
  `d = 0.10482 m`, `C_D = 0.65`. Los fija el `PreLoadFcn` de cada modelo al cargarlo.
- **Cargas en la misma sesión:** el último `PreLoadFcn` gana. Si simulas varios modelos,
  recarga el que vayas a usar.
- **Botón Run:** no ejecuta el post-proceso. Usa los `run_cannon_bullet_*`.
- **Ejecutar escribe archivos:** `run_cannon_bullet_2` regenera `data/cannon_bullet_2.mat` y una
  corrida de #4 deja su PNG/MAT en `results/cannon_bullet_4/`. Es normal que `git status` los
  marque como modificados; `git checkout -- data results` descarta esos cambios.
- **Recuperar un original:** los `.slx`, `data/*.mat` y `results/*` están versionados, así que
  `git checkout -- <archivo>` devuelve cualquier archivo a su estado del último commit.
- **No cambies la estructura de `cannon_bullet_3.slx`:** la sesión de SDO está atada a los nombres
  de bloque. Para variar parámetros usa `Simulink.SimulationInput` y `setVariable`.
- **`d` y `s` son el calibre y el área del proyectil:** no las uses como contador de bucle.

Problemas conocidos y detalles de implementación: [`AGENTS.md`](AGENTS.md).
