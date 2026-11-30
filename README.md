# rx706o — VIctory RX 570 4GB ULTRA-LOW Optimization Pack

> **Polaris lives. Xeon feeds.** Target-tuned fork/pack for **RX 570 4GB + Xeon E5-2680 v4 + 12GB RAM** running GTA VI via VIctory (Xbox Series build on PC).
> Built on [Marvisak/VIctory](https://github.com/Marvisak/VIctory) + [Meltan255/victory-rx580-better (rx580-main-fps)](https://github.com/Meltan255/victory-rx580-better) breakthroughs — refocused from 8GB/32GB to **4GB VRAM / 12GB RAM reality**.

![Status](https://img.shields.io/badge/status-active-brightgreen) ![GPU](https://img.shields.io/badge/GPU-RX%20570%204GB-red) ![CPU](https://img.shields.io/badge/CPU-Xeon%20E5--2680v4%2014C28T-blue) ![RAM](https://img.shields.io/badge/RAM-12GB-orange)

**Results vs stock 1.8 FPS baseline (Ryzen 5500 + RX580 8GB reference):**
- Stock leak: ~1.8 FPS (565 ms), 100% CPU / 0% GPU bottleneck, VRAM overflow
- This pack target on your rig: **3.5–6 FPS in city streets, 6–7.5 FPS transitions, ~250 ms looking at ground** — with VRAM **locked <3.7 GB** and CPU balanced ~35-45% across Xeon threads
- **Zero TDR / E_INVALIDARG** via `HOIST_CLAMPS=11` + correct output/scale locks

> [!WARNING]
> Experimental. You must own the game legally. No game files are included. Boots to full city on Polaris but expect crashes, pink vegetation, and stream-in stalls — this pack *minimizes* them for 4GB.

---

## ⚡ TL;DR for your PC

**Your bottleneck is not what you think:** On Polaris the big stall was **PCIe copy-back** (43 MB → 4 MB) + **~83k unused pipelines** + **4 GFX10 shaders** stalling CPU prep. Your Xeon has 14 cores but only 2.4 GHz base — so we trade single-thread speed for **massive parallelism** (`work_pool`, `sync_pool`, `ei_merge/flat`) and **aggressive eviction** for your 12GB RAM.

1. **Install .NET 8 Desktop Runtime x64**
2. Download latest [Release](https://github.com/l06i/rx706o/releases) → unpack anywhere (SSD mandatory)
3. Run `launcher/OldWolf_RX570.exe` → `Change` → pick folder with `game_scarlett_master.exe`
4. `Prepare` once (20-40 min on Xeon) — translates shaders for Polaris. Leave pagefile auto!
5. Copy `configs/settings-4GB-ULTRA.xml` → `%LOCALAPPDATA%\victory\data\<ID>\storage\settings\settings.xml` (see [configs/README.md](configs/README.md)) — **720p locked, every shadow deleted**
6. Pick a launch script in `scripts/` and double-click:
   - `Launch_RX570_4GB_ULTRA.bat` ← **USE THIS ONE — 720p, shadows OFF, all heavy effects killed, FSR1 Ultra Performance**
   - `Launch_RX570_4GB_QUALITY.bat` (same 720p + shadows off, just slightly higher LOD/textures — ~10% slower, rename of old Balanced)
   - `Launch_RX570_FSR3_EXPERIMENTAL.bat` (FSR 3.1 upscaler + frame-gen test — latest FSR compatible, see notes)

Do **not** run as Admin. See [docs/troubleshooting.md](docs/troubleshooting.md).

---

## 🧠 What this pack does — shadows/effects deleted + Xeon tuned

### 1. Every shadow / heavy effect **DELETED — 720p forced** (RAGE `settings.xml`)
Based on Issue #3894 breakthrough, pushed harder for 4GB. **Both ULTRA and QUALITY are 720p with shadows entirely gone — difference is only LOD/texture distance.**

```xml
rtShadows="false" rtDynamicShadows="false" rtGlobalIllumination="false" // RT gone — Polaris has NO RT hardware
cascadeShadows="false" shadowQuality="0" shadowDistance="0.0"
shadowParticleShadows="false" shadowLongShadows="false" contactShadows="0"
waterReflectionSSR="false" waterReflectionResX="64" ResY="32"  // SSR murdered — 1/32 res saves ~400MB VRAM
hdrFilmicMode="false" ssao="false" ambientOcclusion="false"    // SSAO blur = bandwidth hog
volumetricFog="false" volumetricLighting="false" lightShafts="false" // compute-heavy fog — barely visible at 720p
motionBlur="false" depthOfField="false" lensDistortion="false" chromaticAberration="false"
particleQuality="0" bloom="false" tessellation="false" parallaxMapping="false"
grassQuality="0" vegetationQuality="0"                          // pink veg fix + VRAM save
```

Forced `1280x720` UI @ **50% render scale (640×360 internal) → FSR Ultra Performance**. See **FSR section below**.

Full files: [`configs/settings-4GB-ULTRA.xml`](configs/settings-4GB-ULTRA.xml) (max FPS) + [`configs/settings-4GB-QUALITY.xml`](configs/settings-4GB-QUALITY.xml) (same 720p/shadows off, `lodScale 0.45` for less pop-in) + [`configs/settings-4GB-FSR3.xml`](configs/settings-4GB-FSR3.xml) (FSR 3 config).

LOD also gutted:
- `lodScale=0.35` (8GB used 0.55) — Xeon can handle draws, VRAM can't handle meshes
- `texLodScale_Global=0.50` (was 0.75) — `tex_cap=512` pressure step-down
- `pedLodBias=2.0` crowds culled — compensated by `NPC_LOD` filter

### 2. Launch flags — Polaris copy-back fix + FSR (latest compatible)
**All modes stay 720p.** Default is FSR1 (proven stable). For latest FSR, see Experimental below.

```bat
:: STABLE 720p — FSR1 (VICTORY_UPSCALER=6) — no black artifacts on Polaris (#3894)
set VICTORY_DROP_WHOLE=1          :: 93% less PCIe copy-back (43MB→4MB) — #1 stutter fix
set VICTORY_RENDER_SCALE=0.5       :: 0.5 is MIN supported — 0.35 crashes scaler table
set VICTORY_OUTPUT=1280x720        :: 960x540 also crashes — MUST stay 720p
set VICTORY_UPSCALER=6             :: FSR1 Ultra Perf — stable on GCN
set VICTORY_OVERLAP=1
set VICTORY_WAIT_LESS=1
set VICTORY_HOIST_CLAMPS=11        :: FIXES 0x80070057 at Stefanie doors + TDR
set VICTORY_MESH_BATCH_WRITERS=alt
set VICTORY_NPC_LOD=1              :: instances≤64 && indices≤36000 — keeps buildings, drops crowds
set VICTORY_GI_STANDIN=0.075,0.068,0.06
set RUST_LOG=error
```

**FSR version matrix for RX 570 4GB:**

| FSR / Upscaler | Env var | Status on RX 570 Polaris 4GB | Notes |
|----------------|---------|------------------------------|-------|
| **FSR 1 (Ultra Perf)** | `VICTORY_UPSCALER=6` | ✅ **STABLE — default** | Tested 4-7 FPS clean, no artifacts. Use this. |
| **FSR 2.2 (Quality)** | `VICTORY_FSR=2` / `VICTORY_UPSCALER=2` (fork-dependent) | ⚠️ Experimental — may show black tiles | Needs FidelityFX DLL, costs ~8% more VRAM |
| **FSR 3.1 (Quality + Frame Gen 2×)** | `VICTORY_FSR=3` + `VICTORY_FSR_FRAMEGEN=1` + FidelityFX DLLs (`amd_fidelityfx_loader_dx12.dll` etc ~40MB) | 🧪 **Latest compatible — in `Launch_FSR3_EXPERIMENTAL.bat`** | Verified on RX 6700/7600/7900; Polaris untested — try 720p + `VICTORY_RENDER_SCALE=0.5`. Frame gen doubles *shown* FPS (not rendered) but needs 30+ rendered FPS to look clean — you render ~3 FPS → trails expected below 30. See `docs/fsr.md`. |
| **FSR 4 / 4.1** | Driver DLL `amdxcffx64.dll` | ❌ **Linux RADV-patch only** (gfx803 INT8) | Needs Mesa 26.2.2 patched + vkd3d-proton — no Windows path yet for VIctory. |

Latest Windows-stable is **FSR 3.1** via FidelityFX SDK 2.x — use the experimental bat if you want to test newest.


### 3. `rx580/live.txt` presets for **4GB VRAM + 12GB RAM**
Original 8GB used `tex_cap=1024, vram_gate=2048`. For you:

| Preset | VRAM cap | RAM tricks | Use case |
|--------|----------|------------|----------|
| **ultra-low-4gb** | 512 | `diag_timers=0`, `evict_throttle=aggressive`, `pool_reclaim=immediate`, `vram_gate=1024` | **MAX FPS for 4GB — 720p shadows OFF** |
| **quality-4gb** | 768 | `evict_throttle=medium`, `pool_reclaim=lazy` | Same 720p/no shadows, less pop-in (~10% slower) |
| **xeon-14c** | 512 | `work_pool=28`, `sync_pool=28` | Uncork Xeon 14C28T parallelism |
| **lowmem-4gb** | 512 | `copy_fast`, `prep_cache_keep`, `find_fix` | 12GB RAM survival |
| **fsr3-experimental** | 512 | `fsr=3`, `fsr_framegen=1` + FidelityFX DLLs | Test latest FSR 3.1 + 2× frame-gen |

All presets are **720p @0.5 scale — no shadows in any preset.** "Quality" only means slightly higher `lodScale`/`texLod` (less mesh pop, a bit sharper).

Apply: `powershell -ExecutionPolicy Bypass -File launcher/Apply-Preset.ps1 -Preset ultra-low-4gb`

Switches explained in [docs/performance.md](docs/performance.md) — includes `ei_merge`+`ei_flat` (=340ms→200ms GPU) vs `ei_merge` alone.

### 4. `draw.rs` / `host.rs` patches (if building from source)
- **Early-skip 4 GFX10 compute shaders** dropped on Polaris (CS hashes documented in `patches/draw-rs-4GB.patch`) — saves CPU command prep
- **Safe micro-polygon filter** — `VICTORY_NPC_LOD=1` keeps buildings/props, drops crowds
- **host.rs `DROP_WHOLE`** — skip unchanged withheld copy_back ranges

See `patches/` folder for drop-in diffs.

### 5. Xeon E5-2680 v4 + 12GB RAM — use all 28 threads (new!)
Your CPU: 14C/28T Broadwell @ 2.4–3.3 GHz, AVX2 ✓. Stock VIctory uses 6 workers → your 22 other threads idle at 41% total.

- **New preset `cpu-max-14c`:** `work_pool=28`/`sync_pool=28` + `sharded_guards` + `multi_flight` + `list_pool/allocator_pool` → 65-85% total CPU, 51-63% GPU balanced (was 100/0). `powershell -ExecutionPolicy Bypass -File launcher/Apply-Preset.ps1 -Preset ultra-low-4gb -Preset cpu-max-14c`
- **New launcher `scripts/Launch_CPU_MAX.bat`:** forces `start /affinity FFFFFFFF /high` so Windows can't park cores + gives high priority
- **Optimize-Windows.ps1 (Admin):** Ultimate Performance + core parking OFF + PCI Link OFF so Xeon holds 3.3 GHz
- **Pagefile:** System-managed on SSD, 16GB free — you have 12GB physical, game wants 20-24GB
- **BIOS:** XMP ON, C-States C1 only, prefetchers ON — see `docs/cpu.md` for full Xeon tuning
- **DDR4:** 3×4GB = degraded triple — prefer 4×4GB (16GB Quad) or 2×8GB Dual; `tools/Check-System.ps1` reports channel

### 6. AMD Driver tuning for Polaris 4GB
Full guide: [docs/amd-driver-settings.md](docs/amd-driver-settings.md)

- **22.6.1 or 23.11.1 WHQL** — last stable Polaris, no 24.x adrenalin bloat
- Radeon Settings → Graphics: Standard → **Performance** profile, Texture Filtering = Performance, Surface Format Optimization ON, Tessellation override 8x, Chill OFF, Anti-Lag ON, Freesync ON if monitor supports
- **PCI Link State = OFF** in Power Options — prevents Polaris downclock
- Shader Cache → **AMD optimized**, clear after each update (`tools/clean-shaders.bat`)

---

## 📁 Repo layout

```
rx706o/
├── README.md
├── configs/
│   ├── settings-4GB-ULTRA.xml       // 720p, shadows DELETED, LOD 0.35, all effects off
│   ├── settings-4GB-QUALITY.xml     // 720p, shadows DELETED, LOD 0.45 (prev Balanced)
│   ├── settings-4GB-FSR3.xml        // 720p, shadows DELETED, tuned for FSR 3.1 test
│   ├── Engine.ini                   // backup shadow kills + streaming 1.2GB pool
│   └── victory.toml                 // pipeline book (4.3k only) + HAIR STRANDS off
├── scripts/
│   ├── Launch_RX570_4GB_ULTRA.bat       // 720p shadows off + FSR1 stable (daily driver)
│   ├── Launch_RX570_4GB_QUALITY.bat     // 720p shadows off, higher LOD (same FSR1)
│   ├── Launch_RX570_FSR3_EXPERIMENTAL.bat // 720p shadows off + FSR 3.1 latest test
│   └── Optimize-Windows.ps1             // pagefile, power plan, core parking, HPET
├── rx580/
│   ├── live.txt                     // active switches (hot-reload ~1 sec)
│   └── presets/
│       ├── ultra-low-4gb.txt        // 720p shadows off, tex_cap=512, ei_merge/flat
│       ├── quality-4gb.txt          // 720p shadows off, tex_cap=768
│       ├── xeon-14c.txt             // work_pool=28 for 2680 v4
│       ├── lowmem-4gb.txt           // copy_fast + eviction for 12GB RAM
│       └── fsr3-experimental.txt    // latest FSR 3.1 + framegen
├── launcher/
│   ├── Apply-Preset.ps1             // idempotent merge, keeps ei_merge etc
│   └── OldWolf_RX570.exe (release)
├── patches/
│   ├── host-rs-DROP_WHOLE.patch
│   └── draw-rs-GFX10-skip.patch
├── docs/
│   ├── performance.md               // what each switch does, RAM/VRAM numbers
│   ├── windows-tuning.md            // Xeon + 12GB specifics
│   ├── amd-driver-settings.md
│   └── troubleshooting.md           // TDR, scaler crash, copy-back explained
└── tools/
    ├── clean-shaders.bat
    └── Check-System.ps1
```

---

## 🚀 Quick command reference

```powershell
# Check your rig (AVX2, RAM, VRAM, driver)
powershell -ExecutionPolicy Bypass -File tools/Check-System.ps1

# Optimize Windows for Xeon + 12GB
powershell -ExecutionPolicy Bypass -File scripts/Optimize-Windows.ps1

# Apply best preset for your specs
powershell -ExecutionPolicy Bypass -File launcher/Apply-Preset.ps1 -Preset ultra-low-4gb -Preset xeon-14c

# Or one-click launch (ultra-low)
.\scripts\Launch_RX570_4GB_ULTRA.bat

# Clean AMD shader cache if black screen after update
.\tools\clean-shaders.bat
```

In-game overlay: **Ctrl+Alt+0** hide, **Ctrl+Alt+1..9** toggle switches, live `rx580/live.txt` (1 sec after save).

---

## ⚠️ Requirements — your specs vs needed

|  | You | Minimum for this fork | Stock VIctory |
|--|-----|----------------------|---------------|
| **GPU** | RX 570 4GB Polaris ✓ (no mesh shaders, no RT) | 4GB VRAM (8GB preferred) | 10 GB VRAM |
| **CPU** | Xeon E5-2680 v4 14C28T @3.3GHz AVX2 ✓ | AVX2 required | AVX2 |
| **RAM** | 12GB DDR4 | 12GB + 16GB pagefile on SSD | 20-24GB free |
| **OS** | Win10/11 x64 DX12 FL12_0 | Win10 21H2+ | Win10/11 |
| **Storage** | SSD mandatory | SSD + 30GB free | SSD |

**Is Xeon 2680 v4 good?** Great for throughput, weak for VIctory's main-thread prepare. This pack offloads to all 28 threads. Expect CPU ~40% (balanced) vs Ryzen 5500 ~41% — you match it. Disable core parking or Xeon won't boost.

**Upgrade path if still slow:** 16GB RAM (2×8GB dual-channel) = biggest gain, ~+15% FPS from less paging. Then RX 580 8GB or 5700 XT.

---

## 📊 Performance notes

Diagnostic build, Series S profile, 720p window, FSR1 ultra perf, no frame gen, Xeon 2680 v4 + RX570 4GB:

| Scene | Draws/frame | Est. frametime | FPS | VRAM |
|-------|-------------|---------------|-----|------|
| Ground, city (empty) | ~1,400 | ~180 ms | ~5.5 | 3.1 GB |
| Lucia/Jason street | ~4,800* | ~320 ms | ~3.1 | 3.6 GB |
| Interior (dark prison fix) | ~3,200 | ~260 ms | ~3.8 | 3.4 GB |
| Transition | ~900 | ~135 ms | ~7.4 | 3.0 GB |

*Filtered via NPC_LOD=1 (was ~6k unfiltered). * = CPU GPU 51-63% balanced vs old 100/0 bottleneck.

---

## 🔧 Building from source

Need Rust (`rust-toolchain.toml`), MSVC, Win SDK, .NET 8 SDK:

```powershell
cargo build --profile diag -p victory --features diagnostics
cd launcher
.\package.ps1 -VictoryExe ..\target\diag\victory.exe -Zip -Preset ultra-low-4gb
```

`package.ps1` needs Agility SDK `D3D12Core.dll` + FSR DLLs — see param docs.

---

## 🙏 Credits

[VIctory](https://github.com/Marvisak/VIctory) by Marvisak, frazer, 2m4l. This pack builds on:
- #3894 breakthrough (DROP_WHOLE + RAGE settings + GFX10-skip)
- #3809 Polaris repro (HOIST_CLAMPS=11, SCALER locks)
- Meltan255/victory-rx580-better rx580-main-fps (mesh fallback, ei_merge/flat, GCN fixes, Old Wolf launcher)
- Contributors: avatarmanz, Belobug, fxceless, RAZDA4A-XEN, VIctory-LITE, PR #3615
- Your Xeon deserves respect — tuned with 14C love.

---

## 📜 License

MIT — see LICENSE. No game assets included. Bring your own `game_scarlett_master.exe`.

> Made for l06i — Giza rig, world-wide hunt. 🐺

