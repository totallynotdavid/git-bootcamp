set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"
isolate_git
new_repo "$1"
cd "$1"

printf 'import numpy as np\n\ndatos = np.fromfile("datos/crudo.bin")\n' >analisis.py
git add analisis.py
commit -m "Agrega el analisis"

mkdir datos
"$(python_cmd)" -c '
import random, sys
random.seed(7)
sys.stdout.buffer.write(random.randbytes(3 * 1024 * 1024))
' >datos/crudo.bin
"$(python_cmd)" -c 'import sys; sys.stdout.buffer.write(b"\x7fELF" + bytes(200 * 1024))' >a.out
git add datos/crudo.bin a.out
commit -m "Agrega los datos del detector y el ejecutable"

printf 'import numpy as np\n\ndatos = np.fromfile("datos/crudo.bin")\nprint(datos.mean())\n' >analisis.py
commit -am "Imprime la media"

printf 'La media es compatible con cero.\n' >conclusiones.md
git add conclusiones.md
commit -m "Agrega las conclusiones"
