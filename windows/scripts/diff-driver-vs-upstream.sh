#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$repo_root"

compare() {
  local old="$1"
  local new="$2"
  local old_enc="${3:-raw}"
  local new_enc="${4:-raw}"

  local tmpdir old_tmp new_tmp
  tmpdir="$(mktemp -d)"
  old_tmp="$tmpdir/old/$old.compare"
  new_tmp="$tmpdir/new/$new.compare"

  cleanup() {
    rm -rf "$tmpdir"
  }
  trap cleanup RETURN

  mkdir -p "$(dirname "$old_tmp")" "$(dirname "$new_tmp")"

  case "$old_enc" in
    raw)
      cp "$old" "$old_tmp"
      ;;
    utf16le)
      iconv -f UTF-16LE -t UTF-8 "$old" > "$old_tmp"
      ;;
    latin1)
      iconv -f ISO-8859-1 -t UTF-8 "$old" > "$old_tmp"
      ;;
    *)
      echo "Unknown encoding: $old_enc" >&2
      exit 1
      ;;
  esac

  case "$new_enc" in
    raw)
      cp "$new" "$new_tmp"
      ;;
    utf16le)
      iconv -f UTF-16LE -t UTF-8 "$new" > "$new_tmp"
      ;;
    latin1)
      iconv -f ISO-8859-1 -t UTF-8 "$new" > "$new_tmp"
      ;;
    *)
      echo "Unknown encoding: $new_enc" >&2
      exit 1
      ;;
  esac

  echo "===== $new ====="
  git diff --no-index -- "$old_tmp" "$new_tmp" || true
  echo
}

compare windows/neo-layout/windows/kbdneo2/README.md                          windows/driver/README.md
compare windows/neo-layout/windows/kbdneo2/build/build_all.cmd                windows/driver/build/build_all.cmd
compare windows/neo-layout/windows/kbdneo2/build/build_layout.cmd             windows/driver/build/build_layout.cmd
compare windows/neo-layout/windows/kbdneo2/build/build_variant_x64.cmd        windows/driver/build/build_variant_x64.cmd
compare windows/neo-layout/windows/kbdneo2/build/build_variant_x86.cmd        windows/driver/build/build_variant_x86.cmd
compare windows/neo-layout/windows/kbdneo2/build/build_variant_x86_wow64.cmd  windows/driver/build/build_variant_x86_wow64.cmd
compare windows/neo-layout/windows/kbdneo2/build/kbdneo_win10_install.reg     windows/driver/build/kbdapl_win10_install.reg utf16le raw
compare windows/neo-layout/windows/kbdneo2/build/kbdneo_win10_uninstall.reg   windows/driver/build/kbdapl_win10_uninstall.reg utf16le raw
compare windows/neo-layout/windows/kbdneo2/build/kbdneo_win10_install.reg     windows/driver/build/kbdneoapl_win10_install.reg utf16le raw
compare windows/neo-layout/windows/kbdneo2/build/kbdneo_win10_uninstall.reg   windows/driver/build/kbdneoapl_win10_uninstall.reg utf16le raw
compare windows/neo-layout/windows/kbdneo2/build/zip_all.cmd                  windows/driver/build/zip_all.cmd
compare windows/neo-layout/windows/kbdneo2/build/zip_layout.cmd               windows/driver/build/zip_layout.cmd
compare windows/neo-layout/windows/kbdneo2/source/.vscode/settings.json       windows/driver/source/.vscode/settings.json
compare windows/neo-layout/windows/kbdneo2/source/kbd.sln                     windows/driver/source/kbd.sln
compare windows/neo-layout/windows/kbdneo2/source/kbd_base.c                  windows/driver/source/kbd_base.c
compare windows/neo-layout/windows/kbdneo2/source/kbd_mod.h                   windows/driver/source/kbd_mod.h raw latin1
compare windows/neo-layout/windows/kbdneo2/source/kbdneo2/kbdneo2.c           windows/driver/source/kbdapl/kbdapl.c
compare windows/neo-layout/windows/kbdneo2/source/kbdneo2/kbdneo2.def         windows/driver/source/kbdapl/kbdapl.def
compare windows/neo-layout/windows/kbdneo2/source/kbdneo2/kbdneo2.h           windows/driver/source/kbdapl/kbdapl.h
compare windows/neo-layout/windows/kbdneo2/source/kbdneo2/kbdneo2.rc          windows/driver/source/kbdapl/kbdapl.rc
compare windows/neo-layout/windows/kbdneo2/source/kbdneo2/kbdneo2.c           windows/driver/source/kbdneoapl/kbdneoapl.c
compare windows/neo-layout/windows/kbdneo2/source/kbdneo2/kbdneo2.def         windows/driver/source/kbdneoapl/kbdneoapl.def
compare windows/neo-layout/windows/kbdneo2/source/kbdneo2/kbdneo2.h           windows/driver/source/kbdneoapl/kbdneoapl.h
compare windows/neo-layout/windows/kbdneo2/source/kbdneo2/kbdneo2.rc          windows/driver/source/kbdneoapl/kbdneoapl.rc
compare windows/neo-layout/windows/kbdneo2/source/keysym4utf16.h              windows/driver/source/keysym4utf16.h
