# sampleapp

A Haskell command-line application. The Cabal package `sample-app` exposes the `Greeting` module. Both the executable and test suite depend on that library.

## Run and build

From the project root on x86_64 Linux or Apple Silicon macOS, use Nix with
flakes and `nix-command` enabled. The first build may download dependencies.

```sh
nix run
# Hello from sampleapp!
```

| Command | What it does |
| --- | --- |
| `nix build` | `callCabal2nix` translates the Cabal file into a Nix build. GHC compiles the library and executable. The installed command keeps the name `sampleapp`. The executable is available at `result/bin/sampleapp`. |
| `nix run` | Builds as needed and runs the default app, which points to the packaged executable. |
| `nix develop` | Opens a shell with the tools listed below. |
| `nix fmt` | Runs treefmt with Fourmolu for Haskell and nixfmt for Nix files. |
| `nix flake check` | Builds the package and task wrappers, runs the tests and a smoke check, and verifies formatting, code and workflows. |

## Develop locally

Run these commands from the project root. Each one enters the pinned
development environment automatically. Pass test options after `--`.
The watcher keeps the shell open between runs. Restart it after changing
the toolchain or dependency pins.

| Command | What it does |
| --- | --- |
| `nix run .#test` | Run Cabal in offline mode. |
| `nix run .#watch` | Run tests now and after edits. Stop with Ctrl+C. |
| `nix run .#lint` | Run HLint on the library, CLI and tests. |
| `nix run .#debug` | Load the executable in GHCi. Try `:break main`, then `:main`. |
| `nix run .#repl` | Open GHCi for the library. |
| `nix run .#docs` | Build Haddock documentation. |
| `nix run .#coverage` | Run tests with HPC coverage and print the HTML report path. |
| `nix run .#clean` | Clean Cabal build products. |

The shell provides GHC, cabal-install, Haskell Language Server, HLint and Fourmolu.
It also includes ghcid, GHCi, Haddock and HPC.
Shared tools include Git, nixd, nixfmt, treefmt, watchexec, statix, deadnix,
actionlint, ShellCheck and typos.
With direnv hooked into your shell, run `direnv allow` once to let `.envrc`
load the same environment whenever you enter the directory.

You can also run the native commands inside `nix develop`.

```sh
cabal run exe:sample-app
cabal test
cabal repl lib:sample-app
hlint src app test
```

The library depends only on `base`. Add dependencies to the appropriate `build-depends` field in `sample-app.cabal`. Nix resolves these from its pinned Haskell package set. The named apps run Cabal offline using the Nix-provided package database. Direct Cabal commands may use your own configuration.

## Project layout

| File | Role |
| --- | --- |
| [`sample-app.cabal`](sample-app.cabal) | Defines the library, executable and test suite. |
| [`src/Greeting.hs`](src/Greeting.hs) | Exports the `greeting` value. |
| [`app/Main.hs`](app/Main.hs) | Prints the library value. |
| [`test/Test.hs`](test/Test.hs) | Fails if the greeting differs from the expected string. |

## Nix and CI

[`flake.nix`](flake.nix) exposes the default package, app, development shell,
formatter and checks for both platforms. Change the build and language tools
in [`nix/package.nix`](nix/package.nix). The shell adds shared tools in
[`nix/devshell.nix`](nix/devshell.nix). [`nix/checks.nix`](nix/checks.nix)
combines the package and project checks with the formatting rules from
[`nix/formatter.nix`](nix/formatter.nix).

The `files` list in [`nix/package.nix`](nix/package.nix) limits build inputs
so README edits leave the package cached. Extend it for new source directories
or assets. Stage new files with `git add` so Nix sees them.

`nix flake check` runs the tests and language checks above.
It also runs statix, deadnix and actionlint. Use `nix flake show` to see
the available checks and apps.

`flake.lock` pins Nix inputs, including Nixpkgs and treefmt-nix.
To refresh them, run `nix flake update`,
review the lockfile changes and run the same commands as CI before committing.

On pushes and pull requests, [GitHub Actions](.github/workflows/ci.yml) checks
out the code, installs Nix and enables Magic Nix Cache on Ubuntu and macOS.
Each runner can reuse cached Nix build outputs. To reproduce CI locally, run

```sh
nix flake check -L --no-update-lock-file
nix build -L --no-update-lock-file
```

These commands show build logs and fail if the lockfile needs updating.
The workflow stops after validation and build. It does not publish a release
or deploy the application.

For a system-wide NixOS installation, import this flake’s `nixosModules.default`
and set `programs.sampleapp.enable = true;`. The [module](nix/module.nix)
also accepts a `programs.sampleapp.package` override.

## Protect `main` on GitHub

The optional ruleset requires a pull request, resolved conversations and
passing Linux and macOS builds against the latest `main`. No reviewer approval
is required. It blocks force pushes, branch deletion and merge commits.
The personal repository owner or organization owners can bypass these rules.

After pushing `main` and running CI, enable squash or rebase merging in GitHub.
From the project root, run this **once** with `jq` and the GitHub CLI signed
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
