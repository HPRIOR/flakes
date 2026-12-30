#!/usr/bin/env bash
set -euo pipefail

lang=$1
repo=$PWD
work=$(mktemp -d)
trap 'cd "$repo" && rm -rf -- "$work"' EXIT
cd "$work"
nix flake new -t "$repo#$lang" example
nix run "$repo" -- --lang "$lang" --name demo_app
cd demo_app
nix flake check --no-update-lock-file -L
nix build --no-update-lock-file
test "$(nix run)" = "Hello from demo_app!"
nix fmt
git diff --exit-code
case "$lang" in
  basic) tools="bash-language-server shellcheck bats" ;;
  c) tools="clangd cmake ninja" ;;
  clojure) tools="clojure clojure-lsp clj-kondo" ;;
  haskell) tools="ghc cabal haskell-language-server-wrapper" ;;
  ocaml) tools="dune ocamllsp utop" ;;
  python) tools="python pytest basedpyright ruff" ;;
  roc) tools="roc" ;;
  rust) tools="cargo rust-analyzer cargo-nextest" ;;
  scheme) tools="steel steel-language-server schemat" ;;
  zig) tools="zig zls" ;;
esac
nix develop -c bash -ec 'for tool; do command -v "$tool"; done' -- $tools

if [[ $OSTYPE == linux* ]]; then
  nix eval --impure --expr "import $repo/tests/module.nix (builtins.getFlake \"$PWD\")"
fi
