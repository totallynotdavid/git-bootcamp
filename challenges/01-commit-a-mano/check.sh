set -uo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"

if ! git rev-parse --verify --quiet refs/heads/main >/dev/null; then
	fail "la rama main todavia no apunta a ningun commit"
	verdict
fi
pass "main apunta a $(git rev-parse --short main)"

[ "$(show main hola.txt)" = "hola mundo" ] &&
	pass "hola.txt dice 'hola mundo'" ||
	fail "hola.txt debe contener la linea 'hola mundo'"

[ "$(git cat-file -t main:datos 2>/dev/null)" = tree ] &&
	pass "datos es un arbol dentro del arbol raiz" ||
	fail "datos/ debe ser un subarbol"

[ "$(show main datos/medida.csv)" = "$(printf 't,x\n0,0\n1,4.9')" ] &&
	pass "datos/medida.csv tiene las tres lineas" ||
	fail "datos/medida.csv debe tener las lineas t,x / 0,0 / 1,4.9"

[ "$(git log -1 --format=%s main)" = "Primer commit sin porcelana" ] &&
	pass "el mensaje es correcto" ||
	fail "el mensaje debe ser 'Primer commit sin porcelana'"

[ -z "$(git log -1 --format=%P main)" ] &&
	pass "es un commit raiz, sin padres" ||
	fail "el commit no debe tener padres"

# git commit leaves "commit (initial): ..." in the branch reflog. update-ref
# leaves whatever -m says, empty by default.
if git reflog show --format=%gs refs/heads/main | command grep -q '^commit'; then
	fail "el reflog muestra que usaste git commit; hazlo solo con plomeria"
else
	pass "el reflog no muestra git commit"
fi

verdict
