#!/bin/bash

# Derived from Debian xkb-data / xkeyboard-config integration files.
# Original files patched by this script:
#   /usr/share/X11/xkb/rules/base.xml
#   /usr/share/X11/xkb/rules/evdev.xml
#   /usr/share/X11/xkb/symbols/de
# Those upstream files are distributed under permissive X11/MIT-style terms.
# The added neoapl symbols preserve the Neo contributor attribution block in de.patch.

cp /usr/share/X11/xkb/rules/base.xml /usr/share/X11/xkb/rules/base.xml.orig
cp /usr/share/X11/xkb/rules/evdev.xml /usr/share/X11/xkb/rules/evdev.xml.orig
cp /usr/share/X11/xkb/symbols/de /usr/share/X11/xkb/symbols/de.orig

patch /usr/share/X11/xkb/rules/base.xml base.xml.patch
patch /usr/share/X11/xkb/rules/evdev.xml evdev.xml.patch
patch /usr/share/X11/xkb/symbols/de de.patch
