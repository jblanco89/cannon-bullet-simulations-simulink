# cannon_bullet_3 — estimación de `C_D` con Simulink Design Optimization

![Convergencia de la estimación](media/sdo_convergence.gif)

El tercer paso cambia de pregunta. Los modelos #1 y #2 son directos: conocidos los parámetros,
¿cuál es la trayectoria? Aquí el `C_D` se trata como **desconocido** y se recupera a partir de
una trayectoria medida, añadiendo ruido a la del modelo #2. Es el mismo problema que resuelve
un ingeniero de balística cuando identifica un proyectil a partir de datos de radar.

## El problema inverso

Se busca el valor de `coefD` que minimiza la suma de cuadrados entre la altura medida `y_med` y
la simulada `y(θ)`:

```
J(θ) = Σᵢ ( y_med(tᵢ) − y(tᵢ; θ) )²,      θ = coefD ∈ [0, 1]
```

Como el modelo es no lineal en `θ`, se resuelve iterando. Con el Jacobiano de sensibilidad
`Sᵢ = ∂y(tᵢ)/∂θ`, el paso de Gauss-Newton es

```
θ_{k+1} = θ_k + (SᵀS)⁻¹ Sᵀ r,      r = y_med − y(θ_k)
```

`S` se calcula por diferencias finitas. El desarrollo completo —Levenberg-Marquardt, cotas,
identificabilidad y el motor de SDO— está en
[`../docs/optimizacion_sdo.md`](../docs/optimizacion_sdo.md), y hay una implementación propia
comentada en [`../optim/`](../optim/gaussNewton.m).

## Cómo ejecutarlo

El modelo es el mismo de #2: no se debe modificar su estructura, porque la sesión de estimación
está atada a las rutas de bloque.

1. Abre la app **Parameter Estimator** y carga
   [`../data/cannon_bullet_3_spesession.mat`](../data/cannon_bullet_3_spesession.mat)
   (`File ▸ Open`). La sesión contiene dos experimentos: uno con datos limpios y otro con ruido.
2. Ejecuta la estimación. La convergencia se puede reproducir también por script con
   [`../results/cannon_bullet_3/sdo_replay_estimation/sdo_replay_estimation.m`](../results/cannon_bullet_3/sdo_replay_estimation/sdo_replay_estimation.m).

## Resultados (verificados)

| Estimación | `coefD` | Error | RMSE |
|---|---|---|---|
| Óptimo exacto de mínimos cuadrados (datos limpios) | 0.650000 | — | 0.00 m |
| Sesión de SDO (6 iteraciones, 165 evaluaciones) | 0.651205 | +0.19 % | 4.41 m |
| Reproducción por script (25 evaluaciones) | 0.651611 | +0.25 % | 5.90 m |

- **Sensibilidad:** cada `0.001` de `coefD` mueve el RMSE unos `3.7 m`. Por eso el optimizador
  se detiene cuando dos evaluaciones con ±6 % de diferencia tienen costes casi idénticos.
- **Experimento con ruido:** `σ ≈ 212 m`; el residuo en el óptimo baja a `211.7 m`, es decir,
  el ajuste ya solo ve el ruido.
- El óptimo exacto `0.65` con residuo nulo confirma que el modelo y los datos son consistentes.

## Para experimentar

1. Repite la estimación con el experimento ruidoso y compara la incertidumbre de `coefD` con la
   del caso limpio.
2. Cambia el paso de diferencias finitas y observa cómo se degrada el Jacobiano.
3. Añade `v0` como segundo parámetro: es identificable, pero está fuertemente correlacionado con
   `coefD` (ver el caso 3 de [`../optim/demo_gaussNewton_cannon.m`](../optim/demo_gaussNewton_cannon.m)).

## Archivos relacionados

- Modelo: [`../cannon_bullet_3.slx`](../cannon_bullet_3.slx)
- Sesión de estimación: [`../data/cannon_bullet_3_spesession.mat`](../data/cannon_bullet_3_spesession.mat)
- Reproducción y figuras: [`../results/cannon_bullet_3/`](../results/cannon_bullet_3/)
- Artículo: [`../docs/cannon_bullet_3_paper.mlx`](../docs/cannon_bullet_3_paper.mlx) ·
  [PDF](../docs/cannon_bullet_3_paper.pdf)
- Siguiente paso: [`../cannon_bullet_4/README.md`](../cannon_bullet_4/README.md)
