#!/bin/sh

set -eu

ARCH=$(uname -m)

echo "Installing package dependencies..."
echo "---------------------------------------------------------------"
pacman -Syu --noconfirm --overwrite '/usr/share/qemu/*' \
	dnsmasq          \
	libisoburn       \
	passt            \
	qemu-desktop     \
	qemu-full        \
	swtpm            \
	virt-manager     \
	virtiofsd

echo "Installing debloated packages..."
echo "---------------------------------------------------------------"
get-debloated-pkgs --add-common --prefer-nano ! gtk3-mini

# virt-manager hardcodes /usr/share/virt-manager and prefix=/usr, the patches
# make the paths relative to the installed files so the application is
# relocatable, patch fails the build if upstream changes make them not apply
for p in "$PWD"/patches/*.patch; do
	patch -d / -p1 -i "$p"
done

# Comment this out if you need an AUR package
#make-aur-package PACKAGENAME

# If the application needs to be manually built that has to be done down here

# if you also have to make nightly releases check for DEVEL_RELEASE = 1
#
# if [ "${DEVEL_RELEASE-}" = 1 ]; then
# 	nightly build steps
# else
# 	regular build steps
# fi

# Note that when building manually, you want to output the version of the
# application to a ~/version file and remove VERSION from make-appimage.sh
