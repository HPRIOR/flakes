"""Select the repository CI jobs from the paths changed on GitHub."""

import json
import os
import subprocess
from pathlib import Path


def changed_paths(base, default_branch):
    def git(*args):
        return subprocess.check_output(["git", *args], text=True).strip("\n")

    try:
        # New branches have no previous push. Compare against their fork point.
        if base == "0" * 40:
            base = git("merge-base", "HEAD", f"origin/{default_branch}")
            if base == git("rev-parse", "HEAD"):
                return None
        if not base:
            return None
        # The PR checkout is GitHub's merge commit. Compare it with its base.
        diff = git("diff", "--no-renames", "--name-only", "-z", base, "HEAD", "--")
        return diff.split("\0")[:-1]
    except subprocess.CalledProcessError:
        # A force push can make the old commit unavailable.
        return None


def targets(paths, languages):
    if paths is None:
        return ["initializer", *languages]

    selected = set()
    for path in paths:
        if path.endswith(".md") or path.startswith("docs/"):
            continue
        parts = path.split("/")
        if parts[0] == "templates" and len(parts) >= 3 and parts[1] in languages:
            selected.add(parts[1])
        elif (
            parts[:2] == ["src", "inputs"] and len(parts) == 3 and parts[2] in languages
        ):
            selected.add(parts[2])
        else:
            return ["initializer", *languages]

    return ["initializer", *sorted(selected)] if selected else []


if __name__ == "__main__":
    registry = json.loads(Path("languages.json").read_text())
    paths = changed_paths(os.environ["BASE_SHA"], os.environ["DEFAULT_BRANCH"])
    print("targets=" + json.dumps(targets(paths, registry)))
