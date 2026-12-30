{
  inputs,
  pkgs,
  name,
  src,
  ...
}:
{
  package = inputs.clj-nix.lib.mkCljApp {
    inherit pkgs;
    modules = [
      {
        projectSrc = src;
        name = "local/${name}";
        main-ns = "sample-app.cli";
      }
    ];
  };
  inputsFrom = [ ];
  tools = with pkgs; [
    jdk
    clojure
    clojure-lsp
    clj-kondo
    cljfmt
  ];
  checks.tests = pkgs.runCommand "clojure-tests" { } ''
    cd ${src}
    ${pkgs.clj-kondo}/bin/clj-kondo --lint src test
    ${pkgs.jdk}/bin/java -cp "src:test:${pkgs.clojure}/libexec/*" clojure.main -m sample-app.core-test
    touch "$out"
  '';
}
