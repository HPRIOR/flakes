{
  pkgs,
  name,
  src,
  ...
}:
let
  python = pkgs.python3;
  inherit (python.pkgs) hatchling pytest pytestCheckHook;
  dependencies = [ ];
  pythonEnv = python.withPackages (
    p:
    dependencies
    ++ [
      hatchling
      pytest
      p.build
      p.coverage
      p.debugpy
    ]
  );
in
{
  files = [
    ../pyproject.toml
    ../src
    ../tests
  ];
  package = python.pkgs.buildPythonApplication {
    pname = name;
    inherit src dependencies;
    version = (builtins.fromTOML (builtins.readFile ../pyproject.toml)).project.version;
    pyproject = true;
    build-system = [ hatchling ];
    nativeCheckInputs = [ pytestCheckHook ];
    pythonImportsCheck = [ "sample_app" ];
  };
  tools = [
    pythonEnv
    pkgs.basedpyright
    pkgs.ruff
  ];
  inputsFrom = [ ];
  lintInputs = [ pkgs.ruff ];
  typeInputs = [
    pythonEnv
    pkgs.basedpyright
  ];
  watchExtensions = "py,toml";
  tasks = {
    test = ''exec python -m pytest "$@"'';
    lint = ''exec ruff check src tests "$@"'';
    types = ''exec basedpyright --pythonpath "${pythonEnv}/bin/python" "$@"'';
    debug = ''PYTHONPATH=src exec python -m pdb -m sample_app.cli "$@"'';
    repl = ''PYTHONPATH=src exec python -i -c 'import sample_app' "$@"'';
    docs = ''PYTHONPATH=src exec python -m pydoc sample_app "$@"'';
    coverage = ''
      coverage run --source=src -m pytest "$@"
      coverage report -m
    '';
    clean = ''
      ruff clean .
      coverage erase
      rm -rf -- .pytest_cache build dist
    '';
  };
}
