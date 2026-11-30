@echo off
setlocal
title VIctory RX570 4GB BALANCED — l06i/rx706o
color 0B
echo ============================================================
echo  VIctory RX 570 4GB BALANCED — slightly prettier, ~10% slower
echo  Use ULTRA for max FPS, this for less pop-in
echo ============================================================
echo.

:: Same Polaris fixes as ULTRA, but slightly relaxed LOD/textures via RAGE xml
set VICTORY_DROP_WHOLE=1
set VICTORY_RENDER_SCALE=0.5
set VICTORY_OUTPUT=1280x720
set VICTORY_UPSCALER=6
set VICTORY_OVERLAP=1
set VICTORY_WAIT_LESS=1
set VICTORY_HOIST_CLAMPS=11
set VICTORY_MESH_BATCH_WRITERS=alt
set VICTORY_NPC_LOD=1
set VICTORY_GI_STANDIN=0.075,0.068,0.06
set RUST_LOG=error
set VICTORY_PIPELINE_BOOK=1
set VICTORY_OVERLAY=hidden
set VICTORY_CONSOLE=series-s

:: Balanced VRAM — allow 768 for slightly sharper textures (watch VRAM!)
set VICTORY_TEX_CAP=768
set VICTORY_VRAM_GATE=1024
set VICTORY_EVICT_THROTTLE=1
set VICTORY_POOL_RECLAIM=0
set VIKTORY_WORK_POOL=28
set VICTORY_SYNC_POOL=28
set VICTORY_EI_MERGE=1
set VICTORY_EI_FLAT=1
set VICTORY_COPY_FAST=1

set VICTORY_EXE=victory.exe
if not exist "%VICTORY_EXE%" set VICTORY_EXE=..\target\diag\victory.exe
if not exist "%VICTORY_EXE%" set VICTORY_EXE=..\target\release\victory.exe

set GAME_EXE=
if exist "C:\Games\GTA6\game_scarlett_master.exe" set GAME_EXE=C:\Games\GTA6\game_scarlett_master.exe
if exist "D:\Games\GTA6\game_scarlett_master.exe" set GAME_EXE=D:\Games\GTA6\game_scarlett_master.exe
if defined GAME_EXE (echo [GAME] %GAME_EXE%) else (
  for /f "tokens=2*" %%A in ('reg query "HKCU\Software\OldWolf" /v GamePath 2^>nul') do set GAME_EXE=%%B\game_scarlett_master.exe
)
if not defined GAME_EXE (
  echo [!] Edit GAME_EXE in this .bat with your path
  pause
  exit /b 1
)

echo [LAUNCH] Balanced preset — paired with configs/settings-4GB-Balanced.xml
echo [TIP] Overlay Ctrl+Alt+0. Close browsers to save RAM.
echo.
"%VICTORY_EXE%" run --execute "%GAME_EXE%"
echo Exit %errorlevel%
pause
