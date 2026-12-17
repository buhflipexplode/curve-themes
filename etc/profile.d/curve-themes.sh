# SPDX-License-Identifier: 0BSD
# Curve Linux toolkit theme environment defaults.
# Note: GTK_THEME is intentionally NOT set so GTK 3, GTK 4, and libadwaita
# honor /etc/gtk-{3,4}.0/settings.ini, ~/.config/gtk-{3,4}.0/settings.ini,
# gsettings, and live curve-theme dark/light switching.

: "${XCURSOR_THEME:=Adwaita}"
: "${XCURSOR_SIZE:=24}"
export XCURSOR_THEME XCURSOR_SIZE

if [ -z "${QT_QPA_PLATFORMTHEME:-}" ]; then
	if [ -f /usr/lib/qt6/plugins/platformthemes/libqt6ct.so ] || command -v qt6ct >/dev/null 2>&1; then
		QT_QPA_PLATFORMTHEME=qt6ct
		export QT_QPA_PLATFORMTHEME
	elif [ -f /usr/lib/qt/plugins/platformthemes/libqt5ct.so ] || command -v qt5ct >/dev/null 2>&1; then
		QT_QPA_PLATFORMTHEME=qt5ct
		export QT_QPA_PLATFORMTHEME
	elif [ -z "${QT_STYLE_OVERRIDE:-}" ]; then
		QT_STYLE_OVERRIDE=Fusion
		export QT_STYLE_OVERRIDE
	fi
fi
