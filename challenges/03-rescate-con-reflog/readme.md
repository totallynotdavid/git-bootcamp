# Rescate con el reflog

Alguien cometio dos errores en este repositorio:

1. Borro la rama `experimento` con `git branch -D`. Su ultimo commit tenia el
   ajuste final en `resultado.txt`.
2. Ejecuto `git reset --hard HEAD~1` en `main` y perdio el commit
   `Calibracion fina`.

Recupera los dos:

- `main` debe terminar otra vez en `Calibracion fina`.
- Una rama nueva, `rescate`, debe apuntar al ultimo commit de `experimento`.

Empieza con:

```sh
bin/bootcamp start 03
cd work/03-rescate-con-reflog
```

## Pistas

- `git reflog` muestra a donde apunto `HEAD`. `git reflog show main` muestra
  la historia de `main`.
- Borrar una rama borra tambien su reflog. ¿Que reflog conserva el rastro de
  `experimento`?
- `git fsck --lost-found` encuentra commits que ninguna referencia alcanza.
- Ni `reset` ni `branch -D` borran objetos. Comprueba con `git cat-file -t`.
