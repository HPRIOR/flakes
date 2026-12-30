{
  inputs,
  pkgs,
  name,
  src,
  system,
}:
let
  scope = inputs.opam-nix.lib.${system}.buildOpamProject { } name src {
    ocaml-base-compiler = "5.3.0";
    alcotest = "*";
    ocaml-lsp-server = "*";
    utop = "*";
  };
  package = scope.${name}.overrideAttrs (_: {
    doCheck = true;
  });
in
{
  inherit package;
  files = [
    ../sampleapp.opam
    ../dune-project
    ../bin
    ../lib
    ../test
  ];
  tools = [
    scope.ocaml-lsp-server
    scope.utop
    scope.alcotest
    pkgs.opam
    pkgs.ocamlformat
    pkgs.rlwrap
  ];
  lintInputs = package.buildInputs ++ [
    scope.alcotest
    pkgs.stdenv.cc
  ];
  watchExtensions = "ml,mli,opam";
  tasks = {
    test = ''exec dune runtest "$@"'';
    lint = ''exec dune build --profile dev @check "$@"'';
    debug = ''
      dune build bin/main.bc
      exec ocamldebug -I _build/default/lib/.greeting.objs/byte _build/default/bin/main.bc "$@"
    '';
    repl = ''exec dune utop lib "$@"'';
    docs = ''
      mkdir -p _build/docs
      exec ocamldoc -html -d _build/docs lib/*.ml "$@"
    '';
    clean = "exec dune clean";
  };
}
