set -uo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"

python=$(python_cmd)

if git bisect log >/dev/null 2>&1; then
	fail "todavia estas en medio de un bisect; termina con git bisect reset"
fi

answer=$(head -n 1 respuesta.txt 2>/dev/null | tr -d '[:space:]')
if [ -z "$answer" ]; then
	fail "escribe el hash del primer commit malo en respuesta.txt"
	verdict
fi
commit=$(git rev-parse --verify --quiet "$answer^{commit}")
if [ -z "$commit" ]; then
	fail "'$answer' no es un commit de este repositorio"
	verdict
fi

runs() {
	git show "$1:simula.py" | "$python" - >/dev/null
}

# Exactly one commit turns the test from passing to failing, so a failing
# commit with a passing parent is the answer.
if runs "$commit"; then
	fail "en $answer la simulacion todavia conserva la energia"
elif ! runs "$commit^"; then
	fail "en $answer la simulacion falla, pero ya fallaba en su padre"
else
	pass "$answer es el primer commit malo"
fi

verdict
