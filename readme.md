# git-bootcamp

> [!NOTE]
> The course now lives in
> [learn.rising.sh](https://github.com/risinghq/learn.rising.sh/tree/master/courses/git),
> where `rising` replaces the `bootcamp` command. New changes go there. A course
> already running on a `bootcamp` tag keeps working.

A git course for physicists who already program. It starts from what is
inside `.git`, reads the git source when the documentation runs out, and
practises with exercises and challenges that a script checks.

## Getting started

You need git 2.39 or later, Python 3.9 or later, and bash. On Windows, use
WSL. Install the challenge command with
[uv](https://docs.astral.sh/uv/getting-started/installation/):

```sh
uv tool install git+https://github.com/totallynotdavid/git-bootcamp@v0.3.0
```

The tag fixes the challenges for the length of a course. Your teacher names
the tag to install.

In any directory, create the first task you have not solved:

```sh
bootcamp next
cd 1.1-three-places
```

`next` prints the task. `bootcamp list` shows every exercise and challenge in
course order, with a mark on the ones you solved. `bootcamp start ID` creates
one by its id, such as `1.3` or `05`. Inside its directory:

| Command | What it does |
| --- | --- |
| `bootcamp check` | checks your work, one line per condition, and records it when it passes |
| `bootcamp show` | prints the task again |
| `bootcamp hint` | prints hints when you are stuck |
| `bootcamp reset` | deletes your attempt and creates it again |

To update the challenges, run `uv tool upgrade git-bootcamp`.

## Modules

| Module | Topic |
| --- | --- |
| [0. Setup](modules/00-setup.md) | install, identity, course configuration |
| [1. Everyday git](modules/01-everyday-git.md) | working tree, index and repository; commits; GitHub |
| [2. Inside git](modules/02-inside-git.md) | blobs, trees, commits and refs, byte by byte |
| [3. Branches and merge](modules/03-branches-and-merge.md) | pointers, merge, conflicts, rebase, push |
| [4. Undo and rescue](modules/04-undo-and-rescue.md) | reset, reflog, fsck, revert, stash, bisect |
| [5. Git in a research group](modules/05-git-in-a-research-group.md) | large data, notebooks, tags for papers |
| [6. Reading the git source](modules/06-reading-git-source.md) | from a command to its C function |

## Exercises and challenges

An exercise is a short task on one command, numbered by its module: 3.2
is the second exercise of module 3. Modules 1 to 5 have 18 exercises, and
each module's page lists its own. A challenge is a longer task that combines
a module's ideas:

| Challenge | What you practise |
| --- | --- |
| 01-commit-by-hand | a commit made only with plumbing commands |
| 02-object-in-python | `git hash-object -w` written in Python |
| 03-reflog-rescue | recover a deleted branch and a reset too far |
| 04-conflict | resolve a conflict by understanding both sides |
| 05-clean-rebase | turn four "wip" commits into one |
| 06-bisect | find the commit that broke a simulation |
| 07-large-data | remove data and binaries from the whole history |
| 08-read-the-source | answer questions by reading the git source |
| 09-shared-remote | publish work after a colleague pushed to the same branches |
| 10-split-commits | split uncommitted work into two commits with `git add -p` |

Each one is created in a new directory under the current one. Break it and
start over as often as you like.

## Teaching and contributing

To run the course, read [docs/teaching.md](docs/teaching.md). The lecture
decks, with speaker notes, are at <https://talks.rising.sh/git-bootcamp/>. To
change a
module or write a challenge, read [contributing.md](contributing.md).

## Sources

- MIXI's git course for new engineers (2025):
  [slides](https://speakerdeck.com/mixi_engineers/2025_new_grad_training_git_basic),
  [repository](https://github.com/mixigroup/2025BeginnerTrainingGit) and
  [video](https://www.youtube.com/watch?v=DTY3RBkXQBA). The idea of opening
  `.git` and unpacking the objects comes from there.
- [LiveOverflow](https://www.youtube.com/watch?v=wVknDjTgQoo): do not fear the
  source code, and answer questions by reading it.
- The [git v2.53.0](https://github.com/git/git/tree/v2.53.0) source. The file
  and line references in the modules are from that version.
