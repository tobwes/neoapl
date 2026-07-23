REM Derived from neo-layout.org / windows/kbdneo2/build/build_all.cmd
REM Original filename: build_all.cmd
REM Upstream repository: https://git.neo-layout.org/neo/neo-layout/src/branch/master
REM Imported from upstream commit: 59e79d8d
REM Modified for neoapl on 2026-07-17 by Tobias Wessels (wessels.tobias@arcor.de)
REM License: GPL-3.0-or-later, see LICENSE in the repository root

@echo off

echo Baue alle Layouts (NeoAPL, QwertzAPL) ...
echo.

call build_layout apl
if errorlevel 1 exit /b 1
call build_layout neoapl
if errorlevel 1 exit /b 1

IF NOT EXIST x64 mkdir x64
copy /Y "..\source\kbdapl\x64\kbdapl.dll" "x64\" >nul
if errorlevel 1 exit /b 1
copy /Y "..\source\kbdapl\x64\kbdapl.lib" "x64\" >nul
if errorlevel 1 exit /b 1
copy /Y "..\source\kbdapl\x64\kbdapl.exp" "x64\" >nul
if errorlevel 1 exit /b 1
copy /Y "..\source\kbdapl\x64\kbdapl.pdb" "x64\" >nul
if errorlevel 1 exit /b 1

copy /Y "..\source\kbdneoapl\x64\kbdneoapl.dll" "x64\" >nul
if errorlevel 1 exit /b 1
copy /Y "..\source\kbdneoapl\x64\kbdneoapl.lib" "x64\" >nul
if errorlevel 1 exit /b 1
copy /Y "..\source\kbdneoapl\x64\kbdneoapl.exp" "x64\" >nul
if errorlevel 1 exit /b 1
copy /Y "..\source\kbdneoapl\x64\kbdneoapl.pdb" "x64\" >nul
if errorlevel 1 exit /b 1
