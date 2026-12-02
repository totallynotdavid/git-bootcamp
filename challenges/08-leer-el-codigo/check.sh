set -uo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"

# The answers are stored as blob hashes of the normalized text, so reading
# this file does not give them away.
expected=(
	""
	3873b4683b3469d7a2d5ba59bf9a08700febc237
	42c3763a9ce725ecd96b133f2fce1b75b5e73feb
	2a48a8e584bcf11e851141cdd00638ad7476d06a
	d4658312917d1363d6f9d3286db0053a6ffc5f8b
)

answer() {
	sed -n "s/^$1=//p" respuestas.txt | head -n 1 |
		tr '[:upper:]' '[:lower:]' | sed 's/[[:space:]]\{1,\}/ /g; s/^ //; s/ $//; s/()$//'
}

for n in 1 2 3 4; do
	given=$(answer "$n")
	if [ -z "$given" ]; then
		fail "falta la respuesta $n"
	elif [ "$(printf '%s' "$given" | git hash-object --stdin)" = "${expected[$n]}" ]; then
		pass "respuesta $n"
	else
		fail "la respuesta $n no es correcta"
	fi
done

verdict
