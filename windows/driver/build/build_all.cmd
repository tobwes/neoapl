REM Derived from neo-layout.org / windows/kbdneo2/build/build_all.cmd
REM Original filename: build_all.cmd
REM Upstream repository: https://git.neo-layout.org/neo/neo-layout/src/branch/master
REM Imported from upstream commit: 59e79d8d
REM Modified for neoapl on 2026-07-17 by Tobias Wessels (wessels.tobias@arcor.de)
REM License: GPL-3.0-or-later, see LICENSE in the repository root

@echo off

echo Baue alle Layouts (NeoAPL, QwertzAPL) ...
echo.

pushd ..\source

REM Zuerst die x64-Varianten bauen

set "vswhere=C:\Program Files (x86)\Microsoft Visual Studio\Installer\vswhere.exe"
set "buildtools_dir="

if exist "%vswhere%" (
    for /f "usebackq delims=" %%I in (`"%vswhere%" -latest -products Microsoft.VisualStudio.Product.BuildTools -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath`) do set "buildtools_dir=%%I"
)

if not defined buildtools_dir (
    for /f "delims=" %%I in ('dir /b /ad /o-n "C:\Program Files (x86)\Microsoft Visual Studio\*\BuildTools" 2^>nul') do (
        set "buildtools_dir=C:\Program Files (x86)\Microsoft Visual Studio\%%I\BuildTools"
        goto :buildtools_found
    )
)

:buildtools_found
if not defined buildtools_dir (
    echo Konnte keine Visual Studio Build Tools Installation finden.
    exit /b 1
)

pushd "%buildtools_dir%"
call "%buildtools_dir%\VC\Auxiliary\Build\vcvarsx86_amd64.bat"
popd

cd kbdapl
IF NOT EXIST x64 mkdir x64
call ..\..\build\build_variant_x64.cmd apl
if errorlevel 1 exit /b 1
IF NOT EXIST ..\..\build\x64 mkdir ..\..\build\x64
copy /Y "x64\kbdapl.dll" "..\..\build\x64\" >nul
if errorlevel 1 exit /b 1
copy /Y "x64\kbdapl.lib" "..\..\build\x64\" >nul
if errorlevel 1 exit /b 1
copy /Y "x64\kbdapl.exp" "..\..\build\x64\" >nul
if errorlevel 1 exit /b 1
copy /Y "x64\kbdapl.pdb" "..\..\build\x64\" >nul
if errorlevel 1 exit /b 1
cd ..

cd kbdneoapl
IF NOT EXIST x64 mkdir x64
call ..\..\build\build_variant_x64.cmd neoapl
if errorlevel 1 exit /b 1
copy /Y "x64\kbdneoapl.dll" "..\..\build\x64\" >nul
if errorlevel 1 exit /b 1
copy /Y "x64\kbdneoapl.lib" "..\..\build\x64\" >nul
if errorlevel 1 exit /b 1
copy /Y "x64\kbdneoapl.exp" "..\..\build\x64\" >nul
if errorlevel 1 exit /b 1
copy /Y "x64\kbdneoapl.pdb" "..\..\build\x64\" >nul
if errorlevel 1 exit /b 1
cd ..

popd
