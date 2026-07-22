REM Derived from neo-layout.org / windows/kbdneo2/build/build_layout.cmd
REM Original filename: build_layout.cmd
REM Upstream repository: https://git.neo-layout.org/neo/neo-layout/src/branch/master
REM Imported from upstream commit: 59e79d8d
REM Modified for neoapl on 2026-07-17 by Tobias Wessels (wessels.tobias@arcor.de)
REM License: GPL-3.0-or-later, see LICENSE in the repository root

@echo off

if "%1"=="" (
    echo Bitte das entsprechende Layout angeben, so benannt wie das Quellverzeichnis ^(ohne "kbd"^).
    exit /b
)

IF NOT EXIST ..\source\kbd%1 (
    echo Das Layoutverzeichnis kbd%1 existiert nicht.
    exit /b
)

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

pushd ..\source\kbd%1

IF NOT EXIST x64 mkdir x64
IF NOT EXIST x86 mkdir x86
IF NOT EXIST x86-wow64 mkdir x86-wow64

pushd "%buildtools_dir%"
call "%buildtools_dir%\VC\Auxiliary\Build\vcvarsx86_amd64.bat"
popd
call ..\..\build\build_variant_x64.cmd %1

pushd "%buildtools_dir%"
call "%buildtools_dir%\VC\Auxiliary\Build\vcvars32.bat"
popd
call ..\..\build\build_variant_x86.cmd %1
call ..\..\build\build_variant_x86_wow64.cmd %1

popd
