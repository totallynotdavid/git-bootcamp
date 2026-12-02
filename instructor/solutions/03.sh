set -euo pipefail
# HEAD@{1} is the commit before the reset. The deleted branch survives only in
# the HEAD reflog, as the commit HEAD left when it switched back to main.
git reset --quiet --hard 'HEAD@{1}'
lost=$(git log -g --format='%H %s' HEAD | command grep 'Ajuste con el fondo corregido' | head -n 1 | cut -d' ' -f1)
git branch rescate "$lost"
