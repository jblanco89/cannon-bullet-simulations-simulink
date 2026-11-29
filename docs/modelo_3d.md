# Modelo 3D del proyectil (cannon_bullet_4)

Documento de referencia del modelo tridimensional implementado en `cannon_bullet_4.slx`.
Complementa el analisis del paper de Chand & Panda (`docs/Chand and H.S. Panda.pdf`).

## 1. Convencion de ejes (confirmada)

| Eje | Significado | Unidad |
|-----|-------------|--------|
| `x` | alcance (direccion de tiro) | m |
| `y` | desviacion lateral | m |
| `z` | altura (vertical, positiva hacia arriba) | m |
| `delta` | azimut, medido en el plano horizontal `x-y` respecto del eje `x` | rad |
| `theta` | angulo de elevacion respecto del plano horizontal | rad |

Condiciones iniciales:

```
x0 = 0,  y0 = 0,  z0 = y0_antiguo = 20 m
u0 = V0*cos(theta0)*cos(delta0)
v0 = V0*sin(theta0)
w0 = V0*cos(theta0)*sin(delta0)
```

`delta0 = 0` deja la trayectoria en el plano vertical `x-z` (caso 2D clasico).

## 2. Por que hace falta extender el paper

El paper de Chand & Panda plantea un modelo punto-masa **plano** (3 GDL):

```
dV/dt     = -(D/m) - g*sin(theta)
dtheta/dt = -g*cos(theta)/V
dx/dt     = V*cos(theta)
dy/dt     = V*sin(theta)
D         = 0.5*rho*S*V^2*C_D
```

No hay ecuacion para una tercera componente; el unico termino fuera de plano es el drift
empirico `D_ft = K*t^2*cos(alpha)`, que se anade como desviacion, no como fuerza.

## 3. Ecuaciones del modelo 3D (formulacion vectorial)

Estado: posicion `r = [x; y; z]` y velocidad `v = [u; v; w]`.

```
k = C_D*rho*S/(2*m),      S = pi*d^2/4

dv/dt = -k*|v|*v - [0; 0; g]        (arrastre opuesto a la velocidad + gravedad)
dr/dt = v
```

Ventajas frente a la formulacion angular (`V`, `theta`, `delta`):

- no divide por `V` (sin singularidad cuando la velocidad tiende a 0);
- el arrastre queda alineado con el vector velocidad de forma natural;
- se implementa con senales vectoriales (integradores y operaciones vectoriales);
- con `delta0 = 0` coincide exactamente con el modelo 2D de `cannon_bullet_2/3`.

Equivalencia con el paper: `k*|v|*v` proyectado sobre la tangente reproduce
`-(D/m)` y `-g*sin(theta)`.

## 4. Drift empirico del paper

Se conserva como comparacion opcional, calculado en post-proceso (no modifica la dinamica):

```
alpha(t) = atan2(z(t), x(t))          % angulo de mira (elevacion de la posicion)
y_drift(t) = K * t^2 * cos(alpha(t))
```

Con `K = 0.65` (valor de la tabla del paper) y `t` en segundos. Se puede activar o desactivar
por ejecucion para comparar:

- **solo `delta`**: desviacion puramente geometrica (`y/x = tan(delta0)`);
- **`delta` + drift**: desviacion lateral adicional segun el modelo empirico del paper.

## 5. Implementacion en Simulink

- `air_resistance.slx`: subsistema por referencia enmascarado (`cd`, `rho`, `d`, `m`), entrada
  `v` (3x1), salida `-k*|v|*v` (3x1). Interior: `Dot Product` + `Sqrt` + `Product` + `Gain`.
- `cannon_bullet_4.slx`:
  - integradores vectoriales para `v` y `r` (condiciones iniciales vectoriales);
  - `Constant [0;0;-g]` para gravedad y `Sum` para la aceleracion total;
  - `Selector` (componente 3) + `Compare To Constant (z < 0)` + `Stop Simulation`;
  - `To Workspace` con la variable `xyz` (timeseries Nx3);
  - solver `ode4`, paso fijo `0.02 s`, `StopTime = 150 s`.
- `run_cannon_bullet_4.m`: ejecuta la simulacion y el post-proceso 3D.
- `postsim_cannon_3d.m`: metricas, animacion 3D y exportacion PNG/GIF/MP4.

## 6. Criterios de validacion

1. `delta0 = 0` -> mismos resultados que el modelo 2D: alcance ~8015.22 m,
   altura maxima ~3607.75 m, tiempo de vuelo ~53.20 s.
2. Sin rozamiento y `delta0 != 0` -> `y(t)/x(t) = tan(delta0)` en toda la trayectoria.
3. Con rozamiento (arrastre alineado con la velocidad) -> se mantiene `y/x = tan(delta0)`.
4. `|v| = 0` no produce NaN/Inf (ventaja de la formulacion vectorial).

## 7. Material didactico

`docs/drift_estriado_yaw.html` es un documento interactivo (HTML autocontenido, sin
dependencias) que explica con vectores el efecto del estriado y del yaw sobre el drift:
seccion del anima con sentido de giro, diagrama de fuerzas, vista superior, vista lateral,
vista 3D y comparacion con el modelo empirico del paper.
