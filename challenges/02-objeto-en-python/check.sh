set -uo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"

python=$(command -v "$(python_cmd)")
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT

# blob.py runs with a PATH that holds only Python, so it cannot call git.
mkdir "$scratch/bin"
ln -s "$python" "$scratch/bin/python"

try() {
	local label=$1 file=$2 expected printed
	expected=$(git hash-object "$file")
	rm -f ".git/objects/${expected:0:2}/${expected:2}"
	printed=$(PATH="$scratch/bin" python blob.py "$file" 2>&1 | tail -n 1)
	if [ "$printed" != "$expected" ]; then
		fail "$label: blob.py imprimio '$printed' y git calcula $expected"
		return
	fi
	if ! git cat-file -p "$expected" 2>/dev/null | cmp -s - "$file"; then
		fail "$label: git no puede leer el objeto que escribiste"
		return
	fi
	pass "$label: $expected"
}

printf 'hola mundo\n' >"$scratch/texto"
: >"$scratch/vacio"
"$python" -c 'import sys; sys.stdout.buffer.write(bytes(range(256)) * 40)' >"$scratch/binario"

try "texto" "$scratch/texto"
try "archivo vacio" "$scratch/vacio"
try "binario de 10 KB" "$scratch/binario"

verdict
