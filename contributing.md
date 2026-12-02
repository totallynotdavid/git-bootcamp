# Contribuir

## Como esta armado

- `modules/` tiene la teoria, un archivo por modulo.
- `src/git_bootcamp/challenges/NN-nombre/` tiene cada reto. El paquete de
  Python los instala junto con el comando `bootcamp`.
- `src/git_bootcamp/cli.py` es el comando. Solo usa la biblioteca estandar de
  Python 3.9.

## Como se escribe un reto

- `setup.sh DIR` crea el repositorio en `DIR`. Usa `isolate_git` y `commit` de
  `challenges/lib.sh`: fijan identidad, fecha y configuracion, asi que dos
  ejecuciones dan los mismos hashes.
- `check.sh` corre dentro de la carpeta del participante. Llama `pass` o
  `fail` por cada condicion y termina con `verdict`.
- `readme.md` dice el objetivo, como empezar y pistas. La primera linea es el
  titulo que muestra `bootcamp list`.
- Comprueba el estado final del repositorio. No compruebes los comandos que
  uso el participante, salvo cuando el reto prohibe uno, como el 01.
- Si el revisor guarda respuestas, guardalas como hashes, como el reto 08.
  Leer el revisor no debe ser mas facil que resolver el reto.

## Pruebas

```sh
mise run check
```

Ejecuta shellcheck, shfmt y `test/run.sh`. La prueba crea cada reto con el
comando instalado, comprueba que el revisor falla antes de resolverlo y que
`setup.sh` da los mismos hashes dos veces.

Las soluciones no estan en este repositorio. Quien las tiene ejecuta
`BOOTCAMP_SOLUTIONS=DIR mise run test`, con un archivo `NN.sh` por reto en
`DIR`, y la prueba tambien comprueba que el revisor pasa despues de cada
solucion.
