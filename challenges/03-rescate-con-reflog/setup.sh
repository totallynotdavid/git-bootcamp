set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"
isolate_git
new_repo "$1"
cd "$1"

printf 'import numpy as np\n\nE = np.linspace(100, 150, 501)\n' >analisis.py
git add analisis.py
commit -m "Agrega el analisis base"

git switch --quiet -c experimento
printf 'masa estimada: 124.0 GeV\n' >resultado.txt
git add resultado.txt
commit -m "Primer ajuste"
printf 'masa estimada: 125.1 GeV\nsigma: 0.2 GeV\n' >resultado.txt
git add resultado.txt
commit -m "Ajuste con el fondo corregido"

git switch --quiet main
printf 'factor de escala: 1.0021\n' >calibracion.txt
git add calibracion.txt
commit -m "Calibracion fina"

# The two mistakes the participant undoes.
git branch --quiet -D experimento
git reset --quiet --hard HEAD~1
