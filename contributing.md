# Contributing

## Readers

The repository has three readers, and each file is written for one of them.

| Reader | Reads |
| --- | --- |
| Participant | `readme.md`, `modules/`, and the challenge text through `bootcamp` |
| Teacher | `docs/teaching.md` and the slides, with their speaker notes |
| Maintainer | this file |

Keep teaching advice out of the modules and the challenge text. A participant
reads them alone, after the course.

## Layout

- `modules/` holds the theory, one file per module, written to the
  participant.
- `src/git_bootcamp/challenges/` holds each exercise (`M.N-name/`, for
  module M) and each challenge (`NN-name/`). The Python package installs them
  along with the `bootcamp` command. The id is the part before the first `-`.
- `src/git_bootcamp/course.txt` sets the course order and the module of each
  exercise and challenge. `bootcamp list` and `bootcamp next` follow it.
  Progress is a list of solved names in
  `$XDG_STATE_HOME/git-bootcamp/solved`.
- `src/git_bootcamp/cli.py` is the command. It uses only the Python 3.9
  standard library.
- `docs/teaching.md` holds the timetable and, for each challenge, the usual
  mistakes and the question a teacher asks.
- The lecture decks live in
  [risinghq/talks.rising.sh](https://github.com/risinghq/talks.rising.sh/tree/master/talks/git-bootcamp),
  Its readme explains how to write one.

## Writing an exercise or a challenge

An exercise asks for one thing a module teaches, and takes a few minutes. A
challenge combines several and takes 20 minutes or more. Both use the same four
files, and each needs a line in `course.txt` under its module.

- `setup.sh DIR` creates the repository in `DIR`. Use `isolate_git` and
  `commit` from `challenges/lib.sh`. They fix the identity, the date and the
  configuration, so two runs give the same hashes.
- `check.sh` runs inside the participant's directory. It calls `pass` or
  `fail` for each condition and ends with `verdict`.
- `readme.md` states the goal and how to start. Its first line is the title
  that `bootcamp list` shows. `bootcamp start` and `bootcamp show` print it.
- `hints.md` holds the hints that `bootcamp hint` prints. Its first line is
  `# Hints: ...`. A hint names a tool or asks a question. It never gives the
  command sequence that solves the task.
- An exercise's `readme.md` lists every condition its checker tests, so the
  participant knows what done means before starting.
- Check the final state of the repository. Do not check which commands the
  participant used, unless the challenge forbids one, as 01 does.
- If the checker stores answers, store them as hashes, as challenge 08 and
  exercise 1.3 do. Reading the checker must not be easier than solving the
  task. A checker that stores a commit or tree hash needs its `setup.sh` in the
  determinism test at the end of `test/run.sh`.
- Add a challenge's usual mistakes and a question to `docs/teaching.md`.

## Tests

```sh
mise run check
```

This runs shellcheck, shfmt and `test/run.sh`. The test creates each exercise
and challenge with the installed command, and checks that `bootcamp hint`
prints its hints and that the checker fails before any work. It also checks
that `course.txt` names every one exactly once, that `list` and `next` follow
progress, and that `setup.sh` gives the same hashes twice.

The solutions are not in this repository. Whoever holds them runs
`BOOTCAMP_SOLUTIONS=DIR mise run test`, with one `ID.sh` file per exercise and
challenge in `DIR` (`1.3.sh`, `05.sh`), and the test also checks that the
checker passes after each solution.

CI runs the same test with the solutions on git 2.39, the oldest supported
version, and on macOS, whose `/bin/bash` is 3.2. It reads them from the
`BOOTCAMP_SOLUTIONS_TGZ` secret, a base64 gzip tarball of `DIR`. Update the
secret when a solution changes:

```sh
tar -C DIR -czf - . | base64 -w0 | gh secret set BOOTCAMP_SOLUTIONS_TGZ
```

Pull requests from forks get no secrets, so CI runs them without solutions.

## Releasing

Participants install a tag, so a course keeps the same challenges while
master moves.

1. Set `version` in `pyproject.toml`.
2. Change the tag in the install lines of `readme.md` and
   `modules/00-setup.md`.
3. Merge, then tag the merge commit `vX.Y.Z` and push the tag.

## Design decisions

The course is for physicists who already write Python or C and have used git a
little: `add`, `commit`, `push`, and a fix copied from a forum when something
broke. They read code comfortably. The course treats git as a program they can
open.

- **Internals before workflow.** Module 2 comes before branches and undo.
  Reset, rebase and reflog are easy once a branch is a file with a hash and a
  commit is an object that never changes.
- **Checked challenges.** Each challenge builds a deterministic repository and
  a script checks the end state. Participants get feedback without waiting for
  the teacher, and CI runs every challenge.
- **Python in challenge 02.** Writing `hash-object -w` in about ten lines
  makes the object format stick. The checker runs it with only `python` on
  `PATH`, so it cannot call git.
- **Physics in the scenarios.** Constants, integrators, a harmonic oscillator
  and raw detector data make the challenges look like the participants' own
  repositories.
- **Pinned git version.** Source references use v2.53.0. When the pin moves,
  update every `file:line` in `modules/` and the questions and stored answers
  in challenge 08.
- **Course configuration.** Module 0 sets `pull.rebase`,
  `merge.conflictStyle zdiff3`, `rerere.enabled`, `push.autoSetupRemote` and
  others. Each one removes a default that confuses newcomers, and each is
  explained where it first matters.
- **filter-branch in challenge 07.** It ships with git, so the challenge needs
  no extra install. Module 5 recommends `git filter-repo` for real
  repositories.
- **Windows through WSL.** The challenges are bash scripts, and the
  challenge 02 checker needs symlinks.
- **Demo output from the build.** A deck's commands run when it builds, and
  the slides show their real output, hashes and graphs. A slide cannot drift
  from what git prints, and every demo runs on each build of the site.
- **Hints behind a command.** The task and the hints are separate files, so a
  participant tries first and asks for help on purpose.
