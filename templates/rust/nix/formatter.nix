{ project, ... }:
{
  projectRootFile = "flake.nix";
  programs.nixfmt.enable = true;
  programs.rustfmt = {
    enable = true;
    package = project.toolchain;
  };
}
