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
      pkgs.roc
      pkgs.writableTmpDirAsHomeHook
    ];
    buildPhase = "roc build --opt=speed main.roc";
    doCheck = true;
    checkPhase = "roc test Greeting.roc";
    installPhase = "install -Dm755 main $out/bin/${name}";
  };
  tools = with pkgs; [ roc ];

}
