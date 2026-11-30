# Performance — what each switch does (RX 570 4GB edition)

Measured baseline (Meltan255 rx580-main-fps, diag build, Series S, 720p, FSR ultra perf):
- Ground city: ~250 ms / ~4 FPS (1650 draws)
- Lucia/Jason street: ~470-560 ms / ~2 FPS (6000 draws)
- CPU 41% / GPU 51-63% after DROP_WHOLE fix (was 100/0)

Your rig target with ULTRA: ~180 ms ground (~5.5 FPS), ~320 ms street (~3.1 FPS).

## Env vars (launch .bat) — all 720p, shadows deleted

| Var | Value | Why |
|-----|-------|-----|
| `VICTORY_DROP_WHOLE` | 1 | Drops unchanged copy_back ranges: 43.3 MB → 4.3 MB/frame (93%). #1 stutter fix on cutscenes. host.rs patch. |
| `VICTORY_RENDER_SCALE` | 0.5 | Internal 640×360 → upscaler→720p. 0.35 crashes scaler table (#3809). |
| `VICTORY_OUTPUT` | 1280x720 | 960×540 also crashes. **MUST stay 720p on Polaris + 4GB.** |
| `VICTORY_UPSCALER` | 6 (FSR1) / 3 (FSR3) | **6=FSR1 stable (default). 3=FSR3 experimental via FidelityFX DLLs.** See `docs/fsr.md`. FSR1 = no artifacts; FSR3 = 2× frame-gen but trails at ~3 FPS. |
| `VICTORY_OVERLAP` | 1 | Allow GPU overlap submits — CPU-bound, keep GPU fed |
| `VICTORY_WAIT_LESS` | 1 | Don't spin-wait on GPU fence — frees Xeon cores |
| `VICTORY_HOIST_CLAMPS` | 11 | **Fixes `0x80070057` at Stefanie office door + TDR**. 7 fails, 11 works. |
| `VICTORY_MESH_BATCH_WRITERS` | alt | alt path is faster on GCN wave64 |
| `VICTORY_NPC_LOD` | 1 | Filter tiny crowds: instances≤64 && indices≤36000. Saves ~1.2k draws, keeps buildings. |
| `VICTORY_GI_STANDIN` | 0.075,0.068,0.06 | Ambient stand-in for missing RT GI. Fixes dark interiors/orange uniforms. |
| `VICTORY_PIPELINE_BOOK` | 1 | Only prepare ~4.3k used pipelines, not ~83k (would overflow 4GB driver cache + hours). |
| `RUST_LOG` | error | Less log = less CPU |
| `VICTORY_CONSOLE` | series-s | Series S profile uses less RAM than X |
| `VICTORY_FSR` / `VICTORY_FSR_FRAMEGEN` | 3 / 1 | FSR3.1 + 2× frame-gen (FidelityFX DLLs needed). See `docs/fsr.md`. |

## live.txt switches

| Switch | What it costs/where RAM goes |
|--------|------------------------------|
| `diag_timers=0` | Disables per-frame diagnostics — saves ~2% CPU |
| `evict_throttle` | How aggressively textures evicted under pressure. 1=aggressive (for 12GB). |
| `pool_reclaim` | Immediately return pools vs lazy. 1 saves RAM, 0 saves CPU. Use 1 on 12GB. |
| `tex_cap` | Max texture edge. 1024 (8GB) → 512 (4GB) = ~800MB VRAM saved with pressure step-down. 768 is balanced middle. |
| `vram_gate` | VRAM eviction threshold MB. 2048 (8GB) → 1024 (4GB). Keep on-screen textures (fixes wrong-colour flicker). |
| `stamp_rebind` | Re-bound textures stamped fresh — fixes flicker when VRAM pressured |
| `no_evict_on_screen` | Never evict on-screen textures even at limit — fixes wrong colours |
| `ei_merge` + `ei_flat` | Merge indirect records: 93% of mesh fallback time was fixed per-record cost. Merge/flat = 340 ms → 200 ms GPU (city). On GCN this is biggest GPU win. |
| `work_pool` / `sync_pool` | Thread pools for CPU prepare/submit. Default 6 — Xeon 2680 v4 wants 28. Enable via `xeon-14c` preset. |
| `copy_fast` | Fast path for copies — measured ~5% frame save, opt-in (unmeasured on 4GB, flag present) |
| `prep_cache_keep` | Keep prep cache across frames — saves recompile, costs RAM. Off for 12GB unless lowmem. |
| `find_fix` / `sync_needed` | Fix descriptor find + sync only when needed — lower CPU |
| `multi_flight` / `list_pool` / `allocator_pool` / `sharded_guards` | CPU work sharding — multi-flight submit + pools, from rx580-main-fps |

## Where RAM/VRAM go (from code tracing)

- **Staging**: every texture copy goes through staging (system RAM) before VRAM. Limit via `tex_cap` + `staging_limit`.
- **Eviction**: on-screen textures not evicted near gate (wrong-colour fix) — but that means VRAM can exceed gate briefly. 4GB needs lower gate.
- **Pools**: allocator/list pools save re-alloc but cost RAM — `pool_reclaim=1` frees when pressure high.
- **Pipelines**: ~4 GB driver shader cache per app on AMD — if exceeded, next start recompiles (black screen hours). Use pipeline book (4.3k not 83k).

## How to tune

1. Start `ultra-low-4gb` + `xeon-14c`
2. Check overlay (top-right): FPS, frame time, draws, RAM/VRAM
3. If VRAM >3.8 GB → lower `tex_cap` or `lodScale` in settings.xml
4. If CPU 100% / GPU idle → enable `work_pool`/`sync_pool`/`ei_merge`
5. If stutter on interior → verify `HOIST_CLAMPS=11` and `GI_STANDIN`
6. After each change: `Apply-Preset.ps1` → wait 1 sec → test in street scene (worst case)

## Upstream staging/eviction numbers

See `crates/victory-gpu/src/texture.rs` and `crates/victory-host/src/memory.rs` for `staging_limit` and `eviction` thresholds — this preset uses conservative numbers until measured on 4GB hardware.

## Not built/run on 4GB hardware

All presets are inferred from 8GB measurements + code reading. `fast.txt` switches (work_pool etc) are written but not yet measured in-game on 4GB — opt-in. Post your `run.log` before/after numbers!

