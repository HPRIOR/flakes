{ project, ... }: {
  projectRootFile = "flake.nix";
  programs.nixfmt.enable = true;
  settings.formatter.zig = {
    command = "${project.zig}/bin/zig";
    options = [ "fmt" ];
    includes = [ "*.zig" ];
  };
}
