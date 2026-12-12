#!/bin/sh

set -eu

ARCH=$(uname -m)
VERSION=$(pacman -Q dolphin | awk '{print $2; exit}')
export ARCH VERSION
export OUTPATH=./dist
export ADD_HOOKS="self-updater.hook"
export UPINFO="gh-releases-zsync|${GITHUB_REPOSITORY%/*}|${GITHUB_REPOSITORY#*/}|latest|*$ARCH.AppImage.zsync"
export ICON=/usr/share/icons/hicolor/scalable/apps/org.kde.dolphin.svg
export DESKTOP=/usr/share/applications/org.kde.dolphin.desktop
export STARTUPWMCLASS=dolphin
export DEPLOY_KF=1

# Deploy dependencies. Konsole is bundled so Dolphin's built-in terminal
# panel (F4) and the "Open Terminal" action work inside the AppImage.
quick-sharun \
	/usr/bin/dolphin                                        \
	/usr/bin/konsole                                        \
	/usr/share/dolphin                                      \
	/usr/lib/qt6/plugins/kf6/parts/konsolepart.so

# Konsole's notification definitions (non-executable, so copy them manually)
mkdir -p ./AppDir/share/knotifications6
cp -v /usr/share/knotifications6/*.notifyrc ./AppDir/share/knotifications6/

# Konsole's service menu ("Open Konsole here")
mkdir -p ./AppDir/share/kio
cp -rv /usr/share/kio/servicemenus ./AppDir/share/kio/

# Turn AppDir into AppImage
quick-sharun --make-appimage

# Test the app for 12 seconds, if the test fails due to the app
# having issues running in the CI use --simple-test instead
quick-sharun --test ./dist/*.AppImage
