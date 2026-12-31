# Automated Test Results

## Latest Verification — 2026-12-31 (`redesign-game-levels-and-ai.zip`, 36 Files)
- **Affected Suites:** **15/15 PASS (`0 FAIL`, all `EXIT=0`)**: `test_pop_chambers`, `test_pop_enemy_brain`, `test_s1_reboot_campaign` (`389`), `test_r1_r2_r3_r5_acceptance`, `test_challenger_lighting_regressions`, `test_l01_pilot` (`93`), `test_l02_reboot` (`69`), `test_l10_pylon_d06` (`37`), `test_batch_fixes` (`23`), `test_t022_real_puzzles` (`26`), `test_wallrun_gate_and_collapse` (`273`), `test_ledge_grip` (`37`), `test_traversal_and_touch_regressions` (`20`), `test_combat_and_boss_regressions` (`22`), `test_s1_production_assets` (`2531`).
- **Audits:** `audit_prop_spatial.py` `total_props=661 missing=0 grounding_gt12cm=0 rear_z_clamped=14 snipers=25 snipers_blocked=0 switch_puzzles=0 premature_wr=0` (10 proximity hits verified non-colliding `col=False` at `z=-1.15`); `audit_s1r_pacing.py` `WARNINGS: 0`.
- **Fresh OpenGL 3.3 Captures (`Intel(R) UHD Graphics 620`, `1280x720`, `lights<=4`):** L01 (`137` draws, `99.1 MB`), L02 (`145`, `109.8 MB`), L04 (`97`, `103.5 MB`), L05 (`91`, `116.9 MB`), L14 (`85`, `108.1 MB`), L16 (`106`, `103.7 MB`).
- **Protections:** `jashu_sheet.png` SHA-256 = `484FF2044F2FCE88DED1730FF223B2BDB1577FCC99AE50146B8FD25F6DACC7D3`; `T034_EXISTS=False`; `data/levels/s1_l02.json` untouched; `user_approved: false`; `PUBLIC_RELEASE_BLOCKED`.

## Previous Verification — 2026-12-30 (`new.zip` Floors, `batch 1..4.zip` Story Novels & Steel Catwalk Prop, post-`32cd810`)
- **Affected Suites:** **10/10 PASS (`0 FAIL`, all `EXIT=0`)**: `test_l01_pilot` (`93`), `test_l02_reboot` (`69`), `test_s1_reboot_campaign` (`389`), `test_wallrun_gate_and_collapse` (`198`), `test_s1_production_assets` (`1118`), `test_shared_gates_qa`, `test_props_vfx_and_jump`, `test_m3_step2`, `test_l12_fixes` (`20`), `test_l10_pylon_d06` (`37`).
- **Audits:** `audit_prop_spatial.py` `total_props=190 missing=0 grounding_gt12cm=0 rear_z_clamped=52 enemy_overlaps=0 snipers=25 snipers_blocked=0 switch_puzzles=0 premature_wr=0`; `audit_s1r_pacing.py` `WARNINGS: 0`; comic ref check `86/86` (`16.55 MB`).
- **Fresh OpenGL 3.3 Captures (`Intel(R) UHD Graphics 620`, `1280x720`, `lights<=4`):** L01 (`126` draws, `98.1 MB`), L03 (`109`), L04 (`92`), L07 (`86`), L11 (`97`), L12 (`82`), L15 (`94`), L16 (`94`, `110.4 MB`). Visually verified zero Gemini watermarks on all 6 floor/wall tiles and crisp riveted steel catwalk props across L01/L03/L04.
- **Protections:** `jashu_sheet.png` SHA-256 exact match; `T034_EXISTS=False`; `data/levels/s1_l02.json` untouched; `user_approved: false`; `PUBLIC_RELEASE_BLOCKED`.

## Previous Verification — 2026-12-30 (Reference-Led Visual, Wall-Run Gate & Creator Feedback Pass, post-`323e0c9`)
- **Engine:** Godot `4.7.2.stable.official.ed1daf0bf` | **Renderer:** `gl_compatibility`
- **Status:** **37/37 D08-safe suites PASS (`0 FAIL`, all `EXIT=0`)**. Includes new **`test_wallrun_gate_and_collapse`** (`198 checks, 0 failures`), updated **`test_l10_pylon_d06`** (`37 passed, 0 failed`), updated **`test_l01_pilot`** (`93 checks`), updated **`test_l02_reboot`** (`69 checks`), and **`test_s1_reboot_campaign`** (`389 checks`).
- **Static Audits:** `audit_prop_spatial.py` `total_props=190 missing=0 grounding_gt12cm=0 rear_z_clamped=52 enemy_overlaps=0 snipers=25 snipers_blocked=0 switch_puzzles=0 premature_wr=0` (`EXIT=0`); `audit_s1r_pacing.py` `WARNINGS: 0` (`EXIT=0`); `audit_vo_manifest.py` `manifest_entries=164 temp_vo=3 bad_files=0 beats_checked=33 missing_beats=0 literals_checked=14 missing_literals=0` (`EXIT=0`).
- **Protections:** `jashu_sheet.png` SHA-256 = `484FF2044F2FCE88DED1730FF223B2BDB1577FCC99AE50146B8FD25F6DACC7D3`; `T034_EXISTS=False`; `data/levels/s1_l02.json` untouched; `user_approved: false`; `PUBLIC_RELEASE_BLOCKED`.
- **Fresh OpenGL 3.3 GPU Captures (`Intel(R) UHD Graphics 620`, `1280x720`, `lights<=4`):** `l10_pylon_powered.png`, `l10_pylon_offline.png`, `L01-L05` (20 PNGs, `peak<=132.0MB`), `L10` (4 PNGs, `peak=102.0MB`), `L16` (4 PNGs, `peak=100.5MB`).
- **Note:** Prior Web/Windows/Android export smoke & UHD 620 soak metrics below remain from post-`0f927a3` (re-export recommended after creator uploads new floor/wall tile PNGs).

## Previous Verification — 2026-12-30 (Repository Finishing Pass, post-`0f927a3`)
- **Engine:** Godot `4.7.2.stable.official.ed1daf0bf` | **Renderer:** `gl_compatibility`
- **Status:** **Two consecutive full 36-suite D08-safe sweeps = `36/36 PASS`, `0 FAIL` (72 total runs, all `EXIT=0`)**. Includes **all 6 migrated legacy-coupled suites** (`cbdb931`) + new **`test_l10_pylon_d06`** (`36/36`, `f34e965`) + new **`test_vo_manifest_exact`** (`190/190`, `0f927a3`). Zero missing-VO warnings in `test_s1_reboot_campaign` (`389` checks).
- **Static Audits:** `audit_s1r_pacing.py` `WARNINGS: 0`; `audit_vo_manifest.py` `manifest_entries=164 temp_vo=3 bad_files=0 beats_checked=33 missing_beats=0 literals_checked=14 missing_literals=0`; `MISSING_PROPS=0`; `UNGROUNDED_OR_SUNK_PROPS=0`; `COMICS_MISSING_PATHS=0`; `jashu_sheet.png` SHA-256 exact match; T-034 absent.
- **Exports & Leak Audits:** Web (`exports/web/index.pck`) and Windows (`exports/windows/JashuTombOfTheEclipse.pck`) both `fmt=v4`, `158,898,288 B`, `entries=2087`, `D08=[]`, `T034=[]`, `TEMP_VO_COUNT=6`. Android debug APK (`exports/android/jashu-tomb-of-the-eclipse-debug.apk`): `183,722,092 B`, `zip_entries=2187`, `D08=[]`, `T034=[]`, `TEMP_VO_COUNT=6`. EXE alive 4s (`WIN_EXE_ALIVE_4S=True`).
- **WebGL2 Live Browser Smoke (`http://127.0.0.1:8767/index.html`):** Host-verified 4/4 HTTP `200`, `#build-stamp`=`dev-local`, zero JS/WebGL2 console errors, offline Explorer Agreement, Title Screen rendered cleanly (`656x938`).
- **GPU Soak (`tests/_bench_fps_soak.tscn`, `1280x720`, 180 frames, `Intel(R) UHD Graphics 620`, `glow=true`):** `L01 45.1 FPS (p95 24.23ms, peak 88.7MB)`, `L06 46.6 FPS (p95 23.76ms, peak 107.8MB)`, `L10 46.6 FPS (p95 23.37ms, peak 107.8MB)`, `L16 46.7 FPS (p95 23.17ms, peak 107.8MB)`.
- **Captures:** **70 real OpenGL 3.3 PNGs** indexed in [`AI_BRIDGE/VISUAL_REVIEW/AAA_CAPTURE_INDEX.md`](VISUAL_REVIEW/AAA_CAPTURE_INDEX.md).
- **Android Hardware:** `BLOCKED` (`adb devices` empty, `EMULATOR_EXISTS=False`, no release keystore).

| Suite (Sweep 1 & Sweep 2) | Checks / Result | Exit (SW1 / SW2) |
| --- | --- | --- |
| `test_aaa_pass1` | PASS (`run_hip_spread=0.68 px`) | 0 / 0 |
| `test_aaa_pass2` *(migrated)* | PASS | 0 / 0 |
| `test_batch_fixes` | `23 passed, 0 failed` | 0 / 0 |
| `test_batch1_stability` | `49 checks` | 0 / 0 |
| `test_batch2_difficulty` | `49 checks` | 0 / 0 |
| `test_combat_and_boss_regressions` | `22 checks` | 0 / 0 |
| `test_dialogue_and_audio` | `98 VO / 32 SFX / 12 UNITS / 20 LEVELS` | 0 / 0 |
| `test_eclipse_menu` | PASS | 0 / 0 |
| `test_jashu_scale_consistency` | `67 checks` | 0 / 0 |
| `test_l01_pilot` | `91 checks` | 0 / 0 |
| `test_l01_to_l02_progression` | `75 checks` | 0 / 0 |
| `test_l02_reboot` | `68 checks` | 0 / 0 |
| `test_l10_pylon_d06` *(new)* | `36 passed, 0 failed` | 0 / 0 |
| `test_l12_fixes` | `20 checks` | 0 / 0 |
| `test_ledge_grip` | `37 checks` | 0 / 0 |
| `test_level_geometry_audit` *(migrated)* | PASS | 0 / 0 |
| `test_live_level_editor` | PASS (`CATALOG=66`) | 0 / 0 |
| `test_m2_step2` *(migrated)* | PASS | 0 / 0 |
| `test_m2_step4` *(migrated)* | PASS *(legacy L04 clay warning)* | 0 / 0 |
| `test_new_enemies` | `8/8` | 0 / 0 |
| `test_passability_l1_l20` *(migrated)* | PASS | 0 / 0 |
| `test_polish_fixes` | `44 checks` | 0 / 0 |
| `test_pop_traps_and_quit_scare` | PASS | 0 / 0 |
| `test_props_vfx_and_jump` *(migrated)* | PASS | 0 / 0 |
| `test_s1_audio_pack` | `89 checks` | 0 / 0 |
| `test_s1_production_assets` | `1118 checks` | 0 / 0 |
| `test_s1_reboot_campaign` | `389 checks` *(0 VO warnings)* | 0 / 0 |
| `test_shared_gates_qa` | `533 checks` | 0 / 0 |
| `test_shared_v2_systems` | `43 checks` | 0 / 0 |
| `test_t022_real_puzzles` | `26 checks` | 0 / 0 |
| `test_t047_online_and_android` | `56 checks` | 0 / 0 |
| `test_t048_compliance_and_sync` | `55 checks` | 0 / 0 |
| `test_touch_hud_editor` | `18 checks` | 0 / 0 |
| `test_transition_chapter_labels` | `128 checks` | 0 / 0 |
| `test_traversal_and_touch_regressions` | `20 checks` | 0 / 0 |
| `test_vo_manifest_exact` *(new)* | `190 passed, 0 failed` | 0 / 0 |

---

## Previous Verification — 2026-12-29 (Iterations 1–7, post-`cd4602b`)
- **Engine:** Godot `4.7.2.stable.official.ed1daf0bf` | **Renderer:** `gl_compatibility`
- **Status:** Two consecutive headless sweeps (Sweep E & Sweep F) = **11/11 suites PASS, 2,032+ checks per sweep, 0 failures** (+ **17 other D08-safe suites PASS** in Iteration 6 = **28/28 total**).
- **PCK Export Leak Check (Iteration 8):** `exports/web/index.pck` (`entries=2081`, `D08=[]`, `T034=[]`, exit `0`); `exports/windows/JashuTombOfTheEclipse.pck` (`entries=2081`, `D08=[]`, `T034=[]`, exit `0`); `JashuTombOfTheEclipse.exe` alive 4s boot-smoke PASS; `audit_s1r_pacing.py` `WARNINGS: 0`; `SUNK_ENEMY_ISSUES=0`.
- **Sweeps G & H (post-`s1r_l12.json` fix):** `test_l12_fixes` (`20` checks, exit `0`) + `test_s1_reboot_campaign` (`386` checks, exit `0`) twice consecutively.
- **WebGL2 Live Browser Check (`http://127.0.0.1:8766/index.html`):** `#build-stamp` showed `dev-local`, offline Explorer Agreement accepted (optional leaderboard unchecked), unlocked Title Screen rendered cleanly (`1015x938`, `0` console errors, `0` failed requests).
- **GPU Soak (`tests/_bench_fps_soak.tscn`, `1280x720`, 180 continuous frames, `Intel(R) UHD Graphics 620`, `high`, `glow=true`):**
  - Before (`cd4602b`): `L01 43.9`, `L06 45.7`, `L10 45.6`, `L16 46.5 FPS` (`peak 106.8 MB`)
  - After (Iteration 7 `depth_draw_opaque` sky shader + cached camera/uniform gating): `L01 42.5` (`shd=false, vram=232.8 MB`), `L06 48.0` (`+5.0%, shd=true`), `L10 51.5` (`+12.9%, shd=true`), `L16 50.2 FPS` (`+8.0%, shd=true`, `peak 109.2 MB`). Root cause of `<60 FPS`: fullscreen HDR `glow=true` + ACES + Adjustment + alpha overdraw on integrated UHD 620.
- **GPU Captures:** **67 real OpenGL 3.3 PNGs** indexed in [`AI_BRIDGE/VISUAL_REVIEW/AAA_CAPTURE_INDEX.md`](VISUAL_REVIEW/AAA_CAPTURE_INDEX.md) including real `1170x540` 19.5:9 mobile frames on L01, L10, L16.
- **Note:** `adb.exe` exists off PATH; **zero devices, zero AVDs/emulator binary, zero keystore** (physical Android QA `BLOCKED`).
- **Skipped (D08 Risk, 6 suites):** `test_props_vfx_and_jump`, `test_passability_l1_l20`, `test_level_geometry_audit`, `test_aaa_pass2`, `test_m2_step2`, `test_m2_step4` (all load legacy `s1_l02_cairo_museum.tscn`).

| Suite | Checks | Exit | Result |
| --- | ---: | ---: | --- |
| `tests/test_transition_chapter_labels.tscn` | 128 | 0 | PASS (Sweep E & F) |
| `tests/test_ledge_grip.tscn` | 37 | 0 | PASS (Sweep E & F) |
| `tests/test_traversal_and_touch_regressions.tscn` | 20 | 0 | PASS (Sweep E & F) |
| `tests/test_combat_and_boss_regressions.tscn` | 22 | 0 | PASS (Sweep E & F) |
| `tests/test_l01_pilot.tscn` | 91 | 0 | PASS (Sweep E & F) |
| `tests/test_l02_reboot.tscn` | 68 | 0 | PASS (Sweep E & F) |
| `tests/test_l01_to_l02_progression.tscn` | 75 | 0 | PASS (Sweep E & F) |
| `tests/test_s1_reboot_campaign.tscn` | 386 | 0 | PASS (Sweep E & F; 2 missing VO warnings) |
| `tests/test_eclipse_menu.tscn` | — | 0 | PASS (Sweep E & F) |
| `tests/test_s1_audio_pack.tscn` | 89 | 0 | PASS (Sweep E & F) |
| `tests/test_s1_production_assets.tscn` | 1116 | 0 | PASS (Sweep E & F) |
| `tests/test_shared_gates_qa.tscn` | 533 | 0 | PASS (41/41 gates, Iteration 6) |

---

## Historical Test Logs (Pre-2026-12-29; T-034 rows below superseded)

**Engine:** Godot `4.7.2.stable.official.ed1daf0bf` | **Renderer:** `--rendering-method gl_compatibility` (headless unless noted)
**Recorded:** 2026-12-25 (T-033 Comic-to-Game Visual Parity run)

**Latest T-033 verification (`gl_compatibility` headless, ALL exit `0`):**
- `tests/test_s1_production_assets.tscn`: **1119 checks**, exit `0` (updated L09 assertion to `bg_l10_aswan_quarry.png`).
- `tests/test_s1_audio_pack.tscn`: **290 checks**, exit `0`.
- `tests/test_dialogue_and_audio.tscn`: **PASS** (`98 VO / 32 SFX / 12 UNITS / 20 LEVELS`), exit `0`.
- `tests/test_l01_pilot.tscn`: **75 checks**, exit `0`.
- `tests/test_l02_reboot.tscn`: **66 checks**, exit `0`.
- `tests/test_l01_to_l02_progression.tscn`: **75 checks**, exit `0`.
- `tests/test_t022_real_puzzles.tscn`: **26 checks**, exit `0`.
- `tests/test_aaa_pass1.tscn`: **PASS** (`run_hip_spread=0.68 px`), exit `0`.
- `tests/test_s1_reboot_campaign.tscn`: **356 checks**, exit `0`.
- `tools/audit_s1r_pacing.py`: **WARNINGS: 0**.
- T-033 GPU captures (`AI_BRIDGE/VISUAL_REVIEW/`): `t033_before_after_highlights.png`, `t033_paired_act1_L01_L04.png`, `t033_paired_act2_L05_L08.png`, `t033_paired_act3_L09_L12.png`, `t033_paired_act4_L13_L16.png`.
- Note: Headless runs do not verify speaker audibility on PC/Android. `user_approved` remains `false`.

| Test Suite | Checks | Exit | Result | Notes |
| --- | --- | --- | --- | --- |
| `tests/test_polish_fixes.tscn` | 39 | 0 | PASS | Crate tutorial, exact drop transform, unsafe drop block, no teleport, AABB crane dmg + i-frames, Crate 09 41% height, target lock/LOS, Android target buttons |
| `tests/test_s1_production_assets.tscn` | 1119 | 0 | PASS | Unified `voice_manifest.json` v2 (`162` entries, `163` clean `unified/*.ogg`), multi-speaker `L02` `vo_lines` turns, unique `L01` extraction VO, full orchestral `score_manifest.json` v2 (0 clipped samples!), `191` story-authentic props (`L03–L16`), 4 distinct shard sprites (`prop_shard_1..4.png`), L03 exit lock + combat music switch, L12/L16 surrender & talk sync |
| `tests/test_l01_pilot.tscn` | 75 | 0 | PASS | Full 7-zone L01 + **`B-004`/`T-021` retryable van trigger regression** (early >6 m reject, duplicate reject unlatched, 6 m delivery while overlapping completes once & persists reboot L02) |
| `tests/test_t022_real_puzzles.tscn` | 26 | 0 | PASS | Zero one-press puzzle auto-solve; `L05` Weight Shift gate + physical slab drop & bridge lift + reload persistence + coin non-duplication; `L08` reversed Spell 30B reject/reset; `L15` Tariq keycard gate + glyph lock |
| `tests/test_s1_reboot_campaign.tscn` | 369 | 0 | PASS | Updated to play every puzzle step-by-step via `GlyphPuzzleOverlay` (zero bypass); deep `FloorSkirt`, `>=2` chests/caches, `L05/L08/L15` gates, `L10` grounded `QuarryFlankWall` supports |
| `tests/test_l01_to_l02_progression.tscn` | 75 | 0 | PASS | L01 -> TransitionManager -> L02 comic -> Title Continue -> L02, **3 repeated L01<->L02 transition cycles**, all 16 `REBOOT_LEVEL_SCENES` exist, Chapter Select card 3 launches `s1r_l03`, locked card 4 disabled with zero connections, legacy `LEVEL_SCENES[2]` intact. **Zero lambda errors** |
| `tests/test_l02_reboot.tscn` | 66 | 0 | PASS | L02 zones, Stone Recall, puzzle, Keeper Flame, 1 isolated knock (`D02`), zero mummies, `NextLevelBtn` -> L03 |
| `tests/test_ledge_grip.tscn` | 37 | 0 | PASS | ClimbableLedge grab, shimmy, mantle, drop, chain transfers |
| `tests/test_s1_audio_pack.tscn` | 236 | 0 | PASS | All 64 `AUDIO_MANIFEST.json` OGGs exist and load, 5 buses (+ Master HardLimiter & Ambience 110 Hz HighPass), no-restart ambience crossfade, `stop_all_ambience(false)` retry preserve vs teardown clear, `stop_all_sfx_3d()`, VO ducking (`-8 dB`), 3D SFX pool, `D02` Oath Stone L16-only guard, unique L03–L16 ambience map (audible driver check skipped in headless) |
| `tests/test_s1_reboot_campaign.tscn` | 331 | 0 | PASS | L02->L03 + ALL L03–L16 load, comics, exact `?` questions, Mummy Lock, 4-light cap, pit recovery, >=2 checkpoints, >=2 walls, zero capsule NPCs, L10 power lever + collapsing crane escape, L11 3-step Mind Room Lie Breaker (`D05`) + `EchoSealGate`, L12 real lever -> animated worker capture + non-lethal Rashid + Tariq warning, L15 Kareem follow/attack/no-block/no-friendly-dmg, L16 non-lethal Kareem + OathGate + 3-knock echo (`D02`) + 5-part Tariq betrayal + `CaveSealBlock` + 6-panel rescue ending (`D07`) |
| `tests/test_m4_l15.tscn` | — | 0 | PASS | Legacy L15 updated to assert Rashid surrenders alive (`is_surrendered && !is_dead`) |
| `tests/test_m4_l20.tscn` | — | 0 | PASS | Legacy L20 Oath Stone duel & spoiler-free debrief verified |
| `tests/test_shared_v2_systems.tscn` | 43 | 0 | PASS | Save v1->v2 migration, upgrades, coin anti-duplication, Keeper Flame (run before Part B commit) |
| `tests/test_eclipse_menu.tscn` | — | 0 | PASS | Parallax menu layers, zero `hint_screen_texture` (run before Part B commit) |
| `tests/test_aaa_pass1.tscn` | — | 0 | PASS | Menu/ChapterSelect **16 Reboot Season I cards**, `REBOOT_LEVEL_SCENES` L01/L02/L03/L16 paths, legacy `LEVEL_SCENES[2]` intact, `run_hip_spread=0.68 px` |
| `tests/test_m2_step2.tscn` | — | 0 | PASS | Fixed `Jashu.request_shoot()` missing `_update_aim_direction()`. Measured `68 -> 48 -> 28 -> 8 -> 0` (4 body hits, `pistol_damage_body=20`, zero balance retuning) |

## GPU Runtime Screenshot Captures (`1280x720`, `gl_compatibility`)
Saved into `AI_BRIDGE/VISUAL_REVIEW/`:
- `fonts_title_screen.png`
- `fonts_l03_trench.png`
- `fonts_l04_shard1.png`
- `fonts_l08_shard2.png`
- `fonts_l14_shard3.png`
- `fonts_l15_shard4.png`
- `prop_audit_l03_trench.png`
- `prop_audit_l04_steam.png`
- `prop_audit_l04_shard1.png`
- `prop_audit_l08_shard2.png`
- `prop_audit_l14_shard3.png`
- `prop_audit_l15_shard4.png`
- `act1_l01_pier_nine.png`
- `act1_l02_museum.png`
- `act1_l03_switchyard_trench.png`
- `act1_l03_manifest_platform.png`
- `act1_l04_ballast_deck.png`
- `act1_l04_nesu_vault.png`
- `mummy_qa_l14_husk.png`
- `mummy_qa_l15_crawler.png`
- `mummy_qa_l15_khopesh.png`
- `mummy_qa_l16_cave_mummies.png`
- `prod2_l05_glyph_overlay.png`
- `prod2_l05_ws_puzzle.png`
- `prod2_l08_reversed_puzzle.png`
- `prod2_l10_wall_grounded.png`
- `prod2_l15_shrine_lock.png`
- `prod_l06_sand_warden.png`
- `prod_l10_gunship_arena.png`
- `prod_l12_rashid_capture.png`
- `prod_l16_kareem_standdown.png`
- `l03_viaduct_parity.png`
- `l10_gunship_arena.png`
- `l10_collapsing_escape.png`
- `l11_mind_room_reveal.png`
- `l16_oath_stone_sealed.png`
- `canon_l12_rashid_captured.png`
- `canon_l15_kareem_ally.png`
- `canon_l16_kareem_surrender.png`
- `camp_l01_drop_pad.png`
- `camp_l03_viaduct.png`
- `camp_l06_warden.png`
- `camp_l10_gunship.png`
- `camp_l14_husk.png`
- `camp_l16_oath.png`
- `polish_l01_carry_crate09.png`
- `polish_l01_gun_lock.png`
- `polish_l02_gallery_nospirit.png`
- `polish_l02_keeper_nospirit.png`


## T-034 Audio Pack Removal & Batch 1 Stability — Post-Change Verification

**Engine:** Godot `4.7.2.stable.official.ed1daf0bf` | **Renderer:** `--rendering-method gl_compatibility` (headless)
**Baseline:** `d6f3fa7` + local uncommitted Batch 1 & climbing fixes (`data/levels/s1_l02.json` untouched, `user_approved: false`).

The older audio-pack PASS rows above describe the **pre-removal** implementation only. Current status below:

| Test / check | Checks / Details | Exit | Errors | Status |
|---|---|---|---|---|
| `tests/test_batch1_stability.tscn` | 49 checks (fresh spawn ignores stale cp, idempotent kills, gate persistence, CP A -> CP B, i-frames, 3-life Game Over, Restart Level, L02 stale cp & dup kill, L03 gate revisit + Oath guard, L16 3 knocks, New Game) | 0 | 0 | **PASS** |
| `tests/test_s1_audio_pack.tscn` | 89 checks (generated `assets/audio/generated_s1/` absent; no `s1_*` mappings; core SFX/music/VO load; L16 Oath Stone knock alias intact) | 0 | 0 | **PASS** |
| `tests/test_dialogue_and_audio.tscn` | 98 VO / 32 SFX / 12 UNITS / 20 LEVELS | 0 | 0 | **PASS** |
| `tests/test_s1_production_assets.tscn` | 1119 checks | 0 | 0 | **PASS** |
| `tests/test_l01_pilot.tscn` | 75 checks | 0 | 0 | **PASS** |
| `tests/test_l02_reboot.tscn` | 68 checks (updated reload check: fresh load clears cp to X=3.0; mid-run Keeper Flame respawn returns to X=115.1) | 0 | 0 | **PASS** |
| `tests/test_l01_to_l02_progression.tscn` | 75 checks | 0 | 0 | **PASS** |
| `tests/test_t022_real_puzzles.tscn` | 26 checks | 0 | 0 | **PASS** |
| `tests/test_aaa_pass1.tscn` | `run_hip_spread=0.68 px` | 0 | 0 | **PASS** |
| `tests/test_s1_reboot_campaign.tscn` | 356 checks across L02-L16 | 0 | 0 | **PASS** |
| `tests/test_ledge_grip.tscn` | 37 checks | 0 | 0 | **PASS** |
| GPU UI review (`1280x720`, `gl_compatibility`) | `batch1_hud_lives.png`, `batch1_death_respawn.png`, `batch1_game_over.png` (zero overlap verified visually) | 0 | 0 | **CAPTURED** |
| PC audio audition | Headless runs cannot verify speaker audibility | — | — | **NOT RUN** |
| Android audio audition | Device build/audition not executed in Batch 1 | — | — | **NOT RUN** |

Minor visual observation from Batch 1 (`AimReticle` overlapping `DeathScreen` button corner) is now **FIXED** in Batch 2 (`batch2_death_no_reticle.png`).

## Batch 2 Difficulty System, Reticle Fix & Trap Audio Gating

**Engine:** Godot `4.7.2.stable.official.ed1daf0bf` | **Renderer:** `--rendering-method gl_compatibility` (headless)
**Baseline:** `d6f3fa7` + local uncommitted Batch 1, climbing, and Batch 2 changes (`data/levels/s1_l02.json` untouched, `user_approved: false`).

| Test / check | Checks / Details | Exit | Errors | Status |
|---|---|---|---|---|
| `tests/test_batch2_difficulty.tscn` | 49 checks (EASY/MEDIUM/HARD multipliers, default Medium, Cancel preserves save, Smuggler/Rifle/Rashid/LootChest scaling, zero compounding, save/load, PauseMenu/SettingsMenu display, death/respawn/restart/L02 persistence, AimReticle suppression on DeathScreen, trap proximity + dialogue/comic gating) | 0 | 0 | **PASS** |
| `tests/test_batch1_stability.tscn` | 49 checks | 0 | 0 | **PASS** |
| `tests/test_s1_audio_pack.tscn` | 89 checks | 0 | 0 | **PASS** |
| `tests/test_dialogue_and_audio.tscn` | 98 VO / 32 SFX / 12 UNITS / 20 LEVELS | 0 | 0 | **PASS** |
| `tests/test_s1_production_assets.tscn` | 1119 checks | 0 | 0 | **PASS** |
| `tests/test_l01_pilot.tscn` | 75 checks | 0 | 0 | **PASS** |
| `tests/test_l02_reboot.tscn` | 68 checks | 0 | 0 | **PASS** |
| `tests/test_l01_to_l02_progression.tscn` | 75 checks | 0 | 0 | **PASS** |
| `tests/test_t022_real_puzzles.tscn` | 26 checks | 0 | 0 | **PASS** |
| `tests/test_aaa_pass1.tscn` | `run_hip_spread=0.68 px` | 0 | 0 | **PASS** |
| `tests/test_s1_reboot_campaign.tscn` | 356 checks across L02-L16 | 0 | 0 | **PASS** |
| `tests/test_ledge_grip.tscn` | 37 checks | 0 | 0 | **PASS** |
| `tests/test_eclipse_menu.tscn` | Sanctuary menu layers & settings | 0 | 0 | **PASS** |
| `tests/test_step2a.tscn` | SettingsMenu & PauseMenu lifecycle | 0 | 0 | **PASS** |
| GPU UI captures (`1280x720`, `gl_compatibility`) | `batch2_difficulty_select.png`, `batch2_death_no_reticle.png`, `batch2_pause_menu.png`, `batch2_settings_menu.png`, `batch2_diff_easy.png`, `batch2_diff_medium.png`, `batch2_diff_hard.png` | 0 | 0 | **CAPTURED** |
| PC & Android live audio audition | Headless runs cannot verify speaker audibility or device layout | — | — | **NOT RUN** |

## Consolidated L12 Combat, Visual Parity & Full Campaign Run (15/15 Suites)

See [FINAL_CONSOLIDATED_REVIEW.md](FINAL_CONSOLIDATED_REVIEW.md) for the complete review package, contact sheet (`VISUAL_REVIEW/final_contact_sheet_L01_L16.png`), and before/after sheet (`VISUAL_REVIEW/final_before_after_fixes.png`).

- `tests/test_l12_fixes.tscn`: **20 checks**, exit `0`, errors `0` (10.0s).
- All 14 prior suites re-run post-fix: **ALL exit `0`, errors `0`, zero timeouts**.
- PC/Android live audio audition and physical mobile layout: **NOT RUN**.


## Final L01–L16 Traversal & Trap/Interior Fix Pass Verification

**Engine:** Godot `4.7.2.stable.official.ed1daf0bf` | **Renderer:** `--rendering-method gl_compatibility` (headless)
**Baseline pushed:** `7dc394c` (+ local traversal/interior/trap fixes; D08 untouched; `user_approved: false`).

| Test Suite | Checks / Details | Exit | Errors | Status |
|---|---|---|---|---|
| `tests/test_pop_traps_and_quit_scare.tscn` | Pop traps & menu scare | 0 | 0 | **PASS** |
| `tests/test_shared_v2_systems.tscn` | 43 checks | 0 | 0 | **PASS** |
| `tests/test_s1_production_assets.tscn` | 1122 checks | 0 | 0 | **PASS** |
| `tests/test_l01_pilot.tscn` | 75 checks | 0 | 0 | **PASS** |
| `tests/test_l02_reboot.tscn` | 68 checks | 0 | 0 | **PASS** |
| `tests/test_s1_reboot_campaign.tscn` | 356 checks across L02–L16 | 0 | 0 | **PASS** |
| `tests/test_batch1_stability.tscn` | 49 checks | 0 | 0 | **PASS** |
| `tests/test_batch2_difficulty.tscn` | 49 checks | 0 | 0 | **PASS** |
| `tests/test_l12_fixes.tscn` | 20 checks (fixed `sh2` bounds loop; re-run below) | 0 | 0* | **RE-VERIFY** |


## Creator Assets & P0 Jashu Scale Consistency Verification

| Test Suite | Checks / Details | Exit | Errors | Status |
|---|---|---|---|---|
| `tests/test_jashu_scale_consistency.tscn` | 67 checks (locked atlas, all 24 states, camera Z=11.5, wall-run intact, 12 assets, roar/walk strips) | 0 | 0 | **PASS** |
| `tests/test_ledge_grip.tscn` | 37 checks | 0 | 0 | **PASS** |
| `tests/test_l02_reboot.tscn` | 68 checks | 0 | 0 | **PASS** |
| `tests/test_s1_production_assets.tscn` | 1131 checks | 0 | 0 | **PASS** |
| `tests/test_s1_reboot_campaign.tscn` | 356 checks | 0 | 0 | **PASS** |
| `tests/test_l12_fixes.tscn` | 20 checks | 0 | 0 | **PASS** |
| `tests/test_batch1_stability.tscn` | 49 checks | 0 | 0 | **PASS** |
| `tests/test_batch2_difficulty.tscn` | 49 checks | 0 | 0 | **PASS** |
| `tests/test_aaa_pass1.tscn` | Re-verified after breathing tick phase fix | 0* | 0* | **RE-VERIFYING** |


## Updated `MG-01..MG-05` Asset Re-Verification (2026-12-26)

| Test Suite | Checks / Details | Exit | Errors | Status |
|---|---|---|---|---|
| `tests/test_l01_pilot.tscn` | 75 checks | 0 | 0 | **PASS** |
| `tests/test_l12_fixes.tscn` | 20 checks | 0 | 0 | **PASS** |
| `tests/test_pop_traps_and_quit_scare.tscn` | Pop traps & menu scare | 0 | 0 | **PASS** |
| `tests/test_s1_reboot_campaign.tscn` | 356 checks across L02–L16 | 0 | 0 | **PASS** |
| `tests/test_s1_production_assets.tscn` | 1131 checks | 0 | 0 | **PASS** |
| Proof sheet (`1280x720`, `gl_compatibility`) | `VISUAL_REVIEW/new_5_mg_proof_sheet.png` (5 live captures) | 0 | 0 | **CAPTURED** |


## T-043 Campaign-Wide Visual Parity & UI Migration Sweep (2026-12-27)

Engine: Godot `4.7.2.stable.official.ed1daf0bf` | Renderer: `gl_compatibility` (Intel UHD Graphics 620 for GPU captures)

| Check / Suite | Details | Exit | Status |
|---|---|---|---|
| `tools/audit_s1r_pacing.py` | L03–L16 pacing, prop counts, checkpoint safety | 0 | **PASS (`WARNINGS: 0`)** |
| `tests/test_batch1_stability.tscn` | 49 checks | 0 | **PASS** |
| `tests/test_batch2_difficulty.tscn` | 49 checks (re-run after Pause/Settings compact edit) | 0 | **PASS** |
| `tests/test_touch_hud_editor.tscn` | 18 checks (re-run after Pause/Settings compact edit) | 0 | **PASS** |
| `tests/test_eclipse_menu.tscn` | Sanctuary menu checks (re-run after Settings edit) | 0 | **PASS** |
| `tests/test_l01_pilot.tscn` | 74 checks | 0 | **PASS** |
| `tests/test_l02_reboot.tscn` | 68 checks | 0 | **PASS** |
| `tests/test_l01_to_l02_progression.tscn` | 75 checks | 0 | **PASS** |
| `tests/test_l12_fixes.tscn` | 20 checks | 0 | **PASS** |
| `tests/test_t022_real_puzzles.tscn` | 26 checks | 0 | **PASS** |
| `tests/test_s1_reboot_campaign.tscn` | 356 checks across L02–L16 | 0 | **PASS** |
| `tests/test_s1_production_assets.tscn` | 1131 checks | 0 | **PASS** |
| `tests/test_s1_audio_pack.tscn` | 89 checks (`T-034` removal preserved) | 0 | **PASS** |
| `tests/test_jashu_scale_consistency.tscn` | 67 checks (locked `jashu_sheet.png` intact) | 0 | **PASS** |
| `tests/test_ledge_grip.tscn` | 37 checks | 0 | **PASS** |
| `tests/test_polish_fixes.tscn` | 43 checks | 0 | **PASS** |
| `tests/test_shared_v2_systems.tscn` | 43 checks | 0 | **PASS** |
| Live GPU capture (`gl_compatibility`) | 64 frames L01–L16 (`t043_act1..act4.png`) + 12 UI tiles (`t043_ui_responsive.png`) | 0 | **CAPTURED** |
| `T-014` PC/Android device playthrough | Not yet executed on physical Android / manual full run | — | **OPEN** |
| `T-016` listening audition | Structural map in `SCORE_DECISION_TABLE.md`; listening pending | — | **OPEN** |


## T-045 Batch Fixes Verification (2026-12-27)

Engine: Godot `4.7.2.stable.official.ed1daf0bf` | Renderer: `gl_compatibility` | Save difficulty: `medium` (restored after `test_batch2_difficulty`)

| Suite | Checks / Notes | Exit | Status |
|---|---|---|---|
| `tests/test_batch_fixes.tscn` | 15 checks (grounded lever/statue, L03 Nour, L04 1 boat + Kareem flee, L05 fall sweep, 0 HUD overlaps, VO hold) | 0 | **PASS** |
| `tests/test_l01_pilot.tscn` | 91 checks | 0 | **PASS** |
| `tests/test_l02_reboot.tscn` | 68 checks | 0 | **PASS** |
| `tests/test_shared_gates_qa.tscn` | 507 checks (`39` gates, `0` fails) | 0 | **PASS** |
| `tests/test_shared_v2_systems.tscn` | 43 checks | 0 | **PASS** |
| `tests/test_ledge_grip.tscn` | 37 checks | 0 | **PASS** |
| `tests/test_s1_reboot_campaign.tscn` | 371 checks across L02–L16 | 0 | **PASS** |
| `tests/test_s1_production_assets.tscn` | 1107 checks | 0 | **PASS** |
| `tests/test_batch1_stability.tscn` | 49 checks | 0 | **PASS** |
| `tests/test_batch2_difficulty.tscn` | 49 checks | 0 | **PASS** |
| `tests/test_aaa_pass1.tscn` | PASS (`run_hip_spread=0.68 px`) | 0 | **PASS** |
| `tests/test_aaa_pass2.tscn` | PASS (on `medium` difficulty) | 0 | **PASS** |
| `tests/test_m2_step4.tscn` | PASS (on `medium` difficulty) | 0 | **PASS** |
| `tests/test_m3_step1.tscn` | Legacy pre-difficulty assertion (`max_hp >= 500`, Medium `BossSandWarden` = `396`) | 1 | **FAIL (LEGACY)** |
| Live GPU proof (`1280x720`) | `AI_BRIDGE/VISUAL_REVIEW/props_ground_hud_proof.png` (8 tiles, `L04_BOAT_COUNT=1`) | 0 | **CAPTURED** |


## T-046 Verification (2026-12-27)

Engine: Godot `4.7.2.stable.official.ed1daf0bf` | Renderer: `gl_compatibility` | Preset: `high` (proof), `medium` (save)

| Suite / Check | Details | Exit | Status |
|---|---|---|---|
| Prop Grounding Audit | `TOTAL_UNGROUNDED_PROPS=0` across `s1r_l03..l16.json` | 0 | **PASS** |
| `tests/test_batch_fixes.tscn` | 23 checks (tent, statue, L03 Nour, L05 cp_1, L11 perch, L15 allies, L16 Tariq, HUD reload, no TGT) | 0 | **PASS** |
| `tests/test_polish_fixes.tscn` | 44 checks | 0 | **PASS** |
| `tests/test_touch_hud_editor.tscn` | 18 checks (10 controls incl. `btn_reload`) | 0 | **PASS** |
| `tests/test_s1_reboot_campaign.tscn` | 387 checks across L02–L16 (boss end-arena bounds verified) | 0 | **PASS** |
| `tests/test_l12_fixes.tscn` | 20 checks | 0 | **PASS** |
| `tests/test_s1_production_assets.tscn` | 1116 checks | 0 | **PASS** |
| `tests/test_l01_pilot.tscn` | 91 checks (ACES `tonemap_white=6.0` verified) | 0 | **PASS** |
| `tests/test_l02_reboot.tscn` | 68 checks | 0 | **PASS** |
| `tests/test_shared_gates_qa.tscn` | 533 checks (`41` gates, `0` fails) | 0 | **PASS** |
| `tests/test_shared_v2_systems.tscn` | 43 checks | 0 | **PASS** |
| `tests/test_ledge_grip.tscn` | 37 checks | 0 | **PASS** |
| `tests/test_batch1_stability.tscn` | 49 checks | 0 | **PASS** |
| `tests/test_batch2_difficulty.tscn` | 49 checks | 0 | **PASS** |
| `tests/test_aaa_pass1.tscn` | PASS (`run_hip_spread=0.68 px`) | 0 | **PASS** |
| Live GPU proof (`1280x720`) | `AI_BRIDGE/VISUAL_REVIEW/mega_v2_fixes_proof.png` | 0 | **CAPTURED** |


## T-047 Verification (2026-12-27)

Engine: Godot `4.7.2.stable.official.ed1daf0bf` | Renderer: `gl_compatibility` | Node: `v26.13.1` (`node:sqlite`)

| Suite / Check | Details | Exit | Status |
|---|---|---|---|
| `node backend/test/run_backend_tests.mjs` | 43 checks (exact Worker + `0001_init.sql`, 2-player A/B E2E, 15-level excl, tie-break, top-100 `my_entry`, search, pagination, auth expiry, 429 RL, anti-cheat) | 0 | **PASS** |
| `tests/test_t047_online_and_android.tscn` | 54 checks (reg, validation, offline `PENDING SYNC`, corruption recovery, pause/leaderboard timer exclusion, UI entry points, 5 defects, export config, multi-touch/stuck release) | 0 | **PASS** |
| `tests/test_m3_step1.tscn` | PASS (aligned to active Medium `396` HP tuning; zero format errors) | 0 | **PASS** |
| `tests/test_batch_fixes.tscn` | 23/23 checks | 0 | **PASS** |
| `tests/test_polish_fixes.tscn` | 44 checks | 0 | **PASS** |
| `tests/test_touch_hud_editor.tscn` | 18 checks | 0 | **PASS** |
| `tests/test_s1_reboot_campaign.tscn` | 386 checks across L02-L16 | 0 | **PASS** |
| `tests/test_l12_fixes.tscn` | 20 checks | 0 | **PASS** |
| `tests/test_s1_production_assets.tscn` | 1116 checks | 0 | **PASS** |
| `tests/test_l01_pilot.tscn` | 91 checks | 0 | **PASS** |
| `tests/test_l02_reboot.tscn` | 68 checks | 0 | **PASS** |
| `tests/test_shared_gates_qa.tscn` | 533 checks (`41` gates, `0` fails) | 0 | **PASS** |
| `tests/test_shared_v2_systems.tscn` | 43 checks | 0 | **PASS** |
| `tests/test_ledge_grip.tscn` | 37 checks | 0 | **PASS** |
| `tests/test_batch1_stability.tscn` | 49 checks | 0 | **PASS** |
| `tests/test_batch2_difficulty.tscn` | 49 checks | 0 | **PASS** |
| `tests/test_aaa_pass1.tscn` | PASS (`run_hip_spread=0.68 px`) | 0 | **PASS** |
| Client secret scan | `CLIENT_SECRET_HITS=0` | 0 | **PASS** |
| Protection checks | `JASHU_SHA=484FF2044F2FCE88DED1730FF223B2BDB1577FCC99AE50146B8FD25F6DACC7D3`, `GEN_S1_EXISTS=False`, `D08` unstaged | 0 | **PASS** |
| 6 Live Proof PNGs (`gl_compatibility`) | `leaderboard_registration_proof`, `leaderboard_global_proof`, `leaderboard_player_stats_proof`, `android_touch_hud_proof`, `android_lifecycle_proof`, `android_leaderboard_proof` | 0 | **CAPTURED (local server)** |
| Cloudflare remote deploy | `wrangler` missing, no CF env tokens | N/A | **BLOCKED** |
| Physical Android device / emulator | `adb` missing, no device attached | N/A | **NOT RUN** |

## T-048 Verification — Compliance, Security, Sync & Ending VO Fix (2026-12-28)

Engine: Godot `4.7.2.stable.official.ed1daf0bf` | Renderer: `gl_compatibility` | Node: `v26.13.1` (`node:sqlite`)

| Suite / Check | Details | Exit | Status |
|---|---|---|---|
| `node backend/test/run_backend_tests.mjs` | 34 checks (`0001` + `0002` migrations, CORS allowlist, atomic rate limit, parallel idempotent register race, 18+ gate, refresh rotation + replay family revoke, recovery, consent/withdraw/opt-out, export no-hash leak, 2-step & external delete, report/block/admin 403, `standalone`/`is_interrupted` excl, zero `player_id` leak) | 0 | **PASS** |
| `tests/test_t048_compliance_and_sync.tscn` | 54 checks (re-run after `LeaderboardOverlay` `96px` column spacer edit) | 0 | **PASS** |
| `tests/test_t047_online_and_android.tscn` | 56 checks (`PENDING SYNC` when local nick saved & URL empty) | 0 | **PASS** |
| `tests/test_l01_pilot.tscn` | 91 checks | 0 | **PASS** |
| `tests/test_l02_reboot.tscn` | 68 checks (verified post `maxf` fix in `comic_sequence_player.gd`) | 0 | **PASS** |
| `tests/test_s1_reboot_campaign.tscn` | 386 checks across L02–L16 | 0 | **PASS** |
| `tests/test_batch_fixes.tscn` | 23 checks | 0 | **PASS** |
| `tests/test_polish_fixes.tscn` | 44 checks | 0 | **PASS** |
| `tests/test_m3_step1.tscn` | Medium `396` HP BossSandWarden alignment | 0 | **PASS** |
| `tests/test_s1_production_assets.tscn` | 1116 checks | 0 | **PASS** |
| `tests/test_touch_hud_editor.tscn` | 18 checks | 0 | **PASS** |
| `tools/build_release.ps1` (Web export) | `jashu_sheet.png` SHA256 exact, `generated_s1` absent, `export_presets.cfg` OK, 0 client secrets, `0001_init.sql` absent in PCK, `Web PCK bytes: 141090164` | 0 | **PASS** |
| 4 Live Proof PNGs (`1280x720`, `gl_compatibility`) | `t048_agreement_gate_proof.png`, `t048_privacy_reader_proof.png`, `t048_privacy_center_proof.png`, `t048_leaderboard_mod_proof.png` | 0 | **CAPTURED (local SQLite server)** |
| Live Cloudflare backend | Not deployed (`api_base_url: ""`, placeholder D1 IDs, region undecided) | N/A | **NO (NOT DEPLOYED)** |
| Android emulator / physical device | `adb` installed (`platform-tools`), `adb devices` empty | N/A | **NOT RUN** |
| Counsel / publisher legal approval | Drafts ready under `legal/` & `public_legal/` | N/A | **NO (PUBLIC RELEASE BLOCKED)** |

## T-049 Verification — Release Pipeline, Draft Builds, SEO & Sync Fix (2026-12-28)

Engine: Godot `4.7.2.stable.official.ed1daf0bf` | Renderer: `gl_compatibility` | Source commit built: `9ea385aa5c42af6af0a9553e97e17a8b1ae3a4b7`

| Suite / Check | Details | Exit | Status |
|---|---|---|---|
| `tests/test_t047_online_and_android.tscn` | 56 checks (post `_sync_in_flight` & explanation fix) | 0 | **PASS** |
| `tests/test_t048_compliance_and_sync.tscn` | 54 checks (post `_sync_in_flight` & explanation fix) | 0 | **PASS** |
| `node backend/test/run_backend_tests.mjs` | 34 checks | 0 | **PASS** |
| `tools/build_release.ps1 -Version 1.0.0-draft -ExportWeb -ExportWindows` | Web ZIP `150,461,061` B (`cf419893...`), Win64 ZIP `176,467,372` B (`ce35cb8d...`, `NotSigned`), allowlist/secret/SQL/runbook scan clean, `SHA256SUMS.txt` + `release-manifest.json` written | 0 | **PASS (DRAFT ONLY)** |
| `zipfile.testzip()` | Web ZIP (`9` files) & Win64 ZIP (`3` files) | 0 | **PASS (`None`)** |
| `seo_audit.py` (`jashuraj.github.io`) | Unique titles/descs, canonicals, OG/Twitter, JSON-LD valid, 0 broken local links, 0 missing alt, `sitemap.xml` (6 URLs), `robots.txt` valid | 0 | **PASS** |
| 6 Proof PNGs (`AI_BRIDGE/VISUAL_REVIEW/t049_*.png`) | Homepage, Tomb game page dock, Downloads desktop `1280px` & mobile `390px` iframe, honest local staging README & draft manifest | 0 | **CAPTURED** |
| Android signed release APK | Only `debug_keystore` found; no release keystore | N/A | **BLOCKED** |
| New GitHub repo & draft upload | `gh` CLI absent; repo not found via `git ls-remote` | N/A | **NOT CREATED / NOT UPLOADED** |
| Windows clean-machine & browser matrix QA | Not run on separate clean machine / Firefox / physical Android | N/A | **NOT RUN** |
| Cloudflare live deployment | `api_base_url: ""`, D1 region undecided | N/A | **NOT DEPLOYED** |

## v0.0.1 Release Verification (`e9ae46c`, 2026-12-28)

Engine: Godot `4.7.2.stable.official.ed1daf0bf` | Renderer: `gl_compatibility` | Hardware: Dell Latitude 5490, i5-8350U, Intel UHD 620, 7.8 GB RAM

| Suite / Check | Details | Exit | Status |
|---|---|---|---|
| `node backend/test/run_backend_tests.mjs` | 34 checks | 0 | **PASS** |
| `tests/test_t047_online_and_android.tscn` | 56 checks | 0 | **PASS** |
| `tests/test_t048_compliance_and_sync.tscn` | 55 checks (updated preset test to assert player-facing legal docs + runbook exclusion) | 0 | **PASS** |
| `tests/test_l01_pilot.tscn` | 91 checks | 0 | **PASS** |
| `tests/test_l02_reboot.tscn` | 68 checks | 0 | **PASS** |
| `tests/test_s1_reboot_campaign.tscn` | 386 checks across L02–L16 | 0 | **PASS** |
| `tests/test_s1_production_assets.tscn` | 1116 checks | 0 | **PASS** |
| `tests/test_batch_fixes.tscn` | 23 checks | 0 | **PASS** |
| `tests/test_polish_fixes.tscn` | 44 checks | 0 | **PASS** |
| `tests/test_batch2_difficulty.tscn` | 49 checks | 0 | **PASS** |
| `tests/test_touch_hud_editor.tscn` | 18 checks | 0 | **PASS** |
| `check_v001.gd` (`SaveManager` adaptive guard) | `version=0.0.1`, `window/mode=3`, Windows default `high`, soft-mem `high->medium->low`, saved setting preserved, 3 low-FPS strikes fallback, invalid fallback | 0 | **PASS** |
| `tools/build_release.ps1 -Version 0.0.1 -ExportWeb -WebOptimizeAudio -ExportWindows` | Web PCK `96,408,516` B (`016bc2ea...`), Web ZIP `103,669,251` B (`dce0ce80...`), Win64 ZIP `176,473,740` B (`57b77cea...`, `NotSigned`), `assets/audio/music/` cleanly restored (`git status` empty) | 0 | **PASS** |
| Windows x64 clean temp extract smoke test | `1920x1082` on `1920x1080`, `Responding=True`, `WorkingSet=522.3 MB`, `PeakWS=522.6 MB`, `Private=418.2 MB` (`<= 2048 MB` budget), clean close | 0 | **PASS** |
| Android release APK & device QA | Only `debug.keystore`; `adb devices` empty | N/A | **BLOCKED** |
