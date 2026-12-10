#!/usr/bin/env bash
# For every exercise and challenge: start it, expect hint to print the hints and
# check to fail. When solutions are given, apply one and expect check to pass.
# Then confirm the course order, the progress commands and that setup is
# deterministic.
#
# The solutions are not public. Point BOOTCAMP_SOLUTIONS at a directory of
# ID.sh files to run the full test.
set -euo pipefail

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
challenges=$root/src/git_bootcamp/challenges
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
# Progress goes here, not into the tester's own state.
export XDG_STATE_HOME=$work/state

status=0
cd "$work"
for dir in "$challenges"/[0-9]*/; do
	name=$(basename "$dir")
	id=${name%%-*}
	bootcamp start "$id" >/dev/null
	if ! (cd "$name" && bootcamp hint) | command grep -q '^# Hints'; then
		echo "FAIL $name: bootcamp hint does not print the hints"
		status=1
		continue
	fi
	if bootcamp check "$id" >"$work/out" 2>&1; then
		echo "FAIL $name: check passes before any work"
		status=1
		continue
	fi
	if [ -z "$solutions" ]; then
		echo "ok   $name fails before any work"
		continue
	fi
	# Check runs from inside the item without an id, as a participant would
	# run it.
	if ! (cd "$name" && bash "$solutions/$id.sh" && bootcamp check) >"$work/out" 2>&1; then
		echo "FAIL $name: check fails after the solution"
		cat "$work/out"
		status=1
		continue
	fi
	echo "ok   $name"
done

# course.txt names every item exactly once, and nothing else.
in_order=$(command grep -E '^[0-9]+(\.[0-9]+)?-' "$root/src/git_bootcamp/course.txt")
listed=$(printf '%s\n' "$in_order" | sort)
present=$(for dir in "$challenges"/[0-9]*/; do basename "$dir"; done | sort)
if [ "$listed" = "$present" ]; then
	echo "ok   course.txt lists every item once"
else
	echo "FAIL course.txt and the challenges folder differ:"
	diff <(printf '%s\n' "$listed") <(printf '%s\n' "$present") || true
	status=1
fi

# A solved item gets a mark in list, and next moves past it.
total=$(printf '%s\n' "$present" | wc -l | tr -d ' ')
mkdir "$work/progress"
if [ -n "$solutions" ]; then
	want_list="$total of $total solved."
	want_next="You solved every exercise and challenge."
else
	want_list="0 of $total solved."
	want_next="Ready. Go into $(printf '%s\n' "$in_order" | head -n 1)"
fi
if bootcamp list | command grep -qF "$want_list" &&
	(cd "$work/progress" && bootcamp next) | command grep -qF "$want_next"; then
	echo "ok   list and next follow progress"
else
	echo "FAIL list or next: expected '$want_list' and '$want_next'"
	status=1
fi

# Two setups of the same item give the same commit, so every participant sees
# the same hashes on the projector, and checks can store hashes.
for id in 03 06 1.3 1.4 2.3 3.1 3.2 3.3 3.4 4.1 4.2 4.3 4.4 5.1 5.2; do
	setup=("$challenges/$id"-*/setup.sh)
	a=$(bash "${setup[0]}" "$work/det-a-$id" && git -C "$work/det-a-$id" rev-parse HEAD)
	b=$(bash "${setup[0]}" "$work/det-b-$id" && git -C "$work/det-b-$id" rev-parse HEAD)
	if [ "$a" = "$b" ]; then
		echo "ok   setup $id is deterministic"
	else
		echo "FAIL setup $id gave $a and $b"
		status=1
	fi
done

if [ -z "$solutions" ]; then
	echo "BOOTCAMP_SOLUTIONS is not set: solutions were not applied."
fi
exit "$status"
