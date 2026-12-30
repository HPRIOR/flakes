import io
import unittest
from unittest.mock import Mock, call, patch

from ci_targets import targets
from run_ci import run_targets


class MatrixSelection(unittest.TestCase):
    languages = ("c", "python", "rust")

    def test_docs_only(self):
        self.assertEqual(
            targets(
                ["README.md", "templates/c/README.md", "docs/img.png"], self.languages
            ),
            [],
        )

    def test_combines_language_changes(self):
        paths = [
            "src/inputs/rust",
            "templates/python/pyproject.toml",
            "templates/rust/Cargo.lock",
            "templates/c/README.md",
        ]
        self.assertEqual(
            targets(paths, self.languages), ["initializer", "python", "rust"]
        )

    def test_full_matrix(self):
        for path in (
            "common/.envrc",
            "src/init_proj.py",
            "flake.lock",
            "languages.json",
            ".github/workflows/ci.yml",
            "templates/removed/main.c",
        ):
            with self.subTest(path=path):
                self.assertEqual(
                    targets(["templates/c/src/main.c", path], self.languages),
                    ["initializer", *self.languages],
                )
        self.assertEqual(
            targets(None, self.languages), ["initializer", *self.languages]
        )


@patch("sys.stdout", new_callable=io.StringIO)
@patch("run_ci.subprocess.run")
class TargetExecution(unittest.TestCase):
    def test_success(self, run, output):
        run.return_value.returncode = 0
        self.assertEqual(run_targets(["rust"]), 0)
        self.assertEqual(output.getvalue(), "::group::rust\n::endgroup::\n")

    def test_continues_and_reports_all_failures(self, run, output):
        run.side_effect = [Mock(returncode=code) for code in (1, 0, 2)]
        self.assertEqual(run_targets(["initializer", "c", "rust"]), 1)
        self.assertEqual(
            run.call_args_list,
            [
                call(
                    ["nix", "flake", "check", "-L", "--no-update-lock-file"],
                    check=False,
                ),
                call(["bash", "tests/project.sh", "c"], check=False),
                call(["bash", "tests/project.sh", "rust"], check=False),
            ],
        )
        self.assertTrue(
            output.getvalue().endswith("::error::Failed targets: initializer, rust\n")
        )


if __name__ == "__main__":
    unittest.main()
