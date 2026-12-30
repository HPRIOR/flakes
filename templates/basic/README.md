# sampleapp

A Bash command-line application. `main.sh` loads a Bash function and prints its greeting. You can run the script directly with Bash or use the packaged command from any directory.

## Run and build

From the project root on x86_64 Linux or Apple Silicon macOS, use Nix with
flakes and `nix-command` enabled. The first build may download dependencies.

```sh
nix run
# Hello from sampleapp!
```

| Command | What it does |
| --- | --- |
| `nix build` | `writeShellApplication` wraps the script, sets `GREETING_LIB` to the library in the Nix store and checks the script with ShellCheck. The executable is available at `result/bin/sampleapp`. |
| `nix run` | Builds as needed and runs the default app, which points to the packaged executable. |
| `nix develop` | Opens a shell with the tools listed below. |
| `nix fmt` | Runs treefmt with shfmt for Bash and nixfmt for Nix files. |
| `nix flake check` | Builds the wrapper, runs `bats test.bats` and verifies formatting. The formatting check reports differences without editing your files. |

## Develop locally

The shell provides Bash, Bash Language Server, ShellCheck, shfmt and Bats.
It also includes Git, nixd, nixfmt and the configured treefmt wrapper.
With direnv hooked into your shell, run `direnv allow` once to let `.envrc`
load the same environment whenever you enter the directory.

For a faster edit and test cycle, run these commands inside `nix develop`.

```sh
bash main.sh
bats test.bats
shellcheck main.sh lib/greeting.sh
```

The greeting uses Bash built-ins. When adding an external command, put its Nix package in `runtimeInputs` on `writeShellApplication` in `nix/package.nix`. Put editor or testing tools in `tools`.

## Project layout

| File | Role |
| --- | --- |
| [`main.sh`](main.sh) | Loads the library relative to the script when `GREETING_LIB` is unset. |
| [`lib/greeting.sh`](lib/greeting.sh) | Defines the `greeting` function. |
| [`test.bats`](test.bats) | Loads the library and checks the function’s output and exit status. |

## Nix and CI

[`flake.nix`](flake.nix) exposes the default package, app, development shell,
formatter and checks for both platforms. Change the build and language tools
in [`nix/package.nix`](nix/package.nix). The shell adds shared tools in
[`nix/devshell.nix`](nix/devshell.nix). [`nix/checks.nix`](nix/checks.nix)
combines the package and project checks with the formatting rules from
[`nix/formatter.nix`](nix/formatter.nix).

Stage new files with `git add` so Nix sees them. `flake.lock` pins Nix inputs,
including Nixpkgs and treefmt-nix. To refresh them, run `nix flake update`,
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
