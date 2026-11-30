# configs — RAGE9 & Engine tuning

## Where to put `settings.xml`

1. Close game + launcher.
2. Open Explorer → paste: `%LOCALAPPDATA%\victory\data\`
3. You'll see a hex folder like `a1b2c3d4-...` → `storage\settings\settings.xml`
4. Copy this repo's `settings-4GB-ULTRA.xml` **over** that `settings.xml`
5. If game overwrites on launch: right-click `settings.xml` → Properties → ✓ Read-only

To revert: restore `settings-backup-*.xml` or delete read-only + verify files.

## Which to use

- `settings-4GB-ULTRA.xml` — **Daily driver for RX 570 4GB**. Every shadow/effect deleted. Target 3.7GB VRAM.
- `settings-4GB-Balanced.xml` — Same but `lodScale 0.45` / `texLod 0.65` / pop density 0.5. ~10% slower, less pop-in.

## What was deleted and why

| Setting | Value | Gain |
|---------|-------|------|
| `rtDynamicShadows` + `rtShadows` | false | Polaris has no RT cores — stub wastes CPU + VRAM |
| `cascadeShadows` / `shadowQuality=0` | 0 | Shadow maps = 512MB+ VRAM, huge draw cost |
| `shadowParticleShadows` | false | particles casting shadows = insane overdraw |
| `waterReflectionSSR` | false + 64×32 | SSR ray-marches every pixel — killer |
| `ssao` | false | SSAO blur pass = bandwidth hog |
| `volumetricFog` / `volumetricLighting` | false | compute-heavy, barely visible at 720p |
| `motionBlur` / `depthOfField` | false | blur costs + hides FSR upscale — off is sharper |
| `lodScale 0.35` | 0.35 | 40% fewer meshes vs 0.55 — VRAM win |
| `texLodScale 0.50` + cap 1024 | 0.50 | 4GB can't hold 2K textures — step-down via `tex_cap=512` |

## victory.toml

See `configs/victory.toml` — used when `VICTORY_PIPELINE_BOOK=1` (see launch bats). Sets `CARD_AWAKE=0` on AMD and skips Streamline to save 8GB autotune stalls.

## Engine.ini (optional)

If RAGE ignores settings, drop `Engine.ini` into same folder as `settings.xml` or `%LOCALAPPDATA%\victory\`. It duplicates the kills at engine level as backup.

