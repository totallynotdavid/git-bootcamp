set -euo pipefail
hola=$(printf 'hola mundo\n' | git hash-object -w --stdin)
medida=$(printf 't,x\n0,0\n1,4.9\n' | git hash-object -w --stdin)
git update-index --add --cacheinfo "100644,$hola,hola.txt"
git update-index --add --cacheinfo "100644,$medida,datos/medida.csv"
tree=$(git write-tree)
commit=$(echo "Primer commit sin porcelana" | git commit-tree "$tree")
git update-ref refs/heads/main "$commit"
# Five objects: two blobs, the datos tree, the root tree and the commit.
