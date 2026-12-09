#!/usr/bin/env bash
# For every challenge: start it, expect hint to print the hints and check to
# fail. When solutions are given, apply one and expect check to pass. Then
# confirm setup is deterministic.
#
# The solutions are not public. Point BOOTCAMP_SOLUTIONS at a directory of
# NN.sh files to run the full test.
set -euo pipefail

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
solutions=${BOOTCAMP_SOLUTIONS:-}

bootcamp() {
	uv run --quiet --project "$root" bootcamp "$@"
}

# Solutions run git porcelain, so they need an identity and no user hooks.
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
export GIT_AUTHOR_NAME=Tester GIT_AUTHOR_EMAIL=tester@example.org
export GIT_COMMITTER_NAME=Tester GIT_COMMITTER_EMAIL=tester@example.org

status=0
cd "$work"
for dir in "$root"/src/git_bootcamp/challenges/[0-9]*/; do
	name=$(basename "$dir")
	number=${name%%-*}
	bootcamp start "$number" >/dev/null
	if ! (cd "$name" && bootcamp hint) | command grep -q '^# Hints'; then
		echo "FAIL $name: bootcamp hint does not print the hints"
		status=1
		continue
	fi
	if bootcamp check "$number" >"$work/out" 2>&1; then
		echo "FAIL $name: check passes before any work"
		status=1
		continue
	fi
	if [ -z "$solutions" ]; then
		echo "ok   $name fails before any work"
		continue
	fi
	# Check runs from inside the challenge without a number, as a participant
	# would run it.
	if ! (cd "$name" && bash "$solutions/$number.sh" && bootcamp check) >"$work/out" 2>&1; then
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
	setup=("$root"/src/git_bootcamp/challenges/"$number"-*/setup.sh)
	a=$(bash "${setup[0]}" "$work/det-a-$number" && git -C "$work/det-a-$number" rev-parse HEAD)
	b=$(bash "${setup[0]}" "$work/det-b-$number" && git -C "$work/det-b-$number" rev-parse HEAD)
	if [ "$a" = "$b" ]; then
		echo "ok   setup $number is deterministic"
	else
		echo "FAIL setup $number gave $a and $b"
		status=1
	fi
done

if [ -z "$solutions" ]; then
	echo "BOOTCAMP_SOLUTIONS is not set: solutions were not applied."
fi
exit "$status"
