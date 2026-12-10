set -uo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"

# The answers are stored as blob hashes of the normalized text, so reading
# this file does not give them away. Answer 1 is a full commit hash.
expected=(
	""
	d7be48c6c0ef49846c37c0f88ec552c45eee3ab8
	7db45bede662d7f2d77b31ef9feffe9d176444ca
	e440e5c842586965a7fb77deda2eca68612b1f53
)

answer() {
	sed -n "s/^$1=//p" answers.txt 2>/dev/null | head -n 1 |
		tr '[:upper:]' '[:lower:]' | sed 's/[[:space:]]\{1,\}//g; s/^\.\///'
}

# A short hash names the same commit as the full one. Anything that is not a
# hash, like HEAD~3, does not count.
full_hash() {
	case $1 in
	*[!0-9a-f]* | ?? | ? | ???) return ;;
	esac
	git rev-parse --verify --quiet "$1^{commit}"
}

for n in 1 2 3; do
	given=$(answer "$n")
	[ "$n" = 1 ] && [ -n "$given" ] && given=$(full_hash "$given")
	if [ -z "$(answer "$n")" ]; then
		fail "answer $n is missing"
	elif [ "$(printf '%s' "$given" | git hash-object --stdin)" = "${expected[$n]}" ]; then
		pass "answer $n"
	else
		fail "answer $n is not right"
	fi
done

verdict
