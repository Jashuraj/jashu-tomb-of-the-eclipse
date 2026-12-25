# Known Bugs & Deferred Polish Items

## Minor Technical Bugs
None open in the active Season I Reboot code suites (`B-001`, `B-002`, `B-003` all resolved on 2026-12-25).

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

## Remaining Open Defects (Caught in Visual Review 2026-12-25)
1. **`L10` `QuarryCover_2` vertical grounding (`prod_l10_gunship_arena.png`):** Cover wall slab behind Jashu visually sits slightly raised above the steel deck near the turret. Adjust Y/height in `s1r_l10.json` during `T-022`.
2. **Floor foundation skirt below slab edges (`prod_l06`, `prod_l12`, `prod_l16`):** Lower camera frame reveals a thin slice of backdrop below deck thickness. Add deeper substructure/skirt below `top_y = 0.0` during `T-014`/`T-022`.
3. **`T-022` campaign pacing & structural puzzles (IN PROGRESS):** L05 Weight Shift counterweight puzzle, L08 reversed-warning path puzzle, L15 shrine keycard/glyph lock, optional caches, and measured first-clear / speedrun playtime logs are still open.

## Deferred Visual Redesign & External Items (Phase 2)
1. Final comic panel art (`L02–L16`) and final human VO recordings (`D10`; current 31 clips are labeled `TEMP_VO` and 11 new music stems are labeled `TEMP_PROCEDURAL_SCORE`).
2. Jashu lacks a dedicated two-handed Crate 09 carry sprite animation (currently carries attached to `CarrySocket`).
3. Boss bar placement during airborne spawn drop slightly overlaps upper silhouette in technical screenshots.
4. Manual playtest verification and live PC/Android audio audition across L01–L16 have not yet been performed by the user.

### Review boundaries
- D08 remains protected: never open, read, edit, format, restore, migrate, rename, stage or commit `data/levels/s1_l02.json`.
