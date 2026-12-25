# Antigravity Status Report

**Date:** 2026-12-25
**Task:** CGR-001 Follow-up — Non-Lethal Surrender Presentation, Complete Target Filtering & Regression Tests

## Fixed in This Commit
1. **`scenes/player/Jashu.gd`:** Added shared `_is_enemy_targetable(en)` excluding `is_dead` and `is_surrendered`. Applied across `get_locked_target()`, `get_valid_lock_targets()`, `_update_aim_direction()`, `_find_screen_snap_enemy()`, `_try_snap_target_by_ray_dir()`, `_emit_reticle()`, `_find_auto_aim_target()` (both loops), `_find_quick_tap_bg_target()` (all 3 loops), `_find_executable_target()`, `_perform_slash_hit()`, `_find_point_blank_enemy()`, `_apply_pistol_hit_on_collider()`, and `_fire_pistol_ray()`. Stale `_locked_target` and `_aim_snap_target` references now clear immediately when surrendered or invalid.
2. **`scenes/enemies/boss_duelist.gd`:** Added provisional disarm/surrender presentation with zero death animation, dust puff, or death SFX: lowered/bowed torso tween (`position:y -0.18`, `scale.y 0.87`, `rotation_degrees.z ±11°`), persistent muted non-hostile tint (`is_surrendered` guard in `_physics_process()`), dropped metallic sabre (`DroppedWeapon_Rashid`) or pistol (`DroppedWeapon_Kareem`) prop bouncing onto the floor, cleanup in `reset_boss()`, and explicit `_used_death_path` regression flag.
3. **`scenes/levels/s1_reboot/s1r_level_base.gd`:** Replaced instant worker teleport in `_escort_workers_to_capture_boss()` with smooth parallel tweening from current worker positions to capture formation (`[-1.55, 1.55, 2.85]`), cancelling stale lever-free tweens, flipping workers to face Rashid on arrival, gating `workers_capture_arrived` and `rashid_captured_by_workers` on completion, raising `"DISARMED & CAPTURED"` to `y=3.05`, and adding `"STANDS DOWN"` sign above surrendered Kareem in L16.
4. **`tests/test_s1_reboot_campaign.gd`:** Expanded from 221 to **275 checks** (`EXIT=0`):
   - Shared `_verify_surrendered_untargetable()` tested on both L12 Rashid and L16 Kareem (locks before surrender; clears stale refs; excluded from all target/snap/auto-aim/BG/point-blank/executable/screen-snap loops; post-surrender melee, bullet, pistol-ray, and `request_shoot()` leave `hp == 1`, `is_dead == false`, `_used_death_path == false`).
   - L12 pulls real `l12_cell_lever` via `trigger_active_interaction()` (skipped in generic loop), verifies `CellGate` opens and workers move into yard, asserts workers do NOT teleport on frame 0 when Rashid surrenders, confirms Tariq warning logged, awaits arrival tween and checks all 3 formation offsets, dropped sabre, and lowered pose.
   - L15 verifies Kareem has zero active blocking `CollisionObject3D`, follows Jashu forward, damages intended enemy, and deals zero friendly damage.
   - L16 verifies `OathGate` starts locked and opens on surrender, Kareem lowered pose + dropped pistol + `"STANDS DOWN"` sign + exact 3-knock Oath Stone echo.
5. **Fresh Tests & GPU Captures (`1280x720`, `gl_compatibility`):** All 7 suites exit `0` (`test_s1_reboot_campaign` **275**, `test_m4_l15`, `test_m4_l20`, `test_polish_fixes` **39**, `test_l01_pilot` **68**, `test_l02_reboot` **66**, `test_l01_to_l02_progression` **41** with 2 pre-existing nonfatal lambda errors). Updated `AI_BRIDGE/VISUAL_REVIEW/canon_l12_rashid_captured.png` and `canon_l16_kareem_surrender.png` after tweens complete; both visually show the Tariq/Oath Stone lines, lowered poses, dropped weapons, and L12 surrounding workers.

## Provisional Art Notes (Phase 2)
- L12 workers reuse `hold_worker_sheet.png` provisionally.
- Surrendered `boss_duelist.gd` still holds `stagger` frame 0 provisionally, so the 2D character frames still depict weapons in hand despite the lowered/bowed tween and dropped weapon prop on the floor; dedicated empty-handed surrender/kneel frames belong in Phase 2.
- Dropped weapon props use lightweight `MeshInstance3D` primitives provisionally; Kareem's flat dark pistol reads small on the stone floor.

## D08 Verification
- `data/levels/s1_l02.json` was NEVER opened, read, edited, formatted, restored, migrated, renamed, or staged.
- Its local modified state (` M data/levels/s1_l02.json`) remains preserved.
