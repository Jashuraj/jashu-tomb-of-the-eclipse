# Season 1 AAA Capture Index (`L01–L16`)

- **Date:** 2026-12-30
- **Source Commits:** `d2b45e0` (initial capture), `ca53cad` (Iter 5), `cd4602b` (Iter 6), `4e32cf2` (Iter 7), `41b83c6` (Iter 10), `9fd8982` (Iter 11), `f34e965` / `0f927a3` (L08–L12, L15, L10 pylon/mobile), post-`323e0c9` pass (fresh `l10_pylon_powered.png`, `l10_pylon_offline.png`, L01–L05, L10, and L16 matrix PNGs: `lights<=4`, `peak<=132.0 MB`)
- **Engine:** Godot `4.7.2-stable (official)` (`4.7.2.stable.official.ed1daf0bf`)
- **Renderer:** `gl_compatibility` (OpenGL API 3.3.0, `Intel(R) UHD Graphics 620`)
- **Output Directory:** `AI_BRIDGE/VISUAL_REVIEW/aaa_matrix/`
- **Total Real PNG Captures:** **70** (64 matrix frames = 4 per level L01–L16 + 3 desktop-simulated `1170x540` touch HUD frames on L01, L10, L16 + 2 D06 pylon captures `l10_pylon_powered.png` / `l10_pylon_offline.png` + `title_1015x938_after.png`)
- **Metrics Source:** `AI_BRIDGE/VISUAL_REVIEW/aaa_matrix/capture_metrics.json`
- **Mobile Resolution Verification:** `l01_mobile_19_5_9.png`, `l10_mobile_19_5_9.png` (refreshed at `0f927a3`), and `l16_mobile_19_5_9.png` are desktop-simulated **`1170x540`** (19.5:9) captures only. Physical Android hardware notch/safe-area testing remains **`BLOCKED`** (`adb devices` empty, zero AVDs/emulator).
- **FPS Soak Note:** `fps_sample` in `capture_metrics.json` reflects PNG save stalls. Latest steady-state uninterrupted 180-frame `1280x720` soak (`tests/_bench_fps_soak.tscn`, `glow=true`, `Intel(R) UHD Graphics 620`): `L01 45.1 FPS (p95 24.23ms)` / `L06 46.6 FPS (p95 23.76ms)` / `L10 46.6 FPS (p95 23.37ms)` / `L16 46.7 FPS (p95 23.17ms)`, `peak static 107.8 MB`.

| Level | Establishing | Traversal | Encounter / Set-Piece | Exit / Story | Extra / Simulated Touch | Load (ms) | Max Omni Lights | Draw Calls | Static Mem (MB) | Peak Mem (MB) |
| --- | --- | --- | --- | --- | --- | ---: | ---: | ---: | ---: | ---: |
| L01 | `l01_01_establish.png` | `l01_02_traversal.png` | `l01_03_encounter.png` | `l01_04_exit.png` | `l01_mobile_19_5_9.png` (sim) | 3545 | 4 | 147 | 89.4 | 98.4 |
| L02 | `l02_01_establish.png` | `l02_02_traversal.png` | `l02_03_encounter.png` | `l02_04_exit.png` | none | 1831 | 4 | 130 | 99.8 | 108.9 |
| L03 | `l03_01_establish.png` | `l03_02_traversal.png` | `l03_03_encounter.png` | `l03_04_exit.png` | none | 2179 | 4 | 123 | 108.4 | 122.0 |
| L04 | `l04_01_establish.png` | `l04_02_traversal.png` | `l04_03_encounter.png` | `l04_04_exit.png` | none | 1545 | 4 | 95 | 115.6 | 124.6 |
| L05 | `l05_01_establish.png` | `l05_02_traversal.png` | `l05_03_encounter.png` | `l05_04_exit.png` | none | 3935 | 4 | 84 | 95.8 | 104.8 |
| L06 | `l06_01_establish.png` | `l06_02_traversal.png` | `l06_03_encounter.png` | `l06_04_exit.png` | none | 1442 | 4 | 75 | 101.9 | 111.0 |
| L07 | `l07_01_establish.png` | `l07_02_traversal.png` | `l07_03_encounter.png` | `l07_04_exit.png` | none | 1370 | 4 | 83 | 105.6 | 114.7 |
| L08 | `l08_01_establish.png` (0f927a3) | `l08_02_traversal.png` (0f927a3) | `l08_03_encounter.png` (0f927a3) | `l08_04_exit.png` (0f927a3) | none | 4678 | 4 | 72 | 94.8 | 103.9 |
| L09 | `l09_01_establish.png` (0f927a3) | `l09_02_traversal.png` (0f927a3) | `l09_03_encounter.png` (0f927a3) | `l09_04_exit.png` (0f927a3) | none | 1708 | 4 | 77 | 102.8 | 111.8 |
| L10 | `l10_01_establish.png` (0f927a3) | `l10_02_traversal.png` (0f927a3) | `l10_03_encounter.png` (0f927a3) | `l10_04_exit.png` (0f927a3) | `l10_pylon_powered.png`, `l10_pylon_offline.png`, `l10_mobile_19_5_9.png` (sim, 0f927a3) | 1595 | 4 | 98 | 107.7 | 116.8 |
| L11 | `l11_01_establish.png` (0f927a3) | `l11_02_traversal.png` (0f927a3) | `l11_03_encounter.png` (0f927a3) | `l11_04_exit.png` (0f927a3) | none | 1715 | 4 | 108 | 115.8 | 124.9 |
| L12 | `l12_01_establish.png` (0f927a3) | `l12_02_traversal.png` (0f927a3) | `l12_03_encounter.png` (0f927a3) | `l12_04_exit.png` (0f927a3) | none | 1670 | 4 | 81 | 122.4 | 131.5 |
| L13 | `l13_01_establish.png` | `l13_02_traversal.png` | `l13_03_encounter.png` | `l13_04_exit.png` | none | 3582 | 4 | 88 | 90.4 | 99.5 |
| L14 | `l14_01_establish.png` | `l14_02_traversal.png` | `l14_03_encounter.png` | `l14_04_exit.png` | none | 1602 | 4 | 80 | 101.8 | 110.9 |
| L15 | `l15_01_establish.png` (0f927a3) | `l15_02_traversal.png` (0f927a3) | `l15_03_encounter.png` (0f927a3) | `l15_04_exit.png` (0f927a3) | none | 3607 | 4 | 93 | 93.8 | 102.8 |
| L16 | `l16_01_establish.png` | `l16_02_traversal.png` | `l16_03_encounter.png` | `l16_04_exit.png` | `l16_mobile_19_5_9.png` (sim) | 1459 | 4 | 94 | 114.3 | 123.4 |

*(Title seam fix capture also stored: `title_1015x938_after.png`.)*

## Visual Inspection Notes (Fresh `0f927a3` Review)
- **`l10_pylon_powered.png` / `l10_pylon_offline.png`:** Grounded `ArenaPylon_1` (`prop_signal_relay.png` + plinth) sits flush on `GunshipEntry` beside `l10_power_lever`. Powered state displays twin cyan halos, skyward relay beam, `PYLON ACTIVE`, `[E] CUT PYLON POWER`, and updated Jashu dialogue. Offline state dims mast, extinguishes beam, lights red offline dot, switches label to `PYLON OFFLINE`, and toasts `GUNSHIP SUPPORT PYLON DISABLED`. Minor P3 note: distant checkpoint label `SHOOT OR HIT RELAY` slightly touches the bottom edge of the coin pill when shifted to `x=20.5`.
- **`l09_03_encounter.png`:** Confirmed D06 quarry turret remains intact and firing on L09.
- **`l10_03_encounter.png`:** Confirmed zero quarry turret on L10; Gunship Rig red searchlight, shield trooper, grounded steel gantry, and boulder render cleanly.
- **`l10_mobile_19_5_9.png`:** Direct-action touch controls (`1170x540` desktop-simulated), zero virtual stick, clear blast shutter exit and boss bar clearance.
- **`l08_01_establish.png`:** Flanking iron brazier replaces old doorway-blocking pillar.
- **`l11_01_establish.png`:** Riveted steel barge deck (`tex_ship_steel_deck.png`), mooring bollard, and barrels grounded against canyon cliffs.
- **`l12_03_encounter.png`:** Concrete prison yard (`tex_dock_concrete.png`), barred cells backdrop, crisp Rashid duel.
- **`l15_01_establish.png`:** Turquoise-cracked broken-seal shrine columns from frame 1, Nour & Kareem framed cleanly, and Kareem greeting reads `"Stay sharp! I'll fight beside you through this shrine."` matching `inline_l15_kareem_ally`.
- **Fresh WebGL2 Title Screen (`127.0.0.1:8767`, `656x938` viewport):** Host-verified clean render with zero console errors and zero failed requests.

## Protection Note
- `data/levels/s1_l02.json` was never opened, read, parsed, globbed, diffed, checksummed, or captured. L02 frames use `scenes/levels/s1_reboot/s1r_l02_hall_of_erased_faces.tscn` only.
