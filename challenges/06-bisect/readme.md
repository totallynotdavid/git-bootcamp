# Bisect: que commit rompio la simulacion

`simula.py` integra un oscilador armonico y sale con error cuando la energia
deriva mas de 1e-3. En la punta de `main` falla. En el primer commit
funcionaba. Hay 40 commits y todos cambian `simula.py`.

Encuentra el primer commit malo y escribe su hash en `respuesta.txt`.

Empieza con:

```sh
bin/bootcamp start 06
cd work/06-bisect
python simula.py
```

## Pistas

- `git bisect start`, luego `git bisect bad` y `git bisect good HASH`.
- `git bisect run python simula.py` hace la busqueda solo, porque el script ya
  sale con 0 cuando todo esta bien y con 1 cuando falla.
- Cuenta cuantos pasos necesito git para 40 commits. Compara con log2(40).
- Termina siempre con `git bisect reset`.
- En el codigo de git, `find_bisection` en `bisect.c` elige el commit que parte
  el rango en dos mitades.
