{
  pkgs,
  name,
  src,
  ...
}:
{
  package = pkgs.python3Packages.buildPythonApplication {
    pname = name;
    version = "0.1.0";
    inherit src;
    pyproject = true;
    build-system = [ pkgs.python3Packages.hatchling ];
    nativeCheckInputs = [ pkgs.python3Packages.pytestCheckHook ];
  };
  tools = with pkgs; [
    (python3.withPackages (p: [
      p.pytest
      p.build
      p.hatchling
    ]))
    basedpyright
    ruff
  ];
  inputsFrom = [ ];
  checks.lint = pkgs.runCommand "ruff" { } ''
    ${pkgs.ruff}/bin/ruff check --no-cache ${src}
    touch "$out"
  '';
}
