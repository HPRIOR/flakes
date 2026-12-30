{ pkgs, ... }: {
  projectRootFile = "flake.nix";
  programs.nixfmt.enable = true;
  settings.formatter.zig = {
    command = "${pkgs.zig_0_16}/bin/zig";
    options = [ "fmt" ];
    includes = [ "*.zig" ];
  };
}
