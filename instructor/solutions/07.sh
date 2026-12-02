set -euo pipefail
FILTER_BRANCH_SQUELCH_WARNING=1 git filter-branch --index-filter \
	'git rm --quiet --cached --ignore-unmatch datos/crudo.bin a.out' \
	--prune-empty -- main >/dev/null
git update-ref -d refs/original/refs/heads/main
printf 'datos/\na.out\n' >.gitignore
git add .gitignore
git commit --quiet -m "Ignora los datos crudos y los ejecutables"
