{
  pkgs,
  name,
  src,
  ...
}:
let
  zig = pkgs.zig_0_16;
in
{
  inherit zig;
  files = [
    ../build.zig
    ../src
    (pkgs.lib.fileset.maybeMissing ../build.zig.zon)
  ];
  package = pkgs.stdenv.mkDerivation {
    pname = name;
    version = "0.1.0";
    inherit src;
    nativeBuildInputs = [ zig.hook ];
    doCheck = true;
    checkPhase = "zig build test";
  };
  tools = [
    zig
    pkgs.zls_0_16
    pkgs.lldb
    pkgs.llvmPackages.llvm
  ];
  lintInputs = [ zig ];
  watchExtensions = "zig,zon";
  tasks = {
    test = ''exec zig build test "$@"'';
    lint = ''
      shopt -s globstar
      for file in build.zig src/**/*.zig; do
        zig ast-check "$file" "$@"
      done
    '';
    debug = ''
      zig build -Doptimize=Debug
      exec lldb -- ./zig-out/bin/${name} "$@"
    '';
    docs = ''
      mkdir -p zig-out
      exec zig test -fno-emit-bin -femit-docs=zig-out/docs src/root.zig "$@"
    '';
    clean = "rm -rf -- .zig-cache zig-out";
  };
}
