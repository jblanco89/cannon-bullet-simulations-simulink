# cannon_bullet_4 — balística 3D y drift giroscópico

![Trayectoria 3D con y sin drift](media/trayectoria_3d.gif)

El último paso saca el proyectil del plano. El estado pasa a ser vectorial, el azimut `δ`
entra como condición inicial y aparece el fenómeno que da sentido al modelo: el **drift**, la
desviación lateral que el giro del proyectil provoca fuera del plano de tiro incluso cuando el
tubo apunta exactamente al blanco.

## Qué modela

- Ejes: `x` alcance, `y` desviación lateral, `z` altura.
- Proyectil y aire iguales que en #2 (`m = 16.556 kg`, `C_D = 0.65`, `ρ = 1.225 kg/m³`).
- `z0 = 20 m`, `v0 = 740 m/s`, `θ0 = π/4`, azimut `δ0` (0 por defecto).
- Arrastre `−k·|v|·v` encapsulado en el subsistema por referencia
  [`../air_resistance.slx`](../air_resistance.slx).

## Ecuaciones

```
dv/dt = −k·|v|·v − [0, 0, g]ᵀ ,      dr/dt = v ,      k = C_D·ρ·S/(2m)
```

La forma cartesiana evita la singularidad `1/V` de la formulación angular de #2–#3. El azimut
solo cambia la velocidad inicial:

```
u0 = v0·cos θ0·cos δ0 ,   v0_y = v0·cos θ0·sin δ0 ,   w0 = v0·sin θ0
```

Con `δ0 = 0` el modelo reproduce exactamente el caso 2D.

## El drift

El ánima rayada hace girar al proyectil a decenas de miles de rpm. En vuelo su eje no coincide
con la tangente a la trayectoria (ángulo de *yaw*); al girar, el aire lo golpea de forma
asimétrica y aparece una fuerza lateral pequeña pero sostenida. La ley empírica del paper la
resume en un solo parámetro:

```
D(t) = K·t²·cos α ,     α = atan2(z, x)
```

La forma `t²` es la de una aceleración lateral constante (`d²D/dt² = 2K`). Con `K = 0.65`, la
aceleración lateral ronda `1.3 m/s²`, un 1 % del arrastre inicial (114 m/s²), pero actúa durante
todo el vuelo y desplaza el impacto **1.84 km**. El desarrollo físico —estriado, giro, yaw y yaw
de reposo— está en [`../docs/drift_estriado_yaw.html`](../docs/drift_estriado_yaw.html) y en
[`../docs/modelo_3d.md`](../docs/modelo_3d.md).

## Resultados (verificados)

| `δ0` | Alcance `x` | `y` geométrico | Drift | `y` + drift |
|---:|---:|---:|---:|---:|
| 0° | 8015.22 m | 0.00 m | 1839.66 m | 1839.66 m |
| 15° | 7742.11 m | 2074.49 m | 1839.66 m | 3914.15 m |
| 30° | 6941.39 m | 4007.61 m | 1839.66 m | 5847.27 m |

El drift **no depende del azimut**: su magnitud sale del tiempo de vuelo y de la trayectoria
vertical. Lo que cambia es hacia dónde apunta.

## Cómo ejecutarlo

```matlab
out = run_cannon_bullet_4();                               % sin azimut
out = run_cannon_bullet_4(Delta0=15*pi/180, Drift=true);   % con drift animado
out = run_cannon_bullet_4(Export="gif", Frames=60);        % exporta la animación
```

En el canvas del modelo, el bloque `plot3D` repite la simulación con las variables del
workspace y lanza la animación; el panel `DISPLAY RESULTS` muestra alcance, altura máxima y
desplazamiento por drift.

## Archivos relacionados

- Modelo: [`../cannon_bullet_4.slx`](../cannon_bullet_4.slx) · arrastre:
  [`../air_resistance.slx`](../air_resistance.slx)
- Punto de entrada: [`../run_cannon_bullet_4.m`](../run_cannon_bullet_4.m) · post-proceso:
  [`../postsim_cannon_3d.m`](../postsim_cannon_3d.m) · botón: [`../plot3d_cannon4.m`](../plot3d_cannon4.m)
- Artículo: [`../docs/cannon_bullet_4_paper.mlx`](../docs/cannon_bullet_4_paper.mlx) ·
  [PDF](../docs/cannon_bullet_4_paper.pdf)
