{
  pkgs,
  apps,
  project,
  name,
  scripts,
  src,
  fmt,
  ...
}:
let
  # Run the same commands as the interactive apps in a writable source copy.
  check =
    task: inputs:
    pkgs.runCommand "${name}-${task}"
      {
        nativeBuildInputs = inputs ++ [ pkgs.writableTmpDirAsHomeHook ];
      }
      ''
        cp -R ${src} work
        chmod -R u+w work
        cd work
        ${scripts.${task}}
        touch "$out"
      '';
  infrastructure = pkgs.lib.fileset.toSource {
    root = ../.;
    fileset = pkgs.lib.fileset.unions [
      ../flake.nix
      ../nix
      (pkgs.lib.fileset.maybeMissing ../.github/workflows)
    ];
  };
in
{
  inherit (project) package;
  # Most builders already run the unit suite during the package build.
  tests = if project ? testInputs then check "test" project.testInputs else project.package;
  lint = check "lint" project.lintInputs;
  apps = pkgs.linkFarm "project-apps" (builtins.mapAttrs (_: app: app.program) apps);
  formatting = fmt.config.build.check ../.;
  smoke =
    pkgs.runCommand "${name}-smoke"
      {
        nativeBuildInputs = [ pkgs.writableTmpDirAsHomeHook ];
      }
      ''
        ${project.package}/bin/${name}
        touch "$out"
      '';
  infrastructure =
    pkgs.runCommand "check-infrastructure"
      {
        nativeBuildInputs = with pkgs; [
          statix
          deadnix
          actionlint
          shellcheck
        ];
      }
      ''
        cd ${infrastructure}
        statix check .
        deadnix --fail .
        shopt -s nullglob
        workflows=(.github/workflows/*.yml .github/workflows/*.yaml)
        if (( ''${#workflows[@]} )); then
          actionlint "''${workflows[@]}"
        fi
        touch "$out"
      '';
}
// pkgs.lib.optionalAttrs (scripts ? types) { types = check "types" project.typeInputs; }
// (project.checks or { })
