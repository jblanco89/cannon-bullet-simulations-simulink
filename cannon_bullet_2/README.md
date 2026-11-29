# cannon_bullet_2 — resistencia del aire

![Trayectoria con resistencia](media/trayectoria.gif)

El segundo paso es el que rompe la simetría del tiro parabólico. A 740 m/s el arrastre
aerodinámico es enorme: la desaceleración inicial ronda los 114 m/s², más de diez veces la
gravedad. El resultado es una trayectoria asimétrica, con una rama descendente mucho más
empinada, y un alcance que cae de 56 km a 8 km.

## Qué modela

- Arrastre cuadrático opuesto a la velocidad: `D = ½·ρ·S·C_D·|v|·v`.
- Proyectil: `m = 16.556 kg`, `d = 0.10482 m`, `S = πd²/4 ≈ 8.63·10⁻³ m²`.
- Aire: `ρ = 1.225 kg/m³`; coeficiente de arrastre `C_D = 0.65`.
- Condiciones iniciales: `v0 = 740 m/s`, `θ0 = π/4`, `y0 = 20 m`.

## Ecuaciones

En forma de rapidez y ángulo de trayectoria —la que usa el subsistema, heredada del
[paper de Chand & Panda](../docs/Chand%20and%20H.S.%20Panda.pdf)— el modelo es

```
dV/dt     = −(½·ρ·S·C_D/m)·V² − g·sin θ
dθ/dt     = −g·cos θ / V
dx/dt     = V·cos θ
dy/dt     = V·sin θ
```

con `k = ½·ρ·S·C_D/m ≈ 2.08·10⁻⁴ m⁻¹`, de modo que la desaceleración es `k·V²`: cuadrática en
la rapidez, de ahí que domine al principio y casi desaparezca al final.

## Cómo está construido

El nivel superior ([`../cannon_bullet_2.slx`](../cannon_bullet_2.slx)) es idéntico al de #1
(relojes, constantes, `Mux`, `Scope`, `XY Graph`, `To Workspace`), más un `Display` con el
tiempo de impacto. Toda la física vive en el subsistema `with air resistance`:

- `Square` + `Sign` + `Product` construyen `V²` con su signo.
- `Constant (½ρS)` → ganancia `coefD` → `Product` añaden el coeficiente aerodinámico.
- `Gain (−1/m)` convierte la fuerza en aceleración y `Subtract` la combina con `−g·sin θ`.
- `Math Function (reciprocal)` y `Cos`,`Sin` generan el término `dθ/dt`.
- Los integradores encadenan velocidad → posición.

## Resultados (verificados)

| Magnitud | Vacío (#1) | Con arrastre (#2) |
|---|---|---|
| Alcance | 56.14 km | **8.02 km** |
| Altura máxima | 14.05 km | **3.61 km** |
| Tiempo de vuelo | 107.06 s | **53.20 s** |

El arrastre recorta el alcance un 86 %: no es una corrección menor, es el fenómeno dominante.

## Para experimentar

1. Barre `C_D` entre 0.3 y 1.0 con `Simulink.SimulationInput` y representa `R` frente a `C_D`.
   ¿Dónde es más sensible el alcance?
2. Compara la trayectoria con y sin arrastre: la rama descendente es casi vertical. ¿Por qué?
3. Comprueba que `dθ/dt` explota si `V → 0` (dispara con `v0` muy pequeño). Esa singularidad es
   la razón por la que #4 se reescribió en forma vectorial.

## Archivos relacionados

- Modelo: [`../cannon_bullet_2.slx`](../cannon_bullet_2.slx)
- Punto de entrada: [`../run_cannon_bullet_2.m`](../run_cannon_bullet_2.m) (script, sin paréntesis)
- Post-proceso: [`../postsim_cannon.m`](../postsim_cannon.m) — guarda `data/cannon_bullet_2.mat`
- Artículo: [`../docs/cannon_bullet_2_paper.mlx`](../docs/cannon_bullet_2_paper.mlx) ·
  [PDF](../docs/cannon_bullet_2_paper.pdf)
- Siguiente paso: [`../cannon_bullet_3/README.md`](../cannon_bullet_3/README.md)
