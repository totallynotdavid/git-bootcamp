# Datos grandes en la historia

Alguien subio 3 MB de datos del detector (`datos/crudo.bin`) y un ejecutable
(`a.out`). Despues borrar los archivos no basta: siguen en la historia y cada
`git clone` los descarga.

Limpia `main`:

- Ningun commit contiene `datos/crudo.bin` ni `a.out`.
- `analisis.py` y `conclusiones.md` quedan como estaban en la punta.
- Un `.gitignore` en `main` ignora `datos/` y `a.out`.

Empieza con:

```sh
bin/bootcamp start 07
cd work/07-datos-grandes
```

## Pistas

- Mide primero: `git count-objects -vH` y
  `git rev-list --objects --all | git cat-file --batch-check='%(objecttype) %(objectsize) %(rest)' | sort -k2 -n | tail`.
- Hay tres formas de reescribir la historia:
  - `git rebase -i` y editar el commit que agrego los archivos.
  - `git filter-repo --invert-paths --path datos/crudo.bin --path a.out`.
    Se instala con `pip install git-filter-repo` y es la que recomienda el
    proyecto git.
  - `git filter-branch --index-filter 'git rm --cached --ignore-unmatch ...'`.
    Viene con git pero es lenta y deja copias en `refs/original/`.
- Reescribir cambia los hashes de cada commit desde el primero tocado. ¿Por
  que? Mira que campos tiene un objeto commit.
- En un repositorio compartido, todos tendrian que volver a clonar. Por eso es
  mejor que los datos nunca entren: `.gitignore`, Git LFS, DVC o Zenodo.
