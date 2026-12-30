"""Run the selected CI targets sequentially on one platform."""

import json
import os
import subprocess


def run_targets(targets):
    failed = []
    for target in targets:
        if target == "initializer":
            command = ["nix", "flake", "check", "-L", "--no-update-lock-file"]
        else:
            command = ["bash", "tests/project.sh", target]

        print(f"::group::{target}", flush=True)
        result = subprocess.run(command, check=False)
        print("::endgroup::", flush=True)
        if result.returncode:
            failed.append(target)

    if failed:
        print(f"::error::Failed targets: {', '.join(failed)}")
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(run_targets(json.loads(os.environ["TARGETS"])))
