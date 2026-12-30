#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

command -v dpkg-scanpackages >/dev/null || {
  echo "Missing dpkg-scanpackages. Install dpkg-dev." >&2
  exit 1
}
command -v gzip >/dev/null || {
  echo "Missing gzip." >&2
  exit 1
}

mkdir -p pool/main

# Legacy Cydia source URLs are added as flat APT repositories (distribution ./).
# Therefore Release and Packages must be served from the repository root.
tmp_packages="$(mktemp)"
trap 'rm -f "$tmp_packages"' EXIT

dpkg-scanpackages pool/main /dev/null > "$tmp_packages"

awk 'BEGIN { RS=""; ORS="\n\n" }
  {
    n = split($0, lines, "\n")
    for (i = 1; i <= n; i++) {
      if (lines[i] == "Architecture: iphoneos-arm") {
        print $0
        break
      }
    }
  }' "$tmp_packages" > Packages

gzip -n -9c Packages > Packages.gz

cat > Release <<'EOF'
Origin: Myu
Label: Myu
Suite: stable
Version: 1.0
Architectures: iphoneos-arm
Description: Myu iOS jailbreak package repository
EOF

{
  echo "MD5Sum:"
  md5sum Packages Packages.gz | awk '{ print " " $1 " " $2 " " $3 }'
  echo "SHA256:"
  sha256sum Packages Packages.gz | awk '{ print " " $1 " " $2 " " $3 }'
} >> Release

echo "Flat APT indexes and Release checksums updated."
