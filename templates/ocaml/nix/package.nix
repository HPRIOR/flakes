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
in
{
  package = scope.${name}.overrideAttrs (_: {
    doCheck = true;
  });
  tools = [
    scope.ocaml-lsp-server
    scope.utop
    scope.alcotest
    pkgs.opam
    pkgs.ocamlformat
  ];
}
