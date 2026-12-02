# Rebase y una historia limpia

La rama `rk4` tiene cuatro commits con mensajes como `wip` y `arregla typo`.
Mientras tanto, `main` avanzo con dos commits.

Deja `rk4` lista para revisar:

- Un solo commit encima de la punta de `main`.
- Mensaje `Agrega el integrador RK4`.
- Los archivos de `rk4` quedan igual que antes.
- `main` no cambia.

Empieza con:

```sh
bin/bootcamp start 05
cd work/05-rebase-limpio
```

## Pistas

- `git rebase -i main` abre la lista de commits. Cambia `pick` por `squash` o
  `fixup`.
- Otra ruta: `git reset --soft main` y un solo `git commit`. Piensa por que
  funciona: ¿que mueve `--soft` y que deja quieto?
- Antes de empezar, anota el hash de `rk4`. Si algo sale mal,
  `git reset --hard ESE_HASH` te devuelve al inicio. El reflog tambien lo
  guarda.
- Si `rk4` ya estuviera en GitHub, despues necesitarias
  `git push --force-with-lease`. ¿Por que `--force-with-lease` y no `--force`?
