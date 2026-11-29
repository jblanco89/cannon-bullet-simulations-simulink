# cannon_bullet_1 — tiro en el vacío

![Trayectoria en el vacío](media/trayectoria.gif)

El punto de partida de la familia: un proyectil de 16.556 kg lanzado a 741.6 m/s con 45° de
elevación desde 20 m de altura, sin más fuerza que la gravedad. Es el problema clásico de tiro
parabólico resuelto con bloques de Simulink y sirve de patrón: si el modelo numérico no
reproduce la solución analítica exacta, nada de lo que venga después es fiable.

## Qué modela

- Movimiento **plano**: `x` es el alcance y `y` la altura (convención de #1–#3).
- Gravedad `g = 9.8 m/s²`, **sin** resistencia del aire.
- Condiciones iniciales: `v0 = 741.60 m/s`, `θ0 = π/4`, `x0 = 0`, `y0 = 20 m`.

Las ecuaciones son las del tiro parabólico:

```
x(t) = x0 + v0·cos(θ0)·t
y(t) = y0 + v0·sin(θ0)·t − ½·g·t²
```

## Cómo está construido

El modelo ([`../cannon_bullet_1.slx`](../cannon_bullet_1.slx)) es deliberadamente simple: un
subsistema `no air resistence` (con la errata histórica en el nombre) y un bloque de
visualización en el nivel superior.

| Bloque | Papel |
|---|---|
| `Initial Velocity`, `Shooting angle` | Constantes `v0` y `θ0` |
| `Cos,Sin` + `Product,Product1` | Componentes `v0·cos θ0` y `v0·sin θ0` |
| `g acc` (−9.8) + `Subtract` | Aceleración vertical neta |
| `x_dot`, `y_dot` | Integradores de la velocidad |
| `Less Than` + `Stop Simulation` | Detiene la simulación cuando `y < 0` |
| `Mux`, `Scope`, `XY Graph`, `To Workspace` | Visualización y registro en `out.xy` |

## Resultados (verificados)

| Magnitud | Valor |
|---|---|
| Alcance `R` | 56.14 km |
| Altura máxima `Hmax` | 14.05 km |
| Tiempo de vuelo `T` | 107.06 s |
| Muestras registradas | 5354 |

El impacto se detecta con un paso de retardo (el último `y` vale −1.8 m): es el precio de
detener la simulación con un bloque `Stop`, no un error de integración.

## Para experimentar

1. Calcula `R` a mano con la fórmula analítica y compáralo con los 56.14 km del modelo.
2. Repite el disparo con 30° y 60° de elevación. ¿Se mantiene la igualdad de alcances cuando
   la altura inicial no es cero?
3. Desactiva `Stop Simulation` y observa cómo la trayectoria sigue por debajo del suelo: es el
   recordatorio de que el modelo no incluye rebote.

## Archivos relacionados

- Modelo: [`../cannon_bullet_1.slx`](../cannon_bullet_1.slx)
- Punto de entrada: [`../run_cannon_bullet_1.m`](../run_cannon_bullet_1.m)
- Post-proceso compartido: [`../postsim_cannon.m`](../postsim_cannon.m)
- Artículo: [`../docs/cannon_bullet_1_paper.mlx`](../docs/cannon_bullet_1_paper.mlx) ·
  [PDF](../docs/cannon_bullet_1_paper.pdf)
- Siguiente paso: [`../cannon_bullet_2/README.md`](../cannon_bullet_2/README.md)
