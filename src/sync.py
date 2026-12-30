"""Refresh common files in the standalone native flake templates."""

import json
from pathlib import Path

root = Path(__file__).resolve().parents[1]
common = root / "common"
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
