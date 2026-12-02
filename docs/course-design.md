# Course design

This file records why the course has its current shape. Participant material is
in Spanish. This file is for maintainers.

## Audience

Physicists who already write Python or C and have used git a little:
`add`, `commit`, `push`, and a fix copied from a forum when something broke.
They are comfortable reading code. The course treats git as a program they can
open, not as a set of incantations.

## Sources

**MIXI 2025 new-grad Git training.** The slides, the
[2025BeginnerTrainingGit](https://github.com/mixigroup/2025BeginnerTrainingGit)
repository and the recorded session. Kept:

- The two-part shape: everyday use first, then internals.
- The motivation for internals: copying an error message into a search
  engine fails because the case is never quite the same. Knowing the object
  model lets you judge a fix before you run it.
- The misconceptions to correct: a commit stores a diff from its parent, a
  branch only separates work, reset erases changes. Modules 2 and 4 answer
  each one.
- Opening `.git/objects` and unpacking the packfile with
  `git unpack-objects` so loose objects can be read by hand.
- Reset explained as rewriting HEAD, the index and the working tree, one more
  layer per mode. Module 4 adds the source for it.
- Reflog as the safety net after a bad reset or rebase.

Changed or dropped:

- The opening on versioning by file name (`final_v2.pdf`). The audience
  already uses git.
- `checkout` for both switching and restoring. The modules use `switch` and
  `restore`, which do one thing each.
- `push --force` after a rebase. The modules teach `--force-with-lease`.
- The option reference slides. The modules teach a smaller set in context and
  point to `git help`.
- Added what MIXI's audience did not need: large data, notebooks, tags for
  papers, bisect, and reading git's C source.

**LiveOverflow.** The style, not a topic: when the explanation runs out, open
the source and find the line that decides the behaviour. Every internals claim
in the modules names a file and line in git v2.53.0, and challenge 08 can only
be answered from the source.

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
