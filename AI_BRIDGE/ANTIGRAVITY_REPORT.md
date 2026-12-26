# Antigravity Status Report

**Date:** 2026-12-25
**Task:** T-033 — Comic-to-Game Visual Parity Audit, Crosswalk, Gap List & Phase B Reuse/Retune (`L01–L16`)

## Completed & Verified
1. **Crosswalk & Gap List (`AI_BRIDGE/COMIC_GAME_ASSET_CROSSWALK.md`, `AI_BRIDGE/COMIC_GAME_VISUAL_GAP_LIST.md`):**
   - Inspected all **77** comic panels (`assets/comics/season_1/level_01..level_16/*.webp`), **22** backgrounds, **55** props, **4** NPC sheets, **14** enemy/boss sheets, and **2** player sheets against live `1280x720` `gl_compatibility` runtime captures.
   - Logged **1 A-priority gap**: missing `assets/comics/season_1/level_09/opening_02.webp` (falls back to `bg_l10_aswan_quarry.png`).
   - Logged B/C items honestly (Kareem ally walk strip, erased-face statue variant, L04 amber vs L08 cyan shard note, Sand Warden `roar` alias note, gunship wrecked overlay, daylight Nile plate, vertical mine timber beam, minor enemy windup frames, NPC walk strips).
2. **Phase B Reuse & Retune Fixes (`systems/backdrop_layer.gd`, `scenes/levels/s1_reboot/s1r_level_base.gd`, `tools/apply_t033_visual_parity.py`, `data/season_1_reboot/levels/s1r_l03..l16.json`, `tests/test_s1_production_assets.gd`):**
   - **L09:** Swapped lava-furnace `bg_l13_quarry_kiln.png` -> open-air pink-granite `bg_l10_aswan_quarry.png` (exact match to L09 comic).
   - **L11:** Swapped dry-pit `bg_l11_pink_stone_echo.png` -> Nile river `bg_l12_barge_on_nile.png` (eliminated ocean-over-quarry clash).
   - **L16:** Added `configure_visual_parity()` in `BackdropLayer` and tuned `bg_l20_oath_stone.png` (`scale=0.66, y_offset=-9.8`) so the **Black Solar Eclipse** appears cleanly behind the Oath Stone and Kareem duel. Re-grounded `prop_oath_stone.png` (`+0.36 m` flush).
   - **Doors & Crates:** Swapped 5 flat `prop_tomb_door.png` (`L05` x2, `L06` x3) -> angled `prop_tomb_door_side.png`. Swapped 3 L03 viaduct wood crates -> `prop_shipping_barrels.png`. Downscaled oversized `prop_wood_support.png` (`0.0028` waist height) across `L04`, `L07`, `L09`, `L10`, `L11`, `L14`.
   - **Per-Level Lighting, Material Tints & Biome Exits:** Applied `meta.visual_parity` across all 14 levels (`WorldEnvironment`, `SunLight`, `_zone_lights`, floor/wall tints, exit prop: `prop_metro_train`, `prop_exit_zodiac_boat`, `prop_escape_van`, `prop_blast_shutter_side`, `prop_iron_gate_side`, `prop_tomb_arch_exit`).
3. **Paired Comic-vs-Game Captures (`AI_BRIDGE/VISUAL_REVIEW/`):**
   - `t033_before_after_highlights.png` (L03, L05, L09, L11, L14, L16)
   - `t033_paired_act1_L01_L04.png`, `t033_paired_act2_L05_L08.png`, `t033_paired_act3_L09_L12.png`, `t033_paired_act4_L13_L16.png` (64 post-fix `1280x720` frames).

## Verification (`gl_compatibility` Headless)
- `test_s1_production_assets.tscn`: **1119 checks**, exit `0`.
- `test_s1_audio_pack.tscn`: **290 checks**, exit `0`.
- `test_dialogue_and_audio.tscn`: **98 VO / 32 SFX / 12 UNITS / 20 LEVELS**, exit `0`.
- `test_l01_pilot.tscn`: **75 checks**, exit `0`.
- `test_l02_reboot.tscn`: **66 checks**, exit `0`.
- `test_l01_to_l02_progression.tscn`: **75 checks**, exit `0`.
- `test_t022_real_puzzles.tscn`: **26 checks**, exit `0`.
- `test_aaa_pass1.tscn`: **PASS** (`run_hip_spread=0.68 px`), exit `0`.
- `test_s1_reboot_campaign.tscn`: **356 checks**, exit `0`.
- `tools/audit_s1r_pacing.py`: **WARNINGS: 0**.

## Safety Verification
- `data/levels/s1_l02.json` untouched (`D08`). `jashu_sheet.png` untouched. `user_approved` remains `false`. Live PC/Android audio playback remains pending user playtest.


## T-034 — Generated Season 1 Sound Pack Removal

**Status:** Runtime/source cleanup and asset deletion pushed; post-removal Godot tests and live platform audition are still pending.

- Removed all **102** files from `assets/audio/generated_s1/` (50 generated OGG effects, 50 import sidecars, manifest and import README) and deleted `tools/generate_s1_audio_pack.py`.
- Removed the 50 generated `s1_*` IDs from `AudioManager.SFX_PATHS`.
- Removed generated effect dispatches from `s1r_level_base.gd` and the generated surface-specific footstep map from `Jashu.gd`.
- Preserved original orchestral music, voice-over/dialogue, subtitles and existing core gameplay/UI SFX.
- Preserved the L16-only three-knock story event by routing it through the existing `crate_knock_three.wav` recording using `oath_stone_three_knocks`; the rhythm remains the same as Pier Nine.
- Added an 8 dB SFX-bus duck while VO is active, in addition to the existing Music/ambience duck, to prevent remaining effects from masking spoken story lines.
- Rewrote `tests/test_s1_audio_pack.gd` to assert that the generated pack is absent and that core music, VO, legacy SFX and the L16 knock event remain available.
- Commits: `3af9fcdf`, `5d362292`, `50838025`, `de830e98`, `67bf4857`, plus documentation commits.

## Batch 1 Stability & Post-T-034 Verification (Local, Uncommitted)

**Status:** Complete locally and verified across all 11 Godot suites (`EXIT=0`, `ERR=0`, zero timeouts). Not pushed. `user_approved: false`.

### Root Causes Found & Fixed
1. **T-034 Parse Errors (`scenes/levels/s1_reboot/s1r_level_base.gd`):** Removed empty audio-only `if/elif` block (lines 1761-1764) and empty `if is_finale/else` block (lines 2087-2089), and fixed indentation before `oath_stone_three_knocks` (line 1953). Preserved L16 three-knock Oath Stone guard.
2. **Stale Checkpoint vs Restart Lifecycle (`SaveManager.gd`, `CheckpointManager.gd`, `GameManager.gd`, `s1r_l01_pier_nine.gd`, `s1r_l02_hall_of_erased_faces.gd`, `s1r_level_base.gd`):** `CheckpointManager.activate_checkpoint()` persisted `active_checkpoint_id` on disk, and fresh loads / restarts never cleared it. Added `clear_level_checkpoints()` and `clear_all_checkpoints()`, cleared level checkpoints on fresh `_ready()`, `restart_level()`, `start_reboot_level()`, `start_level()`, `continue_game()`, `complete_level()`, and `start_new_game()`. Unified L01 zone checkpoints (`l01_dock_board`, `l01_cargo_hold`, `l01_stern_extract`) through `CheckpointManager.activate_checkpoint()` so the newest checkpoint always wins. Routed `ReplayBtn` across L01/L02/Base through `GameManager.restart_level()`.
3. **Enemy Death Counter & Gate Persistence (`s1r_l01_pier_nine.gd`, `s1r_l02_hall_of_erased_faces.gd`, `s1r_level_base.gd`, `GameManager.gd`):** Replaced anonymous decrements with unique `enemy_id` meta (`COMBAT1_IDS`, `FINAL_IDS`, `INTRUDER_IDS`, `_gate_required_enemy_ids`) backed by idempotent `GameManager.record_enemy_defeated()` and persistent `GameManager.record_gate_opened()`. Revisit/respawn keeps cleared gates open (`collision_layer = 0`); `restart_level()` resets both.
4. **3-Life System & Game Over (`GameManager.gd`, `Jashu.gd`, `ui/death_screen.gd`, `ui/hud_main.gd`):** Added `MAX_LIVES = 3`, `lives_changed`, `_life_death_lock`, `player.revive_at_position()` (100% HP + 1.2s i-frames), non-overlapping HUD `LivesBadge`, and dual-mode `DeathScreen` (Respawn at Checkpoint when `lives > 0`; Game Over with Restart Level / Main Menu when `lives == 0`).

### Exact Files Modified/Added (Batch 1 + Prior Local Climbing Fix)
- `autoloads/SaveManager.gd`, `autoloads/CheckpointManager.gd`, `autoloads/GameManager.gd`
- `scenes/player/Jashu.gd`, `ui/death_screen.gd`, `ui/hud_main.gd`
- `scenes/levels/s1_reboot/s1r_level_base.gd`, `scenes/levels/s1_reboot/s1r_l01_pier_nine.gd`, `scenes/levels/s1_reboot/s1r_l02_hall_of_erased_faces.gd`
- `tests/test_batch1_stability.gd`, `tests/test_batch1_stability.tscn`, `tests/test_l02_reboot.gd`
- `AI_BRIDGE/VISUAL_REVIEW/batch1_hud_lives.png`, `batch1_death_respawn.png`, `batch1_game_over.png`
- `AI_BRIDGE/TEST_RESULTS.md`, `AI_BRIDGE/ANTIGRAVITY_REPORT.md`
- Prior local climbing fix retained uncommitted: `assets/sprites/player/jashu_ledge_addon_sheet.png`, `jashu_ledge_addon_meta.json`, `scenes/interactables/climbable_ledge.gd`, `tools/update_jashu_ledge_addon.py`, `AI_BRIDGE/VISUAL_REVIEW/ledge_fix_01..05.png`.

### Remaining / Not Run
- PC & Android live audio audition: `NOT RUN`.
- `data/levels/s1_l02.json` untouched (`D08`). `jashu_sheet.png` untouched. `assets/audio/generated_s1/` remains removed. No commits/pushes made.
- Minor polish note: `AimReticle` renders over `DeathScreen` corner diamond because `DeathScreen` sits below `HudMain` layer 10.
- Next queued batches pending user approval: **Batch 2 (Difficulty System: EASY/MEDIUM/HARD)** and **Batch 3 (L01-L04 Comic Parity incl. Amber L04 Shard 1 / Cyan L08 Shard 2)**.

**Not verified on device:** PC/Android live audio output. `user_approved: false`.

## Batch 2 — Difficulty System, AimReticle Fix & Trap Audio Gating (Local, Uncommitted)

**Status:** Complete locally and verified across all **14** Godot test suites (`EXIT=0`, `ERR=0`, zero timeouts). Not pushed. `user_approved: false`.

### Changes Delivered
1. **Batch 1 Reticle Fix (`ui/components/aim_reticle.gd`, `ui/hud_main.gd`):** Added `set_suppressed(bool)` to `AimReticle`. `HudMain.set_modal_overlay_active()` now suppresses reticle and sniper beacon while blocking modals (`DeathScreen`, `PauseMenu`, `SettingsMenu`) are open, and restores visibility on close without breaking gameplay input. Verified visually in `batch2_death_no_reticle.png`.
2. **Trap Proximity & Novel Audio Gating (`autoloads/AudioManager.gd`, 7 trap scripts, `s1r_l01_pier_nine.gd`):** Added `AudioManager.play_sfx_near(world_pos, sfx_id, max_dist, pitch_jitter, base_db)` with smooth distance attenuation (`14m-18m`). Automatically suppresses trap audio when paused, during spoken dialogue (`DialogueManager.is_showing`), or when player physics is disabled during opening/ending comics. Routed `floor_spike_trap.gd`, `pendulum_blade_trap.gd`, `crusher_gate.gd`, `falling_stone_trap.gd`, `crumbling_slab.gd`, `rolling_boulder_trap.gd`, `timed_pressure_plate.gd`, and L01 steam vents through `play_sfx_near()`.
3. **Centralized Difficulty Config (`systems/difficulty_config.gd`, `SaveManager.gd`, `GameManager.gd`, all 12 enemy scripts, `loot_chest.gd`):**
   - Single source of truth: `EASY` (`0.75/0.70/0.85/1.25/1.25`), `MEDIUM` default (`1.00` all), `HARD` (`1.25/1.35/1.15/0.85/0.80`).
   - Captures unscaled base stats once in `_diff_base_stats` / `_diff_base_chest` metadata so multipliers NEVER compound on respawn, reload, or repeated calls.
   - Bosses (`boss_duelist`, `boss_sand_warden`, `boss_gunship_rig`) apply `DifficultyConfig` AFTER `apply_boss_tuning()`, preserving special behaviors and L12/L16 non-lethal canon.
   - Fixed campaign `CoinPickup` values stay untouched to preserve D11/D12 economy invariants; enemy `gold_drop`/`ammo_drop` and `LootChest` `gold_reward`/`ammo_reward` scale cleanly.
   - Live stat samples (L01):
     - EASY: Chief `135 HP / 13 dmg / 75g,8a`, Guard `60 HP / 8 dmg / 9.35m / 1.25x`, Sniper `51 HP / 18.70m / 3.00s`.
     - MEDIUM: Chief `180 HP / 18 dmg / 60g,6a`, Guard `80 HP / 12 dmg / 11.00m / 1.00x`, Sniper `68 HP / 22.00m / 2.40s`.
     - HARD: Chief `225 HP / 24 dmg / 48g,5a`, Guard `100 HP / 16 dmg / 12.65m / 0.85x`, Sniper `85 HP / 25.30m / 2.04s`.
4. **Difficulty UI (`ui/difficulty_select_overlay.tscn/.gd`, `ui/title_screen.gd`, `ui/pause_menu.tscn/.gd`, `ui/settings_menu.tscn/.gd`):**
   - New Game opens sculpted Egyptian 3-card picker defaulting to `MEDIUM`. Cancelling (`BACK` / `ESC`) preserves existing save data untouched.
   - `PauseMenu` shows `DIFFICULTY: EASY / MEDIUM / HARD` badge synced with `SaveManager.settings_changed`.
   - `SettingsMenu` exposes `Difficulty` selector synced and persisted cleanly across saves and levels.
5. **Regression Tests:** Added `tests/test_batch2_difficulty.tscn/.gd` (**49 checks**, `EXIT=0`, `ERR=0`). All 14 suites pass (`EXIT=0`, `ERR=0`).

### Safety & Remaining Notes
- `data/levels/s1_l02.json` untouched (`D08`). `jashu_sheet.png` untouched. `assets/audio/generated_s1/` remains removed. Nothing pushed. `user_approved: false`.
- PC & Android live audio audition and physical mobile layout test: `NOT RUN`.
- Note: `CoinPickup` values stay fixed (`10` each) per D11/D12 economy design; only enemy drops and `LootChest` gold/ammo rewards scale.
- Note: Existing `s1_l01..l20` legacy level scripts outside reboot weren't modified except through the shared 12 enemy scripts and `LootChest`.
- Stopped for Batch 2 review before starting Batch 3 (L01-L04 comic parity incl. Amber L04 Shard 1 / Cyan L08 Shard 2).

## Consolidated Sweep Complete — L12 Fix, Visual Parity & Full Review Package

**Status:** All autonomous technical, L12 combat, difficulty, reticle, trap audio, amber Shard 1, spike trap bar, sniper perch grounding, and L13 overlap fixes are complete and verified across **15/15 Godot test suites (`EXIT=0`, `ERR=0`)**. Nothing pushed. `user_approved: false`.
**Full Review Package:** `AI_BRIDGE/FINAL_CONSOLIDATED_REVIEW.md`
- Contact sheet: `AI_BRIDGE/VISUAL_REVIEW/final_contact_sheet_L01_L16.png`
- Before/after sheet: `AI_BRIDGE/VISUAL_REVIEW/final_before_after_fixes.png`
- Safety intact: `data/levels/s1_l02.json` untouched (`D08`), `jashu_sheet.png` untouched, `assets/audio/generated_s1/` absent.


## Final Production Directive — Full L01–L16 Traversal, L05/L06 Interior Fix & Trap Alignment

**Status:** Complete locally (uncommitted pending creator review). Pushed baseline commit: `7dc394c`. `data/levels/s1_l02.json` untouched (`D08`). `user_approved: false`.

### Key Deliverables
- Report + 11-field prompt pack (`MG-01`..`MG-10`): [FULL_L01_L16_VISUAL_TRAVERSAL_AND_ASSET_REQUESTS.md](file:///d:/JAHU%20THE%20TRESURE%20HUNTING%20GAME%20PROJECT%20WITH%20ANTIGRAVITY/AI_BRIDGE/FULL_L01_L16_VISUAL_TRAVERSAL_AND_ASSET_REQUESTS.md)
- 44-zone contact sheet: [final_traversal_contact_sheet.png](file:///d:/JAHU%20THE%20TRESURE%20HUNTING%20GAME%20PROJECT%20WITH%20ANTIGRAVITY/AI_BRIDGE/VISUAL_REVIEW/final_traversal_contact_sheet.png)
- L05/L06 interior proof: [l05_l06_interior_fix_proof.png](file:///d:/JAHU%20THE%20TRESURE%20HUNTING%20GAME%20PROJECT%20WITH%20ANTIGRAVITY/AI_BRIDGE/VISUAL_REVIEW/l05_l06_interior_fix_proof.png)
- Trap alignment proof: [trap_alignment_proof.png](file:///d:/JAHU%20THE%20TRESURE%20HUNTING%20GAME%20PROJECT%20WITH%20ANTIGRAVITY/AI_BRIDGE/VISUAL_REVIEW/trap_alignment_proof.png)

### Code & Asset Fixes Applied
- Per-zone backdrop switching (`systems/backdrop_layer.gd`, `systems/foreground_parallax_layer.gd`, `scenes/levels/s1_reboot/s1r_level_base.gd`).
- `s1r_l05.json`: Exterior `bg_l5_bent_pyramid.png` -> `L05_EntryArch` -> `bg_l7_the_angle_breaks.png` (`18..122`) -> `bg_l6_two_doors.png` (`122+`).
- `s1r_l06.json`: Clean Sand Warden rear doorway (`L06_ReliefClaw` moved `54.0 -> 41.5`) -> `bg_l6_two_doors.png` (`106+`).
- `s1r_l14.json` / `s1r_l15.json`: Wired `bg_l18_turquoise_cave.png`.
- `s1r_l16.json`: Moved `s1r_l16_cp_1` `14.0 -> 8.0` to clear `SummitOverlook`.
- `pendulum_blade_trap.gd` + `prop_pendulum_blade.png` (`0.00°` plumb, crossbar + rear post, hitbox aligned, clearance raised).
- `floor_spike_trap.gd` (removed black `BoxMesh`, flush steel slot, `0.42` region crop).
- `falling_stone_trap.gd`, `timed_pressure_plate.gd`, `CounterweightSlab` chain, floor-flush `"pressure"` sprite, stone ancient `ClimbableLedge` material.
- 24 props despilled + `640,000+` hidden neon-green RGB mipmap pixels cleaned.


## Creator Asset Integration & P0 Jashu Scale Consistency

**Status:** Complete locally (uncommitted pending creator review). Locked `jashu_sheet.png` SHA256 unchanged (`484FF2044F2FCE88DED1730FF223B2BDB1577FCC99AE50146B8FD25F6DACC7D3`). D08 untouched. `user_approved: false`.
- **15 creator assets integrated** (sparkle watermarks removed, `nour_walk_scan_strip.png` keyed, all wired + reimported in Godot).
- **P0 Jashu scale fix:** Added `ANIM_VISUAL_SCALE_NORM` across all 24 animation states in `scenes/player/Jashu.gd`, clamped `_pulse_squash()` to `±1.5%`, aligned `camera_wall_run_z_offset = 11.5` in `resources/tuning_config.gd`, anchored boot baseline `BOOT_BASELINE_OFFSET_Y + BASE_SPRITE_Y * eff_sy`.
- **Added test:** `tests/test_jashu_scale_consistency.tscn/.gd` (67 checks PASS).
- **Unresolved assets:** `B-05`, `MG-01`, `MG-02`, `MG-03`, `MG-04`, `MG-05`, `MG-07`, `MG-10`.

## Updated `MG-01..MG-05` Asset Integration (2026-12-26)

**Status:** Complete locally (uncommitted pending creator review). D08 untouched. `jashu_sheet.png` SHA256 unchanged (`484FF2044F2FCE88DED1730FF223B2BDB1577FCC99AE50146B8FD25F6DACC7D3`). `user_approved: false`.
- Installed, reimported, captured, and visually verified **5 assets** (`MG-01` `bg_l01_cargo_hold_interior.png`, `MG-02` `bg_l04_ship_vault_interior.png`, `MG-03` flat 9-spike `prop_spike_trap.png` with full `1.0` reveal, `MG-04` clean dead-center `prop_pendulum_blade.png`, `MG-05` flat `prop_pressure_plate.png`).
- Proof sheet: [new_5_mg_proof_sheet.png](file:///d:/JAHU%20THE%20TRESURE%20HUNTING%20GAME%20PROJECT%20WITH%20ANTIGRAVITY/AI_BRIDGE/VISUAL_REVIEW/new_5_mg_proof_sheet.png).
- Minor note: L01 dark-blue corrugated shipping wall covers the right half of `bg_l01_cargo_hold_interior.png` behind Crate 09.
- All 5 affected regression suites passed (`EXIT=0`, `ERR=0`): `test_l01_pilot` (`75`), `test_l12_fixes` (`20`), `test_pop_traps_and_quit_scare`, `test_s1_reboot_campaign` (`356`), `test_s1_production_assets` (`1131`).
- Remaining optional assets only: `MG-07`, `MG-10`, `B-05`. Also noted newer hashed `cultist_brute_windup_strip_67f7df9b.png` in `raw_art/STORY NOVELS/` (windup strips remain staged).
