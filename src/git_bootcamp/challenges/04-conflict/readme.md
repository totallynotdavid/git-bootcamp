# A conflict you have to understand

Two people changed `constants.py` at the same time:

- On `codata-2018`, one of them put in the exact CODATA 2018 values.
- On `main`, the other documented each constant and added `G`.

Merge `codata-2018` into `main` with `git merge`. The result must keep both
intentions: the CODATA 2018 values, the comments from `main` and the constant
`G`.

Start with:

```sh
bootcamp start 04
cd 04-conflict
```

## Before you resolve it

- Find the common ancestor with `git merge-base main codata-2018` and read the
  file at that commit with `git show BASE:constants.py`.
- Run `git config merge.conflictStyle zdiff3` and repeat the merge. The
  conflict now shows three versions: yours, the base and theirs.
- During the conflict, `git ls-files --stage` shows stages 1, 2 and 3 of
  `constants.py`. Read each one with `git show :1:constants.py`.
- If you get it wrong, `git merge --abort` puts everything back.
