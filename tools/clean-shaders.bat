@echo off
title Clean AMD shader cache — rx706o
echo Cleaning AMD DX/D3D12 shader caches (fixes black screen / corrupted compile)
echo Close game first!
pause
echo.
del /s /q "%LOCALAPPDATA%\AMD\DxCache\*" 2>nul
del /s /q "%LOCALAPPDATA%\AMD\DxcCache\*" 2>nul
del /s /q "%LOCALAPPDATA%\AMD\D3D12Cache\*" 2>nul
del /s /q "%LOCALAPPDATA%\AMD\DxCache\BifrostCache\*" 2>nul
:: victory own cache
del /s /q "%LOCALAPPDATA%\victory\shader_cache\*" 2>nul
:: optional: clear victory pipeline cache (will re-prepare on next Prepare)
:: del /s /q "rx580\pipeline_book\*" 2>nul
echo Done. Next Prepare will recompile (20-40 min on Xeon).
echo If still black screen, check tools/Check-System.ps1 and downgrade driver to 23.11.1
pause
