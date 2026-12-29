# Season 1 AAA Capture Index (`L01–L16`)

- **Date:** 2026-12-29
- **Source Commit:** `d2b45e0` (initial capture), re-captured after Iteration 5 visual fixes at `ca53cad`
- **Engine:** Godot `4.7.2-stable (official)` (`4.7.2.stable.official.ed1daf0bf`)
- **Renderer:** `gl_compatibility` (OpenGL API 3.3.0, `Intel(R) UHD Graphics 620`)
- **Output Directory:** `AI_BRIDGE/VISUAL_REVIEW/aaa_matrix/`
- **Total Real PNG Captures:** **67** (64 matrix frames = 4 per level L01–L16 + 3 touch HUD overlay frames on L01, L10, L16)
- **Metrics Source:** `AI_BRIDGE/VISUAL_REVIEW/aaa_matrix/capture_metrics.json`
- **Honest Resolution Caveat:** `project.godot` forces `window/size/mode=3` (fullscreen), so desktop and `--mobile-only` frames captured at `1920x1080` swapchain dimensions. True `19.5:9` phone hardware safe-area framing remains `BLOCKED` pending physical Android device or windowed preset test.
- **Honest FPS Caveat:** `fps_sample` in `capture_metrics.json` (`1.0–30.0`) reflects synchronous PNG capture and scene instantiation stalls, not uninterrupted steady-state gameplay FPS.

| Level | Establishing | Traversal | Encounter / Set-Piece | Exit / Story | Touch Overlay | Load (ms) | Max Omni Lights | Draw Calls | Static Mem (MB) | Peak Mem (MB) |
| --- | --- | --- | --- | --- | --- | ---: | ---: | ---: | ---: | ---: |
| L01 | `l01_01_establish.png` | `l01_02_traversal.png` (`ledge_hang`) | `l01_03_encounter.png` | `l01_04_exit.png` | `l01_mobile_19_5_9.png` | 3545 | 4 | 147 | 89.4 | 98.4 |
| L02 | `l02_01_establish.png` | `l02_02_traversal.png` (`ledge_hang`) | `l02_03_encounter.png` | `l02_04_exit.png` | none | 1831 | 4 | 130 | 99.8 | 108.9 |
| L03 | `l03_01_establish.png` | `l03_02_traversal.png` (`ledge_hang`) | `l03_03_encounter.png` | `l03_04_exit.png` | none | 2179 | 4 | 123 | 108.4 | 122.0 |
| L04 | `l04_01_establish.png` | `l04_02_traversal.png` (`ledge_hang`) | `l04_03_encounter.png` | `l04_04_exit.png` | none | 1545 | 4 | 95 | 115.6 | 124.6 |
| L05 | `l05_01_establish.png` | `l05_02_traversal.png` (`ledge_hang`) | `l05_03_encounter.png` | `l05_04_exit.png` | none | 3935 | 4 | 84 | 95.8 | 104.8 |
| L06 | `l06_01_establish.png` | `l06_02_traversal.png` (`ledge_hang`) | `l06_03_encounter.png` | `l06_04_exit.png` | none | 1442 | 4 | 75 | 101.9 | 111.0 |
| L07 | `l07_01_establish.png` | `l07_02_traversal.png` (`ledge_hang`) | `l07_03_encounter.png` | `l07_04_exit.png` | none | 1370 | 4 | 83 | 105.6 | 114.7 |
| L08 | `l08_01_establish.png` | `l08_02_traversal.png` (`ledge_hang`) | `l08_03_encounter.png` | `l08_04_exit.png` | none | 1569 | 4 | 72 | 114.7 | 123.7 |
| L09 | `l09_01_establish.png` | `l09_02_traversal.png` (`ledge_hang`) | `l09_03_encounter.png` | `l09_04_exit.png` | none | 3674 | 4 | 77 | 91.5 | 100.6 |
| L10 | `l10_01_establish.png` | `l10_02_traversal.png` (`ledge_hang`) | `l10_03_encounter.png` | `l10_04_exit.png` | `l10_mobile_19_5_9.png` | 1539 | 4 | 94 | 96.3 | 105.4 |
| L11 | `l11_01_establish.png` | `l11_02_traversal.png` (`ledge_hang`) | `l11_03_encounter.png` | `l11_04_exit.png` | none | 1688 | 4 | 108 | 104.5 | 113.6 |
| L12 | `l12_01_establish.png` | `l12_02_traversal.png` (`ledge_hang`) | `l12_03_encounter.png` | `l12_04_exit.png` | none | 1595 | 4 | 81 | 111.1 | 120.2 |
| L13 | `l13_01_establish.png` | `l13_02_traversal.png` (`ledge_hang`) | `l13_03_encounter.png` | `l13_04_exit.png` | none | 3582 | 4 | 88 | 90.4 | 99.5 |
| L14 | `l14_01_establish.png` | `l14_02_traversal.png` (`ledge_hang`) | `l14_03_encounter.png` | `l14_04_exit.png` | none | 1602 | 4 | 80 | 101.8 | 110.9 |
| L15 | `l15_01_establish.png` | `l15_02_traversal.png` (`ledge_hang`) | `l15_03_encounter.png` | `l15_04_exit.png` | none | 1483 | 4 | 93 | 107.1 | 116.1 |
| L16 | `l16_01_establish.png` | `l16_02_traversal.png` (`ledge_hang`) | `l16_03_encounter.png` | `l16_04_exit.png` | `l16_mobile_19_5_9.png` | 1459 | 4 | 94 | 114.3 | 123.4 |

## Visual Inspection Notes (Pre-Fix vs Post-Fix Iteration 5)
- **Fixed in `ca53cad` and visually confirmed on spot-checked re-captures (`l01_01`, `l02_04`, `l03_02`, `l06_04`, `l15_04`, `l16_02`):**
  1. Removed 7 clashing heavy-ink `px_*_fg.png` foreground strips that produced floating black horizontal bottom seams.
  2. Replaced flat cyan debug `BoxMesh` + pixel cubes in `systems/stone_recall_zone.gd` with radial `TorusMesh` ring and delicate `SphereMesh` motes.
  3. Rotated exit/interior gates (`s1r_level_base.gd:768`) from `-80/-74 deg` edge-on slices to `-36/-30 deg` with `cast_shadow = ON`.
  4. Added Egyptian dialogue frame top/bottom content padding (`ui/dialogue_overlay.gd:78-90`) so speaker names sit cleanly inside the gold trim.
  5. Lowered `ExitSign` (`s1r_level_base.gd:2092`) clear of top-center banner wings and `POWER: RECALL`.
  6. Increased `boss_bar_panel` clearance (`ui/hud_main.gd:1299`) below `banner_panel` from `+4.0` to `+18.0`.
  7. Softened `ClimbableLedge` neon-yellow grip strip to weathered bronze iron (`scenes/interactables/climbable_ledge.gd`).
  8. Fixed `s1r_level_base.gd:2314` interact prompt to render `TAP —` in touch mode.
  9. Eliminated drop-landing dust puff in capture script by spawning grounded before waiting 22 frames.
- **Remaining Visual Defects Requiring Future Bespoke Art / Layout Passes:**
  - `prop_ledge_platform_ancient.png` lintel sits slightly below `ClimbableLedge` grab rail; needs bespoke ledge-cap support art.
  - Background horizon/tile seams remain visible on certain wide pans (e.g., L07 camp exterior, L13/L14 canyon/mine seams).
  - Unwired art strips remain (`knife_flanker_windup_strip.png`, `saboteur_grenadier_windup_strip.png`, `khaled_tea_strip.png`).
  - L07, L09, L13, L15 share reused orchestral explore/combat stems across chapters (`score_manifest.json`).
  - Physical Android `19.5:9` and tablet safe-area framing remain unverified on real hardware.

## Protection Note
- `data/levels/s1_l02.json` was never opened, read, parsed, globbed, diffed, checksummed, or captured. L02 frames use `scenes/levels/s1_reboot/s1r_l02_hall_of_erased_faces.tscn` only.
