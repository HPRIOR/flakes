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
    nativeBuildInputs = [
      pkgs.cmake
      pkgs.ninja
    ];
    doCheck = true;
  };
  tools = with pkgs; [
    clang
    clang-tools
    lldb
  ];

}
