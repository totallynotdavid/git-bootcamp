# git-bootcamp

A git course for physicists who already program. It starts from what is
inside `.git`, reads the git source when the documentation runs out, and
practises with challenges that a script checks.

## Getting started

You need git 2.39 or later, Python 3.9 or later, and bash. On Windows, use
WSL. Install the challenge command with
[uv](https://docs.astral.sh/uv/getting-started/installation/):

```sh
uv tool install git+https://github.com/totallynotdavid/git-bootcamp@v0.2.0
```

The tag fixes the challenges for the length of a course. Your teacher names
the tag to install.

Create a challenge in any directory:

```sh
bootcamp list
bootcamp start 01
cd 01-commit-by-hand
```

`start` prints the task. Inside the challenge directory:

| Command | What it does |
| --- | --- |
| `bootcamp check` | checks your work, one line per condition |
| `bootcamp show` | prints the task again |
| `bootcamp hint` | prints hints when you are stuck |
| `bootcamp reset` | deletes your attempt and creates the challenge again |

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

## Challenges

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

`bootcamp start` creates each challenge in a new directory under the current
one. Break it and start over as often as you like.

## Teaching and contributing

To run the course, read [docs/teaching.md](docs/teaching.md). The lecture
decks, with speaker notes, are in [slides/](slides/readme.md) and online at
<https://totallynotdavid.github.io/git-bootcamp/>. To change a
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
