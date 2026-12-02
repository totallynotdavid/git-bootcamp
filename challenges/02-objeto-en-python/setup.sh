set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"
isolate_git
new_repo "$1"
cat >"$1/blob.py" <<'EOF'
"""Guarda ARCHIVO como blob de git e imprime su hash. Uso: python blob.py ARCHIVO"""

import hashlib
import sys
import zlib
from pathlib import Path


def main(path):
    data = Path(path).read_bytes()
    # Completa aqui: encabezado, hash, compresion y escritura en .git/objects.


if __name__ == "__main__":
    main(sys.argv[1])
EOF
