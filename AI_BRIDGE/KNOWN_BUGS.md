# Known Bugs & Deferred Polish Items

## Minor Technical Bugs
No open code/asset P0 blockers. Live PC & Android audio audition and playtime telemetry remain pending under `T-028` / `T-029`.

`B-001` through `B-004` resolved. `B-005` remains PARTIAL/OPEN: paths and temporary clips exist, but per-speaker correctness, full source-callsite coverage and PC/Android audible verification are not yet complete.

## Resolved Recently (2026-12-25)
- **`B-004` / `T-021` — L01 retryable van delivery trigger (RESOLVED, P0):** Fixed `scenes/interactables/level_exit_van.gd` so `_done = true` latches ONLY after the optional `validator` Callable approves delivery. Added continuous overlap re-evaluation in `_physics_process()`. Rejected early entries warn once and never consume the trigger. Verified in `test_l01_pilot.tscn` (**75 checks**, exit `0`): early entry (>6 m crate) rejected, duplicate rejected entry stays unlatched, moving crate within 6 m while still overlapping completes L01 exactly once and persists `reboot_resume_scene = s1r_l02`.
- **`UA-01`..`UA-04` + L06/L10 backdrops (`T-024`, RESOLVED):** Processed all 6 user-dropped `raw_art/` PNGs via `tools/sync_user_s1_art.py` (border flood-fill chroma-key, reverse-alpha star watermark removal, height matching). Wired Jashu 7-key ledge addon, left-facing worker walk cycle (+ fixed `flip_h` moonwalk bug!), 6-frame empty-handed Rashid & Kareem `surrender` strips, `DialogueManager`-synced NPC `talk` animations, and new L06/L10 arena panoramas (+ L09 switched to unused `bg_l13_quarry_kiln.png`).
- **`T-023` — Decorative props layer (RESOLVED):** Added validated non-colliding `props` builder in `s1r_level_base.gd` and authored 99 grounded decorative props across L03–L16 via `tools/apply_s1r_production_pass.py`.
- **`T-025` — original 31-clip subset (SUPERSEDED, not full coverage):** The initial selected story-beat clips were replaced by the larger T-029 manifest. Do not treat the old 31-clip pass as proof that every dialogue turn has voice.
- **`T-026` / `T-016` — 11 missing score stems (RESOLVED, TEMP procedural score):** Synthesized 11 distinct 48 kHz stereo looping OGG stems + `score_manifest.json`, eliminated all `l1_harbor_combat.ogg` reuse across L03–L16, and gave every level distinct explore vs combat contrast.
- **`B-001` / `T-004` — `ChapterSelectOverlay` routing (RESOLVED, P1):** Added `GameManager.REBOOT_LEVEL_SCENES` (`1..16`) and `start_reboot_level()`. Replaced legacy 20-card `CHAPTERS` list with exact 16 Season I Reboot chapters (`s1r_l01..s1r_l16`). Locked cards remain disabled with zero pressed connections; unlocked cards launch reboot scenes and update `reboot_resume_scene`. Legacy `GameManager.LEVEL_SCENES` stays unchanged.
- **`B-002` / `T-005` — L01 -> L02 transition lambda errors (RESOLVED, P2):** Root cause in `systems/combat_telegraph_fx.gd` (`spawn_death_dust_puff` / `spawn_explosion_burst` lambdas capturing freed nodes on `SceneTreeTimer` / scene tween). Replaced with node-owned tweens calling `queue_free`. Zero lambda errors across L01 -> L02 and 3-cycle repeated transitions.
- **`B-003` / `T-018` — Legacy `test_m2_step2.tscn` Wing 3 sniper failure (RESOLVED, P2):** Diagnosis proved HP/damage math was intact (`IronWingRifle.max_hp=68`, `pistol_damage_body=20`, `4 x 20 = 80`). Root cause was `Jashu.request_shoot()` calling `_fire_pistol_ray()` without refreshing `_update_aim_direction()` first, so same-frame rapid shots after clearing `_aim_snap_target` fired horizontally from the previous zone and missed the elevated sniper. Fixed in `scenes/player/Jashu.gd` (`_update_aim_direction()` called inside `request_shoot()`). Measured shots: `68 -> 48 -> 28 -> 8 -> 0` (4 body hits, zero balance retuning).
- **`T-020` — Audio teardown ambience & 3D SFX pool cleanup (RESOLVED, P1):** Found `AudioManager.stop_all_ambience()` stopped rain/alarm but left `_amb_a`/`_amb_b` looping when entering Title/L01/L02. Added `include_bed: bool = true` default to `stop_all_ambience()` (`s1r_level_base.gd` passes `false` for seamless same-level retry crossfade) and added `stop_all_sfx_3d()` called from `s1r_level_base._exit_tree()`.
- **Stale L01 VO line `S1_L01_COMIC_02.ogg` (`T-007`):** Updated `tools/gen_shared_v2_assets.py` lines 327 and 378 and regenerated `S1_L01_COMIC_02.ogg` locally (`8.08s`, matching `"Jashu. There are people who may try to take it. Get aboard that barge and recover Crate 09 tonight."`). Bumped scene 2 `duration_sec` in `s1_l01_opening.json` to `8.4`.
- **L02 / campaign dialogue vs prompt overlap:** `hud_main.gd` listens to `DialogueManager.dialogue_started` / `dialogue_ended` and lifts `ContextPill` above the bottom dialogue panel (`offset_top=-140, offset_bottom=-102`) whenever dialogue is showing.
- **Dialogue preempt on instant boss surrender:** Verified fixed in fresh L12 and L16 captures.

## Remaining Open Defects
- **`B-005` / `T-029` — dialogue VO coverage is PARTIAL/OPEN:** The shared branch has a v2 manifest with **152 records** and exact speaker+subtitle fallback in `DialogueManager` and `ComicSequencePlayer`; `AudioManager.play_vo()` reports missing/invalid resources. Independent source audit found remaining correctness gaps:
  - Five L02 comic panels bundle more than one named speaker into one subtitle/one VO record (`comic_l02_end_02`, `comic_l02_open_02`, `comic_l02_open_03`, `comic_l02_seq_01`, `comic_l02_seq_02`). The current renderer plays one speaker profile for the entire panel; character-specific turn-by-turn VO is not achieved.
  - Two distinct L01 Dr. Tariq extraction lines currently share `S1_L01_EXTRACT_GO.ogg`. ChatGPT committed exact-line resolver routing and two generator entries in commits `60e611f` and `5feeae4`; new audio/manifest generation and regression run are still pending.
  - The generator manually lists inline script lines in `INLINE_SCRIPT_LINES`; it does not fully scan all live GDScript callsites. A reproducible source-level inventory and zero-gap QA are pending.
  - Voice-profile audit shows almost all records use only Microsoft David/Zira with rate changes. Enumerate installed free SAPI voices and honestly map what is available; do not claim separate actor voices without distinct profiles.
  - Headless tests validate file load/stream assignment. They cannot prove audible output on the player's device. PC + Android audition remains pending.
  - Keep all current voice assets labelled `TEMP_VO`; final human performances remain D10 work.
- **`T-030` — Anti-speedrun exit lock & multi-wing level expansion (RESOLVED for `L03–L15`):** Enabled `require_enemies_cleared_for_exit: true` on 12 action chapters (`L03–L06`, `L08–L15`). Expanded `L03–L15` from `90–124 m` to `~307–322 m` (`L07` `160 m` breather, `L16` Oath Stone seal finale preserved) with 2 new wings, gated bulkheads, levers, wall-runs/ledges/chains/unstable slabs, traps, caches, 4 checkpoints/level, and **210 total grounded props** (`audit_s1r_pacing.py` `WARNINGS: 0`).

## Pending Manual / Phase 2 Items
1. Real human first-clear vs speedrun timing telemetry (`8–12` / `10–15` / `12–18` min targets) and PC/Android audio audition (`T-028`).
2. Final comic panel art (`L02–L16`) and final human VO recordings (`D10`; current 31 clips are labeled `TEMP_VO` and 11 new music stems are labeled `TEMP_PROCEDURAL_SCORE`).
3. Jashu lacks a dedicated two-handed Crate 09 carry sprite animation (currently carries attached to `CarrySocket`).
4. Boss bar placement during airborne spawn drop slightly overlaps upper silhouette in technical screenshots.

### Review boundaries
- D08 remains protected: never open, read, edit, format, restore, migrate, rename, stage or commit `data/levels/s1_l02.json`.
