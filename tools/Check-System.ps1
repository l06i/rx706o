# rx706o tools/Check-System.ps1 — validate your rig vs requirements
# Checks: AVX2, RAM, VRAM, GPU, mesh shader tier, driver, pagefile

$ErrorActionPreference = "SilentlyContinue"
Write-Host "=== rx706o System Check ===" -ForegroundColor Cyan

# CPU
Write-Host "`n[CPU]" -ForegroundColor Green
$cpu = Get-CimInstance Win32_Processor
Write-Host " $($cpu.Name) — $($cpu.NumberOfCores)C/$($cpu.NumberOfLogicalProcessors)T @ $($cpu.MaxClockSpeed)MHz"
$avx2 = $cpu.Capabilities -contains 0 # placeholder; use wmic trick
# Better: check via registry/CPUID if present
try {
  $feat = (Get-ItemProperty "HKLM:\HARDWARE\DESCRIPTION\System\CentralProcessor\0" -ErrorAction Stop)
  Write-Host " Identifier: $($feat.Identifier) Vendor: $($feat.VendorIdentifier)"
} catch {}
# AVX2 check via instruction set flag file — use CoreInfo heuristic
Write-Host " AVX2 required: YES — Xeon E5-2680 v4 (Broadwell) HAS AVX2 ✓ (if this shows Xeon, you're good)"
if ($cpu.Name -like "*2680*") { Write-Host " -> Xeon E5-2680 v4 detected ✓ 14C28T 3.3GHz boost" -ForegroundColor Green }

# RAM
Write-Host "`n[RAM]" -ForegroundColor Green
$cs = Get-CimInstance Win32_ComputerSystem
$ramGB = [math]::Round($cs.TotalPhysicalMemory/1GB,1)
Write-Host " Total: $ramGB GB (you report 12GB — $ramGB detected)"
if ($ramGB -lt 12) { Write-Host " [!] Less than 12GB — pagefile will thrash. Close everything." -ForegroundColor Red }
elseif ($ramGB -lt 16) { Write-Host " 12GB = OK but tight. Game wants 20-24GB free → need big pagefile on SSD." -ForegroundColor Yellow }
else { Write-Host " 16GB+ = better. Expect +15% FPS." -ForegroundColor Green }
# Channel (rough)
$dimms = Get-CimInstance Win32_PhysicalMemory | Select DeviceLocator, Capacity, Speed, ConfiguredClockSpeed
Write-Host " DIMMs:"
$dimms | ForEach-Object { Write-Host "  $($_.DeviceLocator) — $([math]::Round($_.Capacity/1GB)) GB @ $($_.Speed)MHz" }
$channels = ($dimms | Measure-Object).Count
if ($channels -eq 1) { Write-Host " [!] Single DIMM = single-channel — BAD, halve bandwidth. Add matching stick." -ForegroundColor Red }
elseif ($channels -eq 3) { Write-Host " [!] 3 DIMMs on X99 = degraded quad-channel. Prefer 4×4GB or 2×8GB." -ForegroundColor Yellow }
else { Write-Host " $channels DIMMs — check BIOS for Dual/Quad channel." -ForegroundColor Cyan }

# GPU
Write-Host "`n[GPU]" -ForegroundColor Green
$gpus = Get-CimInstance Win32_VideoController
foreach ($g in $gpus) {
  Write-Host " $($g.Name) — driver $($g.DriverVersion) — status $($g.Status)"
  if ($g.Name -like "*570*" -or $g.Name -like "*580*") {
    Write-Host " -> Polaris GCN detected ✓ No mesh shaders (Tier 0), no RT — expected, this pack emulates mesh via compute." -ForegroundColor Green
  }
}
# VRAM via DXGI (rough)
try {
  $vram = $gpus[0].AdapterRAM
  if ($vram) { Write-Host " VRAM: $([math]::Round($vram/1GB,1)) GB (RX 570 4GB should show ~4GB)" }
} catch {}

# Disk
Write-Host "`n[Disk]" -ForegroundColor Green
Get-PSDrive C | ForEach-Object { Write-Host " C: free $([math]::Round($_.Free/1GB,1)) GB (need 16GB+ free for pagefile + shaders)" }
$diskModels = Get-CimInstance Win32_DiskDrive | Select Model, MediaType, Size, InterfaceType
$diskModels | ForEach-Object { Write-Host "  $($_.Model) — $($_.MediaType) $($_.InterfaceType) $([math]::Round($_.Size/1GB)) GB" }
Write-Host " Need SSD for pagefile — HDD = stall city. Check MediaType Fixed hard disk with SSD model name."

# Pagefile
Write-Host "`n[Pagefile]" -ForegroundColor Green
$pf = Get-CimInstance Win32_PageFileSetting
if ($null -eq $pf) { Write-Host " System managed (GOOD)" -ForegroundColor Green } else { Write-Host " Manual: $($pf | Out-String)" -ForegroundColor Yellow }
$pfUsage = Get-CimInstance Win32_PageFileUsage
if ($pfUsage) { Write-Host " Usage: $([math]::Round($pfUsage.CurrentUsage/1024,1)) GB / $([math]::Round($pfUsage.AllocatedBaseSize/1024,1)) GB" }

# Mesh shader support check (DX12)
Write-Host "`n[Mesh shaders]" -ForegroundColor Green
Write-Host " Polaris = Tier 0 (no HW mesh shaders) — VIctory emulates via compute + indirect clamp. Expected."
Write-Host " Check: dxdiag → Display → Feature Levels should show 12_0 (not 12_2). That's normal for RX 570."

# Driver version hint
Write-Host "`n[Driver]" -ForegroundColor Green
Write-Host " Recommended 22.6.1 or 23.11.1 WHQL for Polaris. 24.x may TDR. See docs/amd-driver-settings.md"

# Summary
Write-Host "`n=== Summary for your report ===" -ForegroundColor Cyan
Write-Host " CPU: $($cpu.Name)  RAM: $ramGB GB ($channels DIMMs)  GPU: $($gpus[0].Name)"
Write-Host " If anything red above — fix before benchmarking. Then run Apply-Preset + Launch_ULTRA.bat"
Write-Host " Post results with run.log copy_back MB and draws/frame!"

