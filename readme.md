# git-bootcamp

Un curso de git para fisicos que ya programan. Empieza por lo que hay dentro
de `.git`, lee el codigo fuente de git cuando la documentacion no alcanza y se
practica con retos que un script revisa.

## Como empezar

Necesitas git 2.30 o mayor, Python 3 y bash. En Windows usa WSL.

```sh
git clone https://github.com/totallynotdavid/git-bootcamp
cd git-bootcamp
bin/bootcamp list
bin/bootcamp start 01
```

Lee `challenges/01-commit-a-mano/readme.md` y resuelve el reto dentro de
`work/01-commit-a-mano`. Despues, desde la raiz del bootcamp:

```sh
bin/bootcamp check 01
```

`bin/bootcamp reset 01` borra tu intento y crea el reto de nuevo.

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

Cada reto crea un repositorio nuevo en `work/`. Puedes romperlo y empezar de
nuevo cuantas veces quieras.

## Para instructores

El horario esta en [docs/schedule.md](docs/schedule.md). Las soluciones y las
notas para dictar el curso estan en [instructor/](instructor/readme.md). Las
decisiones del diseno, en ingles, estan en
[docs/course-design.md](docs/course-design.md).

`mise run check` ejecuta shellcheck, shfmt y la prueba que resuelve cada reto
con su solucion.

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

[docs/comparison.md](docs/comparison.md) compara el curso con estas fuentes,
en ingles.
