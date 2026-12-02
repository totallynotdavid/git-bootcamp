# Notas para instructores

`solutions/NN.sh` resuelve el reto NN. `test/run.sh` las ejecuta en cada
cambio: crea el reto, comprueba que el revisor falla, aplica la solucion y
comprueba que pasa. Si cambias un reto, ejecuta `mise run check`.

Las soluciones son publicas, como todo el repositorio. El curso confia en que
el participante quiere aprender. El reto 08 guarda sus respuestas como hashes
en `check.sh` para que leer el revisor no sea mas facil que leer el codigo de
git, pero `solutions/08.sh` las tiene en texto plano.

## Como se escribe un reto

- `setup.sh DIR` crea el repositorio. Usa `isolate_git` y `commit` de
  `challenges/lib.sh`: fijan identidad, fecha y configuracion, asi que dos
  ejecuciones dan los mismos hashes.
- `check.sh` corre dentro del repositorio del participante. Llama `pass` o
  `fail` por cada condicion y termina con `verdict`.
- `readme.md` dice el objetivo, como empezar y pistas. La primera linea es el
  titulo que muestra `bin/bootcamp list`.
- Comprueba el estado final del repositorio. No compruebes los comandos que
  uso el participante, salvo cuando el reto prohibe uno, como el 01.
