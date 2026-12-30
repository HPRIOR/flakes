{
  description = "Project initializer and standalone Nix templates";
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    treefmt-nix.url = "github:numtide/treefmt-nix";
    treefmt-nix.inputs.nixpkgs.follows = "nixpkgs";
  };
  outputs =
    {
      self,
      nixpkgs,
      treefmt-nix,
    }:
    let
      each = nixpkgs.lib.genAttrs [
        "x86_64-linux"
        "aarch64-darwin"
      ];
      languages = builtins.fromJSON (builtins.readFile ./languages.json);
      fmt =
        system:
        (treefmt-nix.lib.evalModule nixpkgs.legacyPackages.${system} {
          projectRootFile = "flake.nix";
          programs.nixfmt.enable = true;
          programs.ruff-format.enable = true;
        }).config.build;
    in
    {
      formatter = each (system: (fmt system).wrapper);
      templates =
        builtins.mapAttrs (name: description: {
          inherit description;
          path = ./templates + "/${name}";
        }) languages
        // {
          minimal = self.templates.basic;
        };
      packages = each (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        rec {
          default = init-proj;
          init-proj = pkgs.writeShellApplication {
            name = "init-proj";
            runtimeInputs = [
              pkgs.gitMinimal
              pkgs.python3
            ];
            text = ''
              exec python3 ${./src/init_proj.py} ${./templates} ${./languages.json} "$@"
            '';
          };
        }
      );
      devShells = each (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          default = pkgs.mkShell {
            packages = [
              self.packages.${system}.init-proj
              pkgs.git
              pkgs.python3
              pkgs.ruff
              pkgs.nixd
              pkgs.nixfmt
              (fmt system).wrapper
              pkgs.statix
              pkgs.deadnix
              pkgs.actionlint
              pkgs.shellcheck
            ];
          };
        }
      );
      checks = each (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          formatting = (fmt system).check ./.;
          quality =
            pkgs.runCommand "check-template-repository"
              {
                nativeBuildInputs = with pkgs; [
                  python3
                  ruff
                  statix
                  deadnix
                  actionlint
                  shellcheck
                ];
              }
              ''
                cp -R ${./.} repo
                chmod -R u+w repo
                cd repo
                python3 src/sync.py
                diff -ru ${./templates} templates
                python3 tests/test_ci.py
                ruff check --no-cache src tests
                statix check flake.nix
                deadnix --fail flake.nix
                shellcheck tests/project.sh
                actionlint .github/workflows/*.yml
                touch "$out"
              '';
          initializer =
            pkgs.runCommand "test-init-proj"
              {
                nativeBuildInputs = [
                  self.packages.${system}.default
                  pkgs.python3
                  pkgs.gitMinimal
                ];
              }
              ''
                python3 ${./tests/test_cli.py}
                touch "$out"
              '';
        }
      );
    };
}
