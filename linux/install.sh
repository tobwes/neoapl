#!/bin/bash

cp /usr/share/X11/xkb/rules/base.xml /usr/share/X11/xkb/rules/base.xml.orig
cp /usr/share/X11/xkb/rules/evdev.xml /usr/share/X11/xkb/rules/evdev.xml.orig
cp /usr/share/X11/xkb/symbols/de /usr/share/X11/xkb/symbols/de.orig

patch /usr/share/X11/xkb/rules/base.xml base.xml.patch
patch /usr/share/X11/xkb/rules/evdev.xml evdev.xml.patch
patch /usr/share/X11/xkb/symbols/de de.patch
