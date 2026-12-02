# 0. Preparacion

Haz esto antes del primer dia. Toma unos 20 minutos.

## Instala git y Python

- Linux: `sudo apt install git python3` o el gestor de tu distribucion.
- macOS: `xcode-select --install` trae git. Python viene con Homebrew o
  python.org.
- Windows: usa WSL con Ubuntu. Los retos son scripts de bash y el revisor del
  reto 02 necesita enlaces simbolicos, que Git Bash no crea bien.

Comprueba la version. El curso usa git 2.53, pero cualquier version 2.30 o
mayor sirve para los retos.

```sh
git --version
python3 --version
```

## Configura tu identidad

Cada commit guarda un nombre y un correo. Usa el mismo correo que en GitHub
para que tus commits aparezcan enlazados a tu cuenta.

```sh
git config --global user.name "Tu Nombre"
git config --global user.email "tu@correo.pe"
```

## La configuracion del curso

Estas opciones cambian valores por defecto que confunden. Cada una se explica
en el modulo donde aparece.

```sh
git config --global init.defaultBranch main
git config --global pull.rebase true
git config --global rebase.autoStash true
git config --global merge.conflictStyle zdiff3
git config --global rerere.enabled true
git config --global push.autoSetupRemote true
git config --global push.useForceIfIncludes true
git config --global diff.algorithm histogram
git config --global fetch.prune true
```

Mira lo que quedo en el archivo: `cat ~/.gitconfig`. Es texto plano. Git no
guarda la configuracion en ningun otro lugar oculto.

## Conecta con GitHub por SSH

```sh
ssh-keygen -t ed25519 -C "tu@correo.pe"
cat ~/.ssh/id_ed25519.pub
```

Pega la clave publica en GitHub, en Settings, SSH and GPG keys. Prueba con
`ssh -T git@github.com`.

## Instala el comando de los retos

`bootcamp` crea cada reto en una carpeta nueva y revisa tu solucion. Se
instala con [uv](https://docs.astral.sh/uv/getting-started/installation/):

```sh
uv tool install git+https://github.com/totallynotdavid/git-bootcamp
bootcamp list
```

Si ya usas pipx, `pipx install git+https://github.com/totallynotdavid/git-bootcamp`
hace lo mismo. Guarda los retos en una carpeta tuya, por ejemplo
`mkdir ~/retos && cd ~/retos`.

## Clona el codigo de git

Lo leeremos durante el curso. Pesa unos 15 MB con `--depth 1`.

```sh
git clone --depth 1 --branch v2.53.0 https://github.com/git/git ~/git-fuente
```
