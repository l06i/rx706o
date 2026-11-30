# configs — RAGE9 & Engine tuning — ALL 720p, shadows DELETED

## Where to put `settings.xml`

1. Close game + launcher.
2. Open Explorer → paste: `%LOCALAPPDATA%\victory\data\`
3. You'll see a hex folder like `a1b2c3d4-...` → `storage\settings\settings.xml`
4. Copy this repo's `settings-4GB-ULTRA.xml` **over** that `settings.xml`
5. If game overwrites on launch: right-click `settings.xml` → Properties → ✓ Read-only

To revert: restore `settings-backup-*.xml` or delete read-only + verify files.

## Which to use — all 720p, shadows entirely OFF

- `settings-4GB-ULTRA.xml` — **Daily driver for RX 570 4GB**. Every shadow/effect deleted. `lodScale 0.35`, `texLod 0.50`, max FPS. **720p.**
- `settings-4GB-QUALITY.xml` — Same 720p + shadows off, but `lodScale 0.45` / `texLod 0.65` / pop 0.5 — less pop-in, ~10% slower.
- `settings-4GB-FSR3.xml` — Same 720p kills, tuned for **FSR 3.1** test (`upscaler=3`, `frameGeneration=1`). Needs FidelityFX DLLs.

Not higher res, not shadows back — only LOD/texture distance differs. Pick ULTRA.

## What was deleted and why — every intensive effect OFF

| Setting | Value | Gain |
|---------|-------|------|
| `rtShadows` + `rtDynamicShadows` + `rtGlobalIllumination` | false | Polaris has NO RT cores — stub wastes CPU + VRAM |
| `cascadeShadows` / `shadowQuality=0` / `shadowDistance=0` / `contactShadows` / `capsuleShadows` | 0/false | All shadow maps (512MB+) gone — biggest FPS win |
| `shadowParticleShadows` | false | particles casting shadows = insane overdraw |
| `waterReflectionSSR` + `waterReflection 64×32` + `mirrorQuality=0` | false/0 | SSR ray-marches every pixel — killer even at 720p |
| `ssao` / `ambientOcclusion` | false | SSAO blur = bandwidth hog |
| `volumetricFog` / `volumetricLighting` / `godRays` / `lightShafts` | false | compute-heavy, barely visible at 720p |
| `motionBlur` / `depthOfField` / `lensDistortion` / `chromaticAberration` / `bloom` / `flare` | false | blur hides FSR upscale — off is sharper + faster |
| `tessellation` / `parallaxMapping` | false | displacement = VRAM + tess cost |
| `lodScale 0.35` | 0.35 | 40% fewer meshes vs 0.55 — VRAM win |
| `texLodScale 0.50` + cap 1024 | 0.50 | 4GB can't hold 2K — step-down via `tex_cap=512` |

## victory.toml

See `configs/victory.toml` — used when `VICTORY_PIPELINE_BOOK=1` (see launch bats). Sets `CARD_AWAKE=0` on AMD and skips Streamline to save 8GB autotune stalls.

## Engine.ini (optional)

If RAGE ignores settings, drop `Engine.ini` into same folder as `settings.xml` or `%LOCALAPPDATA%\victory\`. It duplicates the kills at engine level as backup — all shadows/effects + SSR/SSAO off, `Streaming.PoolSize=1200` for 4GB.

## FSR

See [`docs/fsr.md`](../docs/fsr.md) for which FSR runs on Polaris. **Stable: FSR1 (`upscaler=6`). Latest: FSR3.1 via FidelityFX DLLs (`upscaler=3`, `Launch_FSR3_EXPERIMENTAL.bat`).**

