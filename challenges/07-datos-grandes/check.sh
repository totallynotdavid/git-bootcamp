set -uo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"

# Every blob any ref reaches, with its size. --all covers refs/original/ too,
# which git filter-branch leaves behind.
largest=$(git rev-list --objects --all |
	git cat-file --batch-check='%(objecttype) %(objectsize) %(rest)' |
	awk '$1 == "blob" && $2 > 100000 { print $3 }' | sort -u)
if [ -z "$largest" ]; then
	pass "ninguna referencia alcanza un archivo de mas de 100 KB"
else
	fail "estos archivos grandes siguen en la historia: $(echo "$largest" | tr '\n' ' ')"
fi

[ -z "$(git log --all --format=%H -- datos/crudo.bin a.out)" ] &&
	pass "ningun commit menciona datos/crudo.bin ni a.out" ||
	fail "algun commit todavia contiene datos/crudo.bin o a.out (revisa refs/original/)"

[ "$(show main analisis.py | tail -n 1)" = "print(datos.mean())" ] &&
	pass "analisis.py conserva su ultima version" ||
	fail "analisis.py debe conservar la linea print(datos.mean())"

git cat-file -e main:conclusiones.md 2>/dev/null &&
	pass "conclusiones.md sigue en main" ||
	fail "conclusiones.md debe seguir en main"

if git cat-file -e main:.gitignore 2>/dev/null; then
	ignored=$(git show main:.gitignore)
	for path in datos/crudo.bin a.out; do
		# check-ignore reads the working tree, so test the committed file in
		# a scratch repository.
		scratch=$(mktemp -d)
		git init --quiet "$scratch"
		printf '%s\n' "$ignored" >"$scratch/.gitignore"
		git -C "$scratch" check-ignore --quiet --no-index "$path" &&
			pass ".gitignore ignora $path" ||
			fail ".gitignore debe ignorar $path"
		rm -rf "$scratch"
	done
else
	fail "main debe tener un .gitignore para que no vuelva a pasar"
fi

verdict
