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
    fmt.config.build.wrapper
  ]
  ++ project.tools;
}
