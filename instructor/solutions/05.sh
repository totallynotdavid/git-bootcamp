set -euo pipefail
git switch --quiet rk4
git rebase --quiet main
git reset --quiet --soft main
git commit --quiet -m "Agrega el integrador RK4"
