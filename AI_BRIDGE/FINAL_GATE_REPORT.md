# JASHU: Tomb of the Eclipse — Final Repository Gate Report

**Status:** `REPOSITORY FINISHING PASS — CREATOR REVIEW REQUIRED — PUBLIC RELEASE BLOCKED.`

## 1. Branch & Commit Summary
- **Repository:** `Jashuraj/jashu-tomb-of-the-eclipse`
- **Branch:** `ai/season1-production`
- **Handover Base SHA:** `9fd8982ccdea755bc346fe4d548cbdba6d84b83a`
- **Commits Made in This Goal:**
  - `f34e965` — `fix(l10): enforce D06 by replacing quarry turret with grounded power pylon`
  - `cbdb931` — `test(d08): migrate six legacy-coupled test suites to reboot L02 with D08Guard`
  - `0f927a3` — `fix(audio): resolve VO manifest gaps with local SAPI TEMP_VO and align L15 Kareem line`
  - `1ecc00a` — `docs(bridge): publish final gate report, 36-suite sweeps, and fresh L08-L12/L15/pylon captures`
  - `27265c8` — `chore(captures): commit refreshed L08-L12 and L15 OpenGL 3.3 matrix PNGs`
  - *(Final D06 parity-brief note commit follows immediately.)*

## 2. Handover Issue Status
| Handover Item | Status | Evidence |
| --- | --- | --- |
| D06 vs T-012 L10 turret conflict | **FIXED** | `f34e965`: removed `ArenaTurret_1` from `s1r_l10.json`, added grounded `ArenaPylon_1`, wired `l10_power_lever` to `BossGunshipRig`, preserved L09 turrets (`test_l10_pylon_d06` 36/36). |
| 6 legacy D08-coupled test suites | **FIXED** | `cbdb931`: added `tests/_d08_guard.gd`, migrated all 6 suites to reboot `s1r_l02_hall_of_erased_faces.tscn`, all 6 pass `EXIT=0`. |
| 3 VO manifest warnings | **FIXED** | `0f927a3`: 3 local SAPI `TEMP_VO` clips (`l03_clue_hint`, `l10_power`, `l16_clue_seal`) + L15 Kareem aligned to existing `inline_l15_kareem_ally`. `test_vo_manifest_exact` 190/190, `audit_vo_manifest.py` exit 0. |
| Stale `AAA_LEVEL_SCORECARD.md` (Iter 10) | **FIXED** | Updated header, Iter 10/11 fixes, D06, VO, and fresh `0f927a3` capture evidence. |
| Web & Windows exports + PCK audits | **VERIFIED** | Both `entries=2087`, `D08=[]`, `T034=[]`, `TEMP_VO_COUNT=6`, EXE alive 4s, WebGL2 Title Screen host-verified (`0` console errors). |
| Android debug APK build | **VERIFIED** | Separate `exports/android/jashu-tomb-of-the-eclipse-debug.apk` (`ANDROID_DEBUG_EXIT=0`, `zip_entries=2187`, `D08=[]`, `T034=[]`). |
| Human playtest / physical Android / dedicated GPU / speaker audition / D10 final VO / legal / Cloudflare / release signing | **BLOCKED_EXTERNAL** | Listed in Section 12 below. |

## 3. D06 Resolution Evidence (L10 Pylon vs L09 Turrets)
- `data/season_1_reboot/levels/s1r_l10.json`: removed `ArenaTurret_1` (`type: "turret"`), added `pylons: [ArenaPylon_1]` at `(22.8, 0.0, -1.15)`, replaced `disables_turrets: true` on `l10_power_lever` with `disables_pylon_id: "ArenaPylon_1"`, label `"CUT PYLON POWER"`, and updated `l10_power` beat wording to pylon.
- `scenes/levels/s1_reboot/s1r_level_base.gd`: `_build_pylons()` renders `prop_signal_relay.png` on a bolted footing plinth with zero added `OmniLight3D` nodes, twin cyan lantern halos, skyward beam, red offline dot, `PYLON ACTIVE` / `PYLON OFFLINE` tag, and `CheckpointManager` persistence.
- `scenes/enemies/boss_gunship_rig.gd`: `set_pylon_support_active(active)` toggles searchlight color/alpha, strafe tempo (`1.0x -> 0.85x`), attack rate (`1.0x -> 0.78x`), and red-missile parry window (`1.25s -> 1.65s`). Never deals damage, skips phases, or disables red-missile parry.
- `tests/test_l10_pylon_d06.tscn`: `36/36` PASS proving L09 keeps `>= 2` armed quarry turrets and working `l09_turret_ctrl`, while L10 has `0` turrets, grounded pylon, PC `[E]` + touch `TAP —` button paths, 3-phase boss intact, and reload persistence.

## 4. Six Migrated Test Suites (`cbdb931`)
All six use `const D08Guard := preload("res://tests/_d08_guard.gd")` (string-only check, never touches `data/levels/s1_l02.json`):
1. `test_props_vfx_and_jump.tscn`: `PASS` (`EXIT=0`) — reboot L02 `Geometry/ErasedStatue_1` & `Geometry/GallerySconce_40`.
2. `test_passability_l1_l20.tscn`: `PASS` (`EXIT=0`) — routes L02 to reboot scene; recognizes `ClimbableLedge` + `ChainTraversal` bridge spans.
3. `test_level_geometry_audit.tscn`: `PASS` (`EXIT=0`) — routes L02 to reboot scene; skips opening comic before 90-frame settle; recognizes ledge/chain bridges.
4. `test_aaa_pass2.tscn`: `PASS` (`EXIT=0`) — reboot L02 `ForegroundParallaxLayer/BiomeAmbientParticles`.
5. `test_m2_step2.tscn`: `PASS` (`EXIT=0`) — inert metadata check on `LEVEL_SCENES[2]`; instantiates reboot L02; `256x256` portrait assertion; `<= 4` `OmniLight3D` + `<= 1` `DirectionalLight3D`; Keeper Flame distance setup.
6. `test_m2_step4.tscn`: `PASS` (`EXIT=0`) — reboot L02 `BackdropPlane` check; `256x256` Kareem portrait assertion. *(Pre-existing legacy `s1_l04_auction_ship.gd:574` `"CLAY CURSE PIECE"` warning logged during run; out of reboot campaign scope.)*

## 5. VO Manifest, Local `TEMP_VO`, & Callsite Audit (`0f927a3`)
- Tooling used: FREE local Windows SAPI (`Microsoft David Desktop`, rate `0`) + `ffmpeg` polish (`-16 LUFS`, `22050 Hz` mono OGG Vorbis q5). Zero paid APIs or credits.
- `l03_clue_hint` (`Jashu`, L03): `"Chalk marks on the relay box: iron, seal, then bird."` -> `res://assets/audio/voice/s1/unified/l03_clue_hint_e66ac11d.ogg` (`4.31s`, `30,117 B`, mean `-17.1 dB`, peak `-1.3 dB`, `status: "TEMP_VO"`).
- `l10_power` (`Jashu`, L10): `"Cut that support pylon from the power switch before jumping into the pit."` -> `res://assets/audio/voice/s1/unified/l10_power_2306a81d.ogg` (`3.70s`, `32,761 B`, mean `-16.4 dB`, peak `-1.1 dB`, `status: "TEMP_VO"`).
- `l16_clue_seal` (`Jashu`, L16): `"Inscription by the seal: sun, scarab, then crown. Weight Shift first."` -> `res://assets/audio/voice/s1/unified/l16_clue_seal_76c5a0de.ogg` (`6.12s`, `38,900 B`, mean `-18.0 dB`, peak `-1.2 dB`, `status: "TEMP_VO"`).
- L15 Kareem ally greeting (`s1r_level_base.gd:1983`): aligned runtime string to existing manifest entry `inline_l15_kareem_ally` (`"Stay sharp! I'll fight beside you through this shrine."`, `inline_l15_kareem_ally_f48e94eb.ogg`).
- `python tools/audit_vo_manifest.py`: `manifest_entries=164 temp_vo=3 bad_files=0 beats_checked=33 missing_beats=0 literals_checked=14 missing_literals=0 dynamic_sites=7` (`EXIT=0`).
- `tests/test_vo_manifest_exact.tscn`: `passed=190 failed=0` (`EXIT=0`). Zero missing-VO warnings in `test_s1_reboot_campaign.tscn` (`389` checks).
- D10 remains open for final phone-mic cast test and speaker audition.

## 6. Two Consecutive Full D08-Safe Test Sweeps (36 Unique Suites x 2)
- **Godot:** `D:\tools\godot-4.7.2\Godot_v4.7.2-stable_win64_console.exe` (`4.7.2.stable.official.ed1daf0bf`)
- **Sweep 1:** `passed=36 failed=0 total=36` (all `EXIT=0`)
- **Sweep 2:** `passed=36 failed=0 total=36` (all `EXIT=0`)
- Highlights: `test_s1_production_assets` (`1118`), `test_shared_gates_qa` (`533`), `test_s1_reboot_campaign` (`389`), `test_vo_manifest_exact` (`190`), `test_transition_chapter_labels` (`128`), `test_l01_pilot` (`91`), `test_s1_audio_pack` (`89`), `test_l01_to_l02_progression` (`75`), `test_l02_reboot` (`68`), `test_jashu_scale_consistency` (`67`), `test_t047_online_and_android` (`56`), `test_t048_compliance_and_sync` (`55`), `test_batch1_stability` (`49`), `test_batch2_difficulty` (`49`), `test_polish_fixes` (`44`), `test_shared_v2_systems` (`43`), `test_ledge_grip` (`37`), `test_l10_pylon_d06` (`36`), `test_t022_real_puzzles` (`26`), `test_batch_fixes` (`23`), `test_combat_and_boss_regressions` (`22`), `test_l12_fixes` (`20`), `test_traversal_and_touch_regressions` (`20`), `test_touch_hud_editor` (`18`), plus all 6 migrated suites + `test_aaa_pass1`, `test_dialogue_and_audio`, `test_eclipse_menu`, `test_live_level_editor`, `test_new_enemies` (8/8), `test_pop_traps_and_quit_scare`.

## 7. Static Audits & Protections
- `python tools/audit_s1r_pacing.py`: `WARNINGS: 0` (`EXIT=0`)
- Prop & comic check: `MISSING_PROPS=0 UNGROUNDED_OR_SUNK_PROPS=0 COMICS_MISSING_PATHS=0`
- `assets/sprites/player/jashu_sheet.png` SHA-256: `484FF2044F2FCE88DED1730FF223B2BDB1577FCC99AE50146B8FD25F6DACC7D3` (exact match)
- T-034: `assets/audio/generated_s1` = `False`, `tools/generate_s1_audio_pack.py` = `False`
- D08: `data/levels/s1_l02.json` never opened/read/parsed/diffed/checksummed/staged/committed; local `M` preserved.
- `user_approved: false` and `data/legal/release_config.json` `release_status: "PUBLIC_RELEASE_BLOCKED"` intact.

## 8. Export, PCK & Smoke Results
- **Web (`exports/web/index.pck`):** `WEB_EXPORT_EXIT=0`, `fmt=v4`, `godot=4.7.2`, `158,898,288 B`, `entries=2087`, `D08=[]`, `T034=[]`, `TEMP_VO_COUNT=6`.
- **WebGL2 Browser Smoke (`http://127.0.0.1:8767/index.html`):** Host-verified via built-in browser (`BROWSER_HOST_FACTS` origin `http://127.0.0.1:8767`, `blocked_origins: none`). 4/4 HTTP `200`, zero JS/WebGL2 console errors, `#build-stamp`=`dev-local`, offline Explorer Agreement accepted, unlocked Title Screen rendered (`656x938` viewport, `final_step_10.png`).
- **Windows (`exports/windows/JashuTombOfTheEclipse.pck`):** `WIN_EXPORT_EXIT=0`, `fmt=v4`, `godot=4.7.2`, `158,898,288 B`, `entries=2087`, `D08=[]`, `T034=[]`, `TEMP_VO_COUNT=6`. `JashuTombOfTheEclipse.exe` alive 4s (`WIN_EXE_ALIVE_4S=True`).
- **Android Debug APK (`exports/android/jashu-tomb-of-the-eclipse-debug.apk`):** `ANDROID_DEBUG_EXIT=0`, `183,722,092 B`, `zip_entries=2187`, `D08=[]`, `T034=[]`, `TEMP_VO_COUNT=6` (debug-signed only; no release keystore created).

## 9. Visual Evidence
- **70 real OpenGL 3.3 PNGs** indexed in `AI_BRIDGE/VISUAL_REVIEW/AAA_CAPTURE_INDEX.md` (`64` L01–L16 matrix + `3` desktop-simulated `1170x540` touch HUD frames + `l10_pylon_powered.png` + `l10_pylon_offline.png` + `title_1015x938_after.png`).
- Refreshed at `0f927a3` and visually inspected: `l08_01`, `l09_03`, `l10_03`, `l10_pylon_powered`, `l10_pylon_offline`, `l10_mobile_19_5_9`, `l11_01`, `l12_03`, `l15_01`.

## 10. Performance (`Intel(R) UHD Graphics 620`, OpenGL 3.3 `gl_compatibility`, `1280x720`, 180 frames, `glow=true`)
- `L01`: `avg_fps=45.1`, `avg=22.17ms`, `p95=24.23ms`, `vram=174.2MB`, `draws<=148`, `mem=68.6MB`, `peak=88.7MB`
- `L06`: `avg_fps=46.6`, `avg=21.47ms`, `p95=23.76ms`, `vram=175.3MB`, `draws<=78`, `mem=75.2MB`, `peak=107.8MB`
- `L10`: `avg_fps=46.6`, `avg=21.45ms`, `p95=23.37ms`, `vram=177.9MB`, `draws<=98`, `mem=80.6MB`, `peak=107.8MB`
- `L16`: `avg_fps=46.7`, `avg=21.41ms`, `p95=23.17ms`, `vram=171.4MB`, `draws<=94`, `mem=83.7MB`, `peak=107.8MB`
- All `<= 4` active dynamic lights; peak RAM `107.8 MB` (`~19x` below 2 GB cap). Not 60 FPS on UHD 620 due to HDR glow + alpha overdraw.

## 11. Known Minor Open Notes
- `s1_l04_auction_ship.gd:574` (legacy unused L04 scene) logs one missing-VO warning for `"CLAY CURSE PIECE"` inside `test_m2_step4.tscn`.
- Distant relay checkpoint label (`SHOOT OR HIT RELAY`) peeks under the coin bar edge in `l10_pylon_powered.png` when framed at `x=20.5` (P3 cosmetic).
- Score stems intentionally/provisionally reuse authored orchestral tracks across chapters per `score_manifest.json`.

## 12. External Gates Remaining Open
1. **Creator:** Human first-clear playthrough & visual approval across L01–L16 (`user_approved: false`).
2. **Creator / Hardware:** Physical Android device/emulator playthrough + notch/safe-area/touch QA (`adb devices` empty, no emulator binary).
3. **Creator / Hardware:** Dedicated-GPU performance test and chosen minimum device spec.
4. **Creator:** PC & Android speaker audition of music, SFX, neural VO, and 3 new `TEMP_VO` lines.
5. **Creator:** D10 phone-mic test (1 Narrator + 1 Jashu) and final cast/voice approvals.
6. **Creator / Art:** Final comic panel artwork (`L02–L16`) and any remaining story/visual approvals.
7. **Creator / Ops:** Release keystore & signing.
8. **Creator / Legal:** Legal review and real `api_base_url` / `policy_base_url` in `data/legal/release_config.json`.
9. **Creator / Ops:** Cloudflare D1 region/database and authenticated production deployment.
10. **Creator:** `release_out/` manifest refresh and explicit public release approval (`PUBLIC_RELEASE_BLOCKED` active).
