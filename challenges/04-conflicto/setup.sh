set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"
isolate_git
new_repo "$1"
cd "$1"

cat >constantes.py <<'EOF'
# Constantes fisicas en unidades SI.
c = 3e8  # m/s
h = 6.626e-34  # J s
k_B = 1.38e-23  # J/K
EOF
git add constantes.py
commit -m "Agrega constantes"

git switch --quiet -c codata-2018
cat >constantes.py <<'EOF'
# Constantes fisicas en unidades SI.
c = 299792458  # m/s
h = 6.62607015e-34  # J s
k_B = 1.380649e-23  # J/K
EOF
commit -am "Usa los valores exactos de CODATA 2018"

git switch --quiet main
cat >constantes.py <<'EOF'
# Constantes fisicas en unidades SI.
c = 3e8  # m/s, velocidad de la luz
h = 6.626e-34  # J s, constante de Planck
k_B = 1.38e-23  # J/K, constante de Boltzmann
G = 6.674e-11  # m^3 kg^-1 s^-2, constante gravitacional
EOF
commit -am "Documenta las constantes y agrega G"
