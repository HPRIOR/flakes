# init-proj

Create a runnable project with a Nix build, development shell, tests, formatting,
GitHub Actions and an optional NixOS module. Requires Nix with flakes and
`nix-command` enabled on x86_64 Linux or Apple Silicon macOS.

```bash
nix profile install github:HPRIOR/flakes#init-proj
init-proj --list
init-proj --lang ocaml --name project_name
cd project_name
direnv allow
nix run
```

For a single invocation, use
`nix run github:HPRIOR/flakes -- --lang rust --name my-app`.
This replaces the former curl installer. From a checkout, use `nix run . -- --list`.

The installed command works offline. It creates a new directory, initializes
Git on main and stages the files including lockfiles. You make the first commit.
Existing destinations are refused. Use ASCII letters and digits with single
hyphens or underscores between words, starting with a letter. The directory
and installed command retain your spelling. Python modules and Clojure paths
use lowercase underscores. Clojure namespaces and Cabal packages use lowercase
hyphens. Each Cabal name component needs a letter.

| Language | Build | Development tools |
| --- | --- | --- |
| basic (alias minimal) | Bash | Bash language server, ShellCheck, Bats, shfmt |
| c | CMake and Ninja | clangd, clang-format, LLDB |
| clojure | clj-nix | Clojure CLI, clojure-lsp, clj-kondo, cljfmt |
| haskell | Cabal | GHC, HLS, HLint, Fourmolu |
| ocaml | opam-nix and Dune | ocamllsp, utop, ocamlformat, Alcotest |
| python | Hatchling | basedpyright, pytest, Ruff |
| roc | Roc | roc experimental-lsp, roc repl, roc fmt |
| rust | Crane and Fenix | rust-analyzer, nextest, Clippy, rustfmt |
| scheme | Steel Scheme | steel-language-server, Forge, Schemat |
| zig | Zig build | ZLS, zig fmt, LLDB |

## Working in a project

Each starter keeps its greeting in a library or module. The CLI prints the
result, and the unit test calls the library directly. Rust also has a separate
integration test in `tests/hello_world.rs`.

For example, in OCaml, edit `lib/greeting.ml` for the application logic,
`bin/main.ml` for the command and `test/test_greeting.ml` for the Alcotest
suite. Run `dune runtest` in the development shell or `nix flake check`.

Use `nix develop` or enable the direnv shell hook and run `direnv allow`.
The first build or shell may download dependencies. Run `nix build` to produce
`result/bin/<name>`, `nix run` to execute it, `nix fmt` to format and
`nix flake check` to test. Stage new files before building.
Pushes and pull requests run on Linux and macOS with Magic Nix Cache.

Import a generated flake input into a NixOS configuration as follows.

```nix
{
  imports = [ inputs.project_name.nixosModules.default ];
  programs.project_name.enable = true;
  # programs.project_name.package = pkgs.myPackage;
}
```

For the unpersonalized example in the current directory use
`nix flake init -t github:HPRIOR/flakes#rust`. All languages and `#minimal`
are available this way. Native templates use sample names and leave Git setup to you.

## Protect `main` on GitHub

In a generated project, the optional ruleset requires a pull request, resolved conversations and
passing Linux and macOS builds against the latest `main`. No reviewer approval
is required. It blocks force pushes, branch deletion and merge commits.
The personal repository owner or organization owners can bypass these rules.

After pushing `main` and running CI, enable squash or rebase merging in GitHub.
From the generated project root, run this **once** with `jq` and the GitHub CLI signed
in with repository administration write access. Check the repository shown by
`gh repo view` first. The command creates an active ruleset on that repository.

```sh
owner=$(gh api 'repos/{owner}/{repo}' --jq '.owner') &&
jq --argjson owner "$owner" '
  if $owner.type == "User" then
    .bypass_actors = [{actor_type: "User", actor_id: $owner.id, bypass_mode: "always"}]
  elif $owner.type == "Organization" then .
  else error("Unknown repository owner type") end
' .github/rulesets/main.json |
  gh api --method POST 'repos/{owner}/{repo}/rulesets' --input -
```

Committing the file alone leaves GitHub settings unchanged. If you rename
the CI jobs, update the required check names in the file and on GitHub.

## Maintaining templates

Run `nix develop` at the repository root or run `direnv allow` with the direnv
shell hook enabled. The shell includes the local `init-proj`, Python, Git,
Ruff, nixd, nixfmt, treefmt, actionlint and ShellCheck. After editing templates,
stage new files and run `direnv reload` or re-enter `nix develop` to refresh
the bundled templates.

Edit shared files in `common/`, extra flake inputs in `src/inputs/` and
language files and project READMEs in `templates/<lang>/`. Each README is
maintained alongside its project so it can describe the actual tools, tests
and source files. Run `python3 src/sync.py` to refresh
the standalone copies. Keep the example identifiers `sampleapp`, `sample_app`
and `sample-app` for substitution. Register new languages in `languages.json`
and add their tool checks to `tests/project.sh`.

Run `nix flake update` in the root or individual templates and commit the
tested locks. Keep the Rust toolchain hash aligned with rust-toolchain.toml.
Regenerate deps-lock.json after changing deps.edn with
`nix run github:jlesquembre/clj-nix#deps-lock`. The OCaml template pins
opam-nix's Nixpkgs separately for opam2json compatibility.

Stage changes, then run `nix flake check` for the CLI tests and
`bash tests/project.sh rust` for a generated project. CI checks shared files
once, then uses one build runner each for Linux and macOS. Each runner tests
the initializer and selected languages in sequence, continues after failures,
and reports all failed targets at the end. Changes under
`templates/<lang>/` or `src/inputs/<lang>` select just those languages on
Linux and macOS. Shared changes or an unavailable comparison run all languages.
Markdown and `docs/` changes alone skip the Nix jobs. Run `python3 tests/test_ci.py`
to test target selection and execution.
