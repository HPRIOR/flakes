{
  pkgs,
  name,
  src,
  ...
}:
let
  # irregex builds with guild alone. MIT Scheme is unavailable on Apple Silicon.
  lspPackages =
    if pkgs.stdenv.isDarwin then
      pkgs.extend (
        _: prev: {
          guile-irregex = prev.guile-irregex.overrideAttrs (_: {
            nativeBuildInputs = [ prev.guile ];
          });
        }
      )
    else
      pkgs;
in
{
  package = pkgs.stdenvNoCC.mkDerivation {
    pname = name;
    version = "0.1.0";
    inherit src;
    nativeBuildInputs = [
      pkgs.guile
      pkgs.makeWrapper
    ];
    doCheck = true;
    checkPhase = "guile --no-auto-compile -L . test.scm";
    installPhase = ''
      mkdir -p $out/share $out/bin
      cp *.scm $out/share/
      makeWrapper ${pkgs.guile}/bin/guile $out/bin/${name} --add-flags "--no-auto-compile -L $out/share $out/share/main.scm"
    '';
  };
  tools = with pkgs; [
    guile
    lspPackages.guile-lsp-server
    schemat
  ];

}
