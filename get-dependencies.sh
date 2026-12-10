#!/bin/sh

set -eu

echo "Installing package dependencies..."
echo "---------------------------------------------------------------"
pacman -Syu --noconfirm \
	breeze              \
	breeze-icons        \
	hunspell            \
	hunspell-en_us      \
	kcolorscheme        \
	kconfig             \
	kcoreaddons         \
	kdeclarative        \
	kguiaddons          \
	ki18n               \
	kiconthemes         \
	kirigami            \
	kirigami-addons     \
	kitemmodels         \
	kmime               \
	knotifications      \
	kvantum             \
	kwindowsystem       \
	lxqt-qtplugin       \
	md4c                \
	md4qt               \
	qqc2-desktop-style  \
	qt6ct               \
	qt6-declarative     \
	qt6-imageformats    \
	qt6-svg             \
	sonnet              \
	syntax-highlighting

if [ "${DEVEL_RELEASE-}" = 1 ]; then
	pacman -S --needed --noconfirm cmake extra-cmake-modules git ninja
else
	pacman -S --needed --noconfirm marknote
fi

echo "Installing debloated packages..."
echo "---------------------------------------------------------------"
get-debloated-pkgs --add-common --prefer-nano kiconthemes-mini

if [ "${DEVEL_RELEASE-}" = 1 ]; then
	echo "Building Marknote from git..."
	echo "---------------------------------------------------------------"
	git clone --depth 1 https://github.com/KDE/marknote.git ./marknote-src
	git -C ./marknote-src rev-parse --short HEAD > ~/version
	cmake -S ./marknote-src -B ./marknote-src/build -G Ninja \
		-DCMAKE_BUILD_TYPE=Release   \
		-DCMAKE_INSTALL_PREFIX=/usr  \
		-DCMAKE_INSTALL_LIBDIR=lib   \
		-DBUILD_TESTING=OFF
	cmake --build ./marknote-src/build
	cmake --install ./marknote-src/build
fi
