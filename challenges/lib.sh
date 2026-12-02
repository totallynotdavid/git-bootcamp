# Shared helpers for challenge setup.sh and check.sh scripts.
# Source it; it defines functions and sets no options of its own.

# Setup runs with fixed identity, fixed dates and no user config, so every
# participant gets the same object hashes for the same challenge.
isolate_git() {
	export GIT_CONFIG_GLOBAL=/dev/null
	export GIT_CONFIG_NOSYSTEM=1
	export GIT_AUTHOR_NAME="Ada Fisica"
	export GIT_AUTHOR_EMAIL="ada@ejemplo.pe"
	export GIT_COMMITTER_NAME="Ada Fisica"
	export GIT_COMMITTER_EMAIL="ada@ejemplo.pe"
	export TZ=UTC
	BOOTCAMP_CLOCK=1767225600 # 2026-01-01T00:00:00Z
}

new_repo() {
	git init --quiet --initial-branch=main "$1"
}

# Each commit is one hour after the previous one.
commit() {
	BOOTCAMP_CLOCK=$((BOOTCAMP_CLOCK + 3600))
	GIT_AUTHOR_DATE="@$BOOTCAMP_CLOCK +0000" \
		GIT_COMMITTER_DATE="@$BOOTCAMP_CLOCK +0000" \
		git commit --quiet --no-gpg-sign "$@"
}

python_cmd() {
	if command -v python3 >/dev/null 2>&1; then
		echo python3
	else
		echo python
	fi
}

# check.sh reports through these. fail() counts problems so a check can list
# every missing piece before it exits.
BOOTCAMP_FAILURES=0

pass() {
	printf '  bien   %s\n' "$1"
}

fail() {
	printf '  falta  %s\n' "$1"
	BOOTCAMP_FAILURES=$((BOOTCAMP_FAILURES + 1))
}

verdict() {
	if [ "$BOOTCAMP_FAILURES" -eq 0 ]; then
		echo "Reto superado."
		exit 0
	fi
	echo "Quedan $BOOTCAMP_FAILURES puntos por resolver."
	exit 1
}

# Prints the content of PATH at REV, or nothing when it does not exist.
show() {
	git cat-file -p "$1:$2" 2>/dev/null
}
