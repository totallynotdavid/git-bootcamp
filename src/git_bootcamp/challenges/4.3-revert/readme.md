# Revert a pushed commit

`Change the integrator to Euler` made the results worse, and the branch is
already shared. Undo that commit without rewriting history. Afterwards:

- `main` still holds all three commits, and one more on top;
- the new commit sets the integrator back to `rk4` and keeps `plot.py`.

Start with:

```sh
bootcamp start 4.3
cd 4.3-revert
git log --oneline
```

Run `bootcamp check` to check your work. If you are stuck, `bootcamp hint`
prints hints.
