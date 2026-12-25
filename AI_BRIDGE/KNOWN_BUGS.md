# Known Bugs & Deferred Polish Items

## Minor Technical Bugs
- **`B-005` / `T-029` — Reboot dialogue VO coverage is incomplete (OPEN, P0):** T-025 only covers 31 selected L03–L16 story beats. Several subtitle dialogue callsites pass an empty VO path, causing `DialogueManager.show_line()` to call `AudioManager.stop_vo()`. `ComicSequencePlayer` only plays a panel's explicit `vo_path`, so empty comic paths are silent. See T-029 acceptance criteria in `TASK_QUEUE.md`.

`B-001`, `B-002`, `B-003` remain resolved (2026-12-25).

## Resolved Recently (2026-12-25)
- **`B-004` / `T-021` — L01 retryable van delivery trigger (RESOLVED, P0):** Fixed `scenes/interactables/level_exit_van.gd` so `_done = true` latches ONLY after the optional `validator` Callable approves delivery. Added continuous overlap re-evaluation in `_physics_process()`. Rejected early entries warn once and never consume the trigger. Verified in `test_l01_pilot.tscn` (**75 checks**, exit `0`): early entry (>6 m crate) rejected, duplicate rejected entry stays unlatched, moving crate within 6 m while still overlapping completes L01 exactly once and persists `reboot_resume_scene = s1r_l02`.
- **`UA-01`..`UA-04` + L06/L10 backdrops (`T-024`, RESOLVED):** Processed all 6 user-dropped `raw_art/` PNGs via `tools/sync_user_s1_art.py` (border flood-fill chroma-key, reverse-alpha star watermark removal, height matching). Wired Jashu 7-key ledge addon, left-facing worker walk cycle (+ fixed `flip_h` moonwalk bug!), 6-frame empty-handed Rashid & Kareem `surrender` strips, `DialogueManager`-synced NPC `talk` animations, and new L06/L10 arena panoramas (+ L09 switched to unused `bg_l13_quarry_kiln.png`).
- **`T-023` — Decorative props layer (RESOLVED):** Added validated non-colliding `props` builder in `s1r_level_base.gd` and authored 99 grounded decorative props across L03–L16 via `tools/apply_s1r_production_pass.py`.
- **`T-025` — L03–L16 story beat temporary VO (RESOLVED, D10 local TTS):** Generated 31 distinct speaker-profiled `TEMP_VO` OGG clips + `voice_manifest.json` and wired `vo_path` playback into `s1r_level_base._update_story_beats()`.
- **`T-026` / `T-016` — 11 missing score stems (RESOLVED, TEMP procedural score):** Synthesized 11 distinct 48 kHz stereo looping OGG stems + `score_manifest.json`, eliminated all `l1_harbor_combat.ogg` reuse across L03–L16, and gave every level distinct explore vs combat contrast.
- **`B-001` / `T-004` — `ChapterSelectOverlay` routing (RESOLVED, P1):** Added `GameManager.REBOOT_LEVEL_SCENES` (`1..16`) and `start_reboot_level()`. Replaced legacy 20-card `CHAPTERS` list with exact 16 Season I Reboot chapters (`s1r_l01..s1r_l16`). Locked cards remain disabled with zero pressed connections; unlocked cards launch reboot scenes and update `reboot_resume_scene`. Legacy `GameManager.LEVEL_SCENES` stays unchanged.
- **`B-002` / `T-005` — L01 -> L02 transition lambda errors (RESOLVED, P2):** Root cause in `systems/combat_telegraph_fx.gd` (`spawn_death_dust_puff` / `spawn_explosion_burst` lambdas capturing freed nodes on `SceneTreeTimer` / scene tween). Replaced with node-owned tweens calling `queue_free`. Zero lambda errors across L01 -> L02 and 3-cycle repeated transitions.
- **`B-003` / `T-018` — Legacy `test_m2_step2.tscn` Wing 3 sniper failure (RESOLVED, P2):** Diagnosis proved HP/damage math was intact (`IronWingRifle.max_hp=68`, `pistol_damage_body=20`, `4 x 20 = 80`). Root cause was `Jashu.request_shoot()` calling `_fire_pistol_ray()` without refreshing `_update_aim_direction()` first, so same-frame rapid shots after clearing `_aim_snap_target` fired horizontally from the previous zone and missed the elevated sniper. Fixed in `scenes/player/Jashu.gd` (`_update_aim_direction()` called inside `request_shoot()`). Measured shots: `68 -> 48 -> 28 -> 8 -> 0` (4 body hits, zero balance retuning).
- **`T-020` — Audio teardown ambience & 3D SFX pool cleanup (RESOLVED, P1):** Found `AudioManager.stop_all_ambience()` stopped rain/alarm but left `_amb_a`/`_amb_b` looping when entering Title/L01/L02. Added `include_bed: bool = true` default to `stop_all_ambience()` (`s1r_level_base.gd` passes `false` for seamless same-level retry crossfade) and added `stop_all_sfx_3d()` called from `s1r_level_base._exit_tree()`.
- **Stale L01 VO line `S1_L01_COMIC_02.ogg` (`T-007`):** Updated `tools/gen_shared_v2_assets.py` lines 327 and 378 and regenerated `S1_L01_COMIC_02.ogg` locally (`8.08s`, matching `"Jashu. There are people who may try to take it. Get aboard that barge and recover Crate 09 tonight."`). Bumped scene 2 `duration_sec` in `s1_l01_opening.json` to `8.4`.
- **L02 / campaign dialogue vs prompt overlap:** `hud_main.gd` listens to `DialogueManager.dialogue_started` / `dialogue_ended` and lifts `ContextPill` above the bottom dialogue panel (`offset_top=-140, offset_bottom=-102`) whenever dialogue is showing.
- **Dialogue preempt on instant boss surrender:** Verified fixed in fresh L12 and L16 captures.

## Remaining Open Defects
- **`B-005` / `T-029` — full reboot dialogue VO coverage (OPEN, P0):** T-025 only voices 31 selected L03–L16 story beats. Inline subtitle calls with empty paths and comic panels with empty `vo_path` remain silent. See the T-029 coverage task in `TASK_QUEUE.md`.

## Pending Manual / Phase 2 Items
1. Real human first-clear vs speedrun timing telemetry (`8–12` / `10–15` / `12–18` min targets) and PC/Android audio audition (`T-028`).
2. Final comic panel art (`L02–L16`) and final human VO recordings (`D10`; current 31 clips are labeled `TEMP_VO` and 11 new music stems are labeled `TEMP_PROCEDURAL_SCORE`).
3. Jashu lacks a dedicated two-handed Crate 09 carry sprite animation (currently carries attached to `CarrySocket`).
4. Boss bar placement during airborne spawn drop slightly overlaps upper silhouette in technical screenshots.

### Review boundaries
- D08 remains protected: never open, read, edit, format, restore, migrate, rename, stage or commit `data/levels/s1_l02.json`.
