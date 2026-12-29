# Season 1 Level-by-Level Scorecard (`L01–L16`)

- **Date:** 2026-12-30 | **Milestone:** Repository Finishing Pass (post-`0f927a3`, base `9fd8982`) | **Engine:** Godot `4.7.2` `gl_compatibility`
- **Scale:** `0–5` strictly backed by inspected code, passing automated tests (`36/36` Sweeps 1 & 2), and real OpenGL 3.3 screenshots (`AI_BRIDGE/VISUAL_REVIEW/aaa_matrix/`).
- **Hardware Rule:** Physical Android, speaker audio audition, and human playtesting are **UNKNOWN** (never scored as passed).

Columns: `1.Identity` `2.Story/Comp` `3.Grounding` `4.Route` `5.Traversal` `6.Combat` `7.Puzzle/SetPiece` `8.CP/Retry` `9.HUD/Cam` `10.Audio/Canon` `11.Perf/Load` `12.Test/Shots`

| Lvl | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | Primary Evidence |
| --- | :-: | :-: | :-: | :-: | :-: | :-: | :-: | :-: | :-: | :-: | :-: | :-: | --- |
| L01 | 4 | 3 | 3 | 4 | 4 | 4 | 4 | 4 | 4 | 4 | 4 | 4 | `s1r_l01_pier_nine.gd`, `test_l01_pilot` (91), `l01_01..04.png`, `l01_mobile_19_5_9.png` |
| L02 | 4 | 3 | 4 | 4 | 4 | 4 | 4 | 4 | 4 | 4 | 4 | 4 | `s1r_l02_hall_of_erased_faces.gd`, `test_l02_reboot` (68), migrated `test_m2_step2`/`test_m2_step4`/`test_passability_l1_l20`/`test_level_geometry_audit`, `l02_01..04.png` |
| L03 | 4 | 3 | 3 | 4 | 4 | 3 | 3 | 4 | 4 | 4 | 4 | 4 | `s1r_l03.json`, `l03_clue_hint` `TEMP_VO` (`test_vo_manifest_exact`), `l03_01..04.png` |
| L04 | 4 | 3 | 3 | 4 | 4 | 3 | 4 | 4 | 4 | 4 | 4 | 4 | `s1r_l04.json`, `l4_auction_combat.ogg`, `l04_01..04.png` |
| L05 | 3 | 3 | 3 | 3 | 4 | 3 | 3 | 4 | 4 | 3 | 4 | 4 | `s1r_l05.json`, `l05_01..04.png` |
| L06 | 4 | 3 | 3 | 3 | 4 | 4 | 4 | 4 | 4 | 3 | 4 | 4 | `s1r_l06.json`, `bg_l06_sand_warden_arena.png`, `test_combat_and_boss_regressions`, `l06_01..04.png` |
| L07 | 3 | 2 | 3 | 3 | 3 | 2 | 3 | 4 | 4 | 3 | 4 | 4 | `s1r_l07.json`, `khaled_tea_strip.png` wired, `l07_01..04.png` |
| L08 | 4 | 3 | 4 | 3 | 4 | 3 | 4 | 4 | 4 | 3 | 4 | 4 | `s1r_l08.json` (Iter 11 doorway brazier), `l08_01..04.png` (refreshed) |
| L09 | 3 | 3 | 3 | 3 | 4 | 3 | 4 | 4 | 4 | 3 | 4 | 4 | `s1r_l09.json`, D06 quarry turrets intact (`test_l10_pylon_d06`), `l09_01..04.png` (refreshed) |
| L10 | 4 | 4 | 4 | 4 | 4 | 4 | 4 | 4 | 4 | 4 | 4 | 4 | `s1r_l10.json`, D06 `ArenaPylon_1` + `l10_power` `TEMP_VO` (`f34e965`/`0f927a3`), `l10_pylon_powered.png`, `l10_pylon_offline.png`, `l10_01..04.png`, `l10_mobile_19_5_9.png` |
| L11 | 4 | 4 | 4 | 3 | 4 | 3 | 4 | 4 | 4 | 3 | 4 | 4 | `s1r_l11.json` (`tex_ship_steel_deck.png`), Mind Room 3-step, `l11_01..04.png` (refreshed) |
| L12 | 4 | 4 | 4 | 3 | 4 | 4 | 4 | 4 | 4 | 3 | 4 | 4 | `s1r_l12.json` (`tex_dock_concrete.png`, 0 stray pillars, `SUNK_ENEMY_ISSUES=0`), Rashid NL surrender, `l12_01..04.png` (refreshed) |
| L13 | 3 | 2 | 3 | 3 | 3 | 3 | 3 | 4 | 4 | 3 | 4 | 4 | `s1r_l13.json`, twilight shader strip, golden cup vision, `l13_01..04.png` |
| L14 | 4 | 3 | 3 | 3 | 4 | 3 | 4 | 4 | 4 | 4 | 4 | 4 | `s1r_l14.json` (`linen_husk` only), `l14_01..04.png` |
| L15 | 4 | 4 | 3 | 3 | 4 | 4 | 4 | 4 | 4 | 4 | 4 | 4 | `s1r_l15.json` (`bg_l19_broken_seal.png` frame 1), Kareem line aligned to `inline_l15_kareem_ally`, Shard 4, `l15_01..04.png` (refreshed) |
| L16 | 4 | 4 | 3 | 4 | 3 | 4 | 4 | 4 | 4 | 4 | 4 | 4 | `s1r_l16.json`, `l16_clue_seal` `TEMP_VO`, Oath Stone 3 knocks + exact D07, `l16_01..04.png`, `l16_mobile_19_5_9.png` |

## Cross-Cutting Evidence & Untested Dimensions
- **Static audits (`0f927a3`):** `audit_s1r_pacing.py` `WARNINGS: 0`; `audit_vo_manifest.py` `manifest_entries=164 temp_vo=3 bad_files=0 beats_checked=33 missing_beats=0 literals_checked=14 missing_literals=0`; `MISSING_PROPS=0`; `UNGROUNDED_OR_SUNK_PROPS=0`; `COMICS_MISSING_PATHS=0`.
- **PC steady-state soak (`Intel(R) UHD Graphics 620`, `1280x720`, 180 frames, `glow=true`):** `L01 45.1 / L06 46.6 / L10 46.6 / L16 46.7 FPS`, `p95 23.17–24.23 ms`, `peak static 107.8 MB` (`~19x` below 2 GB cap). Not 60 FPS on this integrated iGPU. Dedicated-GPU test and human playthrough remain `UNKNOWN`.
- **Physical Android device / emulator:** `BLOCKED` (`adb devices` empty, `EMULATOR_EXISTS=False`, no release keystore). Separate debug APK built (`exports/android/jashu-tomb-of-the-eclipse-debug.apk`, `D08=[]`, `T034=[]`). `l01/l10/l16_mobile_19_5_9.png` are desktop-simulated `1170x540` captures only.
- **Audible PC & Android speaker audition (music/SFX/TEMP_VO/neural VO):** `UNKNOWN` (headless checks do not audition audio).
- **WebGL2 local browser smoke check (`exports/web`, `127.0.0.1:8767`):** `PASS` for load, 4/4 HTTP `200`, `dev-local` `#build-stamp`, zero console errors, offline Explorer Agreement, and unlocked Title Screen render (`656x938` viewport). Interactive full-level Web playthrough `UNKNOWN`.

## Remaining Defects & Notes for Every Score Below 4
*(All previously stale defects fixed in Iterations 6–11, `f34e965`, `cbdb931`, and `0f927a3` have been removed.)*
- **L01 (2=3, 3=3):** `l01_04_exit` pier hatch framing and gantry leg near pier edge. Plan: optional pier exit dressing pass.
- **L02 (2=3):** Remaining cosmetic museum story props optional; brass sill at `x=188.0`, cropped ancient ledge cap, and D08-safe reboot tests now verified (`3=4`).
- **L03 (2=3, 3=3, 6=3, 7=3):** Shared red barrel pallet; dark viaduct gantry X-braces; early `weight_shift` tag before L05 lesson; `W2_` dual-bypass gate. (`l03_clue_hint` VO resolved via `TEMP_VO`, `10=4`.)
- **L04 (2=3, 3=3, 6=3):** Shared ship gantry/barrel props; indoor exit dinghy placement; early `weight_shift` puzzle.
- **L05 (1=3, 2=3, 3=3, 4=3, 6=3, 7=3, 10=3):** Reuses `l2_museum_combat.ogg` and `W2/W3` wing templates; `BentStepLedge` lets players skip Weight Shift lesson.
- **L06 (2=3, 3=3, 4=3, 10=3):** L05-style pillar hall in exit zone; `boss_sand_warden.ogg` reused later on L10/L15; `provisional_story: true`.
- **L07 (1=3, 2=2, 3=3, 4=3, 5=3, 6=2, 7=3, 10=3):** Sparse 160 m camp breather (0 traps, 3 enemies); reuses `l3_viaduct_chase.ogg` for combat. (`khaled_tea_strip.png` and seamless sky/mid parallax shaders are already active.)
- **L08 (2=3, 4=3, 6=3, 10=3):** Reuses `l2_museum_combat.ogg`; `W2/W3` wing template; `provisional_story: true`. (Doorway-blocking `L08_PillarA` replaced with flanking brazier in Iter 11, refreshed `l08_01_establish.png`, `3=4`.)
- **L09 (1=3, 2=3, 3=3, 4=3, 6=3, 10=3):** Only 9 props (4 unique PNGs); reuses `l10_aswan_quarry.ogg` and `l3_viaduct_chase.ogg`. (D06 quarry turrets preserved and verified in `test_l10_pylon_d06`.)
- **L10:** D06 conflict **RESOLVED** (`f34e965` + `0f927a3`): `ArenaTurret_1` removed, grounded `ArenaPylon_1` (`prop_signal_relay.png`) added, `l10_power_lever` disables pylon via PC/touch and updates `BossGunshipRig` cadence/window without skipping phases or disarming red-missile parry. Note: `boss_sand_warden.ogg` stem is still shared (score reuse documented in `score_manifest.json`).
- **L11 (2=4, 4=3, 6=3, 10=3):** Zodiac boat sits on masonry edge; `W2/W3` template; shared music stem. (`tex_ship_steel_deck.png` applied & verified in `l11_01_establish.png`, `3=4`.)
- **L12 (4=3, 10=3):** `W2/W3` template; reuses `l6_crypt_explore.ogg` and `boss_duel_finale.ogg`. (Concrete yard + stray pillars removed + sunk enemies fixed, verified in `l12_03_encounter.png`.)
- **L13 (1=3, 2=2, 3=3, 4=3, 5=3, 6=3, 7=3, 10=3):** Zero puzzles; reuses `l3_viaduct_chase.ogg` combat stem. (Seamless twilight canyon mid strip active.)
- **L14 (2=3, 3=3, 4=3, 6=3):** Abrupt right pit edge; `W2/W3` template; reuses `l2_museum_combat.ogg`.
- **L15 (3=3, 4=3):** Reuses `l17_turquoise_tombs.ogg` / `boss_sand_warden.ogg`. (Opening shrine hall `bg_l19_broken_seal.png` verified on `l15_01_establish.png`; Kareem ally greeting aligned to `inline_l15_kareem_ally`, `10=4`.)
- **L16 (3=3, 5=3):** Flat `y=0.0` finale with 0 chains. (`l16_clue_seal` VO resolved via `TEMP_VO`; `boss_kareem_walk_strip.png` wired in Iter 6.)
