# Un conflicto que hay que entender

Dos personas cambiaron `constantes.py` al mismo tiempo:

- En `codata-2018`, alguien puso los valores exactos de CODATA 2018.
- En `main`, otra persona documento cada constante y agrego `G`.

Une `codata-2018` en `main` con `git merge`. El resultado debe conservar las
dos intenciones: los valores de CODATA 2018, los comentarios de `main` y la
constante `G`.

Empieza con:

```sh
bin/bootcamp start 04
cd work/04-conflicto
```

## Antes de resolver

- Mira el ancestro comun con `git merge-base main codata-2018` y lee el archivo
  en ese commit con `git show BASE:constantes.py`.
- Activa `git config merge.conflictStyle zdiff3` y repite el merge. Ahora el
  conflicto muestra tres versiones: la tuya, la base y la otra.
- Durante el conflicto, `git ls-files --stage` muestra las etapas 1, 2 y 3 de
  `constantes.py`. Lee cada una con `git show :1:constantes.py`.
- Si te equivocas, `git merge --abort` deja todo como estaba.
