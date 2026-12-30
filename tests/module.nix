project:
let
  system = "x86_64-linux";
  pkgs = project.inputs.nixpkgs.legacyPackages.${system};
  packages =
    options:
    (project.inputs.nixpkgs.lib.nixosSystem {
      inherit system;
      modules = [
        project.nixosModules.default
        {
          programs.demo_app = options;
          system.stateVersion = "25.05";
        }
      ];
    }).config.environment.systemPackages;
  installed = options: pkg: builtins.elem pkg (packages options);
  default = project.packages.${system}.default;
in
assert !(installed { } default);
assert installed { enable = true; } default;
assert installed {
  enable = true;
  package = pkgs.hello;
} pkgs.hello;
true
