# AGENTS.md

## Project

Cannon-bullet trajectory simulation. MATLAB R2024a / Simulink R2024a.
Git: 10 commits temáticos en local (`master`), sin remoto; repo listo para publicar.

**Modelo 3D:** `docs/modelo_3d.md` (convención de ejes, ecuaciones y validación).
**Doc interactivo:** `docs/drift_estriado_yaw.html` (estriado, yaw y drift).
**Portada del repo:** `README.md` (recorrido #1→#4, inicio rápido y mapa de carpetas).
**Próxima sesión:** `docs/notas_siguiente_sesion.md` — edición manual del paper de #3 (usuario)
y primer push a GitHub (renombrar `master` → `main` si se quiere alinear con el valor por defecto).

## Repository Layout

| Path | Contents |
|------|----------|
| `README.md` | Portada: recorrido #1→#4, inicio rápido, estructura y enlaces a papers |
| `cannon_bullet_N/` | README de cada modelo + `media/` con su GIF animado (solo documentación) |
| `cannon_bullet_1.slx` | Vacuum projectile model (`no air resistence` subsystem) |
| `cannon_bullet_2.slx` | Air-resistance projectile model (`with air resistance` subsystem) |
| `cannon_bullet_3.slx` | Same plant as #2 + Simulink Design Optimization experiment |
| `cannon_bullet_4.slx` | **3D** projectile model (vector state, `delta` azimuth) |
| `air_resistance.slx` | Referenced subsystem (system mask): drag `-k·|v|·v` for a velocity vector |
| `run_cannon_bullet_1.m` / `run_cannon_bullet_2.m` | Entry points: sim + post-proceso (`SimulationInput` + `PostSimFcn`) |
| `run_cannon_bullet_4.m` | 3D entry point (name-value options, drift, GIF/MP4 export) |
| `plot3d_cannon4.m` | Callback del botón «plot3D» del canvas de #4: simula con las variables actuales y lanza la animación 3D |
| `recorrido_cannon.m` | Recorrido docente: simula #1, #2 y #4 (dos azimuts), imprime la tabla comparativa, lee `coefD` de `results/` y devuelve una `table`; `Graficas=true` dibuja la comparación |
| `postsim_cannon.m` | Shared 2D post-proceso: métricas, gráfica/animación, `assignin` y guardado de `data/cannon_bullet_2.mat` |
| `postsim_cannon_3d.m` | 3D post-proceso: métricas, animación `plot3` (leyenda EN, panel FINAL VALUES, paneo `Rotate`/`Spin`), drift y exportación PNG/GIF/MP4 |
| `data/` | `cannon_bullet_2.mat` (canonical run variables), `cannon_bullet_3_spesession.mat` (SDO session) |
| `docs/` | Papers `cannon_bullet_{1,2,3,4}_paper.mlx`/`.pdf`, `Chand and H.S. Panda.pdf`, `modelo_3d.md`, `optimizacion_sdo.md`, `drift_estriado_yaw.html`, `notas_siguiente_sesion.md`, `make_readme_gifs.m` (GIF de los README), `curso_guia_docente.md` + `curso_cuaderno_estudiante.md` (curso de posgrado) |
| `docs/.mlxbuild/` | Fuentes de los papers ya escritos: `figs/` de #2/#3/#4, `matlab/document.xml` de cada uno, `make_table.m`, `cb4/*.m` (scripts del panel) y el paquete completo de #1 |
| `results/cannon_bullet_3/` | `cannon_bullet_3_exp_sim.png`, `imgs_iteraciones/`, `sdo_replay_estimation/`, `sdo_convergence.gif` + `make_sdo_gif.m` (animación de la estimación) |
| `results/cannon_bullet_4/` | Trayectorias 3D: PNG, GIF/MP4 y MAT por corrida (`delta_XXdeg_drift_{0,1}`) |
| `optim/` | Módulo de mínimos cuadrados no lineales: `gaussNewton.m` (GN/LM), `numJacobian.m`, `ballisticPointMass.m`, `demo_gaussNewton_cannon.m`, `testGaussNewton.m` |
| `backup/` | Original `.slx` copies and old `.slx.autosave` (safe to delete once verified) |
| `.agents/skills/` | Agent skills (tooling — do not reorganize) |

Models stay in the repo root so `load_system('cannon_bullet_N')` works with the repo root as current folder. All model callbacks resolve data via `fileparts(get_param(mdl,'FileName'))`, so they work from any working directory. The `cannon_bullet_N/` folders hold only documentation and media; do not move the `.slx` files into them (would break the name resolution, the callbacks and the SDO session of #3).

| Model | Subsystem | Purpose |
|-------|-----------|---------|
| `cannon_bullet_1.slx` | `no air resistence` | Vacuum projectile (analytic kinematic + Integrator, `g=9.8`, stop on `y<0`) |
| `cannon_bullet_2.slx` | `with air resistance` | Quadratic drag (`cd=0.65`, `rho=1.225`, `d=0.10482`, `m=16.556`, `v0=740`, `theta0=pi/4`) |
| `cannon_bullet_3.slx` | `with air resistance` | Same plant as #2 plus Simulink Design Optimization session (`data/cannon_bullet_3_spesession.mat`) |
| `cannon_bullet_4.slx` | — (vector plant at root) | 3D point-mass: `r=[x;y;z]`, `v=[u;v;w]`, `delta` azimuth; axes `x`=alcance, `y`=lateral, `z`=altura; drag via `air_resistance.slx` |

Models #1-#3 use solver `ode4` (fixed-step). `StopTime`: #1=`120`, #2=`100`, #3=`150`. Their top-level blocks are identical: `Clock`, `Initial Velocity`/`Initial Shooting angle`, `Mux`, `Scope`, `To Workspace` (`xy`, timeseries), `XY Graph`; #2 y #3 añaden un `Display` `Impact time`.

Model #4: solver `ode4`, `FixedStep=0.02`, `StopTime=150`; blocks `Velocity`/`Position` (vector integrators), `Air Resistance` (subsystem reference), `Gravity`, `Acceleration`, `Vertical Position`+`Ground Impact`+`Stop Simulation` (`z<0`), `To Workspace` (`xyz`), `Position Scope` (x,y,z). Estilo visual con anotaciones (título, data inputs, ecuaciones) similar a #2/#3.

Panel de resultados del canvas (añadido 2026-11-29): `res_demux` (separa `xyz`), `res_minmax`+`res_delay` (máximo acumulado de `z` con realimentación y `Unit Delay`), bloque `drift` (MATLAB Function `driftFinal`: `K·t²·cos(atan2(z,x))` y `|Δy|`) y cinco `Display`: `x alcance`, `y sin drift`, `zmax`, `y con drift`, `dy final`. Los Display usan `Format='short'` (4 cifras significativas); los valores exactos quedan en `metrics3d` y en el panel FINAL VALUES.

El botón «plot3D» es un bloque real **Callback Button** (`simulink_hmi_blocks/Callback Button`, `BlockType = CustomCallbackButton`). Su callback y su etiqueta viven en la propiedad `Configuration` (JSON): `components[ButtonStateComponent].settings.clickFcn = 'plot3d_cannon4'` y `states[*].label.text.content = 'plot3D'`. No existe `ClickFcn` como parámetro del bloque; hay que editar ese JSON (`set_param(blk,'Configuration',cfg)`).

## Estado actual (2026-11-29)

- Modelo **#4 3D** reconstruido con estado vectorial `r=[x;y;z]`, `v=[u;v;w]` y azimut `delta`;
  resistencia del aire extraída a `air_resistance.slx` (subsystem reference con máscara).
- Validado: `delta0=0` reproduce #2/#3 (8015.22 m, 3607.75 m, 53.20 s); `delta0=15°` cumple
  `y/x = tan(15°)` con error `5e-12`; `air_resistance` frente a `-k|v|v` con error `< 1e-15`.
- **Post-proceso 3D en inglés**: leyenda “Without drift” / “With drift”, panel `FINAL VALUES`
  (`y` sin/con drift, `x`, `z`, `t`) y paneo lento de cámara (`Rotate`/`Spin`) que vuelve a la
  vista inicial.
- Documento interactivo `docs/drift_estriado_yaw.html` (estriado, yaw, drift y comparación
  con el modelo empírico del paper).
- **Artículo del modelo #2 escrito**: `docs/cannon_bullet_2_paper.mlx` (+ `.pdf`), en español,
  con las 5 figuras (modelo, subsistema, trayectoria, cinemática/energía y barrido de `C_D`)
  y 3 tablas renderizadas como imagen. Cierra el objetivo 1 del plan para #2.
- **Artículo del modelo #3 escrito**: `docs/cannon_bullet_3_paper.mlx` (+ `.pdf`, 9 páginas),
  centrado en la estimación de `coefD` con Simulink Design Optimization: planteamiento de
  mínimos cuadrados, sensibilidad/Gauss-Newton, convergencia, superficie de coste y papel del
  paso de diferencias finitas. Incluye `results/cannon_bullet_3/sdo_convergence.gif`
  (28 fotogramas, generado con `make_sdo_gif.m`) como figura animada.
- **Resultados de la estimación** (verificados): sesión = `0.651205` (6 iteraciones,
  165 evaluaciones); replay scriptado = `0.651611` (25 evaluaciones); óptimo de mínimos
  cuadrados sobre datos limpios = `0.650000` con residuo nulo. Sensibilidad ≈ `3.7 m` de RMSE
  por cada `0.001` de `coefD`.
- **Artículo del modelo #4 escrito**: `docs/cannon_bullet_4_paper.mlx` (+ `.pdf`, 7 páginas),
  centrado en el drift: origen físico (estriado, giro, yaw y yaw de reposo), ley empírica
  `K·t²·cos α`, vistas lateral/superior y comparación con el valor del paper. Incluye la
  captura del modelo con su panel de resultados y el botón `plot3D`.
- **Organización del repo revisada (2026-11-29)**: portada `README.md`, un
  `cannon_bullet_N/README.md` por modelo con su GIF (`docs/make_readme_gifs.m`), tres artefactos
  obsoletos de #1 eliminados (`*_normalized.mlx`, `tabla1_inventario.csv`, `tabla2_metricas.csv`)
  y `docs/.mlxbuild/` podado de 236 a 55 archivos (se conservan figuras, tablas y `document.xml`).
- **Wrapper didáctico para posgrado (2026-11-29)**: `docs/curso_guia_docente.md` (4 sesiones,
  objetivos, itinerario, rúbrica y soluciones), `docs/curso_cuaderno_estudiante.md` (ejercicios y
  valores de referencia) y `recorrido_cannon.m` (tabla comparativa de las cuatro etapas).
- **Repo preparado para publicar (2026-11-29):** `.gitignore` revisado y 10 commits temáticos en
  local, sin remoto (158 archivos, 18.6 MB; clon verificado). Pendiente: edición manual del paper
  de #3 (usuario) y primer push (renombrar `master` → `main` si se desea).
- **Prueba de "usuario cero" (2026-11-29):** clon limpio + recorrido literal del README. Corregidos
  `addpath('optim')` para `demo_gaussNewton_cannon`, las notas obsoletas sobre `backup/`/git y la
  lista de variables y archivos que deja cada corrida.

## Running Simulations

Use MATLAB MCP tools (configured in `opencode.json` — local `matlab-mcp-server.exe` pointing at `C:/Program Files/MATLAB/R2024a`).

```matlab
load_system('cannon_bullet_2')
out = sim('cannon_bullet_2');                          % or specific model
out = sim('cannon_bullet_2','StopTime','50');          % override StopTime
% non-destructive param sweep — prefer SimulationInput over set_param
si = Simulink.SimulationInput('cannon_bullet_2');
si = si.setVariable('v0', 800);
out = sim(si);
```

Run #1/#2 through their wrappers (`run_cannon_bullet_1` / `run_cannon_bullet_2`) to get
metrics, figure/animation and the `data/cannon_bullet_2.mat` refresh:

```matlab
load_system('cannon_bullet_1');   % PreLoadFcn fija sus defaults (v0=741.60)
run_cannon_bullet_1
```

`sim('cannon_bullet_1')`/`sim('cannon_bullet_2')` sin wrapper solo simula: sus
`StopFcn` quedaron **vacíos** a propósito (ver Gotchas). Para el post-proceso
programático equivalente: `si.setPostSimFcn(@postsim_cannon)`.

Run #4 (3D) through its wrapper; devuelve la trayectoria `xyz` y lanza el post-proceso 3D
(animación + exportación PNG/GIF/MP4):

```matlab
out = run_cannon_bullet_4();                        % delta0 = 0 (plano x-z)
out = run_cannon_bullet_4(Delta0=15*pi/180);        % azimut 15 grados
out = run_cannon_bullet_4(Delta0=15*pi/180, Drift=true, Export="both", Frames=60);
sim('cannon_bullet_4')                              % solo simula (delta0=0, PreLoadFcn)
```

Opciones: `V0`, `Theta0`, `Delta0`, `Cd`, `Rho`, `D`, `M`, `G`, `Z0`, `Drift`, `K`,
`Rotate`/`Spin` (paneo de cámara), `Export` (`"none"|"gif"|"mp4"|"both"`), `Frames`, `Fps`.

Recorrido completo (docencia y comprobación del entorno): `recorrido_cannon()` simula #1, #2 y
#4 en dos azimuts, imprime la tabla comparativa y devuelve una `table`; `Graficas=true` añade la
comparación 2D y la vista superior del drift. No abre animaciones ni escribe archivos.

Do not call `restoredefaultpath` — it kills the MCP server.

## Workspace / Data

- `data/cannon_bullet_2.mat` — canonical run variables: `v0`, `theta0`, `m`, `d`, `rho`, `cd`, `x0`, `y0`, `time`/`x`/`y` (2661x1), `impact_time`/`impact_distance`/`max_height`, `out` (`Simulink.SimulationOutput`), plus `h`/`rastro` figure handles. Load with `load('data/cannon_bullet_2.mat')`. `postsim_cannon` regenerates it (lista explícita de 17 variables) al ejecutar `run_cannon_bullet_2`.
- `data/cannon_bullet_3_spesession.mat` — single variable `SDOSessionData` (`sldo.dialogs.data.SessionData`) — Simulink Design Optimization parameter-estimation session for model #3. Open via `sdoSession` GUI or `load`.
- `results/cannon_bullet_3/cannon_bullet_3_exp_sim.png` / `results/cannon_bullet_3/imgs_iteraciones/` — result figures.
- `results/cannon_bullet_3/sdo_replay_estimation/` — scripted replay of the SDO estimation (`sdo_replay_estimation.m`), per-evaluation PNGs, `history.csv`, `resultados.mat`.
- `results/cannon_bullet_4/` — una salida por corrida: `delta_XX.XXdeg_drift_{0,1}.{png,gif,mp4,mat}`. El `.mat` guarda `t`, `r` (Nx3), `metrics` y `opts`.
- `postsim_cannon_3d` deja en el base workspace: `x3d`, `y3d`, `z3d`, `t3d`, `yDrift3d`, `metrics3d` y `out`.
- No `.sldd` data dictionary, no `.prj` project file.

## Build Artifacts — Do Not Edit

- `*.slxc` (Simulink cache), `slprj/` — regenerated on sim. Ignored via `.gitignore` (`*.slxc`, `slprj/`, `*.asv`, `*.slx.autosave`).
- Prefer `SimulationInput` / `setVariable` / `setBlockParameter` over modifying the `.slx` for one-off runs.

## Tooling

- Toolboxes available: Simulink, Optimization Toolbox, Simulink Design Optimization, Signal Processing, Statistics and Machine Learning, Symbolic Math, Financial Toolbox.
- Agent skills in `.agents/skills/` — most relevant:
  - `building-simulink-models` — structural edits (read before `matlab_model_edit`)
  - `simulating-simulink-models` — `SimulationInput`/`parsim` patterns
  - `matlab-create-experiment` / `matlab-review-code` / `matlab-write-test` — MATLAB-specific workflows
- `opencode.json` MCP timeout is 60000ms; long `sim` calls may need retry/polling.

## Gotchas

- `cannon_bullet_1` subsystem name has a typo: `no air resistence`. Use exact string for `find_system`/`get_param`.
- Model names are `cannon_bullet_1` (no numeric suffix underscore) — `find_system('cannon_bullet_1',...)` after `load_system`.
- `Clock` + `Stop Simulation` block terminates on ground impact — sim may end well before `StopTime`.
- Variables `theta0`/`v0` are base-workspace doubles, not data-dictionary entries.
- `StopFcn` de #1/#2 está **vacío**: en R2024a el `StopFcn` corre antes de que `sim` asigne `out`, así que `out.xy` no existía (bug preexistente que solo “funcionaba” con datos viejos). El post-proceso vive en `postsim_cannon` (PostSimFcn). El `StopFcn` de #3 se mantiene (añade ruido y usa `x,y,time` cargados del `.mat`).
- El botón **Run de Simulink** en #1/#2 ya no grafica ni guarda: usar `run_cannon_bullet_1`/`_2`.
- `PreLoadFcn` fija defaults solo al cargar el modelo: #1 usa `v0=741.60`, #2/#3 `v0=740`. Si cargas varios modelos en la misma sesión, el último `PreLoadFcn`/`load` gana.
- El `PreLoadFcn` de #3 carga **todo** `data/cannon_bullet_2.mat` (incluye `out`, `h`, `rastro` viejos): por eso en esa sesión existe un `out` heredado. No usarlo para evaluar corridas nuevas.
- **Convención de ejes distinta:** #1-#3 usan `y` vertical; #4 usa `z` vertical, `y` lateral y `x` alcance. No mezclar métricas entre modelos sin remapear.
- #4 ya **no** carga `data/cannon_bullet_2.mat` (es autocontenido). Su `PreLoadFcn` fija `v0=740`, `theta0=pi/4`, `delta0=0`, `z0=20`, `K=0.65`.
- `cannon_bullet_4` tiene el `StopFcn` **vacío**: el post-proceso 3D vive en `run_cannon_bullet_4` (`postsim_cannon_3d`). El botón Run de Simulink solo simula.
- `air_resistance.slx` se resuelve **por nombre**: la raíz del repo debe estar en el path/`pwd` al simular #4.
- El drift `K·t²·cos(alpha)` es solo post-proceso (no es fuerza): con `Drift=true` se comparan la trayectoria geométrica y la desplazada; no cambia `x`, `z` ni el tiempo de vuelo.
- El bloque `Air Resistance` usa **system mask** (la máscara está en `air_resistance.slx`, no en la instancia); los parámetros de cada instancia se fijan con `set_param(blk,'cd','cd','rho','rho','d','d','m','m')`.
- `bdclose('all')` puede abortar llamadas del servidor MCP: usar `close_system(mdl,0)` por modelo.
- **Fallo transitorio del servidor MCP:** a veces devuelve `matlab error: Index exceeds the number of array elements...` sin ejecutar el código (no es un error del script). Reintentar la misma llamada suele bastar. Reproducible con la forma literal `sim('cannon_bullet_1')`: usar `Simulink.SimulationInput` para #1.
- Los GIF de los README se regeneran con `docs/make_readme_gifs.m` (requiere `addpath('docs')` y MATLAB con escritorio para `getframe`); el de #3 sale de `results/cannon_bullet_3/make_sdo_gif.m`.
- `docs/.mlxbuild/` conserva solo fuentes (figuras, tablas y `document.xml`): los paquetes intermedios y los renders de página se han eliminado, así que no se puede repaquetar un paper directamente desde ahí sin volver a montar `media/`.
