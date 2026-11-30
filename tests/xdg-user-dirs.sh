#!/usr/bin/env bash
# Run with: bash tests/xdg-user-dirs.sh
set -eu
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
export fixtureHome="$tmp/fixture home"
nix eval --impure --raw --expr 'import ./tests/xdg-user-dirs.nix { home = builtins.getEnv "fixtureHome"; }' > "$tmp/activate"
export HOME="$fixtureHome"
mkdir "$HOME"
cd "$tmp"
ln -s absent "$HOME/dangling"
export VERBOSE_ARG=
DRY_RUN=1 bash -eu activate > dry-run
grep -Fq 'mkdir -p' dry-run
[[ ! -e "$HOME/Media-local" ]]
bash -eu activate
bash -eu activate
[[ -d "$HOME/Media-local" && -d "$HOME/it's \$(touch INJECTED)" && -d "$HOME/archive" ]]
[[ ! -e INJECTED && -L "$HOME/dangling" && ! -e "$HOME/absent" ]]
[[ ! -e "$HOME/offline exact" && ! -e "$HOME/Media" ]]
