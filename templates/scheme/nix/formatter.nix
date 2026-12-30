{ pkgs, ... }: {
  projectRootFile = "flake.nix";
  programs.nixfmt.enable = true;
  settings.formatter.schemat = {
    command = "${pkgs.schemat}/bin/schemat";
    includes = [ "*.scm" ];
  };
}
