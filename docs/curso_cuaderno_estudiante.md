# Cuaderno del estudiante — CannonBullet

Cuatro prácticas de modelado y simulación sobre un mismo sistema: el vuelo de un proyectil de
cañón. Cada práctica añade **un solo efecto** al modelo anterior, así que las diferencias que
encuentres se deben a ese efecto y no a otras cosas.

| Práctica | Modelo | Pregunta central |
|:---:|---|---|
| 1 | [`cannon_bullet_1`](../cannon_bullet_1/README.md) | ¿Cómo valido una simulación sin datos? |
| 2 | [`cannon_bullet_2`](../cannon_bullet_2/README.md) | ¿Cuánto cambia todo al añadir el aire? |
| 3 | [`cannon_bullet_3`](../cannon_bullet_3/README.md) | ¿Puedo deducir un parámetro desde la trayectoria? |
| 4 | [`cannon_bullet_4`](../cannon_bullet_4/README.md) | ¿Qué se pierde al trabajar en un plano? |

**Antes de empezar.** Abre MATLAB **en la carpeta raíz del repo** y ejecuta:

```matlab
recorrido_cannon          % simula #1, #2 y #4 y muestra la tabla de referencia
addpath('docs'); addpath('optim')
```

Si la tabla sale con los valores de la sección *Resultados de referencia*, el entorno está bien.
Si no, recarga el modelo que vayas a usar (el `PreLoadFcn` fija `v0`, `theta0`, etc.).

**Cómo se entrega.** Por práctica: las respuestas a los ejercicios, con el comando usado, la
figura cuando se pida y **una frase de interpretación** por resultado. Un resultado sin
interpretación no cuenta.

---

## Práctica 1 — El modelo en el vacío

**Objetivo:** comprobar que una implementación reproduce la solución analítica y entender qué
valida cada comparación.

1. Ejecuta `run_cannon_bullet_1` y anota alcance, altura máxima, tiempo de vuelo y número de
   muestras. ¿Qué representa cada uno físicamente?
2. Deduce a mano `R` y `T` para `v0 = 741.6 m/s`, `θ0 = 45°`, `y0 = 20 m`, `g = 9.8 m/s²`
   (ojo: la altura inicial no es cero) y compáralas con la simulación. Calcula el error relativo.
3. El último valor de `y` no es 0 sino ≈ −1.8 m. Explica por qué, mirando el paso de
   integración y el bloque `Stop Simulation`.
4. Repite el disparo con `θ0 = 30°` y `θ0 = 60°` usando `Simulink.SimulationInput`. ¿Cuál llega
   más lejos? ¿Coincide con la intuición de que 45° es el óptimo?
5. Con `θ0 = 60°`, observa el tiempo de vuelo y el alcance **sin tocar** `StopTime`. Después
   súbelo a 250 s y repite. Explica la diferencia.
6. Desactiva `Stop Simulation` (o pon `StopTime = 200`) y describe qué hace la trayectoria
   después de cruzar el suelo. ¿Es un rebote?

**Comprueba tu resultado**

| Magnitud | Valor de referencia |
|---|---|
| Alcance (45°) | 56141.24 m |
| Altura máxima | 14049.86 m |
| Tiempo de vuelo | 107.06 s |
| Alcance (30°) | 48643.59 m |
| Alcance (60°, sin truncar) | 48619.30 m |

**Para entregar:** el cálculo analítico, la tabla comparativa y una frase sobre por qué 30° y
60° casi empatan.

---

## Práctica 2 — Resistencia del aire

**Objetivo:** cuantificar un término no lineal y su sensibilidad.

1. Ejecuta `run_cannon_bullet_2`. Compara con la práctica 1: ¿qué porcentaje del alcance se
   pierde? ¿Y de altura y de tiempo?
2. Barre `C_D` de 0.5 a 1.0 en pasos de 0.05 con `Simulink.SimulationInput` y representa
   `R(C_D)`. ¿Es lineal? ¿Dónde es más sensible?

   ```matlab
   cds = 0.5:0.05:1.0;  R = zeros(size(cds));
   for k = 1:numel(cds)
       si = Simulink.SimulationInput('cannon_bullet_2');
       si = si.setVariable('cd', cds(k));
       o = sim(si);  R(k) = max(o.xy.Data(:,1));
   end
   plot(cds, R, 'o-'); grid on; xlabel('C_D'); ylabel('alcance (m)')
   ```

3. Estima `dR/dC_D` alrededor de 0.65 con los valores de la tabla y compáralo con lo que da la
   pendiente numérica. ¿Cuántos metros de alcance son 0.01 de `C_D`?
4. Calcula la desaceleración por arrastre en el instante inicial, `k·v0²`, y compárala con `g`.
   ¿Por qué el efecto es tan grande al principio y casi nulo al final?
5. Compara tu resultado con el disparo S-1 del
   [paper de referencia](Chand%20and%20H.S.%20Panda.pdf) (7997.3 m simulados, 7973.4 m medidos,
   53.06 s). Calcula el error relativo y discute si la diferencia es aceptable.
6. La ecuación angular usada por el modelo divide por la velocidad: `dθ/dt = −g·cos θ/V`.
   Dispara con `θ0 = 80°` y explica por qué esa formulación es frágil cerca del vértice.

**Comprueba tu resultado**

| `C_D` | Alcance (m) |
|---:|---:|
| 0.50 | 9679.38 |
| 0.65 | 8015.22 |
| 0.80 | 6874.84 |
| 1.00 | 5808.16 |

**Para entregar:** la gráfica `R(C_D)`, la sensibilidad en m por 0.01 y la comparación con S-1.

---

## Práctica 3 — El problema inverso

**Objetivo:** recuperar un parámetro desconocido a partir de una trayectoria y entender qué
limita la precisión.

1. Abre la app **Parameter Estimator** y carga
   [`../data/cannon_bullet_3_spesession.mat`](../data/cannon_bullet_3_spesession.mat)
   (`File ▸ Open`). Ejecuta la estimación y anota `coefD`, iteraciones y evaluaciones.
2. Ejecuta `optim/demo_gaussNewton_cannon.m`. Compara el resultado del caso 1 (datos limpios)
   con el de la sesión. ¿Por qué uno da 0.650000 exacto y el otro 0.651205?
3. La sesión se detiene antes del mínimo: dos evaluaciones separadas un 6 % tienen costes casi
   iguales. Con la sensibilidad de la práctica 2 (3.7 m de RMSE por 0.001 de `coefD`), explica
   por qué el optimizador no puede distinguirlas.
4. Añade `v0` como segundo parámetro libre. Interpreta la correlación (≈ 0.985) entre ambos:
   ¿el problema es identificable?
5. Compara el experimento con ruido (`σ ≈ 212 m`) y el limpio. ¿Cuánto crece la incertidumbre de
   `coefD`? ¿Qué residuo queda en el óptimo?
6. Repite la estimación con `lsqnonlin` y compara: iteraciones, valor final y tiempo.

**Comprueba tu resultado**

| Estimación | `coefD` | RMSE |
|---|---|---|
| Óptimo exacto | 0.650000 | 0.00 m |
| Sesión SDO | 0.651205 | 4.41 m |
| Reproducción por script | 0.651611 | 5.90 m |

**Para entregar:** el informe de estimación (máx. 4 páginas) con la convergencia, la tabla y una
discusión de la incertidumbre.

---

## Práctica 4 — Salir del plano: el drift

**Objetivo:** extender el modelo a 3D, validar la extensión y cuantificar el drift.

1. Ejecuta `out = run_cannon_bullet_4()` y `run_cannon_bullet_4(Delta0=15*pi/180, Drift=true)`.
   Describe qué cambia y qué no entre las dos animaciones.
2. Verifica que la extensión es correcta: con `δ0 = 0` deben salir los mismos números que en la
   práctica 2 (8015.22 m, 3607.75 m, 53.20 s). Con `δ0 = 15°`, comprueba que
   `max|y − x·tan 15°|` es del orden de `10⁻¹²` m.
3. Barre `δ0 = 0, 10, 15, 20, 30` grados y llena la tabla con `x`, `y` geométrico, drift y
   `y` total. ¿Qué magnitud no cambia? ¿Por qué?

   ```matlab
   for az = [0 10 15 20 30]
       si = Simulink.SimulationInput('cannon_bullet_4');
       si = si.setVariable('delta0', az*pi/180);
       o = sim(si);                       % sin post-proceso: no abre animaciones
       r = o.xyz.Data;  t = o.xyz.Time;
       drift = 0.65 * t(end)^2 * cos(atan2(r(end,3), r(end,1)));
       fprintf('%2d  x=%8.2f  y=%8.2f  drift=%8.2f\n', az, r(end,1), r(end,2), drift);
   end
   ```

   > **No uses `d` ni `s` como variables de bucle.** Son el calibre y la sección del proyectil
   > en el workspace base: si las sobrescribes, la máscara de `air_resistance` falla y los
   > resultados se van a valores absurdos.

4. Con `K = 0.65` el drift al impacto es 1839.66 m. Ajusta `K` para reproducir los 1406.5 m del
   paper y comenta el valor obtenido frente al `K = 0.65` que publica su Tabla 1.
5. El drift se añade al final, no es una fuerza del modelo. Explica qué consecuencias tiene eso
   (¿cambia el alcance?, ¿cambia la altura?, ¿realimenta el arrastre?).
6. Lee [`drift_estriado_yaw.html`](drift_estriado_yaw.html) y resume en cinco líneas por qué el
   proyectil se desvía: estriado → giro → yaw → fuerza lateral → drift.

**Comprueba tu resultado**

| `δ0` | `x` (m) | `y` geométrico (m) | Drift (m) |
|---:|---:|---:|---:|
| 0° | 8015.22 | 0.00 | 1839.66 |
| 15° | 7742.11 | 2074.49 | 1839.66 |
| 30° | 6941.39 | 4007.61 | 1839.66 |

**Para entregar:** el mini-informe del drift (2 páginas) con la tabla, la comprobación de
planaridad y una valoración crítica del modelo empírico.

---

## Resultados de referencia del repo

| Etapa | Alcance | Altura | Tiempo | Nota |
|---|---:|---:|---:|---|
| #1 vacío | 56141.24 m | 14049.86 m | 107.06 s | `v0 = 741.6` |
| #2 arrastre | 8015.22 m | 3607.75 m | 53.20 s | `C_D = 0.65` |
| #3 estimación | — | — | — | `coefD = 0.6512` |
| #4 `δ0 = 15°` | 7742.11 m | 3607.75 m | 53.20 s | drift 1839.66 m |

Si algún valor no coincide, revisa en este orden: modelo cargado (último `PreLoadFcn` gana),
`StopTime` suficiente, y variable correcta en el workspace.

## Cómo se evalúa

| Parte | Peso | Qué se mira |
|---|---:|---|
| Informes | 50 % | Pregunta clara, cifras, validación y límites |
| Cuaderno | 30 % | Respuestas justificadas, no solo el número |
| Defensa (10 min) | 20 % | Una decisión de modelado defendida con datos |

## Recursos

- Guía del profesor con las soluciones: [`curso_guia_docente.md`](curso_guia_docente.md)
- Papers: [`cannon_bullet_1_paper.pdf`](cannon_bullet_1_paper.pdf),
  [`cannon_bullet_2_paper.pdf`](cannon_bullet_2_paper.pdf),
  [`cannon_bullet_3_paper.pdf`](cannon_bullet_3_paper.pdf),
  [`cannon_bullet_4_paper.pdf`](cannon_bullet_4_paper.pdf)
- Fundamento matemático: [`modelo_3d.md`](modelo_3d.md), [`optimizacion_sdo.md`](optimizacion_sdo.md)
- Referencia original: [`Chand and H.S. Panda.pdf`](Chand%20and%20H.S.%20Panda.pdf)
- Comprobación rápida del entorno: `recorrido_cannon`
