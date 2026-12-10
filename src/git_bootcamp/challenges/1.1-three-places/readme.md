# Working tree, index and repository

You left the repository with three changes, each in a different state:

- `readme.md` explains how to run the fit. This change is staged, and you
  want it.
- `notes.txt` is your scratch file. You staged it by mistake.
- `fit.py` has an experiment with a smaller starting width. It did not work.

Make one commit, `Explain how to run the fit`, with only the `readme.md`
change. Afterwards:

- `notes.txt` is still on disk, and it is not staged.
- `fit.py` is the same as in the last commit.

Start with:

```sh
bootcamp start 1.1
cd 1.1-three-places
git status
```

Run `bootcamp check` to check your work. If you are stuck, `bootcamp hint`
prints hints.
