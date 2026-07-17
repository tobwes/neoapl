# neoapl-gpl

`neoapl-gpl` contains keyboard layout integration for a Neo-based German layout extended with APL symbols.

The repository currently contains:

* a Windows keyboard driver under `windows/driver`
* Linux XKB integration under `linux`
* a vendored upstream reference checkout under `windows/neo-layout`

## Repository layout

* `windows/driver`
  Derived Windows driver sources, build scripts, and registry files for the `kbdapl` layout.

* `windows/neo-layout`
  Vendored reference checkout of the upstream Neo layout repository used as the derivation base for the Windows driver review and comparison work.

* `windows/scripts`
  Helper scripts for provenance and diff inspection, including `diff-driver-vs-upstream.sh`.

* `linux`
  Linux XKB patches and generated files for adding a `neoapl` variant to Debian `xkb-data` / `xkeyboard-config`.

## Upstream provenance

### Windows

The Windows driver in `windows/driver` is derived from:

* upstream repository: `https://git.neo-layout.org/neo/neo-layout/src/branch/master`
* imported upstream revision: `59e79d8d`

The vendored upstream checkout is available locally in `windows/neo-layout`.

### Linux

The Linux files are based on Debian `xkb-data` copies of:

* `rules/base.xml`
* `rules/evdev.xml`
* `symbols/de`

The `neoapl` symbol section added to the Linux `de` file is derived from Neo layout material and preserves the original Neo contributor attribution block in the file.

## Licensing

This repository is distributed under the terms in [LICENSE](/home/tobias/workspace/neoapl-gpl/LICENSE:1).

There are two separate provenance tracks inside the tree:

* `windows/driver` is derived from the Neo layout project and carries origin and modification notices in the affected files.
* `linux` combines:
  * permissively licensed `xkb-data` / `xkeyboard-config` base files
  * Neo-derived `neoapl` additions with preserved contributor attribution

See also:

* [windows/driver/README.md](/home/tobias/workspace/neoapl-gpl/windows/driver/README.md:1)
* [linux/README.md](/home/tobias/workspace/neoapl-gpl/linux/README.md:1)

## Windows driver

The Windows driver can be built either with Visual Studio or with the provided build scripts.

Relevant paths:

* sources: `windows/driver/source`
* build scripts: `windows/driver/build`
* upstream comparison helper: `windows/scripts/diff-driver-vs-upstream.sh`

For detailed build instructions, see [windows/driver/README.md](/home/tobias/workspace/neoapl-gpl/windows/driver/README.md:1).

## Linux integration

The Linux tree contains:

* patch files:
  * `linux/base.xml.patch`
  * `linux/evdev.xml.patch`
  * `linux/de.patch`
* generated Debian Bookworm examples under `linux/dists/debian-bookworm`
* a helper installer script: `linux/install.sh`

For provenance and licensing details, see [linux/README.md](/home/tobias/workspace/neoapl-gpl/linux/README.md:1).

## Comparison helper

To inspect how the current Windows driver differs from the vendored upstream source, run:

```bash
windows/scripts/diff-driver-vs-upstream.sh
```
