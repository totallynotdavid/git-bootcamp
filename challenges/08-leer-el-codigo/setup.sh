set -euo pipefail
mkdir -p "$1"
cat >"$1/respuestas.txt" <<'TXT'
# Responde despues de cada signo =. Lee el codigo de git v2.53.0.

# 1. hash.c guarda el arbol vacio como 20 bytes. Escribe ese hash en hexadecimal.
1=

# 2. object-file.c comprime los objetos sueltos con git_deflate_init. Si no
#    cambiaste core.looseCompression, ¿que nivel de zlib usa? Escribe el nombre
#    de la constante de C.
2=

# 3. builtin/reset.c: git reset --soft durante un merge con conflictos falla.
#    ¿Que funcion lo detiene?
3=

# 4. commit.c: ¿que cabecera agrega git a un commit firmado con SHA-1?
4=
TXT
