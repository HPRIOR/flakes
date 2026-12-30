{
  pkgs,
  name,
  src,
  ...
}:
let
  buildTools = [
    pkgs.cmake
    pkgs.ninja
  ];
  build = ''
    cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Debug
    cmake --build build
  '';
in
{
  files = [
    ../CMakeLists.txt
    ../include
    ../src
    ../tests
  ];
  package = pkgs.stdenv.mkDerivation {
    pname = name;
    version = "0.1.0";
    inherit src;
    nativeBuildInputs = buildTools;
    doCheck = true;
  };
  tools = with pkgs; [
    clang-tools
    clang
    lldb
    gcovr
    llvmPackages.llvm
    doxygen
  ];
  lintInputs = buildTools ++ [
    pkgs.stdenv.cc
    pkgs.clang-tools
  ];
  watchExtensions = "c,h,cmake,txt";
  tasks = {
    test = build + ''exec ctest --test-dir build --output-on-failure "$@"'';
    lint = ''
      cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Debug
      exec ${pkgs.clang-tools}/bin/clang-tidy -p build --checks='clang-analyzer-*,bugprone-*' --warnings-as-errors='*' src/*.c tests/*.c "$@"
    '';
    debug = build + ''exec lldb -- ./build/${name} "$@"'';
    docs = ''
      mkdir -p build
      printf 'INPUT = include src\nOUTPUT_DIRECTORY = build\nEXTRACT_ALL = YES\nGENERATE_LATEX = NO\n' | doxygen -
    '';
    coverage = ''
      cmake -S . -B build/coverage -G Ninja -DCMAKE_C_COMPILER=clang -DCMAKE_C_FLAGS=--coverage
      cmake --build build/coverage
      ctest --test-dir build/coverage --output-on-failure
      exec gcovr --gcov-executable "llvm-cov gcov" --filter src "$@" build/coverage
    '';
    clean = "rm -rf -- build";
  };
}
