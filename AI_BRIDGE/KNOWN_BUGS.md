# Known Bugs & Deferred Polish Items

## Minor Technical Bugs
None open in the active Season I Reboot code suites (`B-001`, `B-002`, `B-003` all resolved on 2026-12-25).

## Resolved Recently (2026-12-25)
- **`B-001` / `T-004` — `ChapterSelectOverlay` routing (RESOLVED, P1):** Added `GameManager.REBOOT_LEVEL_SCENES` (`1..16`) and `start_reboot_level()`. Replaced legacy 20-card `CHAPTERS` list with exact 16 Season I Reboot chapters (`s1r_l01..s1r_l16`). Locked cards remain disabled with zero pressed connections; unlocked cards launch reboot scenes and update `reboot_resume_scene`. Legacy `GameManager.LEVEL_SCENES` stays unchanged.
- **`B-002` / `T-005` — L01 -> L02 transition lambda errors (RESOLVED, P2):** Root cause in `systems/combat_telegraph_fx.gd` (`spawn_death_dust_puff` / `spawn_explosion_burst` lambdas capturing freed nodes on `SceneTreeTimer` / scene tween). Replaced with node-owned tweens calling `queue_free`. Zero lambda errors across L01 -> L02 and 3-cycle repeated transitions.
- **`B-003` / `T-018` — Legacy `test_m2_step2.tscn` Wing 3 sniper failure (RESOLVED, P2):** Diagnosis proved HP/damage math was intact (`IronWingRifle.max_hp=68`, `pistol_damage_body=20`, `4 x 20 = 80`). Root cause was `Jashu.request_shoot()` calling `_fire_pistol_ray()` without refreshing `_update_aim_direction()` first, so same-frame rapid shots after clearing `_aim_snap_target` fired horizontally from the previous zone and missed the elevated sniper. Fixed in `scenes/player/Jashu.gd` (`_update_aim_direction()` called inside `request_shoot()`). Measured shots: `68 -> 48 -> 28 -> 8 -> 0` (4 body hits, zero balance retuning).
- **`T-020` — Audio teardown ambience & 3D SFX pool cleanup (RESOLVED, P1):** Found `AudioManager.stop_all_ambience()` stopped rain/alarm but left `_amb_a`/`_amb_b` looping when entering Title/L01/L02. Added `include_bed: bool = true` default to `stop_all_ambience()` (`s1r_level_base.gd` passes `false` for seamless same-level retry crossfade) and added `stop_all_sfx_3d()` called from `s1r_level_base._exit_tree()`.
- **Stale L01 VO line `S1_L01_COMIC_02.ogg` (`T-007`):** Updated `tools/gen_shared_v2_assets.py` lines 327 and 378 and regenerated `S1_L01_COMIC_02.ogg` locally (`8.08s`, matching `"Jashu. There are people who may try to take it. Get aboard that barge and recover Crate 09 tonight."`). Bumped scene 2 `duration_sec` in `s1_l01_opening.json` to `8.4`.
- **L02 / campaign dialogue vs prompt overlap:** `hud_main.gd` listens to `DialogueManager.dialogue_started` / `dialogue_ended` and lifts `ContextPill` above the bottom dialogue panel (`offset_top=-140, offset_bottom=-102`) whenever dialogue is showing.
- **Dialogue preempt on instant boss surrender:** Verified fixed in fresh L12 and L16 captures.

## Deferred Visual Redesign & External Items (Phase 2)
1. **T-016 Missing score stems (`assets/audio/music/` has 19 tracks):** L05 `l5_pyramid_combat`, L08 `l8_red_pyramid_combat`, L09 `l9_obelisk_combat`, L10 `boss_gunship_rig`, L11 `l11_barge_combat`, L12 `l12_prison_explore` + `boss_rashid`, L13 `l13_sinai_combat`, L14 `l14_mine_combat`, L15 `l15_shrine_combat`, L16 `l16_summit_approach`. L05/L08/L09/L13 still temporarily reuse `l1_harbor_combat.ogg`; ambience beds are separate and do not replace score.
2. Zero capsule NPC stand-ins remain across L03–L16 (`L04`/`L11`/`L15` Kareem, `L07`/`L13` Khaled, `L07`/`L16` Nour, `L12` workers use real sheets). `hold_worker_sheet_meta.json` still lacks a `walk` animation (`UA-02` requested in `USER_ASSET_REQUESTS.md`).
3. Surrendered duelist pose currently holds `stagger` frame 0 provisionally with a lowered/bowed tween and dropped `MeshInstance3D` weapon prop on the floor; empty-handed surrender frames (`UA-03`, `UA-04`) requested in `USER_ASSET_REQUESTS.md`.
4. L02–L16 custom comic panel art and final VO recordings are not started (`vo_path: ""`, backdrops reused).
5. Jashu lacks a dedicated two-handed Crate 09 carry sprite animation (currently carries attached to `CarrySocket`).
6. Boss bar placement during airborne spawn drop slightly overlaps upper silhouette in technical screenshots.
7. Manual playtest verification and live PC/Android audio audition across L01–L16 have not yet been performed by the user.

### Review boundaries
- D08 remains protected: never open, read, edit, format, restore, migrate, rename, stage or commit `data/levels/s1_l02.json`.


## Confirmed L01 crate-delivery trigger defect — B-004 (2026-12-25, P0)

**User-observed failure:** After clearing all final enemies, the player goes to the van without the crate (or before it is within range), then later picks up/retrieves Crate 09 and the level does not advance to L02.

**Source-confirmed likely root cause:**
- scenes/interactables/level_exit_van.gd _on_body_entered() sets _done = true and then emits exit_reached.
- L01's callback in s1r_l01_pier_nine.gd may reject the attempt if is_carrying_crate_09() is false and the crate is farther than six metres.
- The rejection returns, but the van trigger is already latched. If the player is still overlapping, there is no second body_entered after pickup; completion never fires.
- This is a source-review finding consistent with the user report; Antigravity must reproduce in Godot and capture runtime evidence.

**Required fix:** Track the player while inside the van Area and re-evaluate delivery readiness until successful completion; alternatively expose an explicit retry/reset/ready callback. Set the one-shot latch only after valid delivery/completion, not before validation. Preserve extraction gate, enemy-clear requirements, one unique Crate 09, safe drop, crate transform and six-metre rule. Do not secretly teleport the crate.

**Mandatory regression:** Defeat all final enemies → enter van with crate missing/out of range → see warning and remain uncompleted → pick up/retrieve crate while still in/near trigger → delivery completes without requiring a leave/re-enter trick → exactly one save/completion → reboot_resume_scene points to reboot L02 → Next/Continue loads reboot L02. Also test carrying on entry, crate within range, crate >6m, leave/re-enter, multiple body-entered events and reload.

**Status:** Confirmed source-level root cause; not yet fixed or runtime-reproduced in ChatGPT's environment. Do not mark resolved until Antigravity commits the fix and passing logs.
