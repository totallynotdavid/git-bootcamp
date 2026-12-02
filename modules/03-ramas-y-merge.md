# 3. Ramas y merge

En el modulo 2 viste que una rama es un archivo con un hash. Este modulo usa
ese hecho para explicar switch, merge, rebase y push.

## Una rama es un puntero

```sh
git switch -c ajuste
cat .git/refs/heads/ajuste
git commit --allow-empty -m "Prueba"
cat .git/refs/heads/ajuste      # cambio
cat .git/refs/heads/main        # no cambio
```

`git commit` mueve solo la rama a la que apunta `HEAD`. Si alguna ref no esta
en `refs/heads/`, busca en `.git/packed-refs`: git junta ahi las refs viejas.

## HEAD separado

```sh
git switch --detach HEAD~2
cat .git/HEAD                   # un hash, no "ref: ..."
```

Puedes mirar y hacer commits. Antes de volver a una rama, crea una para lo que
quieras conservar: `git switch -c nombre`. Si te olvidas, el modulo 4 explica
como recuperarlo.

## Fast-forward y merge de verdad

Si `main` no avanzo desde que creaste tu rama, `git merge ajuste` solo mueve
el puntero de `main`. Eso es un fast-forward y no crea commit.

Si las dos ramas avanzaron, git busca el ancestro comun y combina los cambios
de cada lado desde ahi:

```sh
git merge-base main ajuste
git log --oneline --graph main ajuste
```

El resultado es un commit con dos lineas `parent`. Miralo con
`git cat-file -p HEAD`.

Dos opciones eligen el caso a la fuerza. `git merge --ff-only` falla si no es
fast-forward, asi sabes que no se creara un merge. `git merge --no-ff` crea el
commit de merge aunque bastara mover el puntero, y deja en la historia que esos
commits llegaron juntos.

`git merge-base` esta en `builtin/merge-base.c:147`. La busqueda real de
ancestros comunes vive en `commit-reach.c`. Busca `paint_down_to_common`:
pinta los commits alcanzables desde cada lado y se detiene donde los colores se
juntan.

## Conflictos

Hay conflicto cuando los dos lados cambian las mismas lineas. Con
`merge.conflictStyle=zdiff3`, git te muestra tres versiones:

```
<<<<<<< HEAD
dt = 1e-3  # s, paso del integrador
||||||| base
dt = 1e-2
=======
dt = 5e-3
>>>>>>> paso-adaptativo
```

La seccion del medio es el ancestro comun. Con ella sabes que cambio cada
lado, y no solo como quedo. Resuelve asi:

1. Edita el archivo hasta que diga lo correcto. Borra los marcadores.
2. Ejecuta el codigo o las pruebas.
3. `git add archivo` y `git commit`.

Si te pierdes, `git merge --abort` vuelve al estado anterior al merge.

`rerere.enabled=true` hace que git recuerde como resolviste un conflicto. Si
el mismo conflicto vuelve, por ejemplo al repetir un rebase, git aplica tu
resolucion.

## Rebase

`git rebase main` toma tus commits que no estan en `main` y los vuelve a
aplicar encima de la punta de `main`. Cada commit nuevo tiene otro padre, asi
que tiene otro hash. Los viejos siguen en `.git/objects` hasta que el
recolector de basura los borre.

```
antes:   A---B---C main          despues:  A---B---C main
              \                                     \
               D---E ajuste                          D'---E' ajuste
```

Usa rebase para ordenar tu rama antes del pull request. Con
`git rebase -i main` puedes juntar commits (`squash` o `fixup`), cambiarles el
mensaje o reordenarlos.

La regla: no reescribas commits que otros ya tienen. Si tu rama es solo tuya,
reescribela cuanto quieras.

## Push despues de un rebase

Despues de un rebase, tu rama local y la remota divergen. Un `git push` normal
falla. Usa:

```sh
git push --force-with-lease
```

`--force` pisa la rama remota sin mirar. `--force-with-lease` solo la pisa si
sigue donde la viste en tu ultimo fetch. Si un colega subio algo mientras
tanto, el push falla y no pierdes su trabajo.

Queda un hueco. Muchos editores hacen `git fetch` solos en segundo plano. Ese
fetch actualiza `origin/ajuste` sin que veas el commit nuevo, y el lease pasa.
`push.useForceIfIncludes=true`, del modulo 0, agrega `--force-if-includes`: el
push solo procede si la punta remota se alcanza desde alguna entrada del
reflog de tu rama, es decir, si alguna vez la integraste. Esta en `remote.c:2596`,
`is_reachable_in_reflog`.

## Merge o rebase

Los dos sirven. Este curso usa `pull.rebase=true`: al traer cambios de la
rama remota, tus commits locales se ponen encima y la historia queda lineal.
Para integrar una rama terminada en `main`, el pull request decide. Lo que
importa es que el equipo use una sola convencion.

## Retos

- 04: un conflicto entre dos versiones de constantes fisicas.
- 05: limpia una rama con commits "wip" y ponla encima de `main`.
