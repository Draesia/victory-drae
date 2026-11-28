@echo off
rem Downloads Microsoft's D3D12 Agility SDK runtime (about 35 MB, nuget.org) and puts it beside
rem target\release\victory.exe and target\diag\victory.exe (their D3D12\ folders). Needed on Windows 10,
rem whose own D3D12 runtime refuses the shaders' root signatures; not needed on Windows 11. Run it once,
rem and again after a cargo clean.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\get-d3d12-agility.ps1" %*
echo.
pause
