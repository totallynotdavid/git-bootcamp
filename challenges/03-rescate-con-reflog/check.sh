set -uo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"

[ "$(git log -1 --format=%s main 2>/dev/null)" = "Calibracion fina" ] &&
	pass "main vuelve a terminar en 'Calibracion fina'" ||
	fail "main debe terminar otra vez en el commit 'Calibracion fina'"

[ "$(show main calibracion.txt)" = "factor de escala: 1.0021" ] &&
	pass "calibracion.txt esta en main" ||
	fail "calibracion.txt no esta en main"

if git rev-parse --verify --quiet refs/heads/rescate >/dev/null; then
	[ "$(git log -1 --format=%s rescate)" = "Ajuste con el fondo corregido" ] &&
		pass "rescate apunta al ultimo commit del experimento" ||
		fail "rescate debe apuntar al ultimo commit de la rama borrada"
	show rescate resultado.txt | command grep -q '125.1 GeV' &&
		pass "resultado.txt con 125.1 GeV esta a salvo" ||
		fail "resultado.txt en rescate no tiene el ajuste final"
else
	fail "crea la rama rescate en el ultimo commit de experimento"
fi

verdict
