#!/bin/sh
# Make an already installed, ABI-compatible display image selectable by u-boot-menu.
set -eu
version=$1
abi=$2
out=$3
previous=${4:-}
case "$version" in ''|*[!a-z0-9.+~-]*) exit 2;; esac
case "$abi" in ''|*[!a-z0-9.+~-]*) exit 2;; esac
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
alias="$abi+expej"
mkdir -p "$stage/DEBIAN" "$stage/boot" "$stage/usr/lib" "$stage/usr/share/u-boot-menu/conf.d" "$out"
ln -s "a7a-display-kernel/$version/Image" "$stage/boot/vmlinuz-$alias"
ln -s "initrd.img-$abi" "$stage/boot/initrd.img-$alias"
ln -s "linux-image-$abi" "$stage/usr/lib/linux-image-$alias"
previous_dep=
if [ -n "$previous" ]; then
    case "$previous" in *[!a-z0-9.+~-]*) exit 2;; esac
    [ "$previous" != "$version" ]
    fallback="$alias-previous"
    ln -s "a7a-display-kernel/$previous/Image" "$stage/boot/vmlinuz-$fallback"
    ln -s "initrd.img-$abi" "$stage/boot/initrd.img-$fallback"
    ln -s "linux-image-$abi" "$stage/usr/lib/linux-image-$fallback"
    previous_dep=", a7a-display-kernel-$previous (= $previous)"
fi
cat > "$stage/DEBIAN/control" <<CONTROL
Package: a7a-display-kernel-default
Version: $version
Architecture: arm64
Maintainer: Shawn Chain <w243698397@gmail.com>
Depends: a7a-display-kernel-$version (= $version), linux-image-$abi, u-boot-menu$previous_dep
Description: Boot the selected A733 display kernel with the matching stock initrd and device tree
CONTROL
cat > "$stage/usr/share/u-boot-menu/conf.d/zz-a7a-display.conf" <<'CONF'
# Keep the accepted image selected if other kernels change the menu numbering.
U_BOOT_DEFAULT=$(linux-version list | linux-version sort --reverse |
    awk '$0 == "@ALIAS@" {print "l" (NR - 1); exit}')
U_BOOT_TIMEOUT=40
CONF
sed -i "s/@ALIAS@/$alias/" "$stage/usr/share/u-boot-menu/conf.d/zz-a7a-display.conf"
cat > "$stage/DEBIAN/postinst" <<'POST'
#!/bin/sh
set -eu
if [ "$1" = configure ]; then u-boot-update; fi
POST
cat > "$stage/DEBIAN/postrm" <<'POST'
#!/bin/sh
set -eu
if [ "$1" = remove ]; then u-boot-update; fi
POST
chmod 755 "$stage/DEBIAN/postinst" "$stage/DEBIAN/postrm"
dpkg-deb --root-owner-group --build "$stage" "$out"
