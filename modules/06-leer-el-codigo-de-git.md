# 6. Leer el codigo de git

Cuando la documentacion no alcanza, el codigo responde. Git esta escrito en C,
tiene buenos nombres y comentarios largos. No necesitas entenderlo todo:
necesitas encontrar la funcion que responde tu pregunta.

Usa tu clon de la preparacion:

```sh
cd ~/git-fuente
git log -1 --format='%h %s'      # 67ad421 Git 2.53
```

## De un comando a su funcion

Cada comando de git es una funcion `cmd_NOMBRE` en `builtin/`:

```sh
ls builtin/ | head
git grep -n '^int cmd_reset' builtin/
```

```
builtin/reset.c:336:int cmd_reset(int argc,
```

La tabla que une el nombre con la funcion esta en `git.c:529`:

```c
static struct cmd_struct commands[] = {
	...
	{ "hash-object", cmd_hash_object },
	...
	{ "reset", cmd_reset, RUN_SETUP },
```

`RUN_SETUP` significa que el comando necesita un repositorio. Por eso
`git reset` falla fuera de uno y `git hash-object` no.

## Mira lo que git ejecuta

```sh
GIT_TRACE=1 git version
```

```
21:07:34.330052 git.c:502               trace: built-in: git version
```

La traza dice el archivo y la linea. Prueba con `git pull`: veras que llama a
`git fetch` y despues a `git rebase` o `git merge`.

Otras variables utiles:

| Variable | Que muestra |
| --- | --- |
| `GIT_TRACE=1` | comandos y procesos que lanza git |
| `GIT_TRACE_PACKET=1` | lo que git dice al servidor en un fetch o push |
| `GIT_TRACE_PERFORMANCE=1` | cuanto tarda cada paso |
| `GIT_TRACE_SETUP=1` | como encontro el repositorio y el directorio de trabajo |

## Buscar en el codigo

`git grep` busca en los archivos que git sigue y es rapido:

```sh
git grep -n 'confused by unstable object source data'
git grep -n 'Unstaged changes after reset'
```

Empieza por un mensaje que viste en la terminal. El mensaje te lleva a la
funcion, y la funcion a las que llama.

Para saber cuando y por que cambio una linea:

```sh
git log -L '/^int format_object_header/,+12:object-file.c' --oneline
git blame -L 52,56 builtin/reset.c
```

Esto solo funciona en un clon completo. Con `--depth 1` tienes un unico
commit. Si te interesa la historia, ejecuta `git fetch --unshallow` y espera
unos minutos.

## Mapa de archivos

| Archivo | Que contiene |
| --- | --- |
| `git.c` | punto de entrada y tabla de comandos |
| `builtin/*.c` | un archivo por comando |
| `object-file.c` | leer y escribir objetos sueltos |
| `commit.c` | crear y leer commits |
| `refs/files-backend.c` | ramas como archivos y el reflog |
| `commit-reach.c` | ancestros comunes y alcanzabilidad |
| `bisect.c` | eleccion del punto medio en bisect |
| `Documentation/` | las paginas de `git help`, en AsciiDoc |
| `t/` | miles de pruebas en shell, una buena fuente de ejemplos |

## Las pruebas como documentacion

Si no sabes como se comporta un comando en un caso raro, busca una prueba:

```sh
ls t/ | grep reset
git grep -n 'reset --soft' t/t7102-reset.sh | head
```

Cada prueba crea un repositorio, ejecuta comandos y compara el resultado. Es
el mismo formato que los retos de este curso.

## Compilar git

No hace falta para el curso, pero es la forma de probar una hipotesis:

```sh
sudo apt install make gcc libssl-dev libcurl4-openssl-dev zlib1g-dev gettext
make -j"$(nproc)"
./git version
```

Agrega un `fprintf(stderr, ...)` en una funcion, compila y ejecuta. Asi ves el
camino real del codigo.

## Reto

- 08: responde cuatro preguntas leyendo el codigo de v2.53.0. El revisor no
  guarda las respuestas en texto plano.
