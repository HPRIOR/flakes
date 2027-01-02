{
  project,
  pkgs,
  fmt,
  ...
}:
pkgs.mkShell {
  inputsFrom = project.inputsFrom or [ project.package ];
  packages = [
    pkgs.git
    pkgs.nixd
    pkgs.nixfmt
    pkgs.watchexec
    pkgs.statix
    pkgs.deadnix
    pkgs.actionlint
    pkgs.shellcheck
    pkgs.typos
    fmt.config.build.wrapper
  ]
  ++ project.tools;
}
