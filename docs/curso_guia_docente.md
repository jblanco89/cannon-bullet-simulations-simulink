# Guía docente — CannonBullet

Curso corto de **modelado y simulación de sistemas dinámicos** con Simulink, construido sobre
este repositorio. Cuatro sesiones de dos horas, un modelo por sesión: del tiro en el vacío al
vuelo 3D con drift. La idea es que el alumno recorra el mismo camino que recorrió el repo:
empezar simple, validar, añadir un efecto, estimar un parámetro y salir del plano.

| | |
|---|---|
| Nivel | Posgrado (máster en ingeniería mecánica, aeroespacial o sistemas) |
| Duración | 4 sesiones × 2 h (8 h presenciales + ~6 h de trabajo autónomo) |
| Requisitos | Ecuaciones diferenciales, mecánica de Newton, MATLAB básico. **No** se presupone Simulink |
| Software | MATLAB R2024a, Simulink; Simulink Design Optimization (sesión 3); Optimization Toolbox (opcional, sesión 3) |
| Material | este repo + [`curso_cuaderno_estudiante.md`](curso_cuaderno_estudiante.md) |
| Evaluación | informe 50 %, cuaderno 30 %, defensa 20 % (rúbrica al final) |

## 1. Qué se lleva el alumno

Al terminar, el alumno debería poder mirar un sistema físico, decidir qué modelo es suficiente
para la pregunta que se hace, implementarlo en Simulink, **comprobar que está bien** y explicar
sus límites. El repo está pensado para que esos cuatro pasos se vean por separado: cada modelo
añade un solo efecto y el anterior queda como referencia.

La progresión no es casual:

1. **Vacío** → modelo analítico conocido: sirve para validar la implementación, no la física.
2. **Arrastre** → primer efecto no lineal; rompe la simetría y obliga a comparar con datos.
3. **Estimación** → el modelo pasa de predecir a *identificar*: el problema se invierte.
4. **3D + drift** → el modelo se queda corto y hay que decidir si se amplía o se corrige a mano.

## 2. Objetivos de aprendizaje

| # | Al terminar la sesión, el alumno será capaz de | Nivel (Bloom) |
|---|---|---|
| O1 | Formular un modelo punto-masa y justificar sus supuestos | Analizar |
| O2 | Implementarlo en Simulink con estado, fuerzas y condición de parada | Aplicar |
| O3 | **Validar** una implementación contra la solución analítica (error < 0.1 %) | Evaluar |
| O4 | Cuantificar el efecto de un término no lineal (arrastre) y su sensibilidad | Analizar |
| O5 | Plantear un problema inverso de mínimos cuadrados y estimar un parámetro | Crear |
| O6 | Interpretar la incertidumbre y las correlaciones entre parámetros | Evaluar |
| O7 | Extender un modelo 2D a 3D y decidir qué efectos añadir como fuerza o como corrección | Crear |
| O8 | Comunicar resultados con cifras, figuras y límites del modelo | Comunicar |

## 3. Secuencia de sesiones

| Sesión | Modelo | Pregunta guía | Entregable |
|:---:|---|---|---|
| 1 | [`cannon_bullet_1`](../cannon_bullet_1/README.md) | ¿Cómo sé que mi simulación está bien si no hay datos? | Validación analítica |
| 2 | [`cannon_bullet_2`](../cannon_bullet_2/README.md) | ¿Cuánto cambia el resultado al añadir el aire? | Estudio de sensibilidad |
| 3 | [`cannon_bullet_3`](../cannon_bullet_3/README.md) | ¿Puedo recuperar un parámetro a partir de la trayectoria? | Informe de estimación |
| 4 | [`cannon_bullet_4`](../cannon_bullet_4/README.md) | ¿Qué se pierde al trabajar en un plano? | Mini-informe del drift |

Cada sesión sigue el mismo ritmo: **15 min** de puesta en común, **60 min** de práctica,
**30 min** de discusión y **15 min** de cierre.

---

## 4. Sesión 1 — El modelo en el vacío

**Pregunta guía:** si no hay datos experimentales, ¿contra qué se valida un modelo?

**Conceptos:** modelo físico vs implementación; solución analítica como *oráculo*; condición de
parada; sensibilidad al paso de integración.

**Itinerario**

1. (10 min) Abrir `cannon_bullet_1.slx` y recorrer el canvas: `Initial Velocity`,
   `Shooting angle`, el subsistema `no air resistence` y la cadena de integradores. Señalar que
   el nombre del subsistema tiene una errata histórica (`resistence`).
2. (10 min) Ejecutar `run_cannon_bullet_1` y `recorrido_cannon`. Comparar la tabla con lo que
   esperaban.
3. (30 min) Ejercicios 1–3 del cuaderno (validación analítica, condición de parada).
4. (20 min) Ejercicios 4–5 (ángulos de 30° y 60°, truncamiento por `StopTime`).
5. (30 min) Discusión: ¿qué se ha validado exactamente? ¿La física o el código?

**Resultados esperados**

| Magnitud | Valor |
|---|---|
| Alcance | 56141.24 m |
| Altura máxima | 14049.86 m |
| Tiempo de vuelo | 107.06 s |
| Muestras | 5354 |

**Error típico que hay que provocar a propósito:** cambiar `theta0` a 60° y no tocar `StopTime`.
La simulación se corta a los 120 s, en pleno vuelo, y el alcance sale ≈ 44.5 km en lugar de
48.6 km. Es la mejor lección de la sesión: un resultado plausible puede estar truncado.

---

## 5. Sesión 2 — Resistencia del aire

**Pregunta guía:** ¿qué término domina el vuelo y cómo se nota en la forma de la trayectoria?

**Conceptos:** arrastre cuadrático; número de Reynolds y coeficiente de arrastre; sensibilidad;
comparación con datos publicados.

**Itinerario**

1. (10 min) Comparar la captura del subsistema `with air resistance` con la del vacío.
   Identificar `Square` + `Sign` + `Product` como `|V|·V`.
2. (15 min) Ejecutar `run_cannon_bullet_2`. Contraste con #1: 56.1 → 8.0 km.
3. (35 min) Barrido de `C_D` (ejercicio 2) y comparación con el disparo S-1 del paper
   ([`Chand and H.S. Panda.pdf`](Chand%20and%20H.S.%20Panda.pdf)).
4. (20 min) Ejercicio 4: la singularidad `1/V` de la formulación angular.
5. (30 min) Discusión: ¿es razonable que el arrastre quite el 86 % del alcance?

**Resultados esperados**

| `C_D` | Alcance (m) | Altura (m) | Tiempo (s) |
|---:|---:|---:|---:|
| 0.50 | 9679.38 | 4197.53 | 57.48 |
| 0.60 | 8496.09 | 3781.45 | 54.50 |
| **0.65** | **8015.22** | **3607.75** | **53.20** |
| 0.70 | 7591.15 | 3451.90 | 52.02 |
| 0.80 | 6874.84 | 3183.21 | 49.92 |
| 1.00 | 5808.16 | 2769.02 | 46.52 |

Sensibilidad local: **≈ −90 m de alcance por cada 0.01 de `C_D`** alrededor de 0.65.

---

## 6. Sesión 3 — Del modelo directo al problema inverso

**Pregunta guía:** si el modelo ya funciona, ¿por qué querría estimar un parámetro?

**Conceptos:** mínimos cuadrados; Gauss-Newton; Jacobiano por diferencias finitas; criterios de
parada; identificabilidad y correlación entre parámetros; incertidumbre.

**Itinerario**

1. (15 min) Repasar la formulación: `J(θ) = Σ(y_med − y(θ))²`, paso
   `θ ← θ + (SᵀS)⁻¹Sᵀr`. Apoyarse en [`optimizacion_sdo.md`](optimizacion_sdo.md).
2. (35 min) Abrir la sesión SDO (`data/cannon_bullet_3_spesession.mat`) con la app *Parameter
   Estimator* y ejecutar la estimación. Anotar iteraciones y evaluaciones.
3. (30 min) Ejecutar `optim/demo_gaussNewton_cannon.m` y comparar con `lsqnonlin`.
4. (20 min) Ejercicios 3–5 del cuaderno (parada temprana, dos parámetros, ruido).
5. (20 min) Discusión: ¿qué significa que el óptimo exacto sea 0.650000?

**Resultados esperados**

| Estimación | `coefD` | RMSE |
|---|---|---|
| Óptimo exacto (datos limpios) | 0.650000 | 0.00 m |
| Sesión SDO | 0.651205 | 4.41 m |
| Reproducción scriptada | 0.651611 | 5.90 m |

Sensibilidad: **3.7 m de RMSE por cada 0.001 de `coefD`**. Con dos parámetros (`coefD`, `v0`)
la correlación es 0.985: el problema está mal condicionado aunque tenga solución.

---

## 7. Sesión 4 — Salir del plano: el drift

**Pregunta guía:** ¿qué fenómeno se pierde al modelar en 2D y cuánto vale?

**Conceptos:** estado vectorial; azimut; validación de una extensión (regresión contra el caso
2D); fuerza vs corrección empírica; calibración y extrapolación.

**Itinerario**

1. (15 min) Recorrer el canvas de #4: integradores vectoriales, `air_resistance.slx` como
   subsistema por referencia, `plot3D` y el panel de resultados.
2. (25 min) Validación: `delta0 = 0` debe reproducir #2; `delta0 = 15°` debe ser plano.
3. (30 min) Barrido de azimut y ley del drift `K·t²·cos α`.
4. (20 min) Discusión con [`drift_estriado_yaw.html`](drift_estriado_yaw.html): estriado, yaw y
   yaw de reposo. ¿Es el drift una fuerza o una corrección?
5. (30 min) Cierre del curso: qué modelo usaríamos para un proyectil guiado.

**Resultados esperados**

| `δ0` | `x` (m) | `y` geométrico (m) | Drift (m) | `y` total (m) |
|---:|---:|---:|---:|---:|
| 0° | 8015.22 | 0.00 | 1839.66 | 1839.66 |
| 10° | 7893.46 | 1391.83 | 1839.66 | 3231.49 |
| 15° | 7742.11 | 2074.49 | 1839.66 | 3914.15 |
| 20° | 7531.85 | 2741.37 | 1839.66 | 4581.02 |
| 30° | 6941.39 | 4007.61 | 1839.66 | 5847.27 |

Planaridad para `δ0 = 15°`: `max|y − x·tan δ0| = 5.5·10⁻¹² m`.

---

## 8. Evaluación

**Informe (50 %).** Uno por sesión, máximo 4 páginas: pregunta, modelo, resultados con cifras,
validación y límites. Se valora más un límite bien argumentado que un resultado bonito.

**Cuaderno (30 %).** Los ejercicios del cuaderno, con la respuesta y **el cómo**: comando,
figura y una frase de interpretación.

**Defensa (20 %).** Diez minutos: el alumno defiende una decisión de modelado (por qué punto
masa, por qué ese `C_D`, por qué el drift es post-proceso).

| Criterio | Insuficiente | Suficiente | Notable | Sobresaliente |
|---|---|---|---|---|
| Formulación | Copia ecuaciones sin justificar | Ecuaciones correctas | Justifica supuestos | Discute alternativas |
| Implementación | No simula o no reproducible | Simula con ayuda | Reproducible y limpia | Reutiliza y parametriza |
| Validación | Solo compara a ojo | Una comprobación | Varias, con tolerancia | Diseña casos límite |
| Interpretación | Describe sin explicar | Explica el resultado | Cuantifica sensibilidad | Reconoce límites y validez |
| Comunicación | Figuras sin ejes ni unidades | Correcta | Clara y ordenada | Argumento propio |

## 9. Preguntas transversales de discusión

1. ¿Cuándo es aceptable un modelo punto-masa y cuándo hace falta un 6-DOF?
2. El paper valida contra radar; nosotros validamos contra el paper. ¿Es eso validar?
3. Un modelo calibrado con los mismos disparos que se comparan, ¿predice o describe?
4. ¿Qué cambiaría si el proyectil fuera guiado (control de trayectoria)?
5. ¿Por qué el drift se añade como corrección y no como fuerza? ¿Qué se pierde al hacerlo?
6. Si el alcance depende de `C_D` como `−90 m` por `0.01`, ¿qué precisión necesito en `C_D` para
   acertar a 100 m?

## 10. Logística y trampas

- **Un solo modelo cargado a la vez.** El `PreLoadFcn` fija `v0`, `theta0`, etc., y el último
  que se carga gana. Si un resultado no cuadra, recargar el modelo antes de simular.
- **No usar `d` ni `s` como variables de bucle** en el workspace base: son el calibre y la
  sección del proyectil. Sobrescribirlas rompe la máscara de `air_resistance` y produce
  resultados absurdos. Es el error más frecuente en los barridos.
- **Los wrappers `run_cannon_bullet_1/2` son scripts**: se invocan sin paréntesis. El de #4 es
  función y devuelve `out`.
- **El botón Run de Simulink no post-procesa**: no dibuja ni guarda.
- **No modificar `cannon_bullet_3.slx`**: la sesión SDO está atada a sus rutas de bloque.
- **Ejes distintos**: #1–#3 usan `y` vertical; #4 usa `z` vertical e `y` lateral.
- **`recorrido_cannon`** es la comprobación rápida de que todo el entorno funciona.
- En clase conviene tener MATLAB abierto en la raíz del repo y `addpath('docs')` y
  `addpath('optim')` hechos de antemano.

## 11. Bibliografía

1. K. K. Chand y H. S. Panda, «Mathematical Model to Simulate the Trajectory Elements of an
   Artillery Projectile Proof Shot», *Defence Science Journal* 57(1), 139–148, 2007.
2. R. L. McCoy, *Modern Exterior Ballistics*, 2.ª ed., Schiffer, 2012.
3. D. E. Carlucci y S. S. Jacobson, *Ballistics: Theory and Design of Guns and Ammunition*,
   2.ª ed., CRC Press, 2014.
4. MathWorks, *Simulink User's Guide* y *Simulink Design Optimization User's Guide*, R2024a.
5. Material del repo: [`modelo_3d.md`](modelo_3d.md), [`optimizacion_sdo.md`](optimizacion_sdo.md),
   [`drift_estriado_yaw.html`](drift_estriado_yaw.html).

---

## Anexo. Soluciones de los ejercicios

### Sesión 1

1. `R = 56141.24 m`, `Hmax = 14049.86 m`, `T = 107.06 s`, `N = 5354`.
2. Con `y0 ≠ 0` la fórmula correcta es
   `R = (v0·cos θ0/g)·(v0·sin θ0 + √(v0²·sin²θ0 + 2·g·y0))` y
   `T = (v0·sin θ0 + √(…))/g`. Con `v0 = 741.6`, `θ0 = 45°`, `y0 = 20`, `g = 9.8` sale
   `R = 56141.2 m` y `T = 107.06 s`: coincide con la simulación.
3. El último `y` vale −1.8 m porque la parada se evalúa una vez por paso (0.02 s) y el bloque
   `Stop` actúa *después* de integrar; el proyectil ya está bajo tierra.
4. Con `y0 = 20 m` el óptimo baja ligeramente de 45°: `30°` da 48643.59 m y `60°` da
   48619.30 m. La diferencia (24 m) es real, no ruido numérico.
5. Sin `Stop Simulation`, `y` sigue decreciendo indefinidamente: el modelo no tiene suelo ni
   rebote, solo una condición de parada.

### Sesión 2

1. 8015.22 m frente a 56141.24 m: se pierde el **85.7 %** del alcance. La altura pasa de 14.05 a
   3.61 km y el tiempo de 107 a 53.2 s.
2. Ver la tabla de la sesión. La curva es monótona decreciente y convexa; alrededor de 0.65 la
   pendiente es **−90 m por 0.01**. La sensibilidad crece al disminuir `C_D`.
3. El paper da 7997.3 m simulados y 7973.4 m medidos para S-1; el repo da 8015.2 m (0.22 %).
   La diferencia cabe en la banda de ±5 m/s de velocidad en boca (±28 m de alcance).
4. `dθ/dt = −g·cos θ/V`: con `V → 0` el término explota. Con `θ0 = 80°` el modelo aún termina
   (el integrador pasa por el vértice sin evaluar exactamente `V = 0`), pero el resultado deja
   de ser fiable. Es la razón por la que #4 usa forma vectorial.
5. Al inicio `D/m = k·V² = 2.075·10⁻⁴·740² ≈ 114 m/s²`, unas **11.6 veces** `g`.

### Sesión 3

1. Sesión: `coefD = 0.651205`, 6 iteraciones, 165 evaluaciones. Replay: `0.651611`, 25
   evaluaciones.
2. `optim/gaussNewton` con datos limpios da `0.650000` en 5 iteraciones, con RMSE ≈ 4·10⁻¹²: el
   problema tiene solución exacta y el algoritmo la encuentra.
3. Se detiene porque dos evaluaciones separadas un ±6 % (`0.6122` y `0.6911`) tienen costes casi
   iguales (`5.5489·10⁷`): la mejora cae por debajo de la tolerancia. Con 3.7 m de RMSE por
   0.001, distinguir 0.612 de 0.691 está fuera del alcance de los datos.
4. Con `coefD` y `v0` libres, la correlación es **0.985**: ambos parámetros mueven el alcance en
   la misma dirección, así que los datos apenas los separan. Es un problema mal condicionado.
5. Con ruido `σ ≈ 212 m` el residuo en el óptimo es `211.7 m`: el ajuste ya solo ve el ruido y
   la incertidumbre de `coefD` crece en consecuencia.

### Sesión 4

1. `max|y − x·tan 15°| = 5.5·10⁻¹² m`: la trayectoria es exactamente plana; el azimut solo gira
   el plano de tiro.
2. Ver la tabla. El alcance baja de 8015 a 6941 m al girar el plano, mientras el drift se queda
   en 1839.66 m en todos los casos.
3. Porque `D = K·t²·cos α` depende del tiempo de vuelo y de la elevación, no del rumbo. Lo que
   cambia con `δ` es la **dirección** de la desviación, no su magnitud.
4. `K = 1406.5/53.2² ≈ 0.497`. El paper publica `K = 0.65` en su Tabla 1, pero su propio valor
   de drift corresponde a `K ≈ 0.50`: es una inconsistencia del artículo, no del repo.
5. Como corrección no realimenta el arrastre ni cambia `x` o `z`; como fuerza habría que
   modelar el yaw y la dinámica giroscópica (MPM o 6-DOF).
6. El error del subsistema frente a `−k·|v|·v` es `< 10⁻¹⁵`, incluido `v = 0`.
