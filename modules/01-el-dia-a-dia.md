# 1. El dia a dia

Este modulo cubre los comandos que usaras cada dia. La meta es que puedas
predecir que hace cada uno antes de ejecutarlo.

## Tres lugares

Git trabaja con tres copias de tus archivos:

| Lugar | Que es | Donde vive |
| --- | --- | --- |
| directorio de trabajo | los archivos que editas | tu carpeta |
| indice (staging area) | lo que entrara en el proximo commit | `.git/index` |
| repositorio | todos los commits | `.git/objects` |

Casi todos los comandos copian algo de un lugar a otro:

| Comando | De | A |
| --- | --- | --- |
| `git add archivo` | trabajo | indice |
| `git commit` | indice | repositorio |
| `git restore archivo` | indice | trabajo |
| `git restore --staged archivo` | repositorio (HEAD) | indice |
| `git switch rama` | repositorio | indice y trabajo |

`git status` compara los tres. `git diff` compara trabajo con indice.
`git diff --staged` compara indice con el ultimo commit.

## Una sesion de trabajo

```sh
git switch -c ajuste-gaussiano      # rama nueva para el cambio
# ... editas ajuste.py ...
git status
git diff
git add -p ajuste.py                # elige que partes entran
git diff --staged                   # revisa lo que vas a guardar
git commit -m "Ajusta el pico con una gaussiana"
git log --oneline --graph --all
git push
```

`git add -p` pregunta por cada bloque de cambios. Asi un commit guarda una sola
idea, aunque hayas tocado tres cosas en el mismo archivo.

## Mensajes de commit

La primera linea dice que hace el commit, en imperativo y en menos de 72
caracteres. Si hace falta, deja una linea en blanco y explica por que.

```
Corrige la normalizacion del espectro

El area se calculaba con el paso de la malla anterior. Con la malla
nueva el espectro quedaba 2% por encima.
```

Dentro de un ano, `git log` y `git blame` seran tu cuaderno de laboratorio.
"cambios" y "wip" no le dicen nada a nadie.

## Trabajar con otros

```sh
git fetch                 # trae commits nuevos, no toca tus archivos
git pull                  # fetch y despues rebase (por pull.rebase=true)
git push                  # sube tu rama
```

En GitHub el flujo es: rama, commits, push, pull request, revision, merge. La
rama `main` siempre debe funcionar.

## Que no va en el repositorio

Escribe un `.gitignore` el primer dia:

```
__pycache__/
*.pyc
.ipynb_checkpoints/
a.out
*.o
datos/
resultados/
```

Lo que se genera a partir del codigo no se guarda. Los datos grandes tampoco.
El modulo 5 explica donde van.

## Practica

1. Crea un repositorio con `git init` y un script de Python.
2. Haz tres commits. En uno usa `git add -p` para guardar solo la mitad de
   tus cambios.
3. Mira `git log --stat` y `git show HEAD~1`.
4. Sube el repositorio a GitHub como privado y abre un pull request desde una
   rama.
