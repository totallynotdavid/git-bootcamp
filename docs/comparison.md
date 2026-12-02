# Comparison with the sources

This course borrows from two sources. This file says what each one does, what
the course kept, what it changed, and why. It is for maintainers. Participant
material is in Spanish.

The sources, checked on 2026-12-02:

- **MIXI 2025 new-grad Git training.** The
  [slide deck](https://speakerdeck.com/mixi_engineers/2025_new_grad_training_git_basic)
  (117 slides), the
  [2025BeginnerTrainingGit](https://github.com/mixigroup/2025BeginnerTrainingGit)
  repository, and the [recorded session](https://www.youtube.com/watch?v=DTY3RBkXQBA)
  (1:51:37). Slide numbers below are deck pages. Timestamps are the video.
- **LiveOverflow,
  [Do you know this common Go vulnerability?](https://www.youtube.com/watch?v=wVknDjTgQoo)**
  (15:08). It is a security video, not a git course. The course takes its
  method.

## Shape

| | MIXI | git-bootcamp |
| --- | --- | --- |
| Audience | New-grad engineers joining a product company | Physicists who already program and have used git a little |
| Length | One day: 3.5 h of lecture, then a 3.5 h "Git Challenge" (slide 4) | Two 4-hour sessions, module 0 done at home (`docs/schedule.md`) |
| Material | Slides, read aloud by three instructors | Seven Markdown modules, typed live in a terminal |
| Hands-on | The Git Challenge, run by another team. Its tasks are not in the public repository | Eight challenges, each with a setup script and a checker |
| Internals depth | `cat-file` on unpacked objects | Hash an object in Python, commit with plumbing only, read git's C source |
| Team practice | About 35 minutes: git-flow, a GitHub tour, review culture (1:16:45 to 1:51:07) | Module 5: branches in a group, pull requests, review |

The MIXI repository holds two one-line text files, one per commit, and a
README that says to clone it and run `git unpack-objects` on its packfile. Everything else lives in the slides
and the talk. The Git Challenge is the hands-on half of the day, and its
material is not public, so this file cannot compare it.

## Topics side by side

| Topic | MIXI | git-bootcamp |
| --- | --- | --- |
| Why version control | Files named `書類_最終.pdf` (slides 8 to 10) | Skipped. The audience already uses git |
| Three areas, add, commit | Slides 13 to 17 | Module 1, with a table of which command copies from where to where |
| `add -p`, commit messages | Not covered | Module 1 |
| `switch` and `restore` | Shown, marked experimental, `checkout` taught first | Taught as the default. They left experimental status in git 2.51 |
| Merge, merge-base | Slide 35 | Module 3, with `paint_down_to_common` in `commit-reach.c` |
| `--ff-only`, `--no-ff` | Slide 39 | Module 3 |
| Conflicts | Line-based example | Module 3 and challenge 04, with `zdiff3` and `rerere` |
| Rebase, `rebase -i` | Slides 47 to 49 | Module 3 and challenge 05 |
| Force push | `--force-with-lease --force-if-includes` (slide 54) | Module 3, with `push.useForceIfIncludes` set in module 0 and the reflog check in `remote.c` |
| reset modes | A table of the layers each mode touches (slides 109 and 115) | Module 4, read from `builtin/reset.c` |
| reflog | Slide 45 | Module 4 and challenge 03 |
| cherry-pick, stash, revert, amend | Slides 55 to 58 | Module 4 |
| Hooks | Listed (slide 56) | Not taught on their own. Module 5 installs `nbstripout`, which is a hook |
| bisect | Not covered | Module 4 and challenge 06 |
| Large files, notebooks | Not covered | Module 5 and challenge 07 |
| Tags for reproducible results | A lightweight tag is a ref | Module 5: annotated tags and `git describe --dirty` in the output |
| git-flow | Explained in full, then "most teams don't use it" (1:24:50) | Module 5 names it and says why a research group does not need it |
| GitHub tour | Issues, Projects, Actions, security, settings (1:26:02) | Not covered. Participants find the tabs on their own |
| Review culture | HRT from *Team Geek* (1:33:29), clear text, draft and small PRs, self-review (1:44:16 to 1:47:56) | Module 5 |
| Reading git's source | Not covered | Every internals claim names a file and line in v2.53.0. Module 6 and challenge 08 |

## Internals

Both courses open with the same motivation. Slide 63 describes copying an
error message into a search engine and running the first command that comes
up. Knowing the object model lets you judge a fix before you run it (40:32).
Module 2 opens with the same idea.

Both correct the same misconceptions (slides 67 and 68): a commit stores a
diff, a branch only separates work, and reset erases changes. MIXI answers
them with diagrams. Its object-reuse diagram runs from C0 to C3 (slides 70 to
104), and `git rev-list --objects --all` lists every object (slide 88). Module
2 does the same with a second commit whose tree reuses an unchanged blob, and
names the object count `rev-list` prints. Module 4 answers reset.

MIXI stops at `cat-file`. It shows that the raw file is zlib data and then
switches to plumbing commands to read it (slide 76). The course goes one level
further in three places:

- Challenge 02 writes `hash-object -w` in Python with git off `PATH`, so the
  object format has to be understood, not recalled.
- Challenge 01 builds a commit with `write-tree`, `commit-tree` and
  `update-ref`, without `add` or `commit`.
- Module 2 shows `format_object_header` in `object-file.c`, where the null byte
  in `blob 11\0` comes from.

## Source code reading

The LiveOverflow video audits a Go key-value store from a CTF. Its lessons for
this course are about method:

- Behaviour and error messages reveal the implementation before you see the
  code (0:00 to 0:55).
- Once you have the source, read it for the line that decides the behaviour.
  The bug was one `=` where `:=` was needed. That made a shared variable and a
  race condition (9:17 to 12:33).
- Tools that resolve references, like "find all references" and a debugger,
  answer what reading alone misses (10:24 to 11:29).

Module 6 applies each one to git. You take an error message, find it with
`git grep`, follow it to the C function and `git blame` the line. `GIT_TRACE`
plays the debugger's role. Challenge 08 asks questions that only the source
answers. MIXI has no equivalent. Its internals explain git through diagrams
and never open git's code.

## Adopted from MIXI after this comparison

The first version of the course missed these. They are now in the modules:

- The motivation for internals, at the top of module 2.
- A commit as a full snapshot that reuses unchanged blobs, in module 2. The
  packfile section says that delta compression is storage, not the model.
- `--force-if-includes` and its reflog check, in modules 0 and 3.
- `merge --ff-only` and `--no-ff`, in module 3.
- Push early and open draft pull requests. This is the instructor's own
  first-year story at 1:37:16, where practising alone in a separate project
  hid the progress. It is in module 5.
- Pull request text with context, goal and verification, small pull requests,
  self-review, and review by question, in module 5.

## Left out on purpose

- **The GitHub feature tour.** Participants can find the tabs. A tour does not
  change how they use git.
- **git-flow in detail.** It suits products with several supported releases.
  Module 5 says that in two sentences.
- **Git's history (Linux and BitKeeper, 1:17:50).** It is a good story, but it
  does not change what a participant does.
- **Option reference slides (slides 55 to 58).** The modules teach a smaller
  set in context and point to `git help`.
- **`checkout` as the main command.** `switch` and `restore` each do one thing.

## What MIXI does better

- **Three voices.** Each instructor has their own section and favourite
  command. A two-session course with one instructor loses that variety.
- **A full afternoon of hands-on work.** MIXI gives the Git Challenge 3.5
  hours. This course gives its challenges about 3 hours across two sessions
  and leaves the rest as homework.
- **Diagrams.** The C0 to C3 sequence shows object reuse at a glance. The
  modules use one ASCII rebase diagram and text tables. Draw the diagrams on
  the board while typing.
