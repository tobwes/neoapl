# Linux Driver Provenance and Licensing

This directory contains Linux keyboard layout integration for `neoapl`.

## Upstream files

The `.orig` files under `linux/dists/debian-bookworm/` are copies of files from Debian `xkb-data`:

* `rules/base.xml`
* `rules/evdev.xml`
* `symbols/de`

These files come from the `xkeyboard-config` project as packaged by Debian. Their licensing is the permissive X11/MIT-style license family documented by the `xkb-data` package in `/usr/share/doc/xkb-data/copyright`.

## Local modifications

The following files are local modifications or patch artifacts derived from those upstream files:

* `base.xml.patch`
* `evdev.xml.patch`
* `de.patch`
* `dists/debian-bookworm/base.xml`
* `dists/debian-bookworm/evdev.xml`
* `dists/debian-bookworm/de`
* `install.sh`

The added `neoapl` symbol definitions in `de.patch` and `dists/debian-bookworm/de` are derived from Neo layout material and preserve the original Neo attribution block for:

* Hanno Behrens
* Stephan Hilb
* lucky
* Benjamin Kellermann
* Erik Streb
* and other Neo contributors

For repository-wide licensing of this project, see `LICENSE` in the repository root.
