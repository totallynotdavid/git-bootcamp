# Rebase and a clean history

The branch `rk4` has four commits with messages like `wip` and `fix typo`.
Meanwhile, `main` moved ahead by two commits.

Get `rk4` ready for review:

- One commit on top of the tip of `main`.
- The message `Add the RK4 integrator`.
- The files on `rk4` stay as they were.
- `main` does not change.

Start with:

```sh
bootcamp start 05
cd 05-clean-rebase
```

Run `bootcamp check` to check your work. If you are stuck, `bootcamp hint`
prints hints.
