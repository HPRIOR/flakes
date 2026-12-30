{
  pkgs,
  name,
  src,
  ...
}:
{
  package = (pkgs.haskellPackages.callCabal2nix "sample-app" src { }).overrideAttrs (old: {
    postInstall = (old.postInstall or "") + ''
      if [ "${name}" != sample-app ]; then mv "$out/bin/sample-app" "$out/bin/${name}"; fi
    '';
  });
  tools = with pkgs; [
    ghc
    cabal-install
    haskell-language-server
    hlint
    fourmolu
  ];
  inputsFrom = [ ];
}
