{
  pkgs,
  name,
  src,
  ...
}:
{
  package = pkgs.stdenv.mkDerivation {
    pname = name;
    version = "0.1.0";
    inherit src;
    nativeBuildInputs = [ pkgs.zig_0_16.hook ];
    doCheck = true;
    checkPhase = "zig build test";
  };
  tools = with pkgs; [
    zig_0_16
    zls_0_16
    lldb
  ];

}
