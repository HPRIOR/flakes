{
  pkgs,
  name,
  src,
  ...
}:
{
  package = pkgs.writeShellApplication {
    inherit name;
    runtimeEnv.GREETING_LIB = ../lib/greeting.sh;
    text = builtins.readFile ../main.sh;
  };
  tools = with pkgs; [
    bash-language-server
    shellcheck
    shfmt
    bats
  ];
  checks.tests = pkgs.runCommand "bash-tests" { } ''
    cd ${src}
    ${pkgs.bats}/bin/bats test.bats
    touch "$out"
  '';
}
