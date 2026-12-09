# Contributing

## Layout

- `modules/` holds the theory, one file per module.
- `src/git_bootcamp/challenges/NN-name/` holds each challenge. The Python
  package installs them along with the `bootcamp` command.
- `src/git_bootcamp/cli.py` is the command. It uses only the Python 3.9
  standard library.

## Writing a challenge

- `setup.sh DIR` creates the repository in `DIR`. Use `isolate_git` and
  `commit` from `challenges/lib.sh`. They fix the identity, the date and the
  configuration, so two runs give the same hashes.
- `check.sh` runs inside the participant's directory. It calls `pass` or
  `fail` for each condition and ends with `verdict`.
- `readme.md` states the goal, how to start, and hints. Its first line is the
  title that `bootcamp list` shows.
- Check the final state of the repository. Do not check which commands the
  participant used, unless the challenge forbids one, as 01 does.
- If the checker stores answers, store them as hashes, as challenge 08 does.
  Reading the checker must not be easier than solving the challenge.

## Tests

```sh
mise run check
```

This runs shellcheck, shfmt and `test/run.sh`. The test creates each
challenge with the installed command, checks that the checker fails before
the challenge is solved, and checks that `setup.sh` gives the same hashes
twice.

The solutions are not in this repository. Whoever holds them runs
`BOOTCAMP_SOLUTIONS=DIR mise run test`, with one `NN.sh` file per challenge in
`DIR`, and the test also checks that the checker passes after each solution.
