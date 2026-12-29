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

# dpkg-scanpackages --arch relies on Debian's native architecture names.
# Jailbreak packages use the custom architecture name "iphoneos-arm", so
# scan without that option and filter each package stanza by its control field.
tmp_packages="$(mktemp)"
trap 'rm -f "$tmp_packages"' EXIT
dpkg-scanpackages pool/main /dev/null > "$tmp_packages"

for arch in iphoneos-arm iphoneos-arm64; do
  dir="dists/stable/main/binary-$arch"
  mkdir -p "$dir"
  awk -v arch="$arch" 'BEGIN { RS=""; ORS="\n\n" }
    {
      n = split($0, lines, "\n")
      for (i = 1; i <= n; i++) {
        if (lines[i] == "Architecture: " arch) {
          print $0
          break
        }
      }
    }' "$tmp_packages" > "$dir/Packages"
  gzip -n -9c "$dir/Packages" > "$dir/Packages.gz"
done

release="dists/stable/Release"
cat > "$release" <<'EOF'
Origin: Myu
Label: Myu
Suite: stable
Codename: stable
Architectures: iphoneos-arm iphoneos-arm64
Components: main
Description: Myu iOS jailbreak package repository
EOF

{
  echo "MD5Sum:"
  for arch in iphoneos-arm iphoneos-arm64; do
    for file in "main/binary-$arch/Packages" "main/binary-$arch/Packages.gz"; do
      (cd dists/stable && md5sum "$file")
    done
  done
  echo "SHA256:"
  for arch in iphoneos-arm iphoneos-arm64; do
    for file in "main/binary-$arch/Packages" "main/binary-$arch/Packages.gz"; do
      (cd dists/stable && sha256sum "$file")
    done
  done
} >> "$release"

echo "APT indexes and Release checksums updated."
