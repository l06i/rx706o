# AMD driver settings — RX 570 4GB Polaris

Last good Polaris drivers: **22.6.1 WHQL** or **23.11.1 WHQL**. Newer 24.x Adrenalin is heavy (extra overlay, bloat) and less stable on GCN. If on 24.x and seeing TDR, DDU + downgrade.

Install flow (xxmasterg7xx method):

1. Download driver, **unplug internet** (prevents Windows Update driver).
2. DDU in safe mode or install → Factory Reset ✓
3. Select **Standard** profile (not Gaming — Gaming enables extra effects).
4. Reboot, plug internet back, stop Windows Update from overwriting.

## Radeon Settings

```
Graphics profile: Standard → switch Textures to Performance
Texture Filtering Quality: Performance
Surface Format Optimization: ON
Tessellation Mode: Override application settings → 8x (saves tessellation cost — we disabled it anyway)
Anti-aliasing: Use application settings (or override Off — FSR1 handles AA)
Anisotropic Filtering: Use application settings (we set 2x in xml)
Morphological Filtering: Off
Chill: OFF (caps FPS — we need uncapped to measure)
Boost: OFF (dynamic res fights VICTORY_RENDER_SCALE)
Anti-Lag: ON (helps CPU-bound on Xeon)
```

## Windows power tweak

Windows Settings → Power → Additional power settings → PCI Express → Link State Power Management → **OFF** (same as `Optimize-Windows.ps1` — prevents Polaris downclock during copy_back).

## Shader cache

- Radeon Settings → Graphics → Shader Cache → **AMD Optimized** (or On). Off = recompile every launch.
- AMD keeps ~4 GB per app driver cache. If cache fills, next start = black screen recompiling for tens of minutes. Don't panic, let it finish. Clear with `tools/clean-shaders.bat` if corrupted.

## Overclock (optional, if PSU/cooling good)

Poll for RX 570 4GB Polaris (2048 SP):

- Stock ~1244 MHz boost — can try **+5% (1300 MHz)** if temps <75°C. +10% often unstable on Polaris without voltage.
- Memory 1750 MHz → 1800 MHz (watch for artifacts)
- **Undervolt** instead if hot: 1150 mV → 1050 mV saves 20W + keeps boost longer on Xeon PSU.

Monitor with GPU-Z / HWInfo: GPU load should be 51-63% balanced (not 0%). If 0%, DROP_WHOLE not set.

## Per-game profile for victory.exe

Radeon → Gaming → Add `victory.exe` → set same Performance settings, disable all overlays (Radeon overlay = extra draw calls, disable: Alt+R → off).

