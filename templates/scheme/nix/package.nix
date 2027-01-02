{
  pkgs,
  name,
  src,
  ...
}:
{
  files = [ (pkgs.lib.fileset.fileFilter (file: file.hasExt "scm") ../.) ];
  package = pkgs.stdenvNoCC.mkDerivation {
    pname = name;
    version = "0.1.0";
    inherit src;
    nativeBuildInputs = [
      pkgs.steel
      pkgs.makeWrapper
    ];
    doCheck = true;
    checkPhase = ''
      STEEL_HOME="$TMPDIR/steel" steel test.scm
    '';
    installPhase = ''
      mkdir -p "$out/share" "$out/bin"
      cp main.scm greeting.scm "$out/share/"
      makeWrapper ${pkgs.steel}/bin/steel "$out/bin/${name}" --add-flags "$out/share/main.scm"
    '';
  };
  tools = [
    pkgs.steel
    pkgs.schemat
    pkgs.rlwrap
  ];
  lintInputs = [ pkgs.steel ];
  watchExtensions = "scm";
  tasks = {
    test = ''exec steel test.scm "$@"'';
    lint = ''
      export STEEL_HOME="$PWD/build/steel"
      # Steel 0.8.3 can report parse errors on stderr and exit successfully.
      for file in *.scm; do
        if ! diagnostics=$(steel ast "$file" 2>&1 >/dev/null) || [[ -n "$diagnostics" ]]; then
          printf '%s\n' "$diagnostics" >&2
          exit 1
        fi
      done
    '';
    debug = ''exec steel bytecode main.scm "$@"'';
    repl = ''exec steel interactive greeting.scm "$@"'';
    docs = ''
      mkdir -p build
      steel doc --output-type markdown --input-path greeting.scm > build/greeting.md
    '';
    clean = "rm -f -- build/greeting.md";
  };
}
