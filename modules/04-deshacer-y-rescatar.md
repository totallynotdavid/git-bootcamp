# 4. Deshacer y rescatar

Casi nada se pierde en git. Un commit sigue en `.git/objects` aunque ninguna
rama lo apunte, y el reflog recuerda donde estuvo cada rama. Este modulo
ensena a deshacer sin miedo y a rescatar lo que creias perdido.

## Que quieres deshacer

| Situacion | Comando |
| --- | --- |
| cambios en un archivo que no agregaste | `git restore archivo` |
| agregaste un archivo al indice por error | `git restore --staged archivo` |
| el ultimo commit tiene un error y no lo subiste | `git commit --amend` |
| quieres volver la rama a un commit anterior | `git reset` |
| un commit ya publicado introdujo un error | `git revert COMMIT` |
| guardar cambios a medias para cambiar de rama | `git stash` |
| traer un commit de otra rama | `git cherry-pick COMMIT` |

## Los modos de reset

`git reset COMMIT` mueve la rama actual a `COMMIT`. El modo decide que pasa
con el indice y el directorio de trabajo:

| Modo | Rama | Indice | Trabajo |
| --- | --- | --- | --- |
| `--soft` | se mueve | igual | igual |
| `--mixed` | se mueve | igual a `COMMIT` | igual |
| `--hard` | se mueve | igual a `COMMIT` | igual a `COMMIT` |

`--hard` es el unico que borra trabajo sin commit. Ese trabajo no esta en
ningun objeto, asi que el reflog no lo puede rescatar.

La tabla sale del codigo. Abre `builtin/reset.c`:

- Linea 52: `enum reset_type { MIXED, SOFT, HARD, MERGE, KEEP, NONE };`
- Linea 458: si no diste modo, `reset_type = MIXED`. Ese es el modo por
  defecto.
- Lineas 479 a 481: el comentario dice que `--soft` no toca el indice ni el
  directorio de trabajo. La linea 485, `if (reset_type != SOFT)`, salta todo
  el bloque que reescribe el indice.
- Linea 531: `reset_refs` mueve la rama y guarda la posicion anterior en
  `ORIG_HEAD`.

Por eso `git reset --soft HEAD~3` seguido de `git commit` junta tres commits
en uno: la rama retrocede y el indice conserva el resultado final.

## ORIG_HEAD

Antes de un reset, un merge o un rebase, git guarda la punta anterior en
`.git/ORIG_HEAD`. Si el resultado no te gusta:

```sh
git reset --hard ORIG_HEAD
```

## El reflog

Cada vez que `HEAD` o una rama se mueve, git escribe una linea en
`.git/logs/`:

```sh
cat .git/logs/HEAD
git reflog
git log -g --oneline HEAD
```

`HEAD@{2}` significa "donde estaba HEAD hace dos movimientos". `main@{1}` es
la posicion anterior de `main`. Sirven en cualquier comando que reciba un
commit.

La funcion que escribe cada linea es `files_log_ref_write`, en
`refs/files-backend.c:1940`.

Dos detalles que importan en un rescate:

- `git branch -D` borra la rama y tambien su reflog. Lo que queda es el
  reflog de `HEAD`, que recuerda cada commit que tuviste en la mano.
- El reflog no es eterno. `git gc` borra las entradas de mas de 90 dias, o de
  mas de 30 si el commit ya no es alcanzable desde ninguna rama
  (`gc.reflogExpire` y `gc.reflogExpireUnreachable`).

## fsck

Si el commit nunca paso por `HEAD`, por ejemplo un stash que borraste,
el reflog no lo tiene. `git fsck` recorre todos los objetos y lista los que
nadie apunta:

```sh
git fsck --lost-found
```

Los commits colgantes quedan en `.git/lost-found/commit/`. Miralos con
`git show`.

## revert en lugar de reset

`git reset` reescribe historia. Si la rama ya esta en GitHub y otros la
usan, crea un commit nuevo que deshaga el anterior:

```sh
git revert a1b2c3d
```

La historia queda completa: el error y su correccion.

## stash

```sh
git stash push -m "a medias: ajuste del fondo"
git switch main
# ... arreglas otra cosa ...
git switch -
git stash pop
```

Un stash es un commit con dos o tres padres guardado en `refs/stash`.
Compruebalo con `git cat-file -p stash@{0}`.

## bisect

Una prueba que pasaba ahora falla y hay 40 commits en medio. `git bisect`
hace una busqueda binaria: con 40 commits necesitas unas 6 pruebas.

```sh
git bisect start MALO BUENO
git bisect run python simula.py
git bisect reset
```

`bisect run` interpreta el codigo de salida del script: 0 es bueno, 125
significa "no se puede probar este commit" y cualquier otro valor de 1 a 127
es malo. Un valor de 128 o mas detiene la busqueda. Lo ves en
`builtin/bisect.c`, cerca de la linea 1261. La eleccion del
punto medio esta en `bisect.c:281`, `do_find_bisection`. Con historia que
tiene merges no basta partir una lista en dos: la funcion cuenta cuantos
commits alcanza cada candidato y elige el que mas se acerca a la mitad.

## Retos

- 03: alguien borro una rama con el trabajo de una semana y retrocedio
  `main`. Recupera las dos cosas.
- 06: busca con `git bisect` el commit que rompio una simulacion.
