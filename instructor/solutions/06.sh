set -euo pipefail
python=$(command -v python3 || command -v python)
git bisect start main "$(git rev-list --max-parents=0 main)" >/dev/null
git bisect run "$python" simula.py >/dev/null
git rev-parse refs/bisect/bad >respuesta.txt
git bisect reset >/dev/null 2>&1
