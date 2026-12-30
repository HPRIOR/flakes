"""Refresh shared files and direct input pins in the standalone templates."""

import json
from pathlib import Path

root = Path(__file__).resolve().parents[1]
common = root / "common"


def direct_input(lock, name):
    nodes = lock["nodes"]
    return nodes[nodes[lock["root"]]["inputs"][name]]


def sync_pins(target, shared):
    # Resolve through the root edges. In clj-nix, "nixpkgs" is a transitive
    # input and the template's own Nixpkgs node is named "nixpkgs_2".
    path = target / "flake.lock"
    lock = json.loads(path.read_text())
    for name in ("nixpkgs", "treefmt-nix"):
        node = direct_input(lock, name)
        source = direct_input(shared, name)
        if any(node.get(key) != source.get(key) for key in ("original", "inputs")):
            raise ValueError(f"Reconcile {name} inputs in {path} with the root flake")
        node["locked"] = source["locked"]
    path.write_text(json.dumps(lock, indent=2) + "\n")


shared = json.loads((root / "flake.lock").read_text())
for lang in json.loads((root / "languages.json").read_text()):
    target = root / "templates" / lang
    for source in common.rglob("*"):
        if source.is_file():
            dest = target / source.relative_to(common)
            dest.parent.mkdir(parents=True, exist_ok=True)
            text = source.read_text()
            if dest.name == "flake.nix":
                extra = root / "src" / "inputs" / lang
                text = text.replace(
                    "    # Extra inputs\n", extra.read_text() if extra.exists() else ""
                )
            dest.write_text(text)
    sync_pins(target, shared)
