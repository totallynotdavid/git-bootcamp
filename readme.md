# git-bootcamp

Un curso de git para fisicos que ya programan. Empieza por lo que hay dentro
de `.git`, lee el codigo fuente de git cuando la documentacion no alcanza y se
practica con retos que un script revisa.

## Como empezar

Necesitas git 2.30 o mayor, Python 3.9 o mayor y bash. En Windows usa WSL.
Instala el comando de los retos con
[uv](https://docs.astral.sh/uv/getting-started/installation/):

```sh
uv tool install git+https://github.com/totallynotdavid/git-bootcamp
```

Crea un reto en cualquier carpeta:

```sh
bootcamp list
bootcamp start 01
cd 01-commit-a-mano
```

`start` muestra el enunciado y `bootcamp show` lo muestra otra vez. Dentro de
la carpeta del reto:

```sh
bootcamp check
```

`bootcamp reset` borra tu intento y crea el reto de nuevo. Para actualizar los
retos, `uv tool upgrade git-bootcamp`.

## Modulos

| Modulo | Tema |
| --- | --- |
| [0. Preparacion](modules/00-preparacion.md) | instalacion, identidad, configuracion del curso |
| [1. El dia a dia](modules/01-el-dia-a-dia.md) | trabajo, indice y repositorio; commits; GitHub |
| [2. Git por dentro](modules/02-por-dentro.md) | blobs, arboles, commits y refs, byte por byte |
| [3. Ramas y merge](modules/03-ramas-y-merge.md) | punteros, merge, conflictos, rebase, push |
| [4. Deshacer y rescatar](modules/04-deshacer-y-rescatar.md) | reset, reflog, fsck, revert, stash, bisect |
| [5. Git en un grupo de fisica](modules/05-flujo-de-fisica.md) | datos grandes, notebooks, tags para articulos |
| [6. Leer el codigo de git](modules/06-leer-el-codigo-de-git.md) | de un comando a su funcion en C |

## Retos

| Reto | Que practicas |
| --- | --- |
| 01-commit-a-mano | un commit solo con comandos de plomeria |
| 02-objeto-en-python | `git hash-object -w` escrito en Python |
| 03-rescate-con-reflog | recuperar una rama borrada y un reset de mas |
| 04-conflicto | resolver un conflicto entendiendo los dos lados |
| 05-rebase-limpio | convertir cuatro commits "wip" en uno |
| 06-bisect | encontrar el commit que rompio una simulacion |
| 07-datos-grandes | sacar datos y binarios de toda la historia |
| 08-leer-el-codigo | responder preguntas leyendo el codigo de git |

Cada reto crea un repositorio nuevo en la carpeta donde ejecutas
`bootcamp start`. Puedes romperlo y empezar de nuevo cuantas veces quieras.
Los enunciados estan en
[src/git_bootcamp/challenges/](src/git_bootcamp/challenges/).

## Para instructores

El horario esta en [docs/schedule.md](docs/schedule.md). Como escribir un reto
y como probarlo esta en [contributing.md](contributing.md).

## Fuentes

- El curso de git para nuevos ingenieros de MIXI (2025):
  [diapositivas](https://speakerdeck.com/mixi_engineers/2025_new_grad_training_git_basic),
  [repositorio](https://github.com/mixigroup/2025BeginnerTrainingGit) y
  [video](https://www.youtube.com/watch?v=DTY3RBkXQBA). De ahi viene la idea
  de abrir `.git` y desempaquetar los objetos.
- [LiveOverflow](https://www.youtube.com/watch?v=wVknDjTgQoo): no tenerle miedo
  al codigo fuente y responder preguntas leyendolo.
- El codigo de [git v2.53.0](https://github.com/git/git/tree/v2.53.0). Las
  referencias a archivos y lineas de los modulos son de esa version.
