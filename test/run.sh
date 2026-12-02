#!/usr/bin/env bash
# For every challenge: start it, expect check to fail, apply the instructor
# solution, expect check to pass. Then confirm setup is deterministic.
set -euo pipefail

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
export BOOTCAMP_WORK="$work"

# Solutions run git porcelain, so they need an identity and no user hooks.
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
export GIT_AUTHOR_NAME=Prueba GIT_AUTHOR_EMAIL=prueba@ejemplo.pe
export GIT_COMMITTER_NAME=Prueba GIT_COMMITTER_EMAIL=prueba@ejemplo.pe

status=0
for dir in "$root"/challenges/[0-9]*/; do
	name=$(basename "$dir")
	number=${name%%-*}
	"$root/bin/bootcamp" start "$number" >/dev/null
	if "$root/bin/bootcamp" check "$number" >"$work/out" 2>&1; then
		echo "FAIL $name: check passes before any work"
		status=1
		continue
	fi
	(cd "$work/$name" && bash "$root/instructor/solutions/$number.sh")
	if ! "$root/bin/bootcamp" check "$number" >"$work/out" 2>&1; then
		echo "FAIL $name: check fails after the solution"
		cat "$work/out"
		status=1
		continue
	fi
	echo "ok   $name"
done

# Two setups of the same challenge give the same commit, so every participant
# sees the same hashes on the projector.
for number in 03 06; do
	a=$(cd "$work" && bash "$root"/challenges/"$number"-*/setup.sh "$work/det-a-$number" && git -C "$work/det-a-$number" rev-parse HEAD)
	b=$(cd "$work" && bash "$root"/challenges/"$number"-*/setup.sh "$work/det-b-$number" && git -C "$work/det-b-$number" rev-parse HEAD)
	if [ "$a" = "$b" ]; then
		echo "ok   setup $number is deterministic"
	else
		echo "FAIL setup $number gave $a and $b"
		status=1
	fi
done

exit "$status"
