{
  pkgs,
  name,
  src,
  ...
}:
{
  package = pkgs.stdenvNoCC.mkDerivation {
    pname = name;
    version = "0.1.0";
    inherit src;
    nativeBuildInputs = [
      pkgs.steel
      pkgs.makeWrapper
    ];
    doCheck = true;
    checkPhase = ''
      STEEL_HOME="$TMPDIR/steel" steel test.scm
    '';
    installPhase = ''
      mkdir -p "$out/share" "$out/bin"
      cp main.scm greeting.scm "$out/share/"
      makeWrapper ${pkgs.steel}/bin/steel "$out/bin/${name}" --add-flags "$out/share/main.scm"
    '';
  };
  tools = [
    pkgs.steel
    pkgs.schemat
  ];
}
