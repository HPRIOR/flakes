"""Render one bundled example into a new Git working tree."""

import argparse
import json
import keyword
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

TOKEN = re.compile("sampleapp|sample_app|sample-app")


def identifiers(parser, lang, name):
    if not re.fullmatch(r"[a-zA-Z][a-zA-Z0-9]*(?:[-_][a-zA-Z0-9]+)*", name):
        parser.error(
            "use letters and digits starting with a letter, separated by - or _"
        )
    module = name.lower().replace("-", "_")
    slug = module.replace("_", "-")
    if lang == "python" and keyword.iskeyword(module):
        parser.error("choose a name that is not a Python keyword")
    if lang == "haskell" and any(word.isdigit() for word in slug.split("-")):
        parser.error("each Cabal name component needs a letter")
    if lang == "rust" and name in {"build", "deps", "examples", "incremental"}:
        parser.error("reserved Cargo binary name")
    return {"sampleapp": name, "sample-app": slug, "sample_app": module}


def initialize(source, target, names):
    def render(text):
        return TOKEN.sub(lambda match: names[match.group()], text)

    target.mkdir()
    try:
        for path in source.rglob("*"):
            if not path.is_file():
                continue
            dest = target / render(str(path.relative_to(source)))
            dest.parent.mkdir(parents=True, exist_ok=True)
            if path.name in {"flake.lock", "deps-lock.json"}:
                shutil.copyfile(path, dest)
            else:
                dest.write_text(render(path.read_text()))
            dest.chmod(0o755 if path.stat().st_mode & 0o111 else 0o644)

        # A caller inside a Git hook may have an explicit repository or index.
        env = os.environ.copy()
        for key in (
            "GIT_DIR",
            "GIT_WORK_TREE",
            "GIT_INDEX_FILE",
            "GIT_COMMON_DIR",
            "GIT_OBJECT_DIRECTORY",
            "GIT_ALTERNATE_OBJECT_DIRECTORIES",
        ):
            env.pop(key, None)
        subprocess.run(
            ["git", "init", "-q", "-b", "main"], cwd=target, check=True, env=env
        )
        subprocess.run(["git", "add", "--force", "."], cwd=target, check=True, env=env)
    except BaseException:
        shutil.rmtree(target)
        raise


def main(templates, registry, *argv):
    languages = json.loads(Path(registry).read_text())
    parser = argparse.ArgumentParser(prog="init-proj", allow_abbrev=False)
    parser.add_argument("--list", action="store_true", help="list available templates")
    parser.add_argument("--lang", choices=[*languages, "minimal"])
    parser.add_argument("--name", help="project and new directory name")
    args = parser.parse_args(argv)
    if args.list:
        for lang, description in languages.items():
            print(f"{lang:10} {description}")
        print("\nminimal is an alias for basic")
        return
    if not args.lang or not args.name:
        parser.error("--lang and --name are required")
    lang = "basic" if args.lang == "minimal" else args.lang
    names = identifiers(parser, lang, args.name)
    try:
        initialize(Path(templates) / lang, Path(args.name), names)
    except (OSError, subprocess.CalledProcessError) as error:
        parser.exit(1, f"init-proj: {error}\n")
    print(
        f"Created {args.name} on main with files staged.\n"
        f"  cd {args.name}\n  direnv allow\n  nix build\n  nix run\n  nix run .#test\n  nix flake check"
    )


if __name__ == "__main__":
    main(*sys.argv[1:])
