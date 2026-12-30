{
  inputs,
  pkgs,
  src,
  system,
  ...
}:
let
  toolchain = inputs.fenix.packages.${system}.fromToolchainFile {
    file = ../rust-toolchain.toml;
    sha256 = "sha256-+9FmLhAOezBZCOziO0Qct1NOrfpjNsXxc/8I0c7BdKE=";
  };
  crane = (inputs.crane.mkLib pkgs).overrideToolchain toolchain;
  base = {
    src = crane.cleanCargoSource src;
  };
  args = base // {
    cargoArtifacts = crane.buildDepsOnly base;
  };
in
{
  package = crane.buildPackage args;
  checks = {
    tests = crane.cargoNextest args;
    clippy = crane.cargoClippy (
      args // { cargoClippyExtraArgs = "--all-targets -- -D warnings -D clippy::pedantic"; }
    );
  };
  inputsFrom = [ ];
  tools = with pkgs; [
    toolchain
    cargo-nextest
    cargo-watch
    cargo-edit
    cargo-audit
    cargo-deny
  ];
}
