set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"
isolate_git
new_repo "$1"
cd "$1"

cat >integrador.py <<'EOF'
def euler(f, y, t, dt):
    return y + dt * f(t, y)
EOF
git add integrador.py
commit -m "Agrega el integrador de Euler"

git switch --quiet -c rk4
cat >>integrador.py <<'EOF'


def rk4(f, y, t, dt):
    k1 = f(t, y)
EOF
commit -am "wip"
cat >>integrador.py <<'EOF'
    k2 = f(t + dt / 2, y + dt * k1 / 2)
    k3 = f(t + dt / 2, y + dt * k2 / 2)
    k4 = f(t + dt, y + dt * k2)
    return y + dt * (k1 + 2 * k2 + 2 * k3 + k4) / 6
EOF
commit -am "wip rk4"
sed -i.bak 's|dt \* k2)$|dt * k3)|' integrador.py && rm integrador.py.bak
commit -am "arregla typo"
printf 'from integrador import euler, rk4\n' >prueba_integrador.py
git add prueba_integrador.py
commit -m "ahora si funciona"

git switch --quiet main
printf 'MIT License\n' >LICENSE
git add LICENSE
commit -m "Agrega la licencia"
printf '# Integradores\n' >readme.md
git add readme.md
commit -m "Agrega el readme"
