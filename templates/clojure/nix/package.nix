{
  inputs,
  pkgs,
  name,
  src,
  ...
}:
let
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
  # Resolve with the application's locked Maven and Git cache. Keep source
  # paths relative so Java reads the working tree during development.
  cache = package.deps-cache;
  classpath =
    pkgs.runCommand "clojure-classpath"
      {
        nativeBuildInputs = [ pkgs.clojure ];
      }
      ''
        cp ${../deps.edn} deps.edn
        export HOME="${cache}" JAVA_TOOL_OPTIONS="-Duser.home=${cache}"
        export CLJ_CONFIG="$HOME/.clojure" GITLIBS="$HOME/.gitlibs" CLJ_CACHE="$TMPDIR/cp"
        clojure -Srepro -Spath > "$out"
      '';
  cp = ''"test:$(cat ${classpath})"'';
  clj = "java -cp ${cp} clojure.main";
  cljPkgs = pkgs.extend inputs.clj-nix.overlays.default;
in
{
  inherit package;
  files = [
    ../deps.edn
    ../deps-lock.json
    ../src
    ../test
  ];
  inputsFrom = [ ];
  tools = with pkgs; [
    jdk
    clojure
    clojure-lsp
    clj-kondo
    cljfmt
    rlwrap
  ];
  testInputs = [ pkgs.jdk ];
  lintInputs = [ pkgs.clj-kondo ];
  watchExtensions = "clj,cljc,edn";
  tasks = {
    test = ''exec ${clj} -m sample-app.core-test "$@"'';
    lint = ''exec clj-kondo --lint src test "$@"'';
    debug = ''exec jdb -classpath ${cp} clojure.main -m sample-app.cli "$@"'';
    repl = ''exec rlwrap ${clj} -r "$@"'';
    lock = ''exec ${cljPkgs.deps-lock}/bin/deps-lock "$@"'';
    clean = "rm -rf -- .cpcache .clj-kondo/.cache";
  };
}
