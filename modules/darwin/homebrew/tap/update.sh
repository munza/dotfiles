#!/usr/bin/env bash
# Bumps tap formulae to their latest release: version and checksum, from each
# project's release metadata. Run from the repo root; the weekly update
# workflow runs it next to `nix flake update`. Needs curl and jq.
set -euo pipefail

formula=modules/darwin/homebrew/tap/Formula/herdr-core.rb
meta=$(curl -fsSL https://releases.herdr.dev/core/latest.json)
version=$(jq -r .version <<<"$meta")
sha=$(jq -r '.targets["macos-aarch64"].sha256' <<<"$meta")

sed -i.bak -E \
  -e "s|core/[0-9][0-9.]*/herdr-core-macos-aarch64|core/${version}/herdr-core-macos-aarch64|" \
  -e "s|sha256 \"[0-9a-f]{64}\"|sha256 \"${sha}\"|" \
  "$formula"
rm "$formula.bak"
echo "herdr-core: ${version}"
