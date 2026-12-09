#!/bin/sh

set -eu

ARCH=$(uname -m)
VERSION=$(pacman -Q virt-manager | awk '{print $2; exit}') # example command to get version of application here
export ARCH VERSION
export OUTPATH=./dist
export APPNAME=virt-manager
export ADD_HOOKS="self-updater.hook"
export UPINFO="gh-releases-zsync|${GITHUB_REPOSITORY%/*}|${GITHUB_REPOSITORY#*/}|latest|*$ARCH.AppImage.zsync"
export ICON=/usr/share/icons/hicolor/256x256/apps/virt-manager.png
export DESKTOP=/usr/share/applications/virt-manager.desktop

export DEPLOY_PYTHON=1
export DEPLOY_OPENGL=1
export DEPLOY_VULKAN=1
# libvirt hardcodes /usr/bin, /usr/lib and /usr/share and spawns its own
# daemons by absolute path, patch those paths in the libvirt libraries
export PATH_MAPPING_HARDCODED="libvirt.so.0.* libvirt_driver_*.so virt*d"

# Deploy dependencies
quick-sharun \
	/usr/bin/virt-manager \
	/usr/bin/virt*d \
	/usr/bin/qemu-system-* \
	/usr/bin/qemu-img \
	/usr/bin/qemu-nbd \
	/usr/bin/qemu-pr-helper \
	/usr/bin/qemu-storage-daemon \
	/usr/bin/swtpm* \
	/usr/bin/xorriso* \
	/usr/bin/[gs]etfacl \
	/usr/bin/cpio \
	/usr/bin/dnsmasq \
	/usr/bin/passt \
	/usr/lib/libvirt/* \
	/usr/lib/qemu/*.so \
	/usr/lib/virtiofsd \
	/usr/lib/libgtk-3.so* \
	/usr/lib/libvte-2.91.so* \
	/usr/lib/libgtksourceview-4.so* \
	/usr/lib/libgtk-vnc-*.so* \
	/usr/lib/libspice-client-gtk-*.so* \
	/usr/lib/libvirt-glib-*.so* \
	/usr/lib/libosinfo-*.so* \
	/usr/lib/python*/site-packages/gi/*.so \
	/usr/lib/python*/site-packages/cairo/*.so \
	/usr/lib/python*/site-packages/libvirtmod.*.so \
	/usr/lib/python*/site-packages/libxml2mod.*.so \
	/usr/share/virt-manager \
	/usr/share/osinfo \
	/usr/share/hwdata \
	/usr/share/libvirt \
	/usr/share/qemu \
	/usr/share/edk2

# Additional changes can be done in between here

# Turn AppDir into AppImage
quick-sharun --make-appimage

# Test the app for 12 seconds, if the test fails due to the app
# having issues running in the CI use --simple-test instead
quick-sharun --test ./dist/*.AppImage
