#!/bin/sh
# SPDX-License-Identifier: 0BSD
# Automated test suite for curve-themes and curve-theme CLI.
set -eu

SRC_DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
TMP_DIR=$(mktemp -d "${TMPDIR:-/tmp}/curve-themes-test.XXXXXX")
trap 'rm -rf "$TMP_DIR"' EXIT INT TERM

STAGE="$TMP_DIR/root"
HOME_DIR="$TMP_DIR/home"
CFG_DIR="$HOME_DIR/.config"
PTS_CAPTURE="$TMP_DIR/fake-pts"
mkdir -p "$STAGE" "$HOME_DIR" "$CFG_DIR"
: >"$PTS_CAPTURE"

make -C "$SRC_DIR" DESTDIR="$STAGE" PREFIX=/usr SYSCONFDIR=/etc install >/dev/null

run_ct() {
	HOME="$HOME_DIR" \
	XDG_CONFIG_HOME="$CFG_DIR" \
	CURVE_THEMES_ROOT="$STAGE" \
	CURVE_THEME_TEST_PTS="$PTS_CAPTURE" \
	sh "$STAGE/usr/bin/curve-theme" "$@"
}

# 1. Default status is dark
st=$(run_ct status)
[ "$st" = "dark" ] || { echo "FAIL: expected default dark, got $st" >&2; exit 1; }

# 2. Switch to light and verify all toolkit configs + OSC sequences
: >"$PTS_CAPTURE"
run_ct light
[ "$(run_ct status)" = "light" ] || { echo "FAIL: status after light" >&2; exit 1; }
grep -q '^gtk-theme-name=Curve-Light$' "$CFG_DIR/gtk-3.0/settings.ini"
grep -q '^gtk-icon-theme-name=Frost$' "$CFG_DIR/gtk-3.0/settings.ini"
grep -q '^gtk-application-prefer-dark-theme=0$' "$CFG_DIR/gtk-3.0/settings.ini"
grep -q '^gtk-theme-name=Curve-Light$' "$CFG_DIR/gtk-4.0/settings.ini"
grep -q '^gtk-icon-theme-name=Frost$' "$CFG_DIR/gtk-4.0/settings.ini"
[ ! -e "$CFG_DIR/gtk-4.0/gtk.css" ]
[ ! -e "$CFG_DIR/gtk-3.0/gtk.css" ]
grep -q 'Curve-Light' "$HOME_DIR/.gtkrc-2.0"
grep -q '^gtk-icon-theme-name = "Frost"$' "$HOME_DIR/.gtkrc-2.0"
grep -q 'Curve-Light\.conf' "$CFG_DIR/qt5ct/qt5ct.conf"
grep -q '^icon_theme=Frost$' "$CFG_DIR/qt5ct/qt5ct.conf"
grep -q '^custom_palette=true$' "$CFG_DIR/qt5ct/qt5ct.conf"
grep -q 'Curve-Light\.conf' "$CFG_DIR/qt6ct/qt6ct.conf"
grep -q '^icon_theme=Frost$' "$CFG_DIR/qt6ct/qt6ct.conf"
grep -q '^custom_palette=true$' "$CFG_DIR/qt6ct/qt6ct.conf"
grep -q '^ColorScheme=CurveLight$' "$CFG_DIR/kdeglobals"
grep -q '^Theme=Frost$' "$CFG_DIR/kdeglobals"
grep -q '^initial-color-theme=light$' "$CFG_DIR/curve/foot-theme.ini"
grep -q '^background=ffffffff$' "$CFG_DIR/fuzzel/fuzzel.ini"
grep -q '^icon-theme=Frost$' "$CFG_DIR/fuzzel/fuzzel.ini"
grep -q '^background-color=#FFFFFF$' "$CFG_DIR/mako/config"
tr '\033\007' 'E\n' <"$PTS_CAPTURE" | grep -q 'E\]11;#FAF7F8$'
tr '\033\007' 'E\n' <"$PTS_CAPTURE" | grep -q 'E\]10;#181416$'
tr '\033\007' 'E\n' <"$PTS_CAPTURE" | grep -q 'E\]12;#C85656$'
tr '\033\007' 'E\n' <"$PTS_CAPTURE" | grep -q 'E\]4;1;#C85656$'

# 3. Toggle back to dark and verify Matte Dark configs + OSC sequences
: >"$PTS_CAPTURE"
run_ct toggle
[ "$(run_ct status)" = "dark" ] || { echo "FAIL: status after toggle" >&2; exit 1; }
grep -q '^gtk-theme-name=Curve-Dark$' "$CFG_DIR/gtk-3.0/settings.ini"
grep -q '^gtk-icon-theme-name=Frost$' "$CFG_DIR/gtk-3.0/settings.ini"
grep -q '^gtk-application-prefer-dark-theme=0$' "$CFG_DIR/gtk-3.0/settings.ini"
grep -q '^gtk-theme-name=Curve-Dark$' "$CFG_DIR/gtk-4.0/settings.ini"
grep -q '^gtk-icon-theme-name=Frost$' "$CFG_DIR/gtk-4.0/settings.ini"
grep -q '^gtk-icon-theme-name = "Frost"$' "$HOME_DIR/.gtkrc-2.0"
grep -q 'Curve-Dark\.conf' "$CFG_DIR/qt5ct/qt5ct.conf"
grep -q '^icon_theme=Frost$' "$CFG_DIR/qt5ct/qt5ct.conf"
grep -q 'Curve-Dark\.conf' "$CFG_DIR/qt6ct/qt6ct.conf"
grep -q '^icon_theme=Frost$' "$CFG_DIR/qt6ct/qt6ct.conf"
grep -q '^ColorScheme=CurveDark$' "$CFG_DIR/kdeglobals"
grep -q '^Theme=Frost$' "$CFG_DIR/kdeglobals"
grep -q '^initial-color-theme=dark$' "$CFG_DIR/curve/foot-theme.ini"
grep -q '^background=181416ff$' "$CFG_DIR/fuzzel/fuzzel.ini"
grep -q '^icon-theme=Frost$' "$CFG_DIR/fuzzel/fuzzel.ini"
grep -q '^gtk-icon-theme-name = "Frost"$' "$STAGE/etc/gtk-2.0/gtkrc"
grep -q '^gtk-icon-theme-name=Frost$' "$STAGE/etc/gtk-3.0/settings.ini"
grep -q '^gtk-icon-theme-name=Frost$' "$STAGE/etc/gtk-4.0/settings.ini"
grep -q '^icon_theme=Frost$' "$STAGE/etc/xdg/qt5ct/qt5ct.conf"
grep -q '^icon_theme=Frost$' "$STAGE/etc/xdg/qt6ct/qt6ct.conf"
grep -q '^Theme=Frost$' "$STAGE/etc/xdg/kdeglobals"
grep -q '^IconTheme=Frost$' "$STAGE/usr/share/themes/Curve-Dark/index.theme"
grep -q '^IconTheme=Frost$' "$STAGE/usr/share/themes/Curve-Light/index.theme"
grep -q '^background-color=#181416$' "$CFG_DIR/mako/config"
tr '\033\007' 'E\n' <"$PTS_CAPTURE" | grep -q 'E\]11;#120F11$'
tr '\033\007' 'E\n' <"$PTS_CAPTURE" | grep -q 'E\]10;#F5ECEE$'
tr '\033\007' 'E\n' <"$PTS_CAPTURE" | grep -q 'E\]12;#EA8383$'
tr '\033\007' 'E\n' <"$PTS_CAPTURE" | grep -q 'E\]4;1;#EA8383$'

# 4. Verify profile.d script never exports GTK_THEME and defaults XCURSOR_THEME/XCURSOR_SIZE
unset GTK_THEME QT_QPA_PLATFORMTHEME QT_STYLE_OVERRIDE XCURSOR_THEME XCURSOR_SIZE
. "$STAGE/etc/profile.d/curve-themes.sh"
[ -z "${GTK_THEME:-}" ] || { echo "FAIL: GTK_THEME must not be set" >&2; exit 1; }
[ "${XCURSOR_THEME:-}" = "Adwaita" ] || { echo "FAIL: XCURSOR_THEME expected Adwaita, got ${XCURSOR_THEME:-}" >&2; exit 1; }
[ "${XCURSOR_SIZE:-}" = "24" ] || { echo "FAIL: XCURSOR_SIZE expected 24, got ${XCURSOR_SIZE:-}" >&2; exit 1; }

# 5. Verify README has zero backticks
if grep -q '`' "$SRC_DIR/README"; then
	echo "FAIL: backtick found in README" >&2
	exit 1
fi

echo "PASS: test_curve_theme"
