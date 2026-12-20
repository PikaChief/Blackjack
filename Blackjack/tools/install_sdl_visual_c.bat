@echo off
setlocal
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0install_sdl_visual_c.ps1" %*
exit /b %errorlevel%
