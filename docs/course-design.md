# Course design

This file records why the course has its current shape. Participant material is
in Spanish. This file is for maintainers.

## Audience

Physicists who already write Python or C and have used git a little:
`add`, `commit`, `push`, and a fix copied from a forum when something broke.
They are comfortable reading code. The course treats git as a program they can
open, not as a set of incantations.

## Sources

The course builds on MIXI's 2025 new-grad Git training and on LiveOverflow's
habit of reading the source. [comparison.md](comparison.md) compares the course
with both, topic by topic, and lists what was kept, changed and left out.

## Decisions

- **Internals before workflow depth.** Module 2 comes before branching and
  undo because reset, rebase and reflog are easy once a branch is a file with
  a hash and a commit is an immutable object.
- **Checked challenges.** Each challenge builds a deterministic repository
  (fixed identity, dates and config) and a script checks the end state. The
  instructor can run all of them in CI with `mise run check`, and participants
  get feedback without waiting for the instructor.
- **Python in challenge 02.** Writing `hash-object -w` in about ten lines is
  the fastest way to make the object format stick. The checker runs it with
  only `python` on `PATH` so it cannot shell out to git.
- **Physics in the scenarios.** Constants, integrators, a harmonic oscillator
  and raw detector data make the challenges look like the participants' own
  repositories.
- **Pinned git version.** Source references use v2.53.0. When the pin moves,
  update every `file:line` in `modules/` and the questions in challenge 08,
  then rerun `instructor/solutions/08.sh` against the new answers.
- **Course config.** Module 0 sets `pull.rebase`, `merge.conflictStyle zdiff3`,
  `rerere.enabled`, `push.autoSetupRemote` and others. Each one removes a
  default that confuses newcomers, and each is explained where it first
  matters.
- **filter-branch in challenge 07.** It ships with git, so the challenge needs
  no extra install. Module 5 tells participants to use `git filter-repo` on
  real repositories.
- **Windows through WSL.** The challenges are bash scripts and the
  challenge 02 checker needs symlinks.
