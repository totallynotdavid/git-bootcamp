set -uo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"

parents=$(git log -1 --format=%P main)
first=${parents%% *}
second=${parents#* }

if [ "$first" = "$second" ]; then
	fail "main debe terminar en un commit de merge con dos padres"
	verdict
fi
pass "main termina en un merge"

[ "$(git log -1 --format=%s "$first")" = "Documenta las constantes y agrega G" ] &&
	pass "el primer padre es el main anterior" ||
	fail "el primer padre debe ser el main anterior; haz el merge desde main"

[ "$second" = "$(git rev-parse codata-2018)" ] &&
	pass "el segundo padre es codata-2018" ||
	fail "el segundo padre debe ser codata-2018"

file=$(show main constantes.py)
if printf '%s\n' "$file" | command grep -qE '^(<<<<<<<|=======|>>>>>>>)'; then
	fail "constantes.py todavia tiene marcas de conflicto"
fi

values=$(printf '%s\n' "$file" | "$(python_cmd)" -c '
import sys
ns = {}
exec(sys.stdin.read(), ns)
print(ns.get("c"), ns.get("h"), ns.get("k_B"), ns.get("G"))
' 2>/dev/null)
[ "$values" = "299792458 6.62607015e-34 1.380649e-23 6.674e-11" ] &&
	pass "c, h, k_B y G tienen los valores correctos" ||
	fail "constantes.py debe dar c, h y k_B de CODATA 2018 y conservar G (obtuve: ${values:-error de Python})"

for word in "velocidad de la luz" "constante de Planck" "constante de Boltzmann"; do
	printf '%s\n' "$file" | command grep -q "$word" ||
		fail "se perdio el comentario '$word'"
done

verdict
