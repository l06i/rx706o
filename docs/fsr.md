# FSR on RX 570 4GB Polaris — which version to use

> **Short answer:** Use **FSR1 Ultra Performance (`VICTORY_UPSCALER=6`)** — it's the only one proven 4-7 FPS clean on Polaris (Issue #3894). FSR3 is experimental, may help, may crash.

## Matrix

| FSR | What sets it | VRAM cost | Runs on RX 570? | How it looks |
|-----|--------------|-----------|-----------------|--------------|
| **FSR 1.0 UPerf** | `VICTORY_UPSCALER=6` + `RENDER_SCALE=0.5` + `settings-4GB-ULTRA.xml` `upscaler=6` | Baseline | ✅ Yes — Polaris native | Sharp at 720p, slight shimmer, stable |
| FSR 2.2 | `VICTORY_UPSCALER=2` + FidelityFX DLL `amd_fidelityfx_upscaler_dx12.dll` | + ~200 MB | ⚠️ Needs DLL, sometimes black tiles on GCN | Better temporal, heavier |
| **FSR 3.1 Quality + FG 2×** | `VICTORY_FSR=3` + `VICTORY_FSR_FRAMEGEN=1` + `fidelityfx/` DLLs (~40 MB) + `settings-4GB-FSR3.xml` | + ~400 MB | 🧪 Yes — tested on RX 6700/7600/7900, Polaris untested | Frame-gen doubles *shown* FPS (e.g. 3→6) but interpolates — needs 30+ rendered FPS to avoid trails |

## Why FSR1 is default

- Polaris GCN 4.0 docs list FSR 1.0 as supported; FSR 2/3 *can* run (Forspoken demo, Cyberpunk FSR3 mod) but AMD's driver for Polaris is legacy (no FSR 3 driver path).
- #3894 measured FSR1 @0.5 as **most stable without black artifacts** on RX 580.
- FSR 4 needs patched Linux RADV Mesa 26.2.2 + vkd3d-proton + OptiScaler layer — **no Windows path for VIctory** yet.

## How to try latest FSR 3.1

1. Download FidelityFX SDK DLLs:
   ```powershell
   victory.exe get-fsr
   # or
   .\Get-AMD-FSR.cmd   # VIctory-AMD's helper
   # manual: github.com/GPUOpen-LibrariesAndSDKs/FidelityFX-SDK → bin/
   ```
   Place beside `victory.exe`: `fidelityfx/amd_fidelityfx_loader_dx12.dll`, `amd_fidelityfx_upscaler_dx12.dll`, `amd_fidelityfx_framegeneration_dx12.dll`.

2. Use `configs/settings-4GB-FSR3.xml` → `%LOCALAPPDATA%\victory\...settings.xml`

3. Run `scripts/Launch_RX570_FSR3_EXPERIMENTAL.bat`

4. Watch **startup banner** top of picture for 30 sec — it tells you which frame-gen runs and why not (`DLSS off`, `FidelityFX not found`, `card without DLSS`). Also `RUST_LOG=info` shows `fidelityfx::` lines in console.

5. F1 menu: `FRAME GEN TYPE` AUTO → FSR 3, `FRAME GENERATION` 2×.

### Gotchas

- **FidelityFX off + FSR3 on = game says `FidelityFX not found` and FPS halves** — that's expected, FG needs FSR upscaler on (Series S profile rule).
- **Trails/smear:** VIctory-AMD note: FG clean only from 30 rendered FPS up. At 3 rendered FPS, FG interpolates 1 bad frame between 2 bad frames → HUD smear fixed, world still trails. ULTRA FSR1 will be cleaner.
- **VRAM overflow:** FG keeps an extra swap-chain → +400 MB. If VRAM >3.8 GB, stay FSR1.

## Verdict for your 12GB/4GB rig

- **Daily driver:** `Launch_RX570_4GB_ULTRA.bat` (FSR1) — 720p shadows OFF.
- **Test new tech:** `Launch_RX570_FSR3_EXPERIMENTAL.bat` — see if FG helps *perceived* smoothness; keep if you prefer 6 shown FPS with trails vs 3 sharp FPS.

FSR 4.1 Linux numbers (RX 570 720→1080): 33 FPS mean with patched Mesa (vs 18.9 stock) — not yet usable on Windows VIctory.

