# SPDX-License-Identifier: 0BSD
PREFIX ?= /usr
BINDIR ?= $(PREFIX)/bin
DATADIR ?= $(PREFIX)/share
SYSCONFDIR ?= /etc
DESTDIR ?=

all:
	@:

check:
	sh -n bin/curve-theme
	sh -n etc/profile.d/curve-themes.sh
	sh -n tests/test_curve_theme.sh
	sh tests/test_curve_theme.sh

install:
	install -Dm755 bin/curve-theme "$(DESTDIR)$(BINDIR)/curve-theme"
	install -Dm644 etc/profile.d/curve-themes.sh "$(DESTDIR)$(SYSCONFDIR)/profile.d/curve-themes.sh"
	install -Dm644 etc/gtk-2.0/gtkrc "$(DESTDIR)$(SYSCONFDIR)/gtk-2.0/gtkrc"
	install -Dm644 etc/gtk-3.0/settings.ini "$(DESTDIR)$(SYSCONFDIR)/gtk-3.0/settings.ini"
	install -Dm644 etc/gtk-4.0/settings.ini "$(DESTDIR)$(SYSCONFDIR)/gtk-4.0/settings.ini"
	install -Dm644 etc/xdg/qt5ct/qt5ct.conf "$(DESTDIR)$(SYSCONFDIR)/xdg/qt5ct/qt5ct.conf"
	install -Dm644 etc/xdg/qt6ct/qt6ct.conf "$(DESTDIR)$(SYSCONFDIR)/xdg/qt6ct/qt6ct.conf"
	install -Dm644 etc/xdg/kdeglobals "$(DESTDIR)$(SYSCONFDIR)/xdg/kdeglobals"
	for t in Curve-Dark Curve-Light; do \
		install -Dm644 "themes/$$t/index.theme" "$(DESTDIR)$(DATADIR)/themes/$$t/index.theme"; \
		install -Dm644 "themes/$$t/gtk-2.0/gtkrc" "$(DESTDIR)$(DATADIR)/themes/$$t/gtk-2.0/gtkrc"; \
		install -Dm644 "themes/$$t/gtk-3.0/gtk.css" "$(DESTDIR)$(DATADIR)/themes/$$t/gtk-3.0/gtk.css"; \
		install -Dm644 "themes/$$t/gtk-3.0/gtk-dark.css" "$(DESTDIR)$(DATADIR)/themes/$$t/gtk-3.0/gtk-dark.css"; \
		install -Dm644 "themes/$$t/gtk-4.0/gtk.css" "$(DESTDIR)$(DATADIR)/themes/$$t/gtk-4.0/gtk.css"; \
		install -Dm644 "themes/$$t/gtk-4.0/gtk-dark.css" "$(DESTDIR)$(DATADIR)/themes/$$t/gtk-4.0/gtk-dark.css"; \
		install -Dm644 "qt5ct/colors/$$t.conf" "$(DESTDIR)$(DATADIR)/qt5ct/colors/$$t.conf"; \
		install -Dm644 "qt6ct/colors/$$t.conf" "$(DESTDIR)$(DATADIR)/qt6ct/colors/$$t.conf"; \
	done
	install -Dm644 color-schemes/CurveDark.colors "$(DESTDIR)$(DATADIR)/color-schemes/CurveDark.colors"
	install -Dm644 color-schemes/CurveLight.colors "$(DESTDIR)$(DATADIR)/color-schemes/CurveLight.colors"
	for f in foot-dark.ini foot-light.ini fuzzel-dark.ini fuzzel-light.ini \
		mako-dark.conf mako-light.conf kdeglobals-dark kdeglobals-light; do \
		install -Dm644 "share/$$f" "$(DESTDIR)$(DATADIR)/curve-themes/$$f"; \
	done
	install -Dm644 COPYING "$(DESTDIR)$(DATADIR)/licenses/curve-themes/COPYING"

.PHONY: all check install
