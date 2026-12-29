# Season 1 Level-by-Level Scorecard (`L01–L16`)

- **Date:** 2026-12-29 | **Milestone:** Iteration 10 (post-`a9a4743`) | **Engine:** Godot `4.7.2` `gl_compatibility`
- **Scale:** `0–5` strictly backed by inspected code, passing automated tests, and real OpenGL 3.3 screenshots (`AI_BRIDGE/VISUAL_REVIEW/aaa_matrix/`).
- **Hardware Rule:** Physical Android, speaker audio audition, and human playtesting are **UNKNOWN** (never scored as passed).

Columns: `1.Identity` `2.Story/Comp` `3.Grounding` `4.Route` `5.Traversal` `6.Combat` `7.Puzzle/SetPiece` `8.CP/Retry` `9.HUD/Cam` `10.Audio/Canon` `11.Perf/Load` `12.Test/Shots`

| Lvl | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | Primary Evidence |
| --- | :-: | :-: | :-: | :-: | :-: | :-: | :-: | :-: | :-: | :-: | :-: | :-: | --- |
| L01 | 4 | 3 | 3 | 4 | 4 | 4 | 4 | 4 | 4 | 4 | 4 | 4 | `s1r_l01_pier_nine.gd`, `test_l01_pilot` (91), `l01_01..04.png` |
| L02 | 4 | 3 | 3 | 4 | 4 | 4 | 4 | 4 | 4 | 4 | 4 | 4 | `s1r_l02_hall_of_erased_faces.gd`, `test_l02_reboot` (68), `l02_01..04.png` |
| L03 | 4 | 3 | 3 | 4 | 4 | 3 | 3 | 4 | 4 | 3 | 4 | 4 | `s1r_l03.json`, `l03_01..04.png` |
| L04 | 4 | 3 | 3 | 4 | 4 | 3 | 4 | 4 | 4 | 4 | 4 | 4 | `s1r_l04.json`, `l4_auction_combat.ogg`, `l04_01..04.png` |
| L05 | 3 | 3 | 3 | 3 | 4 | 3 | 3 | 4 | 4 | 3 | 4 | 4 | `s1r_l05.json`, `l05_01..04.png` |
| L06 | 4 | 3 | 3 | 3 | 4 | 4 | 4 | 4 | 4 | 3 | 4 | 4 | `s1r_l06.json`, `bg_l06_sand_warden_arena.png`, `test_combat_and_boss_regressions`, `l06_01..04.png` |
| L07 | 3 | 2 | 3 | 3 | 3 | 2 | 3 | 4 | 4 | 3 | 4 | 4 | `s1r_l07.json`, `l07_01..04.png` |
| L08 | 4 | 3 | 3 | 3 | 4 | 3 | 4 | 4 | 4 | 3 | 4 | 4 | `s1r_l08.json`, `bg_l08_red_pyramid_exterior.png`, `l08_01..04.png` |
| L09 | 3 | 3 | 3 | 3 | 4 | 3 | 4 | 4 | 4 | 3 | 4 | 4 | `s1r_l09.json`, D06 quarry turrets, `l09_01..04.png` |
| L10 | 4 | 3 | 3 | 3 | 4 | 4 | 3 | 4 | 4 | 3 | 4 | 4 | `s1r_l10.json`, `bg_l10_gunship_rig_arena.png`, `test_combat_and_boss_regressions`, `l10_01..04.png` |
| L11 | 4 | 4 | 3 | 3 | 4 | 3 | 4 | 4 | 4 | 3 | 4 | 4 | `s1r_l11.json` (steel barge deck), Mind Room 3-step, `l11_01..04.png` |
| L12 | 4 | 4 | 4 | 3 | 4 | 4 | 4 | 4 | 4 | 3 | 4 | 4 | `s1r_l12.json` (concrete yard, stray pillars removed), Rashid NL surrender, `l12_01..04.png` |
| L13 | 3 | 2 | 3 | 3 | 3 | 3 | 3 | 4 | 4 | 3 | 4 | 4 | `s1r_l13.json`, golden cup vision, `l13_01..04.png` |
| L14 | 4 | 3 | 3 | 3 | 4 | 3 | 4 | 4 | 4 | 4 | 4 | 4 | `s1r_l14.json`, crawler removed (husk only), `l14_01..04.png` |
| L15 | 4 | 4 | 3 | 3 | 4 | 4 | 4 | 4 | 4 | 3 | 4 | 4 | `s1r_l15.json` (`bg_l19_broken_seal` shrine from frame 1), Kareem ally, Shard 4, `l15_01..04.png` |
| L16 | 4 | 4 | 3 | 4 | 3 | 4 | 4 | 4 | 4 | 4 | 4 | 4 | `s1r_l16.json`, Oath Stone 3 knocks + exact D07, `l16_01..04.png` |

## Cross-Cutting Untested Dimensions
- **PC steady-state soak (`Intel(R) UHD Graphics 620`, `1280x720`, 180 frames, `glow=true`):** Measured `42.5–51.5 FPS` (`L01 42.5 / L06 48.0 / L10 51.5 / L16 50.2`, `peak static 109.2 MB`); fullscreen HDR glow + alpha overdraw ceiling on integrated iGPU. Human playthrough `UNKNOWN`.
- **Physical Android device / emulator:** `UNKNOWN` / `BLOCKED` (`adb devices` empty, no AVD/emulator binary, no keystore). Real `1170x540` (19.5:9) desktop-simulated touch HUD captures verified on L01, L10, L16.
- **Audible PC & Android speaker audition (music/SFX/TEMP_VO):** `UNKNOWN` (headless runs do not audition audio).
- **WebGL2 local browser smoke check (fresh D08-clean export):** `PASS` for load, canvas render (`1280x800`), `200 OK`, zero console errors; interactive gameplay after Explorer Agreement modal `UNKNOWN`.

## Specific Defects & Planned Fixes for Every Score Below 4
- **L01 (2=3, 3=3):** `l01_04_exit` van frame shows raw pier hatch and steel gantry leg near pier edge. Plan: dress pier exit framing and add textured crane pylon cap.
- **L02 (2=3, 3=3):** Marble-to-sandstone transition seam in Zone 4; `prop_ledge_platform_ancient` rail floats slightly above carved lintel. Plan: add brass transition sill and bespoke ledge cap art.
- **L03 (2=3, 3=3, 6=3, 7=3, 10=3):** `l03_clue_hint` VO missing; shared red barrel pallet; dark viaduct gantry X-braces; early `weight_shift` tag before L05 lesson; `W2_` dual-bypass gate. Plan: bespoke viaduct props, VO pass under `T-008`, align Weight Shift progression.
- **L04 (2=3, 3=3, 6=3):** Shared ship gantry/barrel props; indoor exit dinghy placement; early `weight_shift` puzzle. Plan: cradle dinghy on hull launch davits and vary prop dressing.
- **L05 (1=3, 2=3, 3=3, 4=3, 6=3, 7=3, 10=3):** Reuses `l2_museum_combat.ogg` and `W2/W3` wing templates; `BentStepLedge` lets players skip Weight Shift lesson; ancient ledge cap floats slightly. Plan: bespoke Bent Pyramid interior corridor plates, unique combat stem, non-skippable lesson geometry.
- **L06 (2=3, 3=3, 4=3, 10=3):** L05-style pillar hall in exit zone; ancient ledge cap gap; `boss_sand_warden.ogg` reused later on L10/L15; `provisional_story: true`. Plan: bespoke exit vestibule with claw marks decal reprise.
- **L07 (1=3, 2=2, 3=3, 4=3, 5=3, 6=2, 7=3, 10=3):** Sparse 155 m camp breather (0 traps, 0 gaps, 3 enemies); vertical backdrop seams on desert pan; `khaled_tea_strip.png` unwired; reuses `l3_viaduct_chase.ogg` for combat. Plan: wire `khaled_tea_strip.png`, seamless camp mid plate, optional Cold-Weld side puzzle.
- **L08 (2=3, 3=3, 4=3, 6=3, 10=3):** Reuses `l2_museum_combat.ogg`; `W2/W3` wing template; ancient ledge cap gap; `provisional_story: true`. Plan: unique Red Pyramid combat stem and interior rubble transition.
- **L09 (1=3, 2=3, 3=3, 4=3, 6=3, 10=3):** Only 9 props (4 unique PNGs); backdrop seam on right; reuses `l10_aswan_quarry.ogg` and `l3_viaduct_chase.ogg`. Plan: add quarry machinery props and seamless granite horizon.
- **L10 (2=3, 3=3, 4=3, 7=3, 10=3):** **Canon conflict (`D06` vs `test_s1_reboot_campaign.gd:244-248`)**: `ArenaTurret_1` + `l10_power_lever` kept pending creator decision. `collapsing_escape` retains `89.0` for `T-012` test compatibility alongside added `294.0/301.5/308.5`. Reuses `boss_sand_warden.ogg`. Plan: creator D06 ruling + dedicated gunship boss stem.
- **L11 (1=3, 2=3, 3=3, 4=3, 6=3, 10=3):** Nile barge masonry deck clash; zodiac boat dry on masonry; right cliff backdrop seam; `W2/W3` template. Plan: river dock davit prop and barge wood/steel floor texture override.
- **L12 (2=3, 3=3, 4=3, 10=3):** Quarry brick floor clashes with grey prison wall; stray temple column; `W2/W3` template; reuses `l6_crypt_explore.ogg` and `boss_duel_finale.ogg`. Plan: concrete prison floor override and unique prison stem.
- **L13 (1=3, 2=2, 3=3, 4=3, 5=3, 6=3, 7=3, 10=3):** Zero puzzles; canyon vertical backdrop seam; bright canyon spires clash with navy sky; reuses `l3_viaduct_chase.ogg` combat stem. Plan: dusk-graded Sinai cliff strip + subtle vision puzzle beat.
- **L14 (2=3, 3=3, 4=3, 6=3):** Mine cave vertical seam; abrupt right pit edge; `W2/W3` template; reuses `l2_museum_combat.ogg`. Plan: seamless turquoise mine wall and mine-timber pit lip.
- **L15 (2=3, 3=3, 4=3, 10=3):** Reuses L14 mine wall on opening zone and `l17_turquoise_tombs.ogg` / `boss_sand_warden.ogg`; `Kareem` ally line lacks VO manifest entry. Plan: distinct broken-seal vestibule art and VO entry under `T-008`.
- **L16 (3=3, 5=3):** Flat `y=0.0` finale with 0 chains; `l16_clue_seal` / Weight Shift story beat lacks VO manifest entry; ancient ledge cap gap; `boss_kareem_sheet.png` lacks dedicated `walk` row (intentionally mapped to `ally_idle`). Plan: bespoke Kareem walk animation (optional) and VO entry under `T-008`.
