#!/bin/sh
# A separately named boot image uses the existing ABI-compatible module tree.
set -eu
version=$1
image=$2
out=$3
case "$version" in ''|*[!a-z0-9.+~-]*) exit 2;; esac
name=a7a-display-kernel
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
mkdir -p "$stage/DEBIAN" "$stage/boot/$name/$version" "$out"
install -m 0644 "$image" "$stage/boot/$name/$version/Image"
cat > "$stage/DEBIAN/control" <<CONTROL
Package: $name-$version
Version: $version
Architecture: arm64
Maintainer: Shawn Chain <w243698397@gmail.com>
Description: Separate A733 display kernel image for verified boot selection
CONTROL
dpkg-deb --root-owner-group -Zgzip -z1 --build "$stage" "$out"
