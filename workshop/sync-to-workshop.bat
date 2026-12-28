@echo off
REM Copia este mod a la carpeta que lee el subidor del Workshop. El script es uno solo para todos los mods.
REM Sale igual para cualquier mod: el nombre se toma de la carpeta.
for %%I in ("%~dp0..") do set MOD=%%~nxI
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0..\..\..\_claude_work\scripts\sync-to-workshop.ps1" -Mod "%MOD%"
pause
