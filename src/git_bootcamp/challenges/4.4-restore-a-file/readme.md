# Restore a file from an old commit

`Refactor spectrum.py` broke the peak finder, and two commits came after it.
Bring back `spectrum.py` as it was before the refactor, keep the readme and
the tests, and commit the result. Afterwards:

- `main` holds one new commit on top of `Add the tests`;
- that commit holds `spectrum.py` from before the refactor.

Start with:

```sh
bootcamp start 4.4
cd 4.4-restore-a-file
git log --oneline -- spectrum.py
```

Run `bootcamp check` to check your work. If you are stuck, `bootcamp hint`
prints hints.
