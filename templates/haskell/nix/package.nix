{
  pkgs,
  name,
  src,
  ...
}:
let
  package = (pkgs.haskellPackages.callCabal2nix "sample-app" src { }).overrideAttrs (old: {
    postInstall = (old.postInstall or "") + ''
      if [ "${name}" != sample-app ]; then mv "$out/bin/sample-app" "$out/bin/${name}"; fi
    '';
  });
  config = pkgs.writeText "cabal-config" "active-repositories: :none\n";
  cabal = "cabal --config-file=${config}";
in
{
  inherit package;
  files = [
    ../sample-app.cabal
    ../app
    ../src
    ../test
  ];
  inputsFrom = [ package.env ];
  tools = with pkgs; [
    cabal-install
    haskell-language-server
    hlint
    fourmolu
    ghcid
  ];
  lintInputs = [ pkgs.hlint ];
  watchExtensions = "hs,lhs,cabal";
  tasks = {
    test = ''exec ${cabal} test --offline "$@"'';
    lint = ''exec hlint src app test "$@"'';
    debug = ''exec ${cabal} repl --offline exe:sample-app "$@"'';
    repl = ''exec ${cabal} repl --offline lib:sample-app "$@"'';
    docs = ''exec ${cabal} haddock --offline "$@"'';
    coverage = ''exec ${cabal} test --offline --enable-coverage "$@"'';
    clean = "exec ${cabal} clean";
  };
}
