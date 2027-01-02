# sampleapp

A Zig command-line application. `build.zig` exposes the `sampleapp` module and imports it as `app` in the executable. The tests run against the library’s root module.

## Run and build

From the project root on x86_64 Linux or Apple Silicon macOS, use Nix with
flakes and `nix-command` enabled. The first build may download dependencies.

```sh
nix run
# Hello from sampleapp!
```

| Command | What it does |
| --- | --- |
| `nix build` | The Zig 0.16 hook runs the build graph and installs the executable into the Nix output. The executable is available at `result/bin/sampleapp`. |
| `nix run` | Builds as needed and runs the default app, which points to the packaged executable. |
| `nix develop` | Opens a shell with the tools listed below. |
| `nix fmt` | Runs treefmt with `zig fmt` for Zig and nixfmt for Nix files. |
| `nix flake check` | Builds the package and task wrappers, runs the tests and a smoke check, and verifies formatting, code and workflows. |

## Develop locally

Run these commands from the project root. Each one enters the pinned
development environment automatically. Pass test options after `--`.
The watcher keeps the shell open between runs. Restart it after changing
the toolchain or dependency pins.

| Command | What it does |
| --- | --- |
| `nix run .#test` | Run the Zig build graph’s test step. |
| `nix run .#watch` | Run tests now and after edits. Stop with Ctrl+C. |
| `nix run .#lint` | Run `zig ast-check` on the build script and source files. |
| `nix run .#debug` | Build in Debug mode and open the executable in LLDB. |
| `nix run .#docs` | Generate API documentation under `zig-out/docs`. |
| `nix run .#clean` | Remove `.zig-cache` and `zig-out`. |

The shell provides Zig 0.16, the matching 0.16 release series of ZLS and LLDB.
It also includes LLVM inspection tools.
Shared tools include Git, nixd, nixfmt, treefmt, watchexec, statix, deadnix,
actionlint, ShellCheck and typos.
With direnv hooked into your shell, run `direnv allow` once to let `.envrc`
load the same environment whenever you enter the directory.

You can also run the native commands inside `nix develop`.

```sh
zig build
./zig-out/bin/sampleapp
zig build test
```

The project uses the Zig standard library and has no third-party packages. The build hook, shell and formatter share the Zig package in `nix/package.nix`. Upgrade ZLS alongside it.

## Project layout

| File | Role |
| --- | --- |
| [`build.zig`](build.zig) | Wires the library into the executable, installs it and declares the `test` step. |
| [`src/root.zig`](src/root.zig) | Exports the greeting and tests it with `std.testing.expectEqualStrings`. |
| [`src/main.zig`](src/main.zig) | Imports `app` and writes its greeting to standard output. |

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
