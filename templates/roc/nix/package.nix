{
  pkgs,
  name,
  src,
  ...
}:
{
  files = [ (pkgs.lib.fileset.fileFilter (file: file.hasExt "roc") ../.) ];
  package = pkgs.stdenvNoCC.mkDerivation {
    pname = name;
    version = "0.1.0";
    inherit src;
    nativeBuildInputs = [
      pkgs.roc
      pkgs.writableTmpDirAsHomeHook
    ];
    buildPhase = "roc build --opt=speed main.roc";
    doCheck = true;
    checkPhase = "roc test main.roc";
    installPhase = "install -Dm755 main $out/bin/${name}";
  };
  tools = [
    pkgs.roc
    pkgs.lldb
    pkgs.llvmPackages.llvm
  ];
  lintInputs = [ pkgs.roc ];
  watchExtensions = "roc";
  tasks = {
    test = ''exec roc test main.roc "$@"'';
    lint = ''exec roc check main.roc "$@"'';
    debug = ''
      mkdir -p build
      roc build --debug --opt=dev --output=build/main main.roc
      exec lldb -- ./build/main "$@"
    '';
    repl = ''exec roc repl "$@"'';
    clean = "rm -f -- build/main";
  };
}
