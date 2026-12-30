import json
import subprocess
import tempfile
import unittest
from pathlib import Path


class Initializer(unittest.TestCase):
    def setUp(self):
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.root = Path(directory.name)

    def cli(self, *args, check=True):
        return subprocess.run(
            ["init-proj", *args],
            cwd=self.root,
            text=True,
            capture_output=True,
            check=check,
        )

    def test_templates(self):
        listing = self.cli("--list").stdout
        languages = "basic c clojure haskell ocaml python roc rust scheme zig minimal"
        for lang in languages.split():
            with self.subTest(lang=lang):
                self.assertIn(lang, listing)
                name = f"Demo-{lang}_app2"
                self.cli("--lang", lang, "--name", name)
                root = self.root / name

                def git(*args, root=root):
                    return subprocess.check_output(
                        ["git", *args], cwd=root, text=True
                    ).strip()

                self.assertEqual(git("branch", "--show-current"), "main")
                self.assertFalse(git("rev-list", "--all"))
                self.assertFalse(git("diff", "--name-only"))
                files = git("ls-files").splitlines()
                for path in [
                    "flake.lock",
                    ".envrc",
                    ".github/workflows/ci.yml",
                    ".github/rulesets/main.json",
                    "nix/module.nix",
                    "nix/apps.nix",
                ]:
                    self.assertIn(path, files)
                for path in files:
                    self.assertNotRegex(
                        path + (root / path).read_text(), r"sample[-_]?app"
                    )
                self.assertIn(name, (root / "flake.nix").read_text())
                json.loads((root / "flake.lock").read_text())
                if lang == "rust":
                    self.assertIn("src/lib/lib.rs", files)
                    self.assertEqual(
                        [f for f in files if f.startswith("tests/")],
                        ["tests/hello_world.rs"],
                    )
                if lang == "python":
                    self.assertIn("src/demo_python_app2/__init__.py", files)
                if lang == "ocaml":
                    self.assertIn(name + ".opam", files)
                    self.assertIn("lib/greeting.ml", files)
                    self.assertIn("bin/main.ml", files)
                    self.assertIn("test/test_greeting.ml", files)

    def test_rejections(self):
        (self.root / "taken").mkdir()
        for name in ("taken", "1bad", "../escape", "two words", ""):
            self.assertNotEqual(
                self.cli("--lang", "c", "--name", name, check=False).returncode, 0
            )
        self.assertNotEqual(
            self.cli("--lang", "unknown", "--name", "test", check=False).returncode, 0
        )
        self.assertEqual(list(self.root.rglob("*")), [self.root / "taken"])


if __name__ == "__main__":
    unittest.main()
