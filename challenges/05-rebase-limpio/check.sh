set -uo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"

[ "$(git log -1 --format=%s main)" = "Agrega el readme" ] &&
	pass "main sigue igual" ||
	fail "main no debe cambiar; el trabajo se hace en rk4"

[ "$(git rev-parse rk4^ 2>/dev/null)" = "$(git rev-parse main)" ] &&
	pass "rk4 sale de la punta de main" ||
	fail "el padre de rk4 debe ser la punta de main"

count=$(git rev-list --count main..rk4)
[ "$count" = 1 ] &&
	pass "rk4 tiene un solo commit propio" ||
	fail "rk4 debe tener 1 commit propio y tiene $count"

[ "$(git log -1 --format=%B rk4 | sed '/^$/d')" = "Agrega el integrador RK4" ] &&
	pass "el mensaje es 'Agrega el integrador RK4'" ||
	fail "el mensaje debe ser exactamente 'Agrega el integrador RK4'"

# Blob ids of the two files at the tip of rk4 as setup.sh leaves it.
while read -r blob path; do
	[ "$(git rev-parse "rk4:$path" 2>/dev/null)" = "$blob" ] &&
		pass "$path quedo igual que antes" ||
		fail "$path debe quedar igual que en el rk4 original"
done <<'EOF'
acb98c5cfd99e53c390501281ea6b4c6f4a900f5 integrador.py
7a0efdd4d7a52a7061ee5b762f6ab1a02c95be5b prueba_integrador.py
EOF
for path in LICENSE readme.md; do
	git cat-file -e "rk4:$path" 2>/dev/null &&
		pass "$path de main esta en rk4" ||
		fail "rk4 debe contener $path de main"
done

verdict
