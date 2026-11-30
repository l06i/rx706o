@echo off
setlocal EnableDelayedExpansion
title VIctory RX570 4GB ULTRA — l06i/rx706o
color 0A

echo ============================================================
echo  VIctory RX 570 4GB ULTRA — Xeon E5-2680 v4 + 12GB RAM
echo  Shadows/effects DELETED, FSR1 0.5x, copy-back fix, 11 clamps
echo  by l06i/rx706o ^| based on #3894 + #3809 breakthroughs
echo ============================================================
echo.

:: --- Safety checks ---
where victory.exe >nul 2>&1
if %errorlevel% neq 0 (
  if not exist "victory.exe" if not exist "..\target\diag\victory.exe" (
    echo [!] victory.exe not found. Run from unpacked release folder or set PATH.
    echo     Expected: .\victory.exe next to this .bat or ..\target\diag\victory.exe
    pause
    exit /b 1
  )
)

:: --- CORE: Polaris stability + performance (DO NOT CHANGE without reading docs) ---
:: Copy-back bottleneck fix — 93% less PCIe traffic (43MB -> 4MB/frame) — #3894
set VICTORY_DROP_WHOLE=1
:: Scaler — 0.5 is MIN supported. 0.35/960x540 CRASH scaler table. Verified #3809
set VICTORY_RENDER_SCALE=0.5
set VICTORY_OUTPUT=1280x720
:: Upscaler — 6 = FSR1, only stable on Polaris (no black artifacts)
set VICTORY_UPSCALER=6
set VICTORY_OVERLAP=1
set VICTORY_WAIT_LESS=1
:: FIX for 0x80070057 at Stefanie office door + TDR — MUST be 11 on Polaris
set VICTORY_HOIST_CLAMPS=11
:: Mesh batch — alt writers tested best on GCN
set VICTORY_MESH_BATCH_WRITERS=alt
:: Crowd cull — keeps buildings/props, drops crowds (indices<=36000, instances<=64)
:: Set to 2 for ghost-town (+1 FPS) — may delete storefront crowds, see docs/cpu.md
set VICTORY_NPC_LOD=1
:: Crowd density via settings.xml — ULTRA is now 0.10 ghost town (was 0.30) — see configs/settings-4GB-ULTRA.xml Advanced/
:: Light stand-in — fixes dark prison interiors + orange uniforms, no sun blowout
set VICTORY_GI_STANDIN=0.075,0.068,0.06
:: Quiet log — RUST_LOG=error saves CPU on Xeon
set RUST_LOG=error
:: Pipeline book — only prepare 4.3k used pipelines, not 83k (would overflow 4GB driver cache)
set VICTORY_PIPELINE_BOOK=1
:: Hide overlay by default — toggle with Ctrl+Alt+0
set VICTORY_OVERLAY=hidden
:: Console profile — Series S profile uses less RAM than X
set VICTORY_CONSOLE=series-s

:: --- 4GB VRAM / 12GB RAM survival ---
:: These also live in rx580\presets\ultra-low-4gb.txt but env takes precedence
set VICTORY_TEX_CAP=512
set VICTORY_VRAM_GATE=1024
set VICTORY_EVICT_THROTTLE=1
set VICTORY_POOL_RECLAIM=1

:: --- Xeon E5-2680 v4: unlock all 28 threads ---
:: Xeon has 14C28T — use them. Default 6-core test rig underuses you.
set VIKTORY_WORK_POOL=28
set VICTORY_SYNC_POOL=28

:: --- Optional FPS switches (enabled here — comment out with REM to test vanilla) ---
set VICTORY_EI_MERGE=1
set VICTORY_EI_FLAT=1
set VICTORY_COPY_FAST=1
set VICTORY_PREP_CACHE_KEEP=1
set VICTORY_WORK_POOL_ENABLE=1

echo [ENV] VICTORY_DROP_WHOLE=1  VICTORY_HOIST_CLAMPS=11  VICTORY_UPSCALER=6
echo [ENV] RENDER_SCALE=0.5 OUTPUT=1280x720 GI_STANDIN fixed
echo [ENV] VRAM 512MB cap for 4GB, Xeon 28 threads
echo.

:: --- Find victory.exe ---
set VICTORY_EXE=victory.exe
if not exist "%VICTORY_EXE%" set VICTORY_EXE=..\target\diag\victory.exe
if not exist "%VICTORY_EXE%" set VICTORY_EXE=..\target\release\victory.exe
if not exist "%VICTORY_EXE%" set VICTORY_EXE=victory.exe

:: --- Find game exe — EDIT THIS PATH ---
set GAME_EXE=
:: Try common locations (launcher/OldWolf sets registry; this is fallback)
if exist "C:\Games\GTA6\game_scarlett_master.exe" set GAME_EXE=C:\Games\GTA6\game_scarlett_master.exe
if exist "D:\Games\GTA6\game_scarlett_master.exe" set GAME_EXE=D:\Games\GTA6\game_scarlett_master.exe
if defined GAME_EXE (
  echo [GAME] Found %GAME_EXE%
) else (
  echo [!] Set GAME_EXE manually in this .bat or run via OldWolf launcher.
  echo     Edit line: set GAME_EXE=C:\Your\Path\game_scarlett_master.exe
  echo.
  echo     Trying launcher registry...
  for /f "tokens=2*" %%A in ('reg query "HKCU\Software\OldWolf" /v GamePath 2^>nul') do set GAME_EXE=%%B\game_scarlett_master.exe
)

if not defined GAME_EXE (
  echo [!] No game found. Edit this .bat with your path and re-run.
  pause
  exit /b 1
)
if not exist "%GAME_EXE%" (
  echo [!] Game not at %GAME_EXE% — edit GAME_EXE in this .bat
  pause
  exit /b 1
)

echo [LAUNCH] %VICTORY_EXE% run --execute "%GAME_EXE%"
echo [TIP] Fullscreen, close Chrome/Discord to protect 12GB RAM. Ctrl+Alt+0 toggles overlay.
echo.

:: --- LAUNCH ---
"%VICTORY_EXE%" run --execute "%GAME_EXE%"

echo.
echo [EXIT] Code %errorlevel% — see docs/troubleshooting.md for TDR/E_INVALIDARG fixes.
pause
