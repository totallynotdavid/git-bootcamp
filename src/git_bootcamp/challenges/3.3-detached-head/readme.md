# A commit on a detached HEAD

Someone checked out a commit, tried a smaller time step and committed it. No
branch points at that commit, so it is lost as soon as you switch away. Save
it on a new branch `small-step`, then go back to `main`. Afterwards:

- `small-step` points at `Try a smaller time step`;
- you are on `main`, and `main` has not moved.

Start with:

```sh
bootcamp start 3.3
cd 3.3-detached-head
git status
```

Run `bootcamp check` to check your work. If you are stuck, `bootcamp hint`
prints hints.
