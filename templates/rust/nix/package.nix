{
  inputs,
  pkgs,
  name,
  src,
  system,
}:
let
  toolchain = inputs.fenix.packages.${system}.fromToolchainFile {
    file = ../rust-toolchain.toml;
    sha256 = "sha256-+9FmLhAOezBZCOziO0Qct1NOrfpjNsXxc/8I0c7BdKE=";
  };
  crane = (inputs.crane.mkLib pkgs).overrideToolchain toolchain;
  base = {
    inherit src;
  };
  args = base // {
    cargoArtifacts = crane.buildDepsOnly base;
  };
  clippyFlags = "--all-targets -- -D warnings -D clippy::pedantic";
in
{
  inherit toolchain;
  files = [ (crane.fileset.commonCargoSources ../.) ];
  package = crane.buildPackage args;
  checks = {
    tests = crane.cargoNextest args;
    lint = crane.cargoClippy (args // { cargoClippyExtraArgs = clippyFlags; });
  };
  inputsFrom = [ ];
  tools = with pkgs; [
    toolchain
    cargo-nextest
    cargo-watch
    cargo-edit
    cargo-audit
    cargo-deny
    cargo-expand
    cargo-llvm-cov
    lldb
  ];
  watchExtensions = "rs,toml,lock";
  tasks = {
    test = ''exec cargo-nextest nextest run --locked "$@"'';
    lint = ''exec cargo clippy --locked "$@" ${clippyFlags}'';
    debug = ''
      cargo build --locked
      exec lldb -- ./target/debug/${name} "$@"
    '';
    docs = ''exec cargo doc --locked --no-deps "$@"'';
    coverage = ''exec cargo-llvm-cov llvm-cov --locked "$@"'';
    clean = "exec cargo clean";
  };
}
