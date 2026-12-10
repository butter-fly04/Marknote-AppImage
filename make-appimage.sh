#!/bin/sh

set -eu

ARCH=$(uname -m)
if [ "${DEVEL_RELEASE-}" = 1 ]; then
	VERSION=$(cat ~/version)
else
	VERSION=$(pacman -Q marknote | awk '{print $2; exit}')
fi
export ARCH VERSION
export OUTPATH=./dist
export ADD_HOOKS="self-updater.hook"
export UPINFO="gh-releases-zsync|${GITHUB_REPOSITORY%/*}|${GITHUB_REPOSITORY#*/}|latest|*$ARCH.AppImage.zsync"
export ICON=/usr/share/icons/hicolor/scalable/apps/org.kde.marknote.svg
export DESKTOP=/usr/share/applications/org.kde.marknote.desktop
export STARTUPWMCLASS=org.kde.marknote
export DEPLOY_KF=1

# Keep only the Hunspell Sonnet backend. The aspell, hspell and voikko
# plugins link against optional libraries we do not install, and
# quick-sharun also deploys this whole directory because DEPLOY_KF=1.
rm -f /usr/lib/qt6/plugins/kf6/sonnet/sonnet_aspell.so \
      /usr/lib/qt6/plugins/kf6/sonnet/sonnet_hspell.so \
      /usr/lib/qt6/plugins/kf6/sonnet/sonnet_voikko.so

# Deploy dependencies
quick-sharun \
	/usr/bin/marknote                 \
	/usr/lib/qt6/plugins/kf6/sonnet/* \
	/usr/share/hunspell               \
	/usr/share/org.kde.syntax-highlighting

# Turn AppDir into AppImage
quick-sharun --make-appimage

# Run the app under Xvfb and fail if it exits early
quick-sharun --test ./dist/*.AppImage
