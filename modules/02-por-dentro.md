# 2. Git por dentro

Cuando git falla, lo comun es copiar el mensaje en un buscador y pegar el
primer comando que aparece. A veces funciona. Otras veces el caso era distinto
y el comando borra trabajo. Si sabes que guarda git, puedes juzgar una
solucion antes de ejecutarla.

Git es una base de datos de objetos con nombres que son hashes. Cuando
entiendas los cuatro tipos de objeto, los comandos dejan de ser magia. En este
modulo abrimos `.git` y leemos lo que hay, byte por byte.

## Abre la carpeta .git

```sh
git init demo && cd demo
ls .git
```

Los nombres importantes son `HEAD`, `objects/`, `refs/` e `index`. Todo lo
demas es configuracion, hooks y registros.

## Un blob

```sh
printf 'hola mundo\n' > hola.txt
git add hola.txt
find .git/objects -type f
```

```
.git/objects/24/db42bb7b999597a72801da70efd5876059bc0b
```

`git add` ya escribio un objeto. Todavia no hay commit. Preguntale a git que
es:

```sh
git cat-file -t 24db42bb   # blob
git cat-file -s 24db42bb   # 11
git cat-file -p 24db42bb   # hola mundo
```

Ahora sin git. El archivo esta comprimido con zlib:

```python
import zlib, hashlib
raw = zlib.decompress(open(".git/objects/24/db42bb7b999597a72801da70efd5876059bc0b", "rb").read())
print(raw)                         # b'blob 11\x00hola mundo\n'
print(hashlib.sha1(raw).hexdigest())  # 24db42bb7b999597a72801da70efd5876059bc0b
```

Ese es todo el formato: el tipo, un espacio, el tamano en bytes, un byte nulo
y el contenido. El nombre del archivo es el SHA-1 de esos bytes. El nombre
`hola.txt` no aparece: un blob solo guarda contenido.

## Un arbol y un commit

```sh
git commit -m "Primer commit"
git cat-file -p HEAD
```

```
tree 10e30303e3aef2eed251953d04e58bb67d6c777a
author Ada Fisica <ada@ejemplo.pe> 1767229200 +0000
committer Ada Fisica <ada@ejemplo.pe> 1767229200 +0000

Primer commit
```

```sh
git cat-file -p 10e30303
```

```
100644 blob 24db42bb7b999597a72801da70efd5876059bc0b	hola.txt
```

El arbol une nombres con blobs y con otros arboles. El commit apunta a un
arbol, a sus padres y guarda autor, fecha y mensaje. El cuarto tipo, `tag`,
apunta a un commit y le pone nombre y firma.

## Un commit es una foto completa

Haz un segundo commit que agregue una carpeta:

```sh
mkdir datos && printf 'adios\n' > datos/adios.txt
git add datos && git commit -m "Agrega datos"
git ls-tree HEAD~1
git ls-tree HEAD
```

```
100644 blob 24db42bb7b999597a72801da70efd5876059bc0b	hola.txt

040000 tree 26ac684d8c4d7ca37c0326795b7f4065c2d9d64d	datos
100644 blob 24db42bb7b999597a72801da70efd5876059bc0b	hola.txt
```

El segundo commit no guarda "se agrego `datos/adios.txt`". Guarda un arbol con
todos los archivos. `hola.txt` no cambio, asi que los dos arboles apuntan al
mismo blob `24db42bb`. Git no lo copia: el mismo contenido tiene el mismo
nombre.

`git rev-list --objects --all` lista cada objeto alcanzable desde alguna rama.
Hay siete: dos commits, tres arboles y dos blobs. Un diff entre commits no
esta guardado en ningun lado. `git diff` lo calcula cada vez comparando dos
arboles, y por eso cambiar de rama es rapido: git escribe la foto del otro
commit sin reconstruir nada.

## Ramas y HEAD

```sh
cat .git/HEAD              # ref: refs/heads/main
cat .git/refs/heads/main   # 379a930ec5afd9959c7c7c8712aa557b705f58e5
```

Una rama es un archivo de texto con un hash. `HEAD` dice en que rama estas.
Crear una rama escribe 41 bytes. Por eso en git las ramas no cuestan nada.

Si `HEAD` contiene un hash en lugar de `ref: ...`, estas en "detached HEAD".
Los commits que hagas ahi no los alcanza ninguna rama.

## Lo que hace git commit

`git commit` hace tres cosas, y cada una tiene su comando de plomeria:

1. `git write-tree` convierte el indice en arboles.
2. `git commit-tree ARBOL -p PADRE` crea el objeto commit.
3. `git update-ref refs/heads/main COMMIT` mueve la rama.

El reto 01 te pide hacer un commit asi, sin `git add` ni `git commit`.

## Lee el codigo

Todo lo anterior esta en el codigo de git. Abre tu clon de v2.53.0.

`object-file.c:108` arma el encabezado que viste en Python:

```c
int format_object_header(char *str, size_t size, enum object_type type,
			 size_t objsize)
{
	const char *name = type_name(type);
	...
	return xsnprintf(str, size, "%s %"PRIuMAX, name, (uintmax_t)objsize) + 1;
}
```

El `+ 1` cuenta el byte nulo que `xsnprintf` deja al final. Ese es el `\x00`
de `b'blob 11\x00'`.

`object-file.c:961`, `write_loose_object`, comprime con zlib y escribe en un
archivo temporal. Al final compara el hash de lo que escribio con el que
esperaba y muere con `confused by unstable object source data` si no
coinciden.

`commit.c:1670`, `write_commit_tree`, escribe el commit linea por linea:

```c
	strbuf_addf(buffer, "tree %s\n", oid_to_hex(tree));

	/*
	 * NOTE! This ordering means that the same exact tree merged with a
	 * different order of parents will be a _different_ changeset even
	 * if everything else stays the same.
	 */
	for (i = 0; i < parents_len; i++)
		strbuf_addf(buffer, "parent %s\n", oid_to_hex(&parents[i]));
```

Ese comentario lo escribio Linus Torvalds. Responde una pregunta que quiza no
te habias hecho: ¿importa el orden de los padres de un merge?

## Consecuencias

- Dos archivos iguales son un solo blob, aunque esten en carpetas o commits
  distintos.
- Cambiar un commit viejo cambia su hash, luego el hash de su hijo, que guarda
  el hash del padre, y asi hasta la punta. Por eso reescribir historia publica
  molesta a los demas.
- Si un bit de un objeto cambia en el disco, su hash ya no coincide. Git lo
  detecta con `git fsck`.

## Packfiles

Con miles de objetos, git los junta en un packfile y guarda diferencias entre
versiones parecidas. Eso es compresion en el disco. Al leer un objeto del pack,
git lo reconstruye entero, y el modelo sigue siendo fotos completas.

```sh
git gc
find .git/objects -type f
git verify-pack -v .git/objects/pack/*.idx
```

Cuando clonas, los objetos llegan empaquetados. Para verlos sueltos otra vez:

```sh
mkdir ../suelto && cd ../suelto && git init
git unpack-objects < ../demo/.git/objects/pack/pack-*.pack
find .git/objects -type f
```

## Retos

- 01: un commit sin `git add` ni `git commit`.
- 02: escribe `git hash-object -w` en Python.
