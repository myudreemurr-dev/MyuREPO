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

echo "=== OldChat Debian control metadata ==="
dpkg-deb -f pool/main/OldChat.deb Package Version Architecture Depends || true
echo "=== End OldChat metadata ==="
for arch in iphoneos-arm iphoneos-arm64; do
  dir="dists/stable/main/binary-$arch"
  mkdir -p "$dir"
  dpkg-scanpackages --arch "$arch" pool/main /dev/null > "$dir/Packages"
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
