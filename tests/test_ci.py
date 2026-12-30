import unittest

from ci_targets import targets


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


if __name__ == "__main__":
    unittest.main()
