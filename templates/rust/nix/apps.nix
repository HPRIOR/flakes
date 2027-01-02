{
  pkgs,
  project,
  scripts,
  name,
  ...
}:
let
  descriptions = {
    test = "Run the native test suite";
    watch = "Rerun tests when source files change";
    lint = "Run language checks";
    debug = "Debug the local application";
    clean = "Clean local build artifacts";
    docs = "Generate documentation";
    coverage = "Measure test coverage";
    repl = "Open an interactive session";
    lock = "Refresh project dependencies";
    types = "Check types";
  };
  # Enter the shell once, including its compiler and library setup hooks.
  # The watcher runs the same test script directly on each subsequent edit.
  commands = builtins.mapAttrs (_: script: [ script ]) scripts // {
    watch = [
      "watchexec"
      "--shell=none"
      "--on-busy-update=queue"
      "--ignore-file=.gitignore"
      "--exts=${project.watchExtensions}"
      "--"
      scripts.test
    ];
  };
  app = task: command: {
    type = "app";
    meta.description = descriptions.${task} or task;
    program = pkgs.lib.getExe (
      pkgs.writeShellApplication {
        name = "run-${task}";
        text = ''
          if [[ ! -f flake.nix || ! -f nix/package.nix ]]; then
            echo "Run this command from the project root." >&2
            exit 1
          fi
          exec nix develop --no-update-lock-file . -c ${pkgs.lib.escapeShellArgs command} "$@"
        '';
      }
    );
  };
in
builtins.mapAttrs app commands
// {
  default = {
    type = "app";
    meta.description = "Run ${name}";
    program = "${project.package}/bin/${name}";
  };
}
