# Contribuir a CannonBullet

Gracias por el interés. Este repositorio es un proyecto docente y de validación: la prioridad
es que **cualquiera pueda reproducir los resultados** con MATLAB R2024a y que cada cambio deje
el modelo, los números y la documentación en el mismo estado.

## Antes de empezar

- Para una errata, un enlace roto o una mejora pequeña, abre directamente un pull request.
- Para cambios de física, de estructura de un modelo, del curso o del sitio, abre antes un
  **issue** con la plantilla correspondiente. Así acordamos el alcance y los valores de
  referencia esperados.
- Los issues etiquetados `good first issue` están pensados para empezar; los `help wanted`
  necesitan más contexto.

## Requisitos

| Pieza | Necesita |
|---|---|
| Modelos #1 y #2 | MATLAB R2024a + Simulink |
| Modelo #3 y su sesión | además Simulink Design Optimization |
| `optim/` y su contraste | además Optimization Toolbox (`lsqnonlin`) |
| Papers y GIF de los README | MATLAB con escritorio (`getframe`, exportación de `.mlx`) |

## Cómo ejecutar el proyecto

Abre MATLAB **en la carpeta raíz del repositorio** (los modelos se cargan por nombre y
`air_resistance.slx` se resuelve por nombre):

```matlab
recorrido_cannon                % comprobación completa: imprime las cuatro etapas
run_cannon_bullet_1             % script, sin paréntesis
run_cannon_bullet_2             % script, sin paréntesis
out = run_cannon_bullet_4();    % función, con opciones name-value
runtests('optim/testGaussNewton.m')
```

Valores de referencia que debe reproducir cualquier cambio:

| Etapa | Alcance | Altura máx. | Tiempo |
|---|---:|---:|---:|
| #1 vacío | 56 141.24 m | 14 049.86 m | 107.06 s |
| #2 arrastre | 8 015.22 m | 3 607.75 m | 53.20 s |
| #4 δ = 0 | 8 015.22 m | 3 607.75 m | 53.20 s |
| #4 δ = 15° | 7 742.11 m | 3 607.75 m | 53.20 s (deriva 1 839.66 m) |

## Reglas del proyecto

Estas no son preferencias de estilo: romperlas invalida los resultados o la sesión de
estimación.

1. **Los `.slx` viven en la raíz.** Las carpetas `cannon_bullet_N/` solo contienen README y
   medios. Mover un modelo rompe `load_system`, los `PreLoadFcn` y las rutas de `data/`.
2. **No cambies la estructura de `cannon_bullet_3.slx`.** Su sesión de SDO está atada a los
   nombres de bloque. Para variar parámetros usa `Simulink.SimulationInput` y `setVariable`.
3. **`d` y `s` son el calibre y el área del proyectil.** No las uses como contador de bucle:
   destruyen el workspace base y arruinan `air_resistance`.
4. **No uses `restoredefaultpath`.** Elimina del path las funciones del entorno de trabajo.
5. **El botón Run de Simulink no ejecuta el post-proceso.** Usa los `run_cannon_bullet_*`.
6. **Cambios de física, con evidencia.** Si una variante debe dar cifras distintas, justifícalo
   en el PR con la comparación antes/después y actualiza el valor de referencia en el README.

## Estilo

### Código MATLAB

- Sigue el estilo del archivo que toques (nombres, comentarios y estructura de `arguments`).
- Los scripts de entrada se documentan con una cabecera `%%` que diga qué simulan y qué dejan
  en el workspace.
- Evita `eval`/`evalin` nuevos; el código existente los usa solo donde no hay alternativa.
- Los modelos se editan en el canvas o con `matlab_model_edit`; no a mano sobre el XML.

### Commits

Mensajes en español, en imperativo y con un cuerpo que permita reconstruir el cambio sin abrir
el diff. Formato usado en el historial:

```
tipo(alcance): resumen corto

- qué cambia, archivo o modelo concreto
- cifras o decisiones que justifican el cambio
```

Tipos: `feat`, `fix`, `docs`, `results`, `data`, `chore`, `refactor`, `test`.
Ejemplos reales: `feat(sdo): modelo #3 y sesion de estimacion de coefD`,
`docs(paper-4): deriva giroscopica como termino y titulo del articulo`.

Un commit debe poder revisarse solo: no mezcles un cambio de física con una reordenación de
documentación.

### Papers y documentación

- Los papers se editan en su `.mlx` y **se reexporta el PDF** en el mismo commit.
- No regeneres el paper #3 desde `docs/.mlxbuild/cb3/`: esa fuente quedaría desfasada respecto
  a la edición manual.
- Si cambias un resultado, actualiza el README del modelo, el README raíz y, si aplica, el
  cuaderno del estudiante.
- Los enlaces deben ser relativos dentro del repo y funcionar en GitHub y en el sitio de Pages.

## Pull requests

1. Haz fork y crea una rama descriptiva: `feat/densidad-variable`, `fix/enlace-roto`, `docs/typo-3`.
2. Ejecuta la comprobación que corresponda y pégala en el PR:
   - `recorrido_cannon` para los modelos,
   - `runtests('optim/testGaussNewton.m')` para `optim/`,
   - reexportación del PDF para los papers.
3. Rellena la plantilla de PR (qué cambia, cómo se verificó, checklist).
4. No incluyas artefactos: `slprj/`, `*.slxc`, `*.asv`, el GIF de 18 MB de `results/`,
   `.agents/`, `opencode.json` ni las tablas CSV de ejemplo. Ya están en `.gitignore`.

## Licencia

El proyecto se publica bajo **Apache 2.0**. Al enviar una contribución aceptas que se distribuya
con esa misma licencia.
