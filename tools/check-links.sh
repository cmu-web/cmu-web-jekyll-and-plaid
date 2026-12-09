#!/usr/bin/env bash
# Build the docs site with the theme in this checkout, then check its own
# links and #anchors offline with lychee, using the settings in lychee.toml.
# Links to other sites are left to the weekly Check Links workflow.
# Run from the checkout: tools/check-links.sh
set -euo pipefail

cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

# Copy the docs and the theme into a work folder, and turn off remote_theme,
# so the build uses the theme as it is here, not as pushed
mkdir "$work/src"
tar -C docs --exclude=./_site --exclude=./.jekyll-cache --exclude=./vendor \
  --exclude=./.bundle -cf - . | tar -C "$work/src" -xf -
cp -r _layouts _includes assets "$work/src"
echo "remote_theme: false" > "$work/src/_check.yml"

# Build with the docs' Gemfile, from the work folder
export BUNDLE_GEMFILE="$PWD/docs/Gemfile"
(cd "$work/src" && PAGES_REPO_NWO=cmu-web/cmu-web-jekyll-and-plaid \
  bundle exec jekyll build --quiet --config _config.yml,_check.yml --destination "$work/site")

# Use lychee from PATH, or from nixpkgs through Nix
if command -v lychee >/dev/null; then
  lychee=(lychee)
elif command -v nix >/dev/null; then
  lychee=(nix --extra-experimental-features "nix-command flakes" shell nixpkgs#lychee -c lychee)
else
  echo "check-links.sh runs lychee. Install it with Homebrew (brew install lychee), Cargo (cargo install lychee) or a release binary from https://github.com/lycheeverse/lychee/releases." >&2
  exit 1
fi

# Check the pages, resolving links that start with / from the site's root
"${lychee[@]}" --config lychee.toml --offline --no-progress \
  --root-dir "$work/site" "$work/site/**/*.html"
