# 5. Git en un grupo de fisica

Los modulos anteriores valen para cualquier codigo. Este trata los problemas
de un laboratorio o un grupo de simulacion: datos grandes, notebooks,
binarios y la version exacta del codigo que produjo una figura.

## Datos grandes

Git guarda cada version completa de cada archivo. Un archivo de 2 GB que
cambia diez veces ocupa hasta 20 GB en cada clon, para siempre. Borrarlo en un
commit nuevo no ayuda: sigue en la historia.

Decide donde va cada cosa:

| Que | Donde |
| --- | --- |
| codigo, configuracion, scripts de analisis | git |
| datos pequenos de prueba (unos pocos MB) | git |
| datos crudos de un experimento | almacenamiento del grupo, Zenodo, un bucket |
| resultados que el codigo regenera | en ningun lado, o como artefacto publicado |
| binarios compilados (`a.out`, `*.o`, `*.so`) | en ningun lado: se compilan |

Si necesitas versionar datos junto al codigo:

- **Git LFS** guarda en git un puntero pequeno y sube el archivo a otro
  servidor. Sirve para archivos medianos que cambian poco. GitHub cobra el
  almacenamiento por encima de la cuota gratuita.
- **DVC** guarda en git un archivo `.dvc` con el hash de los datos y los datos
  en un remoto que eliges: un disco del grupo, S3 o Google Drive. Tambien
  describe el pipeline que va de los datos crudos a los resultados.
- **Zenodo** da un DOI a un conjunto de datos publicado. Cita el DOI en el
  `readme.md` del repositorio.

Revisa que objetos pesan mas en un repositorio:

```sh
git rev-list --objects --all \
  | git cat-file --batch-check='%(objecttype) %(objectname) %(objectsize) %(rest)' \
  | sort -k3 -n | tail
```

Si el archivo grande ya esta en la historia, hay que reescribirla. El reto 07
lo hace con `git filter-branch`, que viene con git. Para un repositorio real
usa `git filter-repo`, que es mas rapido y mas seguro, e instalalo aparte.
Despues de reescribir, cada colaborador debe volver a clonar.

## Notebooks

Un `.ipynb` es JSON con el codigo, las salidas y las imagenes en base64. Un
diff de notebook es ilegible y dos personas que ejecutan la misma celda crean
un conflicto.

- **nbstripout** borra las salidas antes de cada commit:

  ```sh
  pip install nbstripout
  nbstripout --install
  ```

  Lo instala como filtro de git en `.git/config`. Miralo con
  `git config --list --local`.

- **jupytext** guarda una copia del notebook como `.py` o `.md`. Esa copia
  tiene diffs legibles y es la que revisas en un pull request.

Pasa a un modulo de Python el codigo que usas en mas de un notebook. El
notebook queda para explorar y para hacer las figuras.

## La version que produjo un resultado

Un articulo cita una figura. Dentro de dos anos un revisor pregunta como la
hiciste. Necesitas el commit exacto.

```sh
git tag -a paper-prd-2026 -m "Version usada en el articulo enviado a PRD"
git push origin paper-prd-2026
```

Un tag anotado es un objeto con autor, fecha y mensaje. Miralo con
`git cat-file -p paper-prd-2026`.

Escribe la version en cada resultado:

```python
import subprocess
version = subprocess.run(
    ["git", "describe", "--tags", "--dirty", "--always"],
    capture_output=True, text=True, check=True,
).stdout.strip()
# guarda version en los metadatos del archivo de salida o en la figura
```

`git describe` da algo como `paper-prd-2026-3-g1a2b3c4-dirty`: tres commits
despues del tag, en el commit `1a2b3c4`, con cambios sin commit. Si ves
`-dirty` en un resultado final, ese resultado no se puede reproducir.

## Codigo compartido entre grupos

- Una biblioteca que usan varios proyectos va en su propio repositorio, con
  versiones y tags. Los proyectos la instalan con el gestor de paquetes.
- Evita copiar carpetas entre repositorios. Las copias se separan en semanas.
- Los submodulos de git funcionan, pero cada colaborador debe recordar
  `git submodule update --init`. Usalos solo si no hay gestor de paquetes.

## Ramas en un grupo

Un grupo de investigacion necesita poco: `main` siempre funciona, cada cambio
va en una rama corta que vive dias, y los resultados publicados llevan un tag.
Modelos como git-flow agregan ramas `develop`, `release` y `hotfix` para
productos con varias versiones en mantenimiento. Un codigo de analisis casi
nunca las necesita.

Sube tu rama pronto, aunque no este terminada. Una rama en GitHub no cuesta
nada y nadie la ve como definitiva. Trabajar semanas solo en tu computadora
esconde el avance y pierde el trabajo si el disco falla. Abre el pull request
como borrador (draft) para pedir opinion antes de terminar.

## Revision de codigo

Un pull request es un lugar para hacer preguntas antes de que el codigo entre
en `main`. En un grupo de fisica sirve para:

- que alguien mas verifique las unidades y los signos;
- que el analisis no dependa de una ruta de tu computadora;
- que la prueba con datos pequenos pase en GitHub Actions.

Como autor:

- Escribe en la descripcion el contexto, el objetivo y como verificaste el
  cambio. El revisor no estuvo en tu cabeza.
- Lee tu propio diff en GitHub antes de pedir revision. Ahi aparecen los
  `print` olvidados.
- Manda pull requests pequenos. Cien lineas se revisan bien; dos mil se
  aprueban sin leer.
- Tu decides la intencion del cambio. Si un comentario no te convence,
  explica por que.

Como revisor, pregunta en lugar de ordenar: "¿por que dividimos entre `N-1`
aqui?" abre una conversacion que "esta mal" cierra.

## Reto

- 07: un colega subio 3 MB de datos y un binario compilado. Sacalos de toda la
  historia y evita que vuelva a pasar.
