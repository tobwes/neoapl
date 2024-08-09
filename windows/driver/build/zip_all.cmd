REM Derived from neo-layout.org / windows/kbdneo2/build/zip_all.cmd
REM Original filename: zip_all.cmd
REM Upstream repository: https://git.neo-layout.org/neo/neo-layout/src/branch/master
REM Imported from upstream commit: 59e79d8d
REM Modified for neoapl on 2026-07-17 by Tobias Wessels (wessels.tobias@arcor.de)
REM License: GPL-3.0-or-later, see LICENSE in the repository root

@echo off

call zip_layout neo2 neo
call zip_layout gr2 qwertz
call zip_layout bone
call zip_layout mine
call zip_layout koy
call zip_layout noted
