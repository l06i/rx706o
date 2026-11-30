@echo off
setlocal EnableDelayedExpansion
title VIctory RX570 CPU-MAX 14C28T — 720p shadows OFF — l06i/rx706o
color 0A

echo ============================================================
echo  VIctory CPU-MAX — Xeon E5-2680 v4 14C28T ALL 28 THREADS
echo  720p shadows OFF + every parallel knob — see docs/cpu.md
echo ============================================================
echo.

:: --- 720p lock, shadows/effects OFF — same as ULTRA ---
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
:: Crowd — same ghost-town as ULTRA (0.10 in xml) + NPC_LOD filter — edit to 2 for even fewer peds
set VICTORY_NPC_LOD=1

:: --- CPU-MAX pools — force all 28 threads even if live.txt is stale ---
set VIKTORY_WORK_POOL=28
set VICTORY_SYNC_POOL=28
set VICTORY_WORK_POOL_ENABLE=1
set VICTORY_SYNC_POOL_ENABLE=1
set VICTORY_SHARDED_GUARDS=1
set VICTORY_FAST_GUARDS=1
set VICTORY_MULTI_FLIGHT=1
set VICTORY_LIST_POOL=1
set VICTORY_ALLOCATOR_POOL=1
set VICTORY_COPY_FAST=1
set VICTORY_PREP_CACHE_KEEP=1
set VICTORY_FIND_FIX=1
set VICTORY_SYNC_NEEDED=1
set VICTORY_EI_MERGE=1
set VICTORY_EI_FLAT=1

:: Rayon / OS thread hint — some forks read this
set RAYON_NUM_THREADS=28
set VICTORY_WORKERS=14

set VICTORY_TEX_CAP=512
set VICTORY_VRAM_GATE=1024

echo [CPU-MAX] work_pool=28 sync_pool=28 sharded_guards multi_flight list_pool
echo [CPU-MAX] Overlap/WaitLess on, copy_fast, ei_merge/flat — all 28 threads
echo.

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
  echo [!] Edit GAME_EXE in this bat or run via OldWolf launcher
  pause
  exit /b 1
)

echo [LAUNCH] CPU-MAX via start /affinity all cores /HIGH priority — see Task Manager 28 threads
echo [TIP] Compare to ULTRA: overlay should show lower Prepare ms, higher total CPU %%
echo.

:: Launch with all cores + high priority — lets scheduler keep Xeon from parking
start "" /affinity FFFFFFFF /high "%VICTORY_EXE%" run --execute "%GAME_EXE%"

echo Launched. Check Task Manager — CPU should hit 65-85%% total, GPU ~55%%.
echo If still 100%% one core, run Optimize-Windows.ps1 as Admin + check BIOS C-States.
pause
