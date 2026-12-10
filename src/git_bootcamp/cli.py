"""The bootcamp command: lists, starts, shows, hints, checks and resets exercises and challenges."""

import argparse
import os
import re
import shutil
import subprocess
import sys
from importlib import metadata
from pathlib import Path

# The exercises and challenges ship inside the package. A wheel installs them
# as plain files, so bash can run their scripts from this path.
CHALLENGES = Path(__file__).parent / "challenges"
COURSE = Path(__file__).parent / "course.txt"

# Module 0's configuration needs git 2.37, and CI tests the course on 2.39.
# Older git fails on merge.conflictStyle=zdiff3 in every command that reads it.
MIN_GIT = (2, 39)


class BootcampError(Exception):
    """A problem the participant can fix. The message is shown as is."""


def course():
    """Returns the modules in order, as (title, [item names])."""
    modules = []
    for line in COURSE.read_text(encoding="utf-8").splitlines():
        line = line.strip()
        if not line or line.startswith("#"):
            continue
        header = re.fullmatch(r"(\d+) (\D.*)", line)
        if header:
            modules.append((f"{header[1]}. {header[2]}", []))
        else:
            modules[-1][1].append(line)
    return modules


def item_names():
    return [name for _, names in course() for name in names]


def item_id(name):
    """The short id a participant types: "1.3" or "03"."""
    return name.split("-", 1)[0]


def title(name):
    first = (CHALLENGES / name / "readme.md").read_text(encoding="utf-8").splitlines()[0]
    return first.lstrip("# ").strip()


def resolve(wanted):
    """Accepts "1.3", "3", "03" or the full name."""
    if wanted.isdigit():
        wanted = wanted.zfill(2)
    for name in item_names():
        if name == wanted or item_id(name) == wanted:
            return name
    raise BootcampError(f"There is no exercise or challenge '{wanted}'. Run: bootcamp list")


def solved_file():
    state = os.environ.get("XDG_STATE_HOME") or Path.home() / ".local" / "state"
    return Path(state) / "git-bootcamp" / "solved"


def solved():
    try:
        return set(solved_file().read_text(encoding="utf-8").split())
    except FileNotFoundError:
        return set()


def mark_solved(name):
    if name in solved():
        return
    path = solved_file()
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("a", encoding="utf-8") as out:
        out.write(name + "\n")


def find_attempt(name):
    """Finds the participant's directory for an item.

    With a name, it is ./NAME or the current directory when it is NAME. Without
    one, it is the nearest directory, from here up, named after an item.
    """
    here = Path.cwd()
    if name:
        for place in (here, *here.parents):
            if place.name == name:
                return name, place
        return name, here / name
    names = set(item_names())
    for place in (here, *here.parents):
        if place.name in names:
            return place.name, place
    raise BootcampError(
        "You are not inside an exercise or a challenge. Go into its directory or name it: bootcamp check 1.1"
    )


def run_script(name, script, cwd, *args):
    path = CHALLENGES / name / script
    return subprocess.run(["bash", str(path), *args], cwd=cwd).returncode


def create(name, target):
    if target.exists():
        raise BootcampError(
            f"{target} already exists. Run 'bootcamp reset {item_id(name)}' to start over."
        )
    if run_script(name, "setup.sh", target.parent, str(target)) != 0:
        raise BootcampError(f"Could not create {name}.")


def print_task(name, target, created):
    print((CHALLENGES / name / "readme.md").read_text(encoding="utf-8"))
    where = os.path.relpath(target)
    if created:
        print(f"Ready. Go into {name} and work there:\n  cd {where}")
    else:
        print(f"You already started {name}. Go in and continue:\n  cd {where}")
    print("Read the task again with 'bootcamp show' and check your work with 'bootcamp check'.")


def cmd_list(_args):
    done = solved()
    for module, names in course():
        print(module)
        for name in names:
            mark = "✓" if name in done else " "
            print(f"  {mark} {item_id(name):<4} {title(name)}")
    print(f"\n{len(done & set(item_names()))} of {len(item_names())} solved.")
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
    print_task(name, target, created=True)
    return 0


def next_unsolved():
    done = solved()
    return next((name for name in item_names() if name not in done), None)


def cmd_next(_args):
    name = next_unsolved()
    if name is None:
        print("You solved every exercise and challenge.")
        return 0
    # Inside an item's directory, the next one goes beside it.
    here = Path.cwd()
    base = here.parent if here.name in set(item_names()) else here
    target = base / name
    created = not target.exists()
    if created:
        create(name, target)
    print_task(name, target, created)
    return 0


def cmd_check(args):
    name, target = find_attempt(resolve(args.challenge) if args.challenge else None)
    if not target.is_dir():
        raise BootcampError(f"{target} does not exist. First run: bootcamp start {item_id(name)}")
    status = run_script(name, "check.sh", target)
    if status == 0:
        mark_solved(name)
        if next_unsolved():
            print("Run 'bootcamp next' for the next one.")
    return status


def cmd_reset(args):
    name, target = find_attempt(resolve(args.challenge) if args.challenge else None)
    inside = Path.cwd() == target or target in Path.cwd().parents
    if target.is_dir():
        shutil.rmtree(target)
    create(name, target)
    print(f"{name} created again in {target}")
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
        description=(
            "git-bootcamp exercises and challenges. Each one is a new directory "
            "where you run the command."
        ),
    )
    p.add_argument("--version", action="version", version=f"%(prog)s {metadata.version('git-bootcamp')}")
    sub = p.add_subparsers(dest="command", required=True, metavar="command")
    sub.add_parser("list", help="list everything, with what you solved").set_defaults(run=cmd_list)
    sub.add_parser("next", help="create the first one you have not solved").set_defaults(run=cmd_next)
    start = sub.add_parser("start", help="create exercise or challenge ID here")
    start.add_argument("challenge", metavar="ID")
    start.set_defaults(run=cmd_start)
    for verb, run, text in (
        ("show", cmd_show, "print the task"),
        ("hint", cmd_hint, "print hints for the task"),
        ("check", cmd_check, "check your solution"),
        ("reset", cmd_reset, "delete your work and create it again"),
    ):
        command = sub.add_parser(verb, help=f"{text}; without ID, the one you are in")
        command.add_argument("challenge", metavar="ID", nargs="?")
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
