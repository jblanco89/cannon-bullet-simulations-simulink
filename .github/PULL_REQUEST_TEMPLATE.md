## Qué cambia

<!-- Una frase. Si cierra un issue, enlázalo: Closes #12 -->

## Tipo de cambio

- [ ] `fix`: corrige un error sin cambiar los resultados de referencia
- [ ] `feat`: añade una etapa, una variante o una herramienta
- [ ] `docs`: papers, README, guías o sitio
- [ ] `results` / `data`: regenera cifras o corridas canónicas
- [ ] `chore` / `refactor`: sin cambio funcional

## Cómo se ha verificado

<!-- Pega la salida o resume: recorrido_cannon, runtests, reexportación del PDF... -->

```
recorrido_cannon
# etapa 1: 56141.24 / 14049.86 / 107.06
# ...
```

- [ ] `recorrido_cannon` reproduce las cuatro etapas de referencia
- [ ] `runtests('optim/testGaussNewton.m')` pasa 5/5 (si toca `optim/`)
- [ ] El `.mlx` y su `.pdf` están sincronizados (si toca papers)

## Checklist

- [ ] No he movido los `.slx` fuera de la raíz
- [ ] No he modificado la estructura de `cannon_bullet_3.slx`
- [ ] No he usado `d` ni `s` como variables de bucle
- [ ] No he añadido `slprj/`, `*.slxc`, `*.asv`, el GIF de 18 MB ni los CSV de ejemplo
- [ ] He actualizado la documentación y los valores de referencia afectados
