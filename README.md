# init-proj

Create a runnable project with a Nix build, development shell, tests, formatting,
GitHub Actions and an optional NixOS module. Requires Nix with flakes and
`nix-command` enabled on x86_64 Linux or Apple Silicon macOS.

```bash
nix profile install github:HPRIOR/flakes#init-proj
init-proj --list
init-proj --lang ocaml --name project_name
cd project_name
nix run
nix run .#test
nix run .#watch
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

Use the same commands from the root of any generated project. The first
invocation can download dependencies. Run `nix flake show` to list the apps.

| Command | Purpose |
| --- | --- |
| `nix run` | Run the packaged command |
| `nix build` | Install it under `result/bin/<name>` |
| `nix develop` | Open the full toolchain, including debugging tools |
| `nix run .#test` | Run the native tests against local edits |
| `nix run .#watch` | Run tests immediately and again on source changes |
| `nix run .#lint` | Run the language checks below |
| `nix run .#debug` | Open the debugger or inspect execution |
| `nix fmt` | Format Nix and language files |
| `nix flake check` | Build and validate the project using its locked inputs |

The named apps use `nix develop -c` internally, so no shell setup is required.
The watcher enters the shell once and reuses native build caches. Restart it
after changing toolchain or dependency pins. Pass test arguments after `--`,
for example `nix run .#test -- -k greeting` in Python. To work with the
underlying tools directly, use `nix develop` or `direnv allow`.

| Template | Language checks | Debugging | Additional apps |
| --- | --- | --- | --- |
| basic | ShellCheck | Bash trace | repl |
| c | Clang-Tidy | LLDB | coverage, docs, clean |
| clojure | clj-kondo | JDB | repl, lock, clean |
| haskell | HLint | GHCi | repl, coverage, docs, clean |
| ocaml | Dune `@check` | ocamldebug | repl, docs, clean |
| python | Ruff and a separate strict basedpyright check | pdb | types, repl, coverage, docs, clean |
| roc | `roc check` | LLDB | repl, clean |
| rust | Clippy | LLDB | coverage, docs, clean |
| scheme | Steel AST expansion | Steel bytecode dump | repl, docs, clean |
| zig | `zig ast-check` | LLDB | docs, clean |

`nix flake check` builds the package and app wrappers, runs the test suite
and language checks, starts the installed executable outside the source tree,
checks formatting, and runs statix, deadnix and actionlint. Tests run during
packaging where the builder supports it. GitHub Actions runs the checks on
Linux and macOS with Magic Nix Cache.

Stage new files with `git add` so Nix sees them. The `files` list in
`nix/package.nix` selects build inputs. Add new source roots, assets and
build configuration there as needed. Editing a README or workflow leaves
the package cached.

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

Define the native commands, watched extensions and source files in each
`nix/package.nix`. The shared `nix/apps.nix` exposes the commands and
`nix/checks.nix` reuses the scripts for sandboxed checks. Use `testInputs`
when the package builder does not run tests, and `lintInputs` for the
language checker. A project can supply specialized checks, as Rust does
to reuse Crane's dependency artifacts.

Run `nix flake update` at the root and then `python3 src/sync.py` to share
the direct Nixpkgs and treefmt-nix pins across all templates. Update
language-specific inputs in their own template and commit the tested locks.
Generated projects keep their own independent lockfiles. Keep the Rust
toolchain hash aligned with `rust-toolchain.toml`. In Clojure, regenerate
`deps-lock.json` after changing `deps.edn` with `nix run .#lock`. The OCaml
template pins opam-nix's Nixpkgs separately for opam2json compatibility.

Stage changes, then run `nix fmt` and `nix flake check` for the initializer,
formatting and repository checks. Run `bash tests/project.sh rust` to exercise
both creation paths, native apps, tooling and README cache stability.
CI checks shared files once, then uses one build runner each for Linux and
macOS. Each runner tests
the initializer and selected languages in sequence, continues after failures,
and reports all failed targets at the end. Changes under
`templates/<lang>/` or `src/inputs/<lang>` select just those languages on
Linux and macOS. Shared changes or an unavailable comparison run all languages.
Markdown and `docs/` changes alone skip the Nix jobs. Run `python3 tests/test_ci.py`
to test target selection and execution.
