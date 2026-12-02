set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"
isolate_git
new_repo "$1"
cd "$1"

# simula.py integrates a harmonic oscillator and fails when energy drifts.
# Commit 23 swaps the leapfrog step for explicit Euler, whose energy grows.
write_sim() {
	local version=$1 step
	if [ "$version" -lt 23 ]; then
		step='    v -= 0.5 * dt * x
    x += dt * v
    v -= 0.5 * dt * x'
	else
		step='    x, v = x + dt * v, v - dt * x'
	fi
	cat >simula.py <<EOF
"""Oscilador armonico. Sale con error si la energia deriva mas de 1e-3."""
# revision $version
import sys

x, v, dt = 1.0, 0.0, 0.01
energia_inicial = 0.5 * (x * x + v * v)
for _ in range(10000):
$step
deriva = abs(0.5 * (x * x + v * v) - energia_inicial) / energia_inicial
print(f"deriva relativa de energia: {deriva:.2e}")
sys.exit(0 if deriva < 1e-3 else 1)
EOF
}

messages=("Ajusta comentarios" "Refactoriza el bucle" "Actualiza notas" "Limpia el codigo" "Cambia formato de salida")
for i in $(seq 1 40); do
	write_sim "$i"
	printf 'Nota de la sesion %s\n' "$i" >>notas.md
	git add simula.py notas.md
	commit -m "${messages[$((i % 5))]}"
done
