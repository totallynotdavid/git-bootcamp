# Un commit sin git add ni git commit

Crea un commit usando solo comandos de plomeria. No puedes usar `git add` ni
`git commit`. El revisor lee el reflog de `main` y sabe si usaste `git commit`.

El commit debe cumplir esto:

- Esta en la rama `main` y no tiene padres.
- Contiene `hola.txt` con la linea `hola mundo`.
- Contiene `datos/medida.csv` con estas tres lineas:

  ```
  t,x
  0,0
  1,4.9
  ```

- Su mensaje es `Primer commit sin porcelana`.

Empieza con:

```sh
bin/bootcamp start 01
cd work/01-commit-a-mano
```

Revisa con `bin/bootcamp check 01` desde la raiz del bootcamp.

## Herramientas

| Comando | Que hace |
| --- | --- |
| `git hash-object -w --stdin` | guarda un blob y escribe su hash |
| `git update-index --add --cacheinfo MODO,HASH,RUTA` | pone un blob en el indice |
| `git write-tree` | convierte el indice en arboles |
| `git commit-tree ARBOL` | crea un commit con el mensaje que llega por la entrada estandar |
| `git update-ref refs/heads/main HASH` | mueve la rama |

Despues de cada paso mira `.git/objects` y usa `git cat-file -p` sobre el hash
que obtuviste. Pregunta extra: ¿cuantos objetos hay al final y por que?
