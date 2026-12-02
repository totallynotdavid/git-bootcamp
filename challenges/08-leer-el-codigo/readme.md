# Leer el codigo de git

Las respuestas no estan en la documentacion. Estan en el codigo fuente de git.
Clona la version que usamos en el curso:

```sh
git clone --depth 1 --branch v2.53.0 https://github.com/git/git ~/git-fuente
```

Despues crea el reto y completa `respuestas.txt`:

```sh
bin/bootcamp start 08
cd work/08-leer-el-codigo
```

## Como buscar

- `git grep -n format_object_header` dentro del clon encuentra cada uso.
- Cada comando vive en `builtin/NOMBRE.c` y empieza en `cmd_NOMBRE`. Por
  ejemplo, `git reset` empieza en `cmd_reset` de `builtin/reset.c`.
- No necesitas entender todo el archivo. Busca la variable que te interesa y
  sigue de donde sale su valor.
- Confirma lo que leas con un experimento. La respuesta 1 tambien sale de
  `git hash-object -t tree /dev/null`.
- La variable de la pregunta 2 no se define en `object-file.c`. Usa
  `git grep -n 'zlib_compression_level ='` para encontrar donde nace. Despues
  mira los dos primeros bytes de un objeto suelto con `xxd`: zlib los escribe
  segun el nivel de compresion.
- Para la pregunta 4, firma un commit con `git commit -S` y miralo con
  `git cat-file -p HEAD`.

Revisa tus respuestas:

```sh
bin/bootcamp check 08
```
