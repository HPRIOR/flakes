{ pkgs, ... }: {
  projectRootFile = "flake.nix";
  programs.nixfmt.enable = true;
  settings.formatter.roc = {
    command = "${pkgs.roc}/bin/roc";
    options = [ "fmt" ];
    includes = [ "*.roc" ];
  };
}
