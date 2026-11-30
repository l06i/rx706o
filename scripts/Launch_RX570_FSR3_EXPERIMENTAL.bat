@echo off
setlocal EnableDelayedExpansion
title VIctory RX570 FSR3 EXPERIMENTAL — 720p shadows OFF — l06i/rx706o
color 0E
echo ============================================================
echo  VIctory RX570 FSR 3.1 EXPERIMENTAL — 720p shadows OFF
echo  Latest FSR compatible for Polaris 4GB — FidelityFX DLLs needed
echo  READ docs/fsr.md before running!
echo ============================================================
echo.

:: 720p + shadows OFF — same core kills as ULTRA (never change from 720p on 4GB)
set VICTORY_DROP_WHOLE=1
set VICTORY_RENDER_SCALE=0.5
set VICTORY_OUTPUT=1280x720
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

:: --- FSR 3.1 path — latest Windows-compatible ---
:: Needs FidelityFX DLLs beside victory.exe:
::   amd_fidelityfx_loader_dx12.dll + amd_fidelityfx_upscaler_dx12.dll + amd_fidelityfx_framegeneration_dx12.dll (~40MB)
:: Get them: run victory.exe get-fsr  OR  Get-AMD-FSR.cmd  (VIctory-AMD/NVIDIA) or manual from AMD SDK
:: If DLLs missing, this falls back to FSR1 automatically — check startup banner.
set VICTORY_UPSCALER=3
set VICTORY_FSR=3
set VICTORY_FSR_FRAMEGEN=1
set VICTORY_FRAMEGEN=1
set VICTORY_FRAMEGEN_X=2
:: Tell VIctory where FSR DLLs live (default: .\fidelityfx beside exe)
if exist "fidelityfx\amd_fidelityfx_loader_dx12.dll" set VICTORY_FIDELITYFX_DIR=fidelityfx
if exist "amd_fidelityfx_loader_dx12.dll" set VICTORY_FIDELITYFX_DIR=.
:: For fallback forks using folder flag
set VICTORY_FSR_VERSION=3.1.2

:: 4GB VRAM limits still enforced — FSR3 costs slightly more VRAM than FSR1
set VICTORY_TEX_CAP=512
set VICTORY_VRAM_GATE=1024
set VICTORY_EVICT_THROTTLE=1
set VICTORY_POOL_RECLAIM=1
set VIKTORY_WORK_POOL=28
set VICTORY_SYNC_POOL=28
set VICTORY_EI_MERGE=1
set VICTORY_EI_FLAT=1

echo [ENV] FSR 3.1 + frame-gen 2x — 720p @0.5 scale, shadows OFF, GI stand-in
echo [WARN] FSR3 frame-gen needs 30+ rendered FPS to look clean — you render ~3 FPS
echo        so expect trails/smear in fast turns. ULTRA (FSR1) will be cleaner.
echo [CHECK] Looking for FidelityFX DLLs...
if exist "%VICTORY_FIDELITYFX_DIR%\amd_fidelityfx_loader_dx12.dll" (
  echo  Found FidelityFX at %VICTORY_FIDELITYFX_DIR% — FSR3 will attempt.
) else (
  echo  [!] No FidelityFX DLLs found next to victory.exe
  echo      Run: victory.exe get-fsr  (or Get-AMD-FSR.cmd) or download from AMD FidelityFX SDK
  echo      Without DLLs game falls back to FSR1 — use ULTRA bat instead.
  echo.
  choice /M "Continue anyway (fallback FSR1)"
  if errorlevel 2 exit /b 1
)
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
  echo [!] Edit GAME_EXE in this .bat or use OldWolf launcher
  pause
  exit /b 1
)

echo [LAUNCH] FSR3 exp — paired with configs/settings-4GB-FSR3.xml — 720p shadows OFF
echo [TIP] Check startup banner: it says which FSR/frame-gen actually runs + why not if blocked.
echo.
"%VICTORY_EXE%" run --execute "%GAME_EXE%"

echo.
echo [EXIT] Code %errorlevel% — FSR3 log lines start with fidelityfx. See docs/fsr.md.
pause
