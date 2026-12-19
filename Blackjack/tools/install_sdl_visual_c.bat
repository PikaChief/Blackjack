@echo off
setlocal EnableExtensions DisableDelayedExpansion
rem Run from any directory. Build all configurations used by Blackjack.sln.
pushd "%~dp0..\.." || exit /b 1
call :install
set "result=%errorlevel%"
popd
exit /b %result%

:install
set "sdl=Dependencies\SDL"
if not exist "%sdl%\VisualC\SDL.sln" (
    echo Initializing the SDL revision recorded by Blackjack...
    git submodule update --init --checkout -- Dependencies/SDL
    if errorlevel 1 (
        echo ERROR: Could not initialize SDL. Check Git and repository access. 1>&2
        exit /b 1
    )
)
if not exist "%sdl%\include\SDL.h" (
    echo ERROR: Missing Dependencies\SDL\include\SDL.h. Check the SDL checkout. 1>&2
    exit /b 1
)

set "msbuild="
set "vswhere=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe"
if exist "%vswhere%" (
    for /f "usebackq delims=" %%M in (`"%vswhere%" -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -find MSBuild\Current\Bin\MSBuild.exe`) do set "msbuild=%%M"
)
if not defined msbuild for %%M in (MSBuild.exe) do set "msbuild=%%~$PATH:M"
if not defined msbuild (
    echo ERROR: Install Visual Studio with Desktop development with C++ and MSVC v143. 1>&2
    exit /b 1
)

for %%P in (Win32 x64) do (
    for %%C in (Debug Release) do (
        call :build %%P %%C
        if errorlevel 1 exit /b 1
    )
)
echo SDL is ready for Blackjack.
exit /b 0

:build
setlocal
rem SDL disables default libraries. Map MSVC's x86 __ftol2 to SDL's own __ftol.
if "%1"=="Win32" set "LINK=%LINK% /alternatename:__ftol2=__ftol"
echo Building SDL for %1 %2...
"%msbuild%" "%sdl%\VisualC\SDL.sln" /nologo /v:minimal /t:SDL2;SDL2main /p:Platform=%1 /p:Configuration=%2 /p:PlatformToolset=v143 /p:WindowsTargetPlatformVersion=10.0
if errorlevel 1 exit /b 1
for %%F in (SDL2.dll SDL2.lib SDL2main.lib) do (
    if not exist "%sdl%\VisualC\%1\%2\%%F" (
        echo ERROR: Missing %%F for %1 %2. 1>&2
        exit /b 1
    )
)
exit /b 0
