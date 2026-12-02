"""The bootcamp command: lists, starts, shows, checks and resets challenges."""

import argparse
import re
import shutil
import subprocess
import sys
from pathlib import Path

# The challenges ship inside the package. A wheel installs them as plain files,
# so bash can run their scripts from this path.
CHALLENGES = Path(__file__).parent / "challenges"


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
    raise BootcampError(f"No existe el reto '{wanted}'. Usa: bootcamp list")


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
        "No estas dentro de un reto. Entra a su carpeta o di cual: bootcamp check 01"
    )


def run_script(name, script, cwd, *args):
    path = CHALLENGES / name / script
    return subprocess.run(["bash", str(path), *args], cwd=cwd).returncode


def create(name, target):
    if target.exists():
        raise BootcampError(
            f"Ya existe {target}. Usa 'bootcamp reset {name[:2]}' para empezar de cero."
        )
    if run_script(name, "setup.sh", target.parent, str(target)) != 0:
        raise BootcampError(f"No se pudo crear el reto {name}.")


def cmd_list(_args):
    for name in challenge_names():
        print(f"  {name}  {title(name)}")
    return 0


def cmd_show(args):
    name, _ = find_attempt(resolve(args.reto) if args.reto else None)
    print((CHALLENGES / name / "readme.md").read_text(encoding="utf-8"), end="")
    return 0


def cmd_start(args):
    name = resolve(args.reto)
    target = Path.cwd() / name
    create(name, target)
    print((CHALLENGES / name / "readme.md").read_text(encoding="utf-8"))
    print(f"Listo. Entra al reto y trabaja ahi:\n  cd {name}")
    print("Vuelve a leer el enunciado con 'bootcamp show' y revisa con 'bootcamp check'.")
    return 0


def cmd_check(args):
    name, target = find_attempt(resolve(args.reto) if args.reto else None)
    if not target.is_dir():
        raise BootcampError(f"No encuentro {target}. Primero: bootcamp start {name[:2]}")
    return run_script(name, "check.sh", target)


def cmd_reset(args):
    name, target = find_attempt(resolve(args.reto) if args.reto else None)
    inside = Path.cwd() == target or target in Path.cwd().parents
    if target.is_dir():
        shutil.rmtree(target)
    create(name, target)
    print(f"Reto {name} creado de nuevo en {target}")
    if inside:
        # The shell still points at the deleted directory.
        print(f"Tu terminal sigue en la carpeta borrada. Vuelve a entrar:\n  cd {target}")
    return 0


def parser():
    p = argparse.ArgumentParser(
        prog="bootcamp",
        description="Retos del git-bootcamp. Cada reto es una carpeta nueva donde ejecutas el comando.",
    )
    sub = p.add_subparsers(dest="command", required=True, metavar="comando")
    sub.add_parser("list", help="lista los retos").set_defaults(run=cmd_list)
    start = sub.add_parser("start", help="crea la carpeta del reto NN aqui")
    start.add_argument("reto", metavar="NN")
    start.set_defaults(run=cmd_start)
    for verb, run, text in (
        ("show", cmd_show, "muestra el enunciado"),
        ("check", cmd_check, "revisa tu solucion"),
        ("reset", cmd_reset, "borra tu trabajo y crea el reto de nuevo"),
    ):
        command = sub.add_parser(verb, help=f"{text}; sin NN usa el reto donde estas")
        command.add_argument("reto", metavar="NN", nargs="?")
        command.set_defaults(run=run)
    return p


def main(argv=None):
    args = parser().parse_args(argv)
    if shutil.which("bash") is None:
        print("Los retos necesitan bash. En Windows usa WSL.", file=sys.stderr)
        return 1
    try:
        return args.run(args)
    except BootcampError as problem:
        print(problem, file=sys.stderr)
        return 1
