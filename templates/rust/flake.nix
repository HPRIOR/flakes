{
  description = "sampleapp CLI";
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    treefmt-nix.url = "github:numtide/treefmt-nix";
    treefmt-nix.inputs.nixpkgs.follows = "nixpkgs";
    crane.url = "github:ipetkov/crane";
    fenix.url = "github:nix-community/fenix";
    fenix.inputs.nixpkgs.follows = "nixpkgs";
  };
  outputs =
    inputs@{ self, nixpkgs, ... }:
    let
      name = "sampleapp";
      projects = nixpkgs.lib.genAttrs [ "x86_64-linux" "aarch64-darwin" ] (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          src = pkgs.lib.fileset.toSource {
            root = ./.;
            fileset = pkgs.lib.fileset.unions project.files;
          };
          project = import ./nix/package.nix {
            inherit
              inputs
              pkgs
              name
              system
              src
              ;
          };
          fmt = inputs.treefmt-nix.lib.evalModule pkgs (import ./nix/formatter.nix { inherit pkgs project; });
          scripts = builtins.mapAttrs (
            task: text:
            pkgs.lib.getExe (
              pkgs.writeShellApplication {
                name = "project-${task}";
                inherit text;
              }
            )
          ) project.tasks;
          apps = import ./nix/apps.nix args;
          args = {
            inherit
              project
              pkgs
              fmt
              scripts
              src
              name
              ;
          };
        in
        {
          packages = {
            default = project.package;
          }
          // {
            ${name} = project.package;
          };
          inherit apps;
          devShells.default = import ./nix/devshell.nix args;
          checks = import ./nix/checks.nix (args // { inherit apps; });
          formatter = fmt.config.build.wrapper;
        }
      );
      collect = key: builtins.mapAttrs (_: p: p.${key}) projects;
    in
    {
      packages = collect "packages";
      apps = collect "apps";
      checks = collect "checks";
      devShells = collect "devShells";
      formatter = collect "formatter";
      nixosModules.default = import ./nix/module.nix self;
    };
}
