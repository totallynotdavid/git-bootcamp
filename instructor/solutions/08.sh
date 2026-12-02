set -euo pipefail
sed -i.bak \
	-e 's/^1=$/1=4b825dc642cb6eb9a060e54bf8d69288fbee4904/' \
	-e 's/^2=$/2=Z_BEST_SPEED/' \
	-e 's/^3=$/3=die_if_unmerged_cache/' \
	-e 's/^4=$/4=gpgsig/' \
	respuestas.txt
rm respuestas.txt.bak
