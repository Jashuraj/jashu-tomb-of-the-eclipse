# Antigravity Status Report

**Date:** 2026-12-25
**Task:** Merge ChatGPT Triage (`a5a175c`, `91db6ff`) and Resolve All Open Code & Audio Bugs (`B-001`/`T-004`, `B-002`/`T-005`, `B-003`/`T-018`, `T-007`, `T-019`, `T-020`)

## Fixed & Verified
1. **`B-001` / `T-004` / `T-019` — Chapter Select Reboot Routing:** `ui/components/chapter_select_overlay.gd` now renders exact 16 Season I Reboot chapters (`s1r_l01..s1r_l16`) using `GameManager.start_reboot_level()`. Locked cards remain disabled with zero pressed connections. Legacy `GameManager.LEVEL_SCENES` stays intact.
2. **`B-002` / `T-005` — L01 -> L02 Freed Lambda Errors:** Replaced `SceneTreeTimer` / scene-owned lambdas in `systems/combat_telegraph_fx.gd` with node-owned tweens calling `queue_free`. Zero lambda errors across L01 -> L02 and 3 repeated L01 <-> L02 transition cycles.
3. **`B-003` / `T-018` — Sniper Body-Shot Aim Defect:** Root cause in `scenes/player/Jashu.gd`: `request_shoot()` fired `_fire_pistol_ray()` without calling `_update_aim_direction()` first, missing the elevated sniper after `_aim_snap_target` cleared. Fixed with zero balance change. Measured per-shot HP in `test_m2_step2.tscn`: `68 -> 48 -> 28 -> 8 -> 0` (`pistol_damage_body=20`).
4. **`T-020` — Audio Teardown Leak:** `AudioManager.stop_all_ambience(include_bed: bool = true)` now stops `_amb_a`/`_amb_b` on scene leave (`s1r_level_base.gd` passes `false` for seamless retry). Added `AudioManager.stop_all_sfx_3d()` called in `s1r_level_base._exit_tree()`.
5. **`T-007` — L01 Temp VO Sync:** Updated `tools/gen_shared_v2_assets.py` lines 327/378 and regenerated `S1_L01_COMIC_02.ogg` (`8.08s`, scene 2 `duration_sec=8.4`).
6. **Dialogue vs Prompt Overlap:** `ui/hud_main.gd` lifts `ContextPill` above the active bottom dialogue box (`offset_top=-140`, `offset_bottom=-102`).

## Verification (All 9 Suites Exit `0`, Zero Lambda/Script Errors)
- `test_m2_step2.tscn`: PASS (`0`), `68 -> 48 -> 28 -> 8 -> 0`
- `test_aaa_pass1.tscn`: PASS (`0`), 16 reboot cards, `run_hip_spread=0.68 px`
- `test_l01_to_l02_progression.tscn`: PASS (`75` checks, `0`), 3-cycle transition + Chapter Select L03 launch + locked L04 check
- `test_l01_pilot.tscn`: PASS (`68` checks, `0`)
- `test_polish_fixes.tscn`: PASS (`39` checks, `0`)
- `test_l02_reboot.tscn`: PASS (`66` checks, `0`)
- `test_s1_reboot_campaign.tscn`: PASS (`331` checks, `0`)
- `test_s1_audio_pack.tscn`: PASS (`233` checks, `0`, expected `D02` block warning on `lvl=11`)
- `test_ledge_grip.tscn`: PASS (`37` checks, `0`)

## Remaining Non-Code / Art / Manual Items
- `T-014` full 4-frame runtime capture set per level and prop dressing.
- `T-016` 11 missing score stems (`assets/audio/music/`).
- `UA-01`..`UA-04` user-generated strips in `AI_BRIDGE/USER_ASSET_REQUESTS.md`.
- Dedicated two-handed Crate 09 carry sprite animation.
- Final comic panel art, final human VO (`D10`), and user PC/Android playtest + audio audition.

## D08 Verification
- `data/levels/s1_l02.json` was NEVER opened, read, edited, formatted, restored, migrated, renamed, or staged.
