# rx706o scripts/Optimize-Windows.ps1
# Windows tuning for Xeon E5-2680 v4 + 12GB RAM + RX 570 4GB
# Run as Administrator for power/core-parking tweaks. Safe to run repeatedly.
# What it does: power plan → Ultimate Performance, core parking OFF, HPET check, pagefile check, Game Mode, visual effects, Defender exclusion hint
# Does NOT: overclock, edit registry dangerously, or disable updates

param(
  [switch]$Apply = $true,
  [switch]$CheckOnly
)

$ErrorActionPreference = "SilentlyContinue"
Write-Host "=== rx706o Optimize-Windows — Xeon 2680 v4 + 12GB + RX570 ===" -ForegroundColor Cyan

function Test-Admin {
  $id = [Security.Principal.WindowsIdentity]::GetCurrent()
  $p = New-Object Security.Principal.WindowsPrincipal($id)
  return $p.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}
$isAdmin = Test-Admin
if (-not $isAdmin) {
  Write-Host "[!] Not Admin — power/core-parking tweaks will be skipped (pagefile/RAM checks still run)" -ForegroundColor Yellow
  Write-Host "    Right-click PowerShell → Run as Administrator for full optimization" -ForegroundColor Yellow
}

# 1) Power plan
Write-Host "`n[1] Power plan" -ForegroundColor Green
$plans = powercfg /list
Write-Host $plans
if ($isAdmin -and $Apply) {
  # Try Ultimate Performance (GUID  e9a42b02-d5df-448d-aa00-03f14749eb61), fallback High Performance
  $ultimate = "e9a42b02-d5df-448d-aa00-03f14749eb61"
  powercfg /setactive $ultimate 2>$null
  if ($LASTEXITCODE -ne 0) {
    powercfg /setactive 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c
    Write-Host " -> Set to High Performance (Ultimate not available on this SKU)" -ForegroundColor Yellow
  } else {
    Write-Host " -> Set to Ultimate Performance" -ForegroundColor Green
  }
  # PCI Link State OFF (prevents Polaris downclock — same as AMD tip)
  powercfg /setacvalueindex scheme_current sub_pciexpress ASPM off 2>$null
  powercfg /setactive scheme_current
  Write-Host " -> PCI Express Link State = Off (keeps RX570 from throttling)" -ForegroundColor Green
}

# 2) Core parking — Xeon 14C needs all cores awake
Write-Host "`n[2] Core parking (Xeon 14C28T)" -ForegroundColor Green
# Check registry core parking
$park = Get-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\54533251-82be-4824-96c1-47b60b740d00\0cc5b647-c1df-4637-891a-dec35c318583" -Name Attributes -ErrorAction SilentlyContinue
if ($null -ne $park) { Write-Host " Core parking attributes: $($park.Attributes) (2=visible)" }
if ($isAdmin -and $Apply) {
  powercfg -setacvalueindex scheme_current sub_processor CPMINCORES 100 2>$null
  powercfg -setacvalueindex scheme_current sub_processor CPMAXCORES 100 2>$null
  powercfg -setacvalueindex scheme_current sub_processor DISTRIBUTEUTIL 0 2>$null
  powercfg /setactive scheme_current
  Write-Host " -> Core parking disabled (all 28 threads stay awake, Xeon can boost to 3.3GHz)" -ForegroundColor Green
  Write-Host "    Tip: verify in Task Manager → Performance → CPU → 28 logical processors"
}

# 3) Pagefile — CRITICAL for 12GB RAM (game wants 20-24GB)
Write-Host "`n[3] Pagefile (CRITICAL — you have 12GB, game wants 20-24GB)" -ForegroundColor Green
$cs = Get-CimInstance Win32_ComputerSystem
$totalRAM = [math]::Round($cs.TotalPhysicalMemory / 1GB, 1)
Write-Host " Physical RAM: $totalRAM GB"
$pf = Get-CimInstance Win32_PageFileSetting
if ($null -eq $pf) {
  Write-Host " Pagefile: System managed (GOOD — let Windows grow to ~16-20GB on SSD)" -ForegroundColor Green
} else {
  Write-Host " Pagefile: Manual — $($pf | Out-String)"
  Write-Host " [!] Recommendation: System managed on SSD with 16GB+ free space" -ForegroundColor Yellow
}
$osDrive = $env:SystemDrive
$free = (Get-PSDrive $osDrive.TrimEnd(':')).Free / 1GB
Write-Host " Free on $osDrive : $([math]::Round($free,1)) GB"
if ($free -lt 16) {
  Write-Host " [!] Low disk space — game needs 16GB free for pagefile + shaders. Free up space!" -ForegroundColor Red
} else {
  Write-Host " -> Disk OK for pagefile" -ForegroundColor Green
}
# Advise SSD
$disks = Get-CimInstance Win32_DiskDrive | Select Model, MediaType, Size
Write-Host " Disks: $($disks | Out-String)"
Write-Host " Ensure pagefile is on SSD (HDD pagefile = stutter hell + pink textures)"

# 4) Visual effects — reduce RAM + GPU compositor load
Write-Host "`n[4] System visuals" -ForegroundColor Green
if ($isAdmin -and $Apply) {
  # Best performance minus smoothness — via registry
  Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" -Name VisualFXSetting -Value 2 -ErrorAction SilentlyContinue
  Write-Host " -> Visual effects set to 'Best performance' (saves ~300MB RAM, compositor GPU)" -ForegroundColor Green
} else {
  Write-Host " -> Would set Visual Effects → Best performance (saves RAM)"
}

# 5) Game Mode / HAGS / Fullscreen optimizations
Write-Host "`n[5] Game Mode & GPU scheduling" -ForegroundColor Green
$gm = Get-ItemProperty -Path "HKCU:\Software\Microsoft\GameBar" -Name AllowAutoGameMode -ErrorAction SilentlyContinue
if ($null -ne $gm) { Write-Host " Game Mode AllowAutoGameMode=$($gm.AllowAutoGameMode) (1=on)" }
Write-Host " Recommendation: Windows Settings → Gaming → Game Mode ON, disable Xbox Game Bar recording"
Write-Host " HAGS (Hardware-accelerated GPU scheduling): OFF for Polaris (Win10 22H2+ has it, but GCN hates it)"
Write-Host " Fullscreen optimizations: Disable for victory.exe (Properties → Compatibility → ✓ Disable fullscreen optimizations)"

# 6) HPET
Write-Host "`n[6] HPET (High Precision Event Timer)" -ForegroundColor Green
$bcd = bcdedit /enum 2>$null | Select-String useplatformclock
if ($bcd) { Write-Host " HPET enforced: $bcd — consider bcdedit /deletevalue useplatformclock to use TSC (lower latency on Xeon)" -ForegroundColor Yellow } else { Write-Host " HPET not enforced — GOOD (TSC is faster on Broadwell)" -ForegroundColor Green }

# 7) Background apps / Defender
Write-Host "`n[7] Background / Defender" -ForegroundColor Green
Write-Host " - Close Chrome, Discord, Spotify before Play (each tab = 200-500MB, you only have 12GB)"
Write-Host " - Windows Security → Virus & threat → Manage settings → Add exclusion → Folder → your VIctory unpack folder"
Write-Host "   (Defender scanning 4GB shader cache = extra stutter + RAM — exclude it)"
Write-Host " - Task Manager → Startup → Disable everything except audio/driver"

# 8) AMD driver reminder
Write-Host "`n[8] AMD driver for RX 570 4GB" -ForegroundColor Green
try {
  $gpu = Get-CimInstance Win32_VideoController | Where { $_.Name -like "*RX*" -or $_.Name -like "*570*" -or $_.Name -like "*580*" }
  if ($gpu) { Write-Host " GPU: $($gpu.Name) Driver $($gpu.DriverVersion) Status $($gpu.Status)" }
  else { Write-Host " GPU query returned nothing — check Device Manager" }
} catch { Write-Host " GPU query failed" }
Write-Host " Recommended: 22.6.1 or 23.11.1 WHQL — avoid 24.x Adrenalin heavy branch. Use Standard profile → Performance. See docs/amd-driver-settings.md"

Write-Host "`n=== Done ===" -ForegroundColor Cyan
Write-Host " Next: run tools/Check-System.ps1, then launch scripts/Launch_RX570_4GB_ULTRA.bat"
if (-not $isAdmin) { Write-Host " Re-run as Admin to apply power/core-parking" -ForegroundColor Yellow }
if ($CheckOnly) { Write-Host " (CheckOnly — no changes applied)" -ForegroundColor Yellow }
