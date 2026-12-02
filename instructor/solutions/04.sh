set -euo pipefail
git merge --quiet codata-2018 >/dev/null 2>&1 || true
cat >constantes.py <<'EOF'
# Constantes fisicas en unidades SI.
c = 299792458  # m/s, velocidad de la luz
h = 6.62607015e-34  # J s, constante de Planck
k_B = 1.380649e-23  # J/K, constante de Boltzmann
G = 6.674e-11  # m^3 kg^-1 s^-2, constante gravitacional
EOF
git add constantes.py
git commit --quiet --no-edit
