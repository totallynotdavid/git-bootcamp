set -euo pipefail
cat >blob.py <<'EOF'
"""Guarda ARCHIVO como blob de git e imprime su hash. Uso: python blob.py ARCHIVO"""

import hashlib
import sys
import zlib
from pathlib import Path


def main(path):
    data = Path(path).read_bytes()
    raw = b"blob " + str(len(data)).encode() + b"\0" + data
    digest = hashlib.sha1(raw).hexdigest()
    target = Path(".git/objects") / digest[:2] / digest[2:]
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_bytes(zlib.compress(raw))
    print(digest)


if __name__ == "__main__":
    main(sys.argv[1])
EOF
