{
  description = "Project initializer and standalone Nix templates";
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  outputs =
    { self, nixpkgs }:
    let
      each = nixpkgs.lib.genAttrs [
        "x86_64-linux"
        "aarch64-darwin"
      ];
      languages = builtins.fromJSON (builtins.readFile ./languages.json);
    in
    {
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
              pkgs.treefmt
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
