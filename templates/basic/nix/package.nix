{ pkgs, name, ... }:
{
  files = [
    ../main.sh
    ../lib
    ../test.bats
  ];
  package = pkgs.writeShellApplication {
    inherit name;
    runtimeEnv.GREETING_LIB = ../lib/greeting.sh;
    text = builtins.readFile ../main.sh;
  };
  tools = with pkgs; [
    bashInteractive
    bash-language-server
    shfmt
    bats
    shellharden
  ];
  testInputs = [ pkgs.bats ];
  lintInputs = [ pkgs.shellcheck ];
  watchExtensions = "sh,bats";
  tasks = {
    test = ''exec bats "$@" test.bats'';
    lint = ''exec shellcheck "$@" main.sh lib/*.sh'';
    debug = ''exec bash -x main.sh "$@"'';
    repl = ''exec bash --rcfile lib/greeting.sh -i "$@"'';
  };
}
