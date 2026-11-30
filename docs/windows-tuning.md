# Windows tuning — Xeon E5-2680 v4 + 12GB RAM

Your CPU: 14C/28T Broadwell-EP, 2.4 GHz base / 3.3 GHz turbo, 30 MB L3, DDR4-2400 quad-channel, AVX2 ✓, TDP 120W, LGA2011-3. Great throughput, weaker single-thread vs Ryzen 5500 — VIctory's prepare is main-thread heavy, so we spread it.

## Pagefile — you MUST fix this

Game wants 20-24 GB free RAM (city). You have 12 GB physical → **pagefile is your RAM**.

- **Keep System-managed on SSD**. Never manual small. Need 16 GB+ free on OS drive.
- Minimum: `wmic pagefileset list /format:list` should show no manual limit or large initial.
- If on HDD: move pagefile to SSD — HDD pagefile = multi-second stalls entering new area.
- Check: `Optimize-Windows.ps1` reports free space. If <16 GB, free up or game will OOM.

## Power plan

- **Ultimate Performance** (or High Performance if Ultimate missing). `Optimize-Windows.ps1` sets it + PCI Link State OFF.
- Disable sleep/hibernate — VIctory doesn't handle resume well.

## Core parking

Xeon parks cores to save power — kills turbo.

- `powercfg -setacvalueindex scheme_current sub_processor CPMINCORES 100`
- `Optimize-Windows.ps1` does this + sets 100% max cores. Verify Task Manager shows 28 logical processors active during game (Performance → CPU graph should use many threads ~35-45% total, not 1 core 100%).
- BIOS: disable C-States deeper than C1 if you can (keeps clocks up). Or Windows will still park.

## NUMA / channel

- 12 GB on X99 usually = 3×4 GB → **triple-channel? Actually quad-channel board with 3 sticks = degraded**. If possible run **4×4 GB = 16 GB** (quad-channel) or 2×8 GB dual-channel — bandwidth matters for copy_back fix.
- `Check-System.ps1` reports channel: should say Quad or Dual, not Single.

## Visual effects / background

- System → Advanced → Performance → Settings → **Best performance** (saves ~300 MB + compositor GPU)
- Game Mode ON, Xbox Game Bar recording OFF
- Task Manager → Startup → disable everything
- Close Chrome/Discord before Play — each Chrome tab 200 MB, Discord 400 MB, you can't afford on 12 GB

## HPET / timers

- Don't enforce HPET: `bcdedit /enum` should NOT show `useplatformclock Yes`. If it does, `bcdedit /deletevalue useplatformclock` (needs admin) — Broadwell's TSC is lower latency.
- Keep `r.OneFrameThreadLag=1` in Engine.ini — smooths frame pacing on Xeon.

## Defender exclusion

Defender scanning 4 GB shader cache = extra RAM + stutter.

Settings → Windows Security → Virus & threat → Manage → Add exclusion → Folder → your VIctory unpack folder + game folder.

## Storage

- SSD mandatory. VIctory streams city constantly — HDD = 5-10 sec stall per new area + RAM pressure.
- Keep 30 GB free for shader cache: `%LOCALAPPDATA%\AMD\DxCache` and `D3D12Cache` can be 4 GB each.

## Quick verify

```powershell
powershell -ExecutionPolicy Bypass -File tools/Check-System.ps1
powershell -ExecutionPolicy Bypass -File scripts/Optimize-Windows.ps1 -CheckOnly
```

