"""The bootcamp command: lists, starts, shows, hints, checks and resets challenges."""

import argparse
import re
import shutil
import subprocess
import sys
from importlib import metadata
from pathlib import Path

# The challenges ship inside the package. A wheel installs them as plain files,
# so bash can run their scripts from this path.
CHALLENGES = Path(__file__).parent / "challenges"

# Module 0's configuration needs git 2.37, and CI tests the course on 2.39.
# Older git fails on merge.conflictStyle=zdiff3 in every command that reads it.
MIN_GIT = (2, 39)


class BootcampError(Exception):
    """A problem the participant can fix. The message is shown as is."""


def challenge_names():
    return sorted(p.name for p in CHALLENGES.iterdir() if re.match(r"\d\d-", p.name))


def title(name):
    first = (CHALLENGES / name / "readme.md").read_text(encoding="utf-8").splitlines()[0]
    return first.lstrip("# ").strip()


def resolve(wanted):
    """Accepts "3", "03" or the full challenge name."""
    if wanted.isdigit():
        wanted = wanted.zfill(2)
    for name in challenge_names():
        if name == wanted or name.startswith(wanted + "-"):
            return name
    raise BootcampError(f"There is no challenge '{wanted}'. Run: bootcamp list")


def find_attempt(name):
    """Finds the participant's directory for a challenge.

    With a name, it is ./NAME or the current directory when it is NAME. Without
    one, it is the nearest directory, from here up, named after a challenge.
    """
    here = Path.cwd()
    if name:
        for place in (here, *here.parents):
            if place.name == name:
                return name, place
        return name, here / name
    names = set(challenge_names())
    for place in (here, *here.parents):
        if place.name in names:
            return place.name, place
    raise BootcampError(
        "You are not inside a challenge. Go into its directory or name it: bootcamp check 01"
    )


def run_script(name, script, cwd, *args):
    path = CHALLENGES / name / script
    return subprocess.run(["bash", str(path), *args], cwd=cwd).returncode


def create(name, target):
    if target.exists():
        raise BootcampError(
            f"{target} already exists. Run 'bootcamp reset {name[:2]}' to start over."
        )
    if run_script(name, "setup.sh", target.parent, str(target)) != 0:
        raise BootcampError(f"Could not create challenge {name}.")


def cmd_list(_args):
    for name in challenge_names():
        print(f"  {name}  {title(name)}")
    return 0


def print_file(args, filename):
    name, _ = find_attempt(resolve(args.challenge) if args.challenge else None)
    print((CHALLENGES / name / filename).read_text(encoding="utf-8"), end="")
    return 0


def cmd_show(args):
    return print_file(args, "readme.md")


def cmd_hint(args):
    return print_file(args, "hints.md")


def cmd_start(args):
    name = resolve(args.challenge)
    target = Path.cwd() / name
    create(name, target)
    print((CHALLENGES / name / "readme.md").read_text(encoding="utf-8"))
    print(f"Ready. Go into the challenge and work there:\n  cd {name}")
    print("Read the task again with 'bootcamp show' and check your work with 'bootcamp check'.")
    return 0


def cmd_check(args):
    name, target = find_attempt(resolve(args.challenge) if args.challenge else None)
    if not target.is_dir():
        raise BootcampError(f"{target} does not exist. First run: bootcamp start {name[:2]}")
    return run_script(name, "check.sh", target)


def cmd_reset(args):
    name, target = find_attempt(resolve(args.challenge) if args.challenge else None)
    inside = Path.cwd() == target or target in Path.cwd().parents
    if target.is_dir():
        shutil.rmtree(target)
    create(name, target)
    print(f"Challenge {name} created again in {target}")
    if inside:
        # The shell still points at the deleted directory.
        print(f"Your shell is still in the deleted directory. Go in again:\n  cd {target}")
    return 0


def git_version():
    """Returns git's (major, minor), or None when git is missing or unreadable."""
    try:
        out = subprocess.run(["git", "--version"], capture_output=True, text=True).stdout
    except OSError:
        return None
    found = re.search(r"(\d+)\.(\d+)", out)
    return (int(found[1]), int(found[2])) if found else None


def warn_old_git():
    version = git_version()
    if version is None:
        print("git is not installed. See modules/00-setup.md.", file=sys.stderr)
    elif version < MIN_GIT:
        have = ".".join(map(str, version))
        need = ".".join(map(str, MIN_GIT))
        print(
            f"Your git is {have}. The course needs {need} or later. "
            "See 'Install git and Python' in modules/00-setup.md.",
            file=sys.stderr,
        )


def parser():
    p = argparse.ArgumentParser(
        prog="bootcamp",
        description="git-bootcamp challenges. Each challenge is a new directory where you run the command.",
    )
    p.add_argument("--version", action="version", version=f"%(prog)s {metadata.version('git-bootcamp')}")
    sub = p.add_subparsers(dest="command", required=True, metavar="command")
    sub.add_parser("list", help="list the challenges").set_defaults(run=cmd_list)
    start = sub.add_parser("start", help="create the directory for challenge NN here")
    start.add_argument("challenge", metavar="NN")
    start.set_defaults(run=cmd_start)
    for verb, run, text in (
        ("show", cmd_show, "print the task"),
        ("hint", cmd_hint, "print hints for the task"),
        ("check", cmd_check, "check your solution"),
        ("reset", cmd_reset, "delete your work and create the challenge again"),
    ):
        command = sub.add_parser(verb, help=f"{text}; without NN, the challenge you are in")
        command.add_argument("challenge", metavar="NN", nargs="?")
        command.set_defaults(run=run)
    return p


def main(argv=None):
    args = parser().parse_args(argv)
    if shutil.which("bash") is None:
        print("The challenges need bash. On Windows, use WSL.", file=sys.stderr)
        return 1
    warn_old_git()
    try:
        return args.run(args)
    except BootcampError as problem:
        print(problem, file=sys.stderr)
        return 1
