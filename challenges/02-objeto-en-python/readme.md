# Un objeto de git escrito en Python

Completa `blob.py` para que guarde un archivo como objeto de git sin llamar a
git. El revisor ejecuta tu script con un `PATH` donde solo existe Python.

```sh
python blob.py datos.csv
```

debe imprimir el mismo hash que `git hash-object datos.csv` y dejar el objeto
en `.git/objects`, donde `git cat-file -p HASH` pueda leerlo.

Empieza con:

```sh
bin/bootcamp start 02
cd work/02-objeto-en-python
```

## Lo que necesitas saber

Un blob se guarda asi:

1. Arma `b"blob " + tamano_en_bytes + b"\0" + contenido`.
2. El hash es el SHA-1 de esos bytes, en hexadecimal.
3. El archivo es esos mismos bytes comprimidos con zlib.
4. La ruta es `.git/objects/` + los 2 primeros caracteres del hash + `/` + los
   38 restantes.

Comprueba cada paso al reves: abre un objeto que git ya escribio, descomprimelo
con `zlib.decompress` y mira sus bytes.

En el codigo de git, `format_object_header` en `object-file.c` arma el
encabezado y `write_loose_object` en el mismo archivo lo comprime y lo escribe.
