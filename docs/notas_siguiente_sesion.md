# Notas de sesion y plan

> **Recordatorio:** al inicio de la proxima sesion, revisar el plan de abajo y el estado del
> repo en `AGENTS.md`. El modelo matematico 3D esta en `docs/modelo_3d.md`.

Fecha de redaccion: 2026-11-01 · Ultima actualizacion: 2026-11-29

## Plan para la proxima sesion

1. **Articulos `.mlx`: cerrados.** #2, #3 y #4 estan escritos y exportados a PDF
   (`docs/cannon_bullet_2_paper.mlx`, `_3_paper.mlx` y `_4_paper.mlx`). No queda redaccion
   pendiente.
   - La celda de codigo de #2 (`run_cannon_bullet_2`) fue **corregida por el usuario**: el
     wrapper es un script, se invoca sin parentesis, y el barrido usa un `SimulationInput`
     aparte para no heredar el `PostSimFcn`.
   - Fuentes reutilizables: `docs/.mlxbuild/` (figuras, tablas y `document.xml` de cada paper);
     `results/cannon_bullet_3/make_sdo_gif.m` regenera la animacion de #3.
2. **Revision de la organizacion del repo: hecha (2026-11-29).** Ver la seccion
   *Reorganizacion del repo* mas abajo. Resumen: portada `README.md`, un
   `cannon_bullet_N/README.md` por modelo con su GIF, tres artefactos obsoletos de #1 borrados y
   `docs/.mlxbuild/` podado de 236 a 55 archivos (27.4 MB -> 9.2 MB en `docs/`).
3. **Wrapper didactico del repo para posgrado: hecho (2026-11-29).** `docs/curso_guia_docente.md`
   (4 sesiones, objetivos de aprendizaje, itinerario con tiempos, resultados esperados, rubrica
   y **soluciones** de todos los ejercicios), `docs/curso_cuaderno_estudiante.md` (ejercicios por
   practica y valores de referencia para autocorregirse) y `recorrido_cannon.m` (simula #1, #2 y
   #4 en dos azimuts, imprime la tabla comparativa y devuelve una `table`).
4. **Edicion manual del paper `.mlx` de #3 (usuario).** Revision netamente manual de
   `docs/cannon_bullet_3_paper.mlx`: titulo, tono, objetivos y captions al estilo del paper #2
   ya revisado a mano. Tras editarlo, reexportar `docs/cannon_bullet_3_paper.pdf`.
   - No regenerar el `.mlx` desde `docs/.mlxbuild/cb3/`: esa fuente quedaria desfasada respecto
     a la edicion manual.
5. **Commit inicial de git.** El repositorio no tiene ningun commit: todo esta sin seguimiento
   y `backup/` es la unica red de seguridad. Hacer un primer commit (con `.gitignore` revisado)
   antes de plantear limpiezas o de borrar `backup/`.
   - Incluye decidir si se versiona `docs/.mlxbuild/` (fuentes de los papers) o se deja fuera.

### Limpieza pendiente (candidatos, sin borrar todavia)

- **Regenerables:** `slprj/`, `*.slxc` (raiz y `results/cannon_bullet_3/sdo_replay_estimation/`),
  `slprj/` dentro de `sdo_replay_estimation/`, `backup/cannon_bullet_3.slx.autosave`.
- **Resultados:** `results/cannon_bullet_3/` y `results/cannon_bullet_4/` (el GIF de ~18.6 MB es
  el archivo mas pesado; se regenera con `run_cannon_bullet_4(..., Export="gif", Frames=60)`).
- **Backups:** `backup/` no es necesario para ejecutar, pero **git no tiene commits**: es la
  unica copia de los modelos originales. No borrar hasta hacer un commit inicial.
- **Versionado:** decidir si `docs/.mlxbuild/` (2.7 MB de fuentes) entra en el commit inicial o
  se excluye. Los GIF de los README (`cannon_bullet_N/media/`, ~4.8 MB) si conviene versionarlos:
  son la portada del repo y no se regeneran sin MATLAB de escritorio.
- **Fuera del repo (temporales):** `%TEMP%\opencode` (scripts/capturas de la sesion),
  `%TEMP%\ar_test`, `%TEMP%\vec_probe`, `%TEMP%\subref_probe` (modelos de prueba) y
  `%TEMP%\matlab-mcp-server-*` (borrar al cerrar la sesion). Caches de MATLAB en
  `%APPDATA%\MathWorks\MATLAB\R2024a\blkCache` y `lbstream` (se regeneran con MATLAB cerrado).

### Reorganizacion del repo (2026-11-29)

- **Portada `README.md`**: recorrido #1->#4 con resultados, inicio rapido, estructura, indice de
  documentacion y convenciones. Incluye la seccion *El paper de referencia: Chand & Panda (2007)*
  (problema, modelo 2D, resultados y que comprueba cada modelo del repo). Todos los enlaces
  relativos verificados (60, 0 rotos).
- **Un README por modelo** en `cannon_bullet_N/README.md` + `media/` con su GIF animado:
  - `cannon_bullet_1/media/trayectoria.gif` (976 KB, 60 fotogramas) - tiro en el vacio.
  - `cannon_bullet_2/media/trayectoria.gif` (1064 KB, 60 fotogramas) - con arrastre.
  - `cannon_bullet_3/media/sdo_convergence.gif` (686 KB) - copia de `results/cannon_bullet_3/`.
  - `cannon_bullet_4/media/trayectoria_3d.gif` (1424 KB, 70 fotogramas) - orbita de camara para
    que se vea la separacion por drift (delta0 = 15).
  - Generador reproducible: `docs/make_readme_gifs.m` (`make_readme_gifs([1 2 3 4])`).
- **Los `.slx` siguen en la raiz** a proposito: moverlos romperia `load_system`, los
  `PreLoadFcn` (que resuelven `data/` desde `fileparts(FileName)`) y la sesion SDO de #3.
  Las carpetas `cannon_bullet_N/` contienen solo documentacion y medios.
- **Borrados (3 artefactos obsoletos de #1):** `docs/cannon_bullet_1_paper_normalized.mlx`
  (duplicado exacto: 1020 palabras, 8 bytes de diferencia), `docs/tabla1_inventario.csv` y
  `docs/tabla2_metricas.csv`.
- **`docs/.mlxbuild/` podado:** de 236 archivos / 19.8 MB a 55 archivos / 2.7 MB. Se conservan
  las figuras de #2 (`figs/`), #3 y #4 (`cbN/figs/`), el `document.xml` + rels de cada paper,
  `make_table.m`, los scripts del panel de #4 y el paquete completo de #1. Se eliminaron los
  paquetes duplicados (`norm2`, `*_norm`, `norm/`), los renders de pagina (`pages/`), las
  capturas exploratorias, los `.mat` de trabajo y las pruebas de GIF.
- **Totales:** repo de 53.4 MB / 382 archivos a 35.2 MB / 183 archivos (sin `.git` ni `.agents`).
- **Verificado tras la limpieza:** #1 56.14 km / 14.05 km / 107.06 s; #2 8015.22 m / 3607.75 m /
  53.20 s; #4 delta 0 identico a #2 y delta 15 con drift 1839.66 m. `g = 9.8` en los cuatro.

### Curso de posgrado (2026-11-29)

- **`docs/curso_guia_docente.md`** (profesor): encuadre, 8 objetivos de aprendizaje (Bloom),
  secuencia de 4 sesiones x 2 h con pregunta guia, itinerario minutado, resultados esperados,
  errores tipicos provocados a proposito, rubrica de evaluacion, 6 preguntas transversales,
  logistica y bibliografia. Incluye un **anexo con las soluciones** de todos los ejercicios.
- **`docs/curso_cuaderno_estudiante.md`** (alumno): 6 ejercicios por practica con fragmentos de
  codigo listos para pegar, tablas de "comprueba tu resultado", entregables y criterios.
- **`recorrido_cannon.m`** (raiz): simula #1, #2 y #4 (azimut 0 y 15), imprime la tabla
  comparativa, lee `coefD` de `results/` y devuelve una `table`; `Graficas=true` dibuja la
  comparacion 2D y la vista superior. Es la comprobacion de entorno del curso y del repo.
- **Hallazgo docente:** con `theta0 = 60` el `StopTime = 120` de #1 trunca el vuelo (el real dura
  131.12 s) y el alcance sale ~44.5 km en vez de 48.62 km. Se usa como ejercicio de truncamiento.
- **Hallazgo docente 2:** usar `d` como variable de bucle destruye el calibre en el workspace base
  y arruina `air_resistance`; documentado en ambas guias con la version corregida del barrido.

---

## Historial: sesion 2026-11-29 (ejecutada)

### Estado de ejecucion (2026-11-29)

| Objetivo | Estado |
|---|---|
| 1. Paper `.mlx` de #2 | Hecho; **reescrito a mano por el usuario** (titulo, resumen, objetivos y captions) |
| 2. Paper `.mlx` de #3 | Hecho: `docs/cannon_bullet_3_paper.mlx` + `.pdf` (9 paginas) |
| 3. Animacion de la estimacion | Hecho: `results/cannon_bullet_3/sdo_convergence.gif` (28 fotogramas) + `make_sdo_gif.m` |
| 4. Verificacion del paper #3 | Hecho: `pack-mlx`/`verify-mlx` PASS y PDF revisado pagina a pagina |
| 5. Diagnostico de la celda de #2 | Hecho y **corregido por el usuario** (script sin parentesis + `SimulationInput` aparte) |
| 6. Modulo `optim/` + articulo de optimizacion | Hecho: `docs/optimizacion_sdo.md`, 5/5 tests PASS |
| 7. Panel y boton `plot3D` en #4 | Hecho: 5 `Display` + `Callback Button` que lanza `postsim_cannon_3d` |
| 8. Paper `.mlx` de #4 | Hecho: `docs/cannon_bullet_4_paper.mlx` + `.pdf` (7 paginas), centrado en el drift |

### Contenido del paper #3

- 1499 palabras de cuerpo (limite acordado: 1500), 9 paginas, 6 figuras y 3 tablas.
- Enfasis matematico: problema inverso, coste de minimos cuadrados con dos experimentos,
  Gauss-Newton (`θ = θ + (SᵀS)⁻¹Sᵀr`), sensibilidad por diferencias finitas, aproximacion
  cuadratica `J ≈ J* + A(θ−θ*)²` y cotas `0 ≤ coefD ≤ 1`.
- Figuras: modelo (bloque magenta con `C_D = ?`), subsistema con la ganancia `coefD`,
  GIF de la reproduccion, convergencia (`coefD` y SSE), superficie de coste + residuos y
  montaje de la sesion SDO en iteracion 0 y 6 (de `imgs_iteraciones/`).
- Tablas: parametros, configuracion del optimizador y resultados de las tres estimaciones.

### Resultados verificados de la estimacion

| Estimacion | coefD | Error vs 0.65 | RMSE |
|---|---|---|---|
| Optimo exacto de minimos cuadrados | 0.650000 | — | 0.00 m |
| Sesion SDO (2 experimentos) | 0.651205 | +0.19 % | 4.41 m |
| Reproduccion scriptada (limpio) | 0.651611 | +0.25 % | 5.90 m |

- Sesion: 6 iteraciones y 165 evaluaciones. Replay: 25 evaluaciones, `exitflag = 2`.
- Sensibilidad del coste: 3.7 m de RMSE por cada 0.001 de `coefD`.
- Experimento con ruido: sigma = 212 m; residuo en el optimo = 211.7 m.
- El optimizador se detiene antes del minimo porque las dos ultimas evaluaciones
  (0.6122 y 0.6911, ±6 %) tienen costes practicamente iguales (5.5489·10⁷).

### Animacion (`sdo_convergence.gif`)

- 28 fotogramas = portada + 25 evaluaciones + 2 resultados finales, 760x479, ~0.7 MB.
- La portada hace que el primer fotograma del PDF sea informativo (el PDF no anima).
- Se regenera con `make_sdo_gif.m` (sin argumentos usa `run_20261101_171822/`).
- Candidata a reutilizarse en el `README` didactico (pendiente, ver plan).

### Articulo de optimizacion y modulo `optim/`

- `docs/optimizacion_sdo.md` (1791 palabras): fundamentos de minimos cuadrados no lineales,
  Gauss-Newton, Levenberg-Marquardt, busqueda lineal, cotas (proyeccion vs punto interior),
  diferencias finitas, identificabilidad, descripcion del motor SDO y comparativa de metodos.
- `optim/` (nuevo modulo reutilizable):
  - `gaussNewton.m`: GN/LM con amortiguamiento adaptativo, Armijo, cotas con gradiente
    proyectado y salida con covarianza y error estandar.
  - `numJacobian.m`: Jacobiano por diferencias centrales o forward.
  - `ballisticPointMass.m`: modelo 2D con RK4 h = 0.02 (reproduce ode4).
  - `demo_gaussNewton_cannon.m`: tres casos + contraste con `lsqnonlin`.
  - `testGaussNewton.m`: 5 pruebas unitarias, **5/5 PASS** (`runtests`).
- Resultados de la demo (3 s de ejecucion): GN con datos limpios -> 0.650000 en 5 iteraciones
  (RMSE 4e-12); LM con ruido de 5 m -> 0.650036 (stdErr 3.1e-5); dos parametros
  (`coefD`, `v0`) -> correlacion 0.985; `lsqnonlin` -> 0.650000 en 4 iteraciones.
- Criterios de parada del modulo: 1 TolFun, 2 TolX, 3 gradiente proyectado, 5 optimo en la
  frontera, 0 MaxIter.

### Panel de resultados y boton plot3D en #4

- Añadidos al canvas de `cannon_bullet_4.slx` (edicion manual previa del usuario respetada):
  - `res_demux` + 5 `Display`, con rotulos finales en ingles puestos por el usuario: `x range`,
    `no drift y`, `zmax`, `drifted y` y `dy`, bajo el titulo `DISPLAY RESULTS`.
  - `res_minmax` + `res_delay`: maximo acumulado de `z` (MinMax realimentado con Unit Delay, IC = `z0`).
  - Bloque `drift`: MATLAB Function `driftFinal` con `K*t^2*cos(atan2(z,x))` y `|dy|`.
  - Boton `plot3D` (bloque Callback Button, ver mas abajo).
- El boton es un bloque **Callback Button** (`simulink_hmi_blocks/Callback Button`), no una
  anotacion: el callback y la etiqueta se guardan en la propiedad `Configuration` (JSON), en
  `components[ButtonStateComponent].settings.clickFcn` y `states[*].label.text.content`.
  Ese bloque no expone `ClickFcn` como parametro (se ignora silenciosamente).
- Nuevo `plot3d_cannon4.m`: callback del boton; simula con `v0`, `theta0`, `delta0`, `K` y `Drift`
  del workspace y lanza `postsim_cannon_3d`.
- Verificado: `zmax = 3607.75`, `x = 8015.22`, `y = 0`, `y + drift = 1839.66`, `dy = 1839.66`
  (delta0 = 0); simulacion de 2661 muestras hasta 53.20 s; 0 puertos sin conectar y 0 lineas
  huerfanas; guardado y recargado desde disco.
- Nota: los `Display` redondean a 4 cifras significativas (`short`); los valores exactos estan en
  `metrics3d`. En el instante de impacto, `Stop Simulation` puede dejar uno de los Display del
  drift un muestreo atras (1838 frente a 1840); agrupar los dos valores en un solo Display
  elimina la discrepancia.

### Articulo del modelo #4 (drift)

- `docs/cannon_bullet_4_paper.mlx` + `.pdf`: 1486 palabras, 7 paginas, 4 figuras y 3 tablas.
- Enfasis en el drift: origen fisico (estriado -> giro -> yaw -> yaw de reposo -> fuerza
  lateral ~1 % del arrastre), ley empirica `D = K*t^2*cos(alpha)`, por que crece como `t^2`
  y por que el factor `cos alpha`.
- Figuras: modelo con panel y boton, subsistema `air_resistance`, vistas lateral/superior y
  ley del drift (K = 0.65 frente al K ~ 0.50 implicito del paper).
- Tablas: parametros, validacion (regresion 2D, planaridad 5.5e-12 m, `air_resistance`
  < 1e-15, `|v| -> 0` finito) y barrido de azimut (drift = 1839.66 m independiente de `delta`).
- Referencia el documento interactivo `docs/drift_estriado_yaw.html`.

### Hallazgos sobre el wrapper de #2

1. `run_cannon_bullet_2.m` es un **script** (no tiene linea `function`), asi que
   `out = run_cannon_bullet_2()` falla con "Execution of script ... as a function is not
   supported". La forma correcta es la invocacion desnuda: `run_cannon_bullet_2`.
   El script deja en el workspace `out`, `si`, `x`, `y`, `time`, `max_height`,
   `impact_distance`, `impact_time`, `h` y `rastro`.
2. `Simulink.SimulationInput` es una **clase de valor** (`isa(si,'handle') = 0`), de modo que
   `si.setVariable(...)` no modifica `si`. Pero **si hereda el `PostSimFcn`**: reutilizar el
   `si` de la corrida nominal para el barrido ejecuta `postsim_cannon`, que sobrescribe `out`,
   las metricas y `data/cannon_bullet_2.mat` con la corrida del barrido.
   Solucion: crear un `SimulationInput` nuevo para el barrido.

### Estado al cerrar la sesion

- Los **cuatro modelos** tienen paper: `docs/cannon_bullet_{1,2,3,4}_paper.mlx` con su PDF.
- `optim/` (GN/LM, Jacobiano, modelo de prueba, demo y tests 5/5) y `docs/optimizacion_sdo.md`
  como apoyo matematico del paper #3.
- `cannon_bullet_4.slx` con panel de resultados y boton `plot3D`: 22 bloques, 2661 muestras,
  53.20 s, sin puertos sueltos ni lineas huerfanas.
- `docs/drift_estriado_yaw.html` referenciado desde el paper #4 y `docs/modelo_3d.md` como
  referencia matematica.
- **Repo reorganizado:** portada `README.md`, un `README.md` por modelo con GIF propio, repo de
  35.2 MB / 183 archivos y `docs/.mlxbuild/` reducido a fuentes (2.7 MB).
- **Curso de posgrado listo:** guia docente con soluciones, cuaderno del alumno y
  `recorrido_cannon.m` como comprobacion rapida.
- **Pendiente:** edicion manual del paper #3 (usuario) y commit inicial de git.

---

## Historial: sesion 2026-11-22 (ejecutada)

### Estado de ejecucion (2026-11-22)

| Objetivo | Estado |
|---|---|
| 1. Ecuaciones del paper / extension 3D | Hecho: `docs/modelo_3d.md` (formulacion vectorial) |
| 2. Subsistema por referencia de resistencia | Hecho: `air_resistance.slx` (system mask, validado < 1e-15) |
| 3. Modelo 4 usa el subsistema | Hecho: el #4 reconstruido ya lo usa |
| 4. Vectorizacion / bloques avanzados | Hecho: `Dot Product`, `Sqrt`, `Product`, integradores vectoriales, `Selector`, `Compare To Constant`, `Subsystem Reference` |
| 5. Modelo 3D + animacion | Hecho: `cannon_bullet_4.slx`, `run_cannon_bullet_4.m`, `postsim_cannon_3d.m`, PNG/GIF/MP4 |

Notas:

- El paso intermedio "refactor 2D de #4" se omitio por coherencia con D3/D6: el #4 se convirtio
  directamente al enfoque vectorial 3D (el 2D sigue disponible en #2/#3).
- El modelo #3 **no** se toco (la sesion SDO sigue valida).
- Backup previo del #4 2D: `backup/cannon_bullet_4_pre3d.slx`.
- `tabla1_inventario.csv` / `tabla2_metricas.csv` no se actualizaron: describen el modelo 1.

Validaciones ejecutadas:

- `delta0 = 0` -> n=2661, alcance 8015.22 m, hmax 3607.75 m, t=53.20 s (igual que #2/#3).
- `delta0 = 15°` -> `y/x = tan(15°)` con error maximo 5.46e-12.
- `air_resistance` vs `-k·|v|·v`: error maximo 4.4e-16, incluido `v = 0`.
- Exportacion: PNG, GIF (60 fotogramas) y MP4 verificados.

Estado del repo al cerrar la sesion anterior: reorg de carpetas terminada, wrappers
`run_cannon_bullet_1/2` con `postsim_cannon` (PostSimFcn), modelos #1/#2 sin `StopFcn`,
`data/`, `docs/`, `results/`, `backup/` en uso.

---

## Objetivos de la sesion ejecutada (historico)

1. Revisar si las ecuaciones del paper de Chand & Panda permiten un modelo 3D.
2. Extraer la resistencia del aire de `cannon_bullet_3.slx` a un subsistema por referencia.
3. Modificar `cannon_bullet_4.slx` para usar ese subsistema.
4. Sustituir operaciones de Simulink por bloques de vectorizacion / mas sofisticados.
5. Adaptar `cannon_bullet_4.slx` a 3D (componente Z + angulo `delta`) con animacion 3D.

---

## 1) Paper `docs/Chand and H.S. Panda.pdf` y el modelo 3D

Titulo: *Mathematical Model to Simulate the Trajectory Elements of an Artillery Projectile
Proof Shot* (Defence Science Journal, 2007).

**Conclusion: el paper es estrictamente 2D (modelo punto-masa plano de 3 GDL).** Lo dice
explicitamente: "simplified 2-D point-mass model" y "no forces acting outside the plane of the
figure". Sus ecuaciones (eq. 1 y 3) son:

```
dV/dt = -(D/m) - g*sin(theta)
dtheta/dt = -g*cos(theta)/V
dx/dt = V*cos(theta)
dy/dt = V*sin(theta)

D = 0.5*rho*S*V^2*C_D,   C_D = C_D0 + C_D2*delta_yaw (constante en el estudio)
```

Lo unico fuera de plano es el **drift empirico** `D_ft = K*t^2*cos(alpha)` (p. 142), que es una
desviacion lateral anadida a posteriori, no una ecuacion de movimiento. El paper cita PM/MPM/6-DOF
solo como literatura, no los desarrolla.

### Extension 3D propuesta

Opcion A (angular, hereda el paper): anadir azimut `delta`

```
dV/dt      = -k*V^2 - g*sin(theta)
dtheta/dt  = -g*cos(theta)/V
ddelta/dt  = 0
dx/dt      = V*cos(theta)*cos(delta)
dy/dt      = V*sin(theta)
dz/dt      = V*cos(theta)*sin(delta)
```

Problema: singularidad cuando `V -> 0` (division por V en `dtheta/dt`).

Opcion B (vectorial cartesiana, **recomendada**): con `k = C_D*rho*S/(2*m)`

```
v_vec = [u; v; w],  r_vec = [x; y; z]

dv_vec/dt = -k*norm(v_vec)*v_vec - [0; g; 0]
dr_vec/dt = v_vec

u0 = V0*cos(theta0)*cos(delta0)
v0 = V0*sin(theta0)
w0 = V0*cos(theta0)*sin(delta0)
```

Sin singularidades, natural para bloques vectoriales, y con `delta0 = 0` reproduce exactamente
el modelo 2D actual (excelente test de regresion).

Convencion supuesta: `y` vertical, `x` alcance, `z` lateral, `delta` = azimut horizontal,
`z0 = 0`. **Confirmar con el usuario.**

---

## 2) Subsistema por referencia de la resistencia del aire

Cadena actual (identica en #3 y #4, dentro de `with air resistance`):

```
From1(v) -> Square -> Product(3 entradas, element-wise)
From1(v) -> Sign    -> Product
Constant(rho*s*1/2) -> coefD(Gain) -> Product
Product -> Gain(-1/m) -> Subtract(++)
Gain1(-9.8) <- From(sin_theta) -> Subtract
Subtract -> Integrator(V) -> Goto4(tag v)
```

Plan:

- Crear `air_resistance.slx` en la raiz del repo con un subsistema raiz y mascara.
  El bloque `Subsystem Reference` esta disponible en R2024a
  (`simulink/Ports & Subsystems/Subsystem Reference`).
- Entrada: `v` (rapidez escalar) o `v_vec` segun decision D3.
- Parametros de mascara: `cd`, `rho`, `d` (calcular `S = pi*d^2/4`) y `m`;
  coeficiente interno `k = cd*rho*S/(2*m)`.
- Interior escalar: `a_drag = -k*v*abs(v)` con bloques `Abs`, `Product`, `Gain`.
- Interior vectorial: `a_drag = -k*norm(v_vec)*v_vec` con
  `Math Function('magnitude^2')` + `Sqrt` + `Product` + `Gain`
  (o `Dot Product` + `Sqrt`).
- Sin `Goto/From` dentro del subsistema.
- **No modificar `cannon_bullet_3.slx`**: la sesion SDO (`data/cannon_bullet_3_spesession.mat`)
  esta atada a las rutas de bloque del modelo. La extraccion es una copia de bloques.
- Validacion: comparar la salida del subsistema con la cadena original para varios `v`
  (error < 1e-12) y comprobar que el modelo #3 sigue simulando igual.

Bloques que se retiran del modelo al usarlo: `Constant`, `coefD`, `Square`, `Sign`, `Product`,
`Gain(-1/m)`. Se conservan `Subtract`, `Gain1(-9.8)`, `From(sin_theta)` e integradores.

---

## 3) `cannon_bullet_4.slx` usando el subsistema

- Sustituir los bloques de la cadena por el bloque de referencia, manteniendo la suma con
  gravedad y la cinematica actual.
- Verificacion de equivalencia con #3: `n = 2661`, `x_end = 8015.22 m`, `hmax = 3607.75 m`,
  `t_end = 53.20 s` (o diferencia numerica despreciable).
- **Bug detectado en #4 (corregir):** su `PreLoadFcn` hace
  `get_param('cannon_bullet_3','FileName')`; falla si el modelo 3 no esta cargado.
  Cambiar por `'cannon_bullet_4'`.
- Revisar tambien su `StopFcn` (anade ruido con `x,y,time` del `.mat`); decidir si se deja o
  se elimina en favor de un post-proceso tipo `postsim_cannon` (coherencia con #1/#2).

---

## 4) Bloques de vectorizacion / mas sofisticados (candidatos)

Disponibles en la libreria (verificado en R2024a): `Dot Product`, `Product`, `Abs`,
`Math Function (magnitude^2)`, `Sqrt`, `Sum of Elements`, `Vector Concatenate`,
`Matrix Concatenate`, `Selector`, `Reshape`, `Variant Subsystem`, `Variant Assembly Subsystem`,
`Subsystem Reference`, `MATLAB Function`.

Sustituciones propuestas:

| Actual | Alternativa |
|---|---|
| `Sign` + `Square` + `Product` (3-4 bloques) | `Product(v, Abs(v))` + `Gain(-k)` |
| Producto escalar manual | `Dot Product` (o `Sum of Elements` de `a.*b`) |
| `Square` sobre vector | `Math Function ('magnitude^2')` |
| Norma | `Math Function('magnitude^2')` + `Sqrt` |
| Integradores por componente | `Integrator` vectorial con `InitialCondition` vector |
| Logueo de x,y,z | `Vector Concatenate` -> `To Workspace` |
| Suma de terminos | `Sum of Elements` / `Sum` con ganancias |

Opcion "sofisticada" a valorar: concentrar la planta en un unico `MATLAB Function`
(`a = -k*norm(v)*v - [0;g;0];`) por legibilidad y aptitud para generacion de codigo, a cambio de
menos "grafo de bloques". Decidir en la sesion.

---

## 5) Modelo 3D y animacion

- Estados vectoriales `r_vec` (3x1) y `v_vec` (3x1) con la formulacion B.
- Entradas: `V0`, `theta0`, `delta0`; gravedad como `Constant [0; -g; 0]`.
- Condicion de parada: `Stop Simulation` cuando `y < 0` (igual que ahora).
- Logueo: `To Workspace` con variable `xyz` (Nx3); retirar `XY Graph` (2D).
- Post-proceso 3D:
  - `run_cannon_bullet_4.m` (SimulationInput + `setPostSimFcn`).
  - `postsim_cannon_3d.m`: metricas (alcance, altura maxima, desviacion lateral, tiempo de
    impacto), animacion 3D con `plot3` y estela animada (`drawnow` o `comet3`), vista 3D.
  - Guardar salidas en `results/cannon_bullet_4/` (PNG + MAT). Opcional GIF/MP4.
- Tests de validacion:
  - `delta0 = 0` -> resultados identicos al modelo 2D (regresion).
  - Caso sin rozamiento -> `z/x = tan(delta0)` (trayectoria contenida en un plano vertical).
  - Caso con rozamiento -> misma relacion `z/x = tan(delta0)` (solo actuan gravedad y arrastre
    alineado con la velocidad).

---

## Decisiones (confirmadas el 2026-11-22)

- **D1. Ejes y `delta`:** `x` alcance, `y` lateral, `z` vertical; `delta` = azimut en el plano
  `x-y`; `z0 = 20 m` (altura inicial anterior) e `y0 = 0`.
- **D2. Modelo 3:** intacto (la sesion SDO sigue valida).
- **D3. Interfaz del subsistema:** vectorial desde el principio (`v` de 3x1 -> `-k·|v|·v`).
- **D4. Drift:** primero solo `delta` geometrico; despues, comparacion opcional con
  `K·t²·cos(alpha)` (post-proceso, `Drift=true`, `K=0.65`).
- **D5. Animacion:** figura animada con exportacion opcional a GIF y/o MP4
  (`Export="gif"|"mp4"|"both"`).
- **D6. `cannon_bullet_4`:** pasa a ser el modelo 3D definitivo; backup del 2D en
  `backup/cannon_bullet_4_pre3d.slx`.

---

## Orden de trabajo seguido (ejecutado el 2026-11-22)

1. Backup de `cannon_bullet_3.slx` y `cannon_bullet_4.slx` en `backup/`.
2. Corregir el `PreLoadFcn` de #4.
3. Escribir `docs/modelo_3d.md` con el desarrollo matematico elegido (A o B).
4. Crear `air_resistance.slx` + validacion unitaria contra la cadena original.
5. Refactor de #4 para usar el subsistema + verificacion de equivalencia con #3.
6. Vectorizaciones del punto 4.
7. Conversion a 3D + `run_cannon_bullet_4.m` + `postsim_cannon_3d.m` + animacion.
8. Actualizar `AGENTS.md` (layout, flujo de ejecucion, gotchas nuevos).
9. Actualizar `docs/tabla1_inventario.csv` / `tabla2_metricas.csv` si aplica.
