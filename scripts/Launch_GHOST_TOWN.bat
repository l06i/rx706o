@echo off
setlocal
title VIctory GHOST TOWN — 720p no crowds — l06i/rx706o
color 0C
echo ============================================================
echo  GHOST TOWN — 720p shadows OFF, crowds 0.10 + NPC_LOD=2
echo  Emptiest streets = max FPS — ~+1.5 FPS vs ULTRA
echo ============================================================
echo.
set VICTORY_DROP_WHOLE=1
set VICTORY_RENDER_SCALE=0.5
set VICTORY_OUTPUT=1280x720
set VICTORY_UPSCALER=6
set VICTORY_OVERLAP=1
set VICTORY_WAIT_LESS=1
set VICTORY_HOIST_CLAMPS=11
set VICTORY_MESH_BATCH_WRITERS=alt
set VICTORY_NPC_LOD=2
set VICTORY_GI_STANDIN=0.075,0.068,0.06
set RUST_LOG=error
set VICTORY_PIPELINE_BOOK=1
set VICTORY_OVERLAY=hidden
set VICTORY_CONSOLE=series-s
set VICTORY_TEX_CAP=512
set VICTORY_VRAM_GATE=1024
set VIKTORY_WORK_POOL=28
set VICTORY_SYNC_POOL=28
set VICTORY_EI_MERGE=1
set VICTORY_EI_FLAT=1
echo [ENV] NPC_LOD=2 + ghost density 0.10 — empty streets for max FPS
set VICTORY_EXE=victory.exe
if not exist "%VICTORY_EXE%" set VICTORY_EXE=..\target\diag\victory.exe
set GAME_EXE=
if exist "C:\Games\GTA6\game_scarlett_master.exe" set GAME_EXE=C:\Games\GTA6\game_scarlett_master.exe
if not defined GAME_EXE for /f "tokens=2*" %%A in ('reg query "HKCU\Software\OldWolf" /v GamePath 2^>nul') do set GAME_EXE=%%B\game_scarlett_master.exe
if not defined GAME_EXE (echo [!] Set GAME_EXE path & pause & exit /b 1)
echo [LAUNCH GHOST] streets empty — paired with configs/settings-4GB-ULTRA.xml (0.10)
"%VICTORY_EXE%" run --execute "%GAME_EXE%"
pause
