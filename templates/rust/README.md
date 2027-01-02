# sampleapp

A Rust command-line application. The binary calls `lib::greeting()`. A unit test inside the library checks the package name, and a separate integration test exercises the public API.

## Run and build

From the project root on x86_64 Linux or Apple Silicon macOS, use Nix with
flakes and `nix-command` enabled. The first build may download dependencies.

```sh
nix run
# Hello from sampleapp!
```

| Command | What it does |
| --- | --- |
| `nix build` | Fenix selects the pinned compiler. Crane builds Cargo dependencies separately, then reuses those artifacts to build the binary. The executable is available at `result/bin/sampleapp`. |
| `nix run` | Builds as needed and runs the default app, which points to the packaged executable. |
| `nix develop` | Opens a shell with the tools listed below. |
| `nix fmt` | Runs treefmt with rustfmt for Rust and nixfmt for Nix files. |
| `nix flake check` | Builds the package and task wrappers, runs the tests and a smoke check, and verifies formatting, code and workflows. |

## Develop locally

Run these commands from the project root. Each one enters the pinned
development environment automatically. Pass test options after `--`.
The watcher keeps the shell open between runs. Restart it after changing
the toolchain or dependency pins.

| Command | What it does |
| --- | --- |
| `nix run .#test` | Run Nextest with the committed Cargo lockfile. |
| `nix run .#watch` | Run tests now and after edits. Stop with Ctrl+C. |
| `nix run .#lint` | Run Clippy on all targets with warnings and pedantic lints denied. |
| `nix run .#debug` | Build the debug binary and open LLDB. Type `run` to start it. |
| `nix run .#docs` | Build rustdoc for the project. |
| `nix run .#coverage` | Run tests with LLVM coverage and print a report. |
| `nix run .#clean` | Clean Cargo build products. |

The shell provides Rust 1.89.0, Cargo, rust-src, rust-analyzer, rustfmt, Clippy, cargo-nextest, cargo-watch, cargo-edit, cargo-audit and cargo-deny.
It also includes LLDB, cargo-expand, cargo-llvm-cov and the toolchain’s LLVM tools.
Shared tools include Git, nixd, nixfmt, treefmt, watchexec, statix, deadnix,
actionlint, ShellCheck and typos.
With direnv hooked into your shell, run `direnv allow` once to let `.envrc`
load the same environment whenever you enter the directory.

You can also run the native commands inside `nix develop`.

```sh
cargo run
cargo test --lib
cargo test --test hello_world
cargo-nextest nextest run --locked
cargo clippy --all-targets -- -D warnings -D clippy::pedantic
```

The application currently uses only the standard library. Use `cargo add` to add a crate and commit both Cargo files. When changing the toolchain, update the Fenix hash in `nix/package.nix` too. `cargo audit` and `cargo deny` are optional local commands.

## Project layout

| File | Role |
| --- | --- |
| [`Cargo.toml`](Cargo.toml) | Declares the Rust 2024 package, `lib` library and `sampleapp` binary. |
| [`Cargo.lock`](Cargo.lock) | Records resolved crate versions. |
| [`rust-toolchain.toml`](rust-toolchain.toml) | Selects the Fenix compiler, formatter and LLVM tools used across the project. |
| [`src/lib/lib.rs`](src/lib/lib.rs) | Contains the greeting and its unit test. |
| [`src/main.rs`](src/main.rs) | Calls the library and prints its result. |
| [`tests/hello_world.rs`](tests/hello_world.rs) | Imports the library as an external caller would. |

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
