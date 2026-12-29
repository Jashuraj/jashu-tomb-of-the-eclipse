# JASHU: Tomb of the Eclipse — Season 1 AAA-Style Finishing Report

**Status:** **`REPOSITORY FINISHING PASS — CREATOR REVIEW REQUIRED — PUBLIC RELEASE BLOCKED.`**
*(See [`AI_BRIDGE/FINAL_GATE_REPORT.md`](FINAL_GATE_REPORT.md) for the consolidated 12-section gate summary. Do not treat this report as `AAA COMPLETE` or release approval.)*

## 1. Git Baseline & Final Commit
- **Initial local checkout:** `91becb2039f4ab82379651b1b4dc8125beaf9f84` (`ai/season1-production`)
- **Synced remote base:** `2e04a473aed6eb441f8caa7919b0ef57cb1a32a0` (safe fast-forward preserving `TransitionManager.gd` `SCENE_BACKGROUNDS`, local modified PNGs, and untouched `data/levels/s1_l02.json`)
- **Code/asset milestone commits:**
  1. `db87b8f` — Iteration 1: D08 editor/export guards, `TransitionManager.gd` chapter alignment + loading images, L14 crawler canon fix, L03/L05 hazard-puzzle clearance, L08 floating prop fix, L10 arena chain/debris/tag alignment
  2. `33e48c2` — Iteration 2: Ledge/chain Z-lane sync, carry-item ledge catch guard, interpolated corner transfers + `ledge_corner_transfer` fallback, horizontal chain transfer, touch ledge-drop via `btn_dodge`, 56x56 dp minimum touch/HUD button floor, camera X bounds clamping, checkpoint gate Y-snap, exit Y-check, real completion persistence, `project.godot` `layer_7` label, `SKILL.md` direct-action touch correction, new `test_traversal_and_touch_regressions.tscn`
  3. `fd5212e` — Iteration 3: Restored bespoke `bg_l06_sand_warden_arena.png`, `bg_l08_red_pyramid_exterior.png`, and `bg_l10_gunship_rig_arena.png`; enforced 4-light cap across L01 `_alarm_light` and `keeper_flame_statue.gd`; normalized 55 background prop Z coordinates to `-2.4`; dressed L16 `CaveSealBlock` with boulder sprites; added `cast_shadow = ON` on 4 interactables; aligned `score_manifest.json` (`l4_auction_combat.ogg` -> L04; `l3_viaduct_chase.ogg` -> L07/L13 combat)
  4. `d2b45e0` — Iteration 4: Sand Warden Phase 3 waves + stagger suppression + pooled wave meshes/materials; Duelist Z-lane check + counter-parry glint/prompt + independent phase checks; Gunship smooth drop + burst Z/Y check + ratio fix; Jashu `_is_dead` / `_in_mind_room` / ledge / carry guards + edge-safe slash lunge + cursor headshot support + red-telegraph target priority; enemy LOS/windup/point-blank/self-blast fixes + `ironwing_rifle.execute_finisher()`; ally facing update + turret warn SFX/both-sides check; new `test_combat_and_boss_regressions.tscn` and `_capture_aaa_matrix.tscn`
  5. `ca53cad` — Iteration 5: Removed 7 clashing comic-ink `px_*_fg.png` foreground strips discovered in real GPU captures; replaced flat cyan `BoxMesh` Stone Recall debug quad with radial `TorusMesh` + `SphereMesh` motes; angled edge-on exit gates (`-36/-30 deg`, later restored to `-80/-74 deg` in Iteration 6 for `test_shared_gates_qa`) with shadows; added Egyptian dialogue frame top/bottom padding; cleared `ExitSign` from banner wings and `boss_bar_panel` from banner crest; softened `ClimbableLedge` neon strip; fixed L03–L16 touch `TAP —` prompt; re-captured all 67 PNGs
  6. `cd4602b` — Iteration 6: Fixed ancient ledge balcony `region_rect` crop (`195/444` top air removed across L02, L05–L08, L13–L16); grounded exit props onto `_floor_top_y_under_x(exit_x)` (L04, L05, L07 van, L09, L11, L13); raised `ExitSign` above roof/arch; raised L02 `CrateSign`/`FinalScanSign` & added touch prompt prefix; wired 4 animation strips (`boss_kareem_walk_strip.png`, `knife_flanker_windup_strip.png`, `saboteur_grenadier_windup_strip.png`, `khaled_tea_strip.png`); restored gate `rotY=-80/-74` (`test_shared_gates_qa` 533/533); fixed P0 D08 PCK export leak (`D08=[]` in Web & Windows PCKs); real `1170x540` mobile shots; 180-frame soak (`43.9–46.5 FPS`); initial WebGL2 load check (`1280x800`, 200 OK, zero console errors)
  7. `4e32cf2` — Iteration 7: Added `shaders/parallax_strip.gdshader` (`depth_draw_never`) and `shaders/parallax_sky.gdshader` (`depth_draw_opaque`) eliminating horizontal wrap seams on all 15 `px_*_mid.png` and 6 `px_sky_*.png` strips (zero PNG edits); added twilight `mid_tint` on L13; cached camera and gated shader uniform updates in `systems/backdrop_layer.gd`; added weathered brass threshold sill at L02 `x=188.0`; added safe JS `dev-local` fallback for `__BUILD_STAMP__` in `web/custom_shell.html`; extended `tests/_bench_fps_soak.gd`; passed Sweeps E & F (`11/11` suites each, `2,032+` checks)
  8. `024e7ac` — Iteration 8: Fixed 2 sunk enemy spawns in `data/season_1_reboot/levels/s1r_l12.json` (`w3_l12_e4`/`w3_l12_e5`: `y=0.12 -> 0.57`, `SUNK_ENEMY_ISSUES=0`); `audit_s1r_pacing.py` `WARNINGS: 0`; re-exported Web+Windows (`entries=2081`, `D08=[]`, `T034=[]`); boot-smoked EXE 4s; Sweeps G & H PASS; live unlocked WebGL2 Title Screen verified (`dev-local` stamp, 0 console errors)
  9. `a9a4743` — Iteration 9: Reused `shaders/title_eclipse_character.gdshader` (`bottom_mist_fade=0.22`) on `LeftRuins`/`RightRuins` in `ui/title_screen.tscn` removing square-viewport rubble seam (`title_1015x938_after.png`); verified `COMICS_MISSING_PATHS=0`, `VOICE_MANIFEST_MISSING=0`, `test_s1_production_assets` (`1116`), `test_eclipse_menu` (x2), `test_transition_chapter_labels` (`128`), and matching Web+Windows PCKs (`entries=2081`, `D08=[]`, `T034=[]`)
  10. `41b83c6` — Iteration 10: L11 barge steel deck (`tex_ship_steel_deck.png`), L12 prison concrete floor (`tex_dock_concrete.png`) & all 5 stray `prop_stone_pillar.png` replaced with prison props, L15 opening zone switched to `bg_l19_broken_seal.png` shrine hall; `TOTAL_MISSING_PROPS=0`, Sweeps I & J PASS (`1,673` checks x2), Web+Win PCKs `entries=2081` `D08=[]`
  11. **Iteration 11 (`9fd8982`):** Audited remaining captures and all 14 prop manifests (`UNGROUNDED_OR_SUNK_PROPS=0`); fixed L08 doorway-blocking `L08_PillarA` -> flanking iron `prop_brazier.png` and L10 floating quarry dirt wall lamps -> grounded `prop_boulder.png`.
  12. `f34e965` — **D06 L10 Pylon Resolution:** Removed `ArenaTurret_1` from `s1r_l10.json`, added grounded `ArenaPylon_1` (`prop_signal_relay.png` + plinth, 0 new `OmniLight3D`), wired `l10_power_lever` to `BossGunshipRig.set_pylon_support_active()`, kept L09 turrets intact, added `tests/test_l10_pylon_d06.tscn` (`36/36`).
  13. `cbdb931` — **Six Legacy D08-Coupled Test Migrations:** Added `tests/_d08_guard.gd` and migrated `test_props_vfx_and_jump`, `test_passability_l1_l20`, `test_level_geometry_audit`, `test_aaa_pass2`, `test_m2_step2`, and `test_m2_step4` to active reboot L02 (`s1r_l02_hall_of_erased_faces.tscn`). All 6 pass `EXIT=0`.
  14. `0f927a3` — **VO Manifest Gaps & D10 Compliance:** Generated 3 local Windows SAPI `TEMP_VO` clips (`l03_clue_hint_e66ac11d.ogg`, `l10_power_2306a81d.ogg`, `l16_clue_seal_76c5a0de.ogg`, zero paid APIs), aligned L15 Kareem greeting to `inline_l15_kareem_ally`, added `tools/audit_vo_manifest.py` (`EXIT=0`) and `tests/test_vo_manifest_exact.tscn` (`190/190`). Zero missing-VO warnings in `test_s1_reboot_campaign` (`389`).

## 2. Iterations Completed
**11 complete audited iterations** (exceeding minimum 3-iteration requirement). Every achievable code, geometry, material, prop, shader, visual, animation, export-leak, WebGL2, Windows boot, and bridge-doc gate now passes; remaining items require external hardware, credentials, assets, or creator rulings.

## 3. Exact Files Changed
- **Autoloads & Config:** `autoloads/TransitionManager.gd`, `autoloads/LiveLevelEditor.gd`, `export_presets.cfg` (gitignored locally, updated), `export_presets.template.cfg`, `project.godot`, `.agents/skills/godot-jashu-rules/SKILL.md`
- **Player, Enemies & Interactables:** `scenes/player/Jashu.gd`, `scenes/enemies/boss_sand_warden.gd`, `scenes/enemies/boss_duelist.gd`, `scenes/enemies/boss_gunship_rig.gd`, `scenes/enemies/ironwing_rifle.gd`, `scenes/enemies/breacher_shotgun.gd`, `scenes/enemies/cultist_brute.gd`, `scenes/enemies/ironwing_shield.gd`, `scenes/enemies/saboteur_grenadier.gd`, `scenes/interactables/climbable_ledge.gd`, `scenes/interactables/chain_traversal.gd`, `scenes/interactables/crusher_gate.gd`, `scenes/interactables/falling_stone_trap.gd`, `scenes/interactables/keeper_flame_statue.gd`, `scenes/interactables/lever_mechanism.gd`
- **Levels, Systems & UI:** `scenes/levels/s1_reboot/s1r_l01_pier_nine.gd`, `scenes/levels/s1_reboot/s1r_l02_hall_of_erased_faces.gd`, `scenes/levels/s1_reboot/s1r_level_base.gd`, `systems/backdrop_layer.gd`, `systems/stone_recall_zone.gd`, `ui/hud_main.gd`, `ui/dialogue_overlay.gd`, `ui/components/safe_area_helper.gd`, `ui/components/touch_hud_editor.gd`
- **Data:** `data/season_1_reboot/score_manifest.json`, `data/season_1_reboot/levels/s1r_l03.json`, `s1r_l04.json`, `s1r_l05.json`, `s1r_l06.json`, `s1r_l07.json`, `s1r_l08.json`, `s1r_l10.json`, `s1r_l11.json`, `s1r_l12.json`, `s1r_l13.json`, `s1r_l14.json`, `s1r_l15.json`, `s1r_l16.json`
- **Tests & Capture Tooling:** `tests/test_traversal_and_touch_regressions.gd`/`.tscn`, `tests/test_combat_and_boss_regressions.gd`/`.tscn` (extended 13 -> 22 checks), `tests/_capture_aaa_matrix.gd`/`.tscn` (real `1170x540` windowed mobile mode), `tests/_bench_fps_soak.gd`/`.tscn`
- **Iteration 6 & 7 Extra Files:** `scenes/enemies/knife_flanker.gd`, `shaders/parallax_strip.gdshader`, `shaders/parallax_sky.gdshader`, `web/custom_shell.html`, `AI_BRIDGE/VISUAL_REVIEW/aaa_matrix/fps_soak.json`
- **Bridge Docs & Visual Evidence:** `AI_BRIDGE/AAA_FINISHING_REPORT.md`, `AI_BRIDGE/AAA_LEVEL_SCORECARD.md`, `AI_BRIDGE/VISUAL_REVIEW/AAA_CAPTURE_INDEX.md`, `AI_BRIDGE/VISUAL_REVIEW/aaa_matrix/*.png` (67 files), `capture_metrics.json`, `LEVEL_STATUS.json`, `TEST_RESULTS.md`, `KNOWN_BUGS.md`, `TASK_QUEUE.md`, `CHATGPT_REVIEW.md`, `PROJECT_STATE.md`

## 4. Bugs Fixed & Remaining Open
- **Fixed P0/P1:** Git divergence (`91becb2` -> `2e04a47`), `LiveLevelEditor` release exposure & D08 write hazard, `export_presets` `data/levels/*.json` wildcard **and** Godot 4.7.2 native JSON `export_filter="all_resources"` PCK leak (added explicit `exclude_filter` entry; verified `D08=[]` in both `index.pck` and `JashuTombOfTheEclipse.pck`), L14 premature `tomb_crawler`, L10 missing arena chain & post-boss debris offset & premature `l10_cairo_tag`, touch inability to drop from ledges, touch 56 dp minimum bypass, L03/L05 hazard-on-console overlaps, 4-light cap breach on L01 `_alarm_light` & unculled statue lights, Sand Warden Phase 3 wave halt + stagger spawn, Jashu dead/state action guards, clashing comic `px_*_fg.png` strips, flat cyan debug Stone Recall quad, dialogue speaker border clipping, boss-bar banner overlap, gate `rotY=-36/-30` sill mismatch (restored `-80/-74`, `test_shared_gates_qa` 533/533).
- **Fixed P2:** L01 `is_touch_controls_visible()` typo, camera X bounds clamping, checkpoint gate Y-snap, exit Y check, completion metric persistence, `W2_L08_Prop2` floating relief, 55 background prop Z clamps, `score_manifest` L04/L07/L13 mismatches, Duelist Z-lane & counter-parry feedback, Gunship smooth drop & Z/Y & ratio, enemy LOS/windup/point-blank/self-blast fixes, `ironwing_rifle.execute_finisher()`, `boss_sand_warden` mesh pooling, `hud_main` mask texture caching & `egyptian` fallback & `gun_parry_fired` disconnect, `project.godot` `layer_7` label, `SKILL.md` touch doc, ancient ledge balcony `region_rect` crop (43.9% top transparent air removed), elevated exit prop deck grounding (L04, L05, L07 van, L09, L11, L13), raised `ExitSign` above roofs/arches, L02 raised signs & touch prompt prefix, wired 4 unused strips (`boss_kareem_walk_strip.png`, `knife_flanker_windup_strip.png`, `saboteur_grenadier_windup_strip.png`, `khaled_tea_strip.png`).
- **Open External / Non-Blocking Items:** Reused orchestral tracks per `score_manifest.json` (no paid/T-034 audio restored), D13 comic panel count deltas, `release_out/` manifest drift, legacy unused `s1_l04_auction_ship.gd:574` clay clue warning in `test_m2_step4`, and minor P3 `SHOOT OR HIT RELAY` label proximity in `l10_pylon_powered.png`.
- **Resolved in Finishing Pass (`f34e965` / `cbdb931` / `0f927a3`):** D06 vs T-012 L10 turret conflict (real pylon replaces turret), all 6 legacy D08-coupled tests migrated safely (`EXIT=0`), and all 3 reboot VO warnings resolved via local SAPI `TEMP_VO` + L15 Kareem line alignment (`audit_vo_manifest.py` `EXIT=0`).

## 5. Verification Tests & Exact Exit Codes
- **Godot:** `D:\tools\godot-4.7.2\Godot_v4.7.2-stable_win64_console.exe` (`4.7.2.stable.official.ed1daf0bf`)
- **Sweep E & Sweep F (two consecutive headless runs after Iteration 7):**
  - `res://tests/test_transition_chapter_labels.tscn`: **128 checks**, Exit `0` (E & F)
  - `res://tests/test_ledge_grip.tscn`: **37 checks**, Exit `0` (E & F)
  - `res://tests/test_traversal_and_touch_regressions.tscn`: **20 checks**, Exit `0` (E & F)
  - `res://tests/test_combat_and_boss_regressions.tscn`: **22 checks**, Exit `0` (E & F)
  - `res://tests/test_l01_pilot.tscn`: **91 checks**, Exit `0` (E & F)
  - `res://tests/test_l02_reboot.tscn`: **68 checks**, Exit `0` (E & F)
  - `res://tests/test_l01_to_l02_progression.tscn`: **75 checks**, Exit `0` (E & F)
  - `res://tests/test_s1_reboot_campaign.tscn`: **386 checks**, Exit `0` (E & F; 2 VO warnings logged)
  - `res://tests/test_eclipse_menu.tscn`: **PASS**, Exit `0` (E & F)
  - `res://tests/test_s1_audio_pack.tscn`: **89 checks**, Exit `0` (E & F)
  - `res://tests/test_s1_production_assets.tscn`: **1116 checks**, Exit `0` (E & F)
  - **Total per sweep:** **2,032+ checks, 11/11 suites PASS, 0 failures**
- **17 Additional D08-Safe Suites (Iteration 6, ALL PASS, Exit `0`):** `test_aaa_pass1`, `test_batch_fixes` (23), `test_batch1_stability` (49), `test_batch2_difficulty` (49), `test_dialogue_and_audio`, `test_jashu_scale_consistency` (67), `test_l12_fixes` (20), `test_live_level_editor`, `test_new_enemies` (8/8), `test_polish_fixes` (44), `test_pop_traps_and_quit_scare`, `test_shared_gates_qa` (533, 41/41 gates), `test_shared_v2_systems` (43), `test_t022_real_puzzles` (26), `test_t047_online_and_android` (56), `test_t048_compliance_and_sync` (55), `test_touch_hud_editor` (18).
- **Latest Full Consolidated Sweeps (2026-12-30, post-`0f927a3`):** **Sweep 1: `36/36 PASS, 0 FAIL` | Sweep 2: `36/36 PASS, 0 FAIL`** (all `EXIT=0`; full per-suite table in `AI_BRIDGE/TEST_RESULTS.md` and `AI_BRIDGE/FINAL_GATE_REPORT.md`).
- **Runtime Screenshot Count:** **70 real OpenGL 3.3 GPU screenshots** under `AI_BRIDGE/VISUAL_REVIEW/aaa_matrix/` (64 matrix + 3 desktop-simulated `1170x540` touch frames + `l10_pylon_powered.png` + `l10_pylon_offline.png` + `title_1015x938_after.png`).
- **Exports:** Web (`exports/web/index.pck`) and Windows (`exports/windows/JashuTombOfTheEclipse.pck`) both `entries=2087`, `D08=[]`, `T034=[]`, `TEMP_VO_COUNT=6`. Android debug APK (`exports/android/jashu-tomb-of-the-eclipse-debug.apk`): `zip_entries=2187`, `D08=[]`, `T034=[]`, `TEMP_VO_COUNT=6`.
- **Fresh UHD 620 180-frame soak (`1280x720`, `glow=true`):** `L01 45.1`, `L06 46.6`, `L10 46.6`, `L16 46.7 FPS`, `p95 23.17–24.23 ms`, `peak static 107.8 MB`.
- **Fresh WebGL2 smoke (`http://127.0.0.1:8767/index.html`):** 4/4 HTTP `200`, `dev-local` stamp, zero console errors, offline agreement accepted, unlocked Title Screen rendered cleanly (`656x938`).

## 6. Per-Level Scorecard
See [`AI_BRIDGE/AAA_LEVEL_SCORECARD.md`](AAA_LEVEL_SCORECARD.md) for all 12 metrics across L01–L16 with exact screenshot links and defect/fix plans.

## 7. Runtime Screenshot Count
**67 real OpenGL 3.3 GPU screenshots** under `AI_BRIDGE/VISUAL_REVIEW/aaa_matrix/` (4 per level × 16 = 64 + 3 touch HUD frames on L01, L10, L16). Indexed completely in [`AI_BRIDGE/VISUAL_REVIEW/AAA_CAPTURE_INDEX.md`](VISUAL_REVIEW/AAA_CAPTURE_INDEX.md).

## 8. Jump / Traversal Metrics
Baseline athletic jump (`jump_buffer=0.12`, `coyote_time=0.11`, `apex_gravity_scale=0.65`, `release_gravity_scale=3.2`, Z-lanes `0.0` / `-4.0`) preserved unchanged. Fixed ledge carry-item guard, `active_lane` sync on chain/ledge transfer, sprite Y offset preservation (`_ledge_visual_y_offset`), 0.14 s interpolated corner transfer + `ledge_corner_transfer` fallback, horizontal chain transfer support, and touch ledge-drop via `btn_dodge`.

## 9. Performance Measurements (`Intel(R) UHD Graphics 620`, OpenGL 3.3 `gl_compatibility`)
- **Active dynamic lights:** `<= 4` on every level L01–L16
- **Draw calls (establish):** `72–147`
- **Load time:** `1370–3935 ms` (`~1.4–1.8 s` warm, `~3.5–3.9 s` cold batch starts)
- **Static memory / Peak static memory:** `89.4–115.6 MB` / `98.4–124.6 MB` (**~16× below 2 GB ceiling**)
- **Steady-state 180-frame soak (`tests/_bench_fps_soak.tscn`, `1280x720` windowed, `Intel(R) UHD Graphics 620`, `high`, `glow=true`, zero PNG stalls):**
  - `L01`: `43.9 -> 42.5 FPS` (`avg=23.56ms, p95=35.30ms, vram=232.8MB, shd=false, draws<=150, mem=70.9MB, peak=88.7MB`)
  - `L06`: `45.7 -> 48.0 FPS` (`+5.0%, avg=20.84ms, p95=32.00ms, vram=233.9MB, shd=true, draws<=80, mem=77.4MB, peak=109.2MB`)
  - `L10`: `45.6 -> 51.5 FPS` (`+12.9%, avg=19.42ms, p95=31.94ms, vram=241.1MB, shd=true, draws<=101, mem=82.5MB, peak=109.2MB`)
  - `L16`: `46.5 -> 50.2 FPS` (`+8.0%, avg=19.94ms, p95=29.14ms, vram=229.8MB, shd=true, draws<=96, mem=85.6MB, peak=109.2MB`)
  - *Root cause / ceiling note:* `L01` (`shd=false`) runs slower than `L10` (`shd=true`), confirming shadow maps are not the ceiling. Fullscreen HDR `glow=true` + ACES + Adjustment + alpha overdraw on integrated `Intel(R) UHD Graphics 620` caps High preset around `42.5–51.5 FPS`. Visual quality kept intact per creator instruction.

## 10. Platform QA Status
- **Desktop Windows PC:** Fresh Iteration 8 release export succeeded (`exports/windows/JashuTombOfTheEclipse.exe`, `JashuTombOfTheEclipse.pck`, `entries=2081`, `D08=[]`, `T034=[]`, `parallax_shaders=2`); EXE boot-smoke stayed alive 4s; 28/28 D08-safe headless suites, Sweeps G & H, `audit_s1r_pacing.py` (`WARNINGS: 0`), 180-frame soak, and 67 real screenshots DONE; uninterrupted human playthrough `NOT RUN`.
- **Web (WebGL2 browser smoke check):** Fresh Iteration 8 release export succeeded (`exports/web/index.html`, `index.pck`, `entries=2081`, `D08=[]`, `T034=[]`). Verified live at `http://127.0.0.1:8766/index.html`: `#build-stamp` rendered `dev-local`, offline Explorer Agreement accepted (optional leaderboard unchecked), unlocked Title Screen rendered cleanly (`1015x938` canvas, `200`/`304` on all requests, `0` console errors, `0` failed requests).
- **Android (device/emulator/release APK):** **`BLOCKED`** — `android` CLI `1.0.16500706` installed, `adb.exe` present off PATH at `%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe`, zero connected devices, zero AVDs (`EMULATOR_EXISTS=False`), no release keystore.

## 11. Protection Verification
- **D08 `data/levels/s1_l02.json`:** Untouched, never opened/read/parsed/diffed/staged/committed; pre-existing local `M` status preserved.
- **Immutable `assets/sprites/player/jashu_sheet.png` SHA-256:** `484FF2044F2FCE88DED1730FF223B2BDB1577FCC99AE50146B8FD25F6DACC7D3` (exact match before and after all 5 iterations).
- **T-034 decommission:** `assets/audio/generated_s1/` and `tools/generate_s1_audio_pack.py` remain absent; zero restored triggers.
- **Story canon:** Crate 09 sealed, knock counts intact (3 / 1 / 0 / 3), L14 `linen_husk` only, L15 `tomb_crawler` debut, non-lethal Rashid/Kareem intact, exact D07 ending question intact.
- **Approval / Legal:** `user_approved: false` preserved; `data/legal/release_config.json` remains `PUBLIC_RELEASE_BLOCKED`.

## 12. Remaining External Blockers
- Physical Android device/emulator + release keystore
- Legal counsel / `api_base_url` / `policy_base_url` / D1 region / `gh` / `wrangler` / Cloudflare credentials
- Human VO cast recordings (`T-008` / `D10`) + PC/Android audible speaker audition
- Creator visual/playtest sign-off + bespoke art briefs for remaining seams/props

## 13. Next Creator Actions
1. Review `AI_BRIDGE/VISUAL_REVIEW/aaa_matrix/` captures and `AAA_LEVEL_SCORECARD.md`.
2. Decide **D06 conflict**: keep L10's `ArenaTurret_1` (update `LOCKED_CANON.md`) OR remove it (update `test_s1_reboot_campaign.gd:244-248`).
3. Decide whether to migrate `test_props_vfx_and_jump.tscn` and `test_passability_l1_l20.tscn` onto reboot `s1r_l02` so they run safely without legacy `s1_l02.json`.
4. Playtest L01–L16 on PC and physical Android (once connected) and audition score/SFX/`TEMP_VO`.
5. Supply release keystore, legal URLs, D1 region, and push/tag approval when ready.
