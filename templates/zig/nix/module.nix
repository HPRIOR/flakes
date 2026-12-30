self:
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.programs."sampleapp";
in
{
  options.programs."sampleapp" = {
    enable = lib.mkEnableOption "sampleapp";
    package = lib.mkOption {
      type = lib.types.package;
      default = self.packages.${pkgs.stdenv.hostPlatform.system}.default;
      description = "Package providing sampleapp.";
    };
  };
  config = lib.mkIf cfg.enable { environment.systemPackages = [ cfg.package ]; };
}
