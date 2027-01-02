#!/usr/bin/env bash
set -euo pipefail

lang=$1
repo=$PWD
work=$(mktemp -d)
trap 'cd "$repo" && rm -rf -- "$work"' EXIT
cd "$work"
nix flake new -t "$repo#$lang" example
test "$(nix run --no-update-lock-file ./example)" = "Hello from sampleapp!"
nix run "$repo" -- --lang "$lang" --name demo_app
cd demo_app
nix flake check --no-update-lock-file -L
nix build --no-update-lock-file
test "$(nix run --no-update-lock-file)" = "Hello from demo_app!"
nix run --no-update-lock-file .#test
nix run --no-update-lock-file .#lint
nix fmt
git diff --exit-code

# Documentation edits must leave the package derivation unchanged.
before=$(nix path-info --derivation .)
cp README.md "$work/"
printf '\nDocumentation only.\n' >> README.md
after=$(nix path-info --derivation .)
mv "$work/README.md" .
if [[ "$before" != "$after" ]]; then
  echo "README.md invalidated the $lang package" >&2
  exit 1
fi

case "$lang" in
  basic) tools=(bash-language-server shellcheck bats shellharden) ;;
  c) tools=(clangd clang-tidy cmake ninja lldb gcovr) ;;
  clojure) tools=(clojure clojure-lsp clj-kondo jdb) ;;
  haskell) tools=(ghc cabal haskell-language-server-wrapper ghci ghcid) ;;
  ocaml) tools=(dune ocamllsp utop ocamldebug) ;;
  python) tools=(python pytest basedpyright ruff debugpy coverage) ;;
  roc) tools=(roc lldb) ;;
  rust) tools=(cargo rust-analyzer cargo-nextest lldb cargo-llvm-cov) ;;
  scheme) tools=(steel steel-language-server schemat rlwrap) ;;
  zig) tools=(zig zls lldb) ;;
  *) echo "Missing tool checks for $lang" >&2; exit 1 ;;
esac
# shellcheck disable=SC2016 # Expand inside the development shell.
nix develop -c bash -ec 'for tool; do command -v "$tool"; done' -- \
  watchexec statix deadnix actionlint "${tools[@]}"

if [[ $OSTYPE == linux* ]]; then
  nix eval --impure --expr "import $repo/tests/module.nix (builtins.getFlake \"$PWD\")"
fi

if [[ "$lang" == scheme ]]; then
  printf '(\n' > invalid.scm
  if nix run --no-update-lock-file .#lint > "$work/lint.log" 2>&1; then
    echo "Steel lint accepted a parse error" >&2
    exit 1
  fi
  grep -q invalid.scm "$work/lint.log"
fi
