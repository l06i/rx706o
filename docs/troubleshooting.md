# Troubleshooting

## Black screen on Prepare / long hang

Normal first Prepare = tens of minutes (translates shaders). AMD compiler cache miss = hours if doing 83k pipelines. This pack uses `VICTORY_PIPELINE_BOOK=1` (4.3k pipelines) — should be 20-40 min on Xeon 2680 v4. If longer: kill, run `tools/clean-shaders.bat`, retry. Don't run `--pipelines` full build — would take hours and overflow 4 GB driver cache (upstream #1 feedback).

## 0x80070057 (E_INVALIDARG) at Stefanie gates office

Fixed by `VICTORY_HOIST_CLAMPS=11` (was 7). `ID3D12GraphicsCommandList::Close()` failed with E_INVALIDARG exactly at office door. If you still see it: verify env is set (echo %VICTORY_HOIST_CLAMPS% should be 11) and no trailing space.

## 0x887A0005 (DXGI_ERROR_DEVICE_REMOVED / TDR)

Poliaris timeout. Causes:

- Wrong `VICTORY_OUTPUT` / `VICTORY_RENDER_SCALE` (see below)
- VRAM overflow (check overlay VRAM >4GB)
- Driver too new

Fix: set `VICTORY_OUTPUT=1280x720` + `VICTORY_RENDER_SCALE=0.5` + `VICTORY_UPSCALER=6`, run `Optimize-Windows.ps1` (Ultimate perf, PCI off), downgrade driver to 23.11.1, ensure `RUST_LOG=error`.

## Scaler table crash — invalid OUTPUT/SCALE

VIctory expects RAGE scaler table entries. Validated:

- `VICTORY_OUTPUT=1280x720` ✓
- `VICTORY_RENDER_SCALE=0.5` ✓ (minimum)
- `960x540` or `0.35` → **outside table → crash** (Issue #3809). Don't use.

## Copy-back still high (stutter cutscenes)

Verify `VICTORY_DROP_WHOLE=1` — without it 43.3 MB/frame, with it 4.3 MB. Check `run.log` copy_back lines. If still high, host.rs patch not applied — rebuild or set env again.

## VRAM overflow (wrong colours / pink flicker)

You have 4 GB, not 8 GB. Stock `tex_cap=1024` overflows. Use `ultra-low-4gb` preset (512) + `settings-4GB-ULTRA.xml`. Overlay VRAM should be 3.0-3.7 GB. If >3.8, close Chrome, lower lodScale to 0.30, or set game to windowed (saves compositing).

## Game resets settings.xml

Set file Read-only after overwrite (Properties → ✓ Read-only). Or use `victory.toml` path.

## Pink/purple vegetation, desaturated Lucia

Known issue on GCN even with GI stand-in. Stand-in (`0.075,0.068,0.06`) fixes dark interiors/orange uniforms but not all vegetation (ray-traced foliage missing). No fix yet — awaiting upstream.

## Occasional 0xC0000005 crash walking/loading

Streaming stall — city streams over pagefile. Ensure pagefile on SSD, 16 GB free, close background apps, wait 3 sec if stall (don't force move).

## Low FPS vs expected

- Check overlay draws: ground ~1.4k good, street ~4.8k with NPC filter (was 6k). If 6k, `VICTORY_NPC_LOD=1` not set.
- CPU 100% single-core? `xeon-14c` preset not applied — apply it (work_pool=28).
- GPU 0%? DROP_WHOLE or ei_merge missing — verify live.txt.
- RAM 95%+? You have 12 GB, close browsers or add RAM (16 GB = +15% FPS).

## Logs

- `run.log` next to victory.exe
- `crashes.log` in game folder
- Post `run.log` with issue: include before/after `copy_back` MB and `draws/frame` to help tune.

