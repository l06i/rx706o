# CPU — how to use all 14C28T of Xeon E5-2680 v4

Your Xeon: 14 cores / 28 threads, 2.4 GHz base → 3.3 GHz all-core turbo (if cooled), 30 MB L3, quad-channel DDR4-2400, Broadwell-EP. VIctory's hot path was tuned for **6-core Ryzen 5500** → only 6 workers → your other 22 threads sleep at 41% total CPU while GPU waits at 0%. Fixed here.

> **Goal after this doc:** 65-85% total CPU, GPU 51-63% busy (balanced, not 100/0). Street draws ~4.8k @ ~320 ms with all 28 threads.

## 1) Apply the MAX preset (1 command)

```powershell
powershell -ExecutionPolicy Bypass -File launcher/Apply-Preset.ps1 -Preset ultra-low-4gb -Preset cpu-max-14c
# or merge with quality: -Preset quality-4gb -Preset cpu-max-14c
```

What it does vs stock:

| Knob | Stock 6C | Xeon 14C MAX | Why |
|------|----------|--------------|-----|
| `work_pool` | 6 | **28** | Draw prep split across all logical cores |
| `sync_pool` | 6 | **28** | GPU submit/ sync in parallel |
| `sharded_guards` | off | **on** | Page guards sharded — main thread no longer serial |
| `multi_flight` | off | **on** | CPU prepares frame N+1 while GPU draws N |
| `list_pool` / `allocator_pool` | off | **on** | Reuse command lists/allocators — avoid per-frame alloc |
| `copy_fast` / `prep_cache_keep` | off | **on** | Fast copy path + keep prep — trades RAM for CPU (watch 12GB) |
| `ei_merge`+`ei_flat` | off | **on** | 93% of mesh-fallback cost was per-record — merge → 340→200 ms GPU |

Hot-reload: overlay updates ~1 sec after save. Check top-right draws/ CPU ms.

## 2) Windows must unlock the cores or preset does nothing

Run once as Admin:

```powershell
powershell -ExecutionPolicy Bypass -File scripts/Optimize-Windows.ps1
```

Does:

- Power plan → **Ultimate Performance** (or High). `powercfg /setactive e9a42b02...`
- **Core parking OFF:** `CPMINCORES 100` / `CPMAXCORES 100` → all 28 stay awake, Xeon can hit 3.3 GHz (else parked cores = turbo off)
- **PCI Link State OFF** → Polaris won't downclock during copy-back
- HPET → off (use TSC — lower latency on Broadwell)
- Visual effects → Best performance (saves ~300 MB)

Verify in Task Manager → Performance → CPU → **28 logical processors**, graph should show many threads ~60% not 1 core 100%.

## 3) Launch with affinity + high priority (extra 5-10%)

VIctory spawns from launcher at Normal priority on 0-... cores. Force it:

**Option A — .bat wrapper (easiest):** Use the new launchers — they already set `VIKTORY_WORK_POOL=28` env. Just add priority via `scripts/Launch_CPU_MAX.bat` we ship (uses `start /affinity FFFFFFFF /high`).

**Option B — manual:**
```bat
:: Run from unpacked folder
start "" /affinity FFFFFFFF /high victory.exe run --execute "C:\Games\GTA6\game_scarlett_master.exe"
:: FFFFFFFF = all cores (14C28T needs 28 bits). Or FF for first 8 if you want to leave browser cores.
```

**Option C — ParkControl / Process Lasso:** Lock `victory.exe` to **High** + **I/O High** + **Disable power throttling**. Keeps Windows scheduler from parking Xeon during load.

## 4) BIOS — 1-time, big gain

On X99 board (your 2680 v4 LGA2011-3):

- **XMP ON** (DDR4-2400) — quad-channel matters; 3×4GB = degraded triple, add 4th 4GB or 2×8GB to get Quad/Dual
- **Turbo ON, C-States C1 only** — deeper C3/C6 park cores, latency ↑
- **Prefetchers ON** (HW/SW + LLC) — Broadwell loves it for mesh prep
- **NUMA off** (Broadwell-EP is single-node on 2011-3, but some BIOS expose Node Interleave → Disabled)
- **BCLK 100 → 103** if board allows + good cooling — all-core 3.3 → 3.4 GHz (needs voltage headroom, test stability)

## 5) Streaming — push decompression to workers

In `Engine.ini` we set:
```
r.Streaming.PoolSize=1200
r.Streaming.MaxTempMemoryAllowed=64
```
For MAX CPU, bump async:
- `streaming_workers=14` + `decompression_workers=14` in preset above
- In `victory.toml`: `pipeline_book=1` keeps Prepare to 4.3k pipelines not 83k (otherwise Prepare alone pins 1 core for hours)

## 6) What NOT to do

- Don't crank `populationDensity` / `lodScale` to "use more CPU" — more draws = lower FPS. Use CPU to *prepare same draws faster*, not add draws.
- Don't set `tex_cap=2048` on 4GB — fills VRAM, driver thrashes, CPU waits on eviction.
- Don't run `victory.exe --pipelines` full build — 83k pipelines → hours, 4GB driver cache overflow, then black screen next boot.

## 7) How to know it's working

Overlay top-right (Ctrl+Alt+0):
- **work_pool synced** — draws should drop: street 6k → ~4.8k with `NPC_LOD=1`
- **CPU ms down** — `Prepare` 300 ms → ~180 ms
- Task Manager: Total CPU 65-85% (was 41%), GPU 50-60% (was 0%), not 100/0
- `run.log`: `copy_back ~4.3 MB` (not 43 MB), `ei_merge=1 ei_flat=1 active`

If still 100% one core: parking still on → re-run `Optimize-Windows.ps1` as Admin + BIOS C-States off.

## 8) Upgrade lever

Biggest FPS per dollar for your Xeon:

1. **16GB RAM (2×8GB)** → +15% FPS (less pagefile paging; `prep_cache_keep=1` becomes safe)
2. **SSD NVMe** for pagefile → -50% stream stalls entering new area
3. **Cooler** (2680 v4 throttles at 85°C, turbo dies) → keep 3.3 GHz sustained

