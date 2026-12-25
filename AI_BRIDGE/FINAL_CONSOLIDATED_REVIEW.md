# Final Consolidated Review Package — Season 1: THE SECOND CROWN

**Branch:** `ai/season1-production` (HEAD `d6f3fa7` + local uncommitted fixes, not pushed)  
**Engine:** Godot `4.7.2.stable.official.ed1daf0bf` | **Renderer:** `--rendering-method gl_compatibility`  
**Status:** `user_approved: false` | **D08 Protected File:** `data/levels/s1_l02.json` untouched  
**Audio Pack:** `assets/audio/generated_s1/` remains removed (`T-034`)  
**Player Atlas:** `assets/sprites/player/jashu_sheet.png` untouched (`2048x2048`, `8x8`, `Y=246`)

---

## 1. Visual Review Sheets

- **Full L01–L16 Contact Sheet (Comic Left | Live Godot Right):** [final_contact_sheet_L01_L16.png](VISUAL_REVIEW/final_contact_sheet_L01_L16.png)
- **Before vs After Consolidated Fixes:** [final_before_after_fixes.png](VISUAL_REVIEW/final_before_after_fixes.png)
  1. `DeathScreen` AimReticle overlap removed.
  2. L04 Shard 1 recolored cyan -> confirmed **AMBER** (`final_l04.png`); L08 Shard 2 confirmed **CYAN**.
  3. L12 FloorSpikeTrap neon yellow `warn_bar` removed -> subtle ember sprite pulse.
  4. L12 Sniper perch post grounded (`-2.6 m` below deck) + stuck `CAPTAIN RASHID` boss bar hidden outside `34 m`.
- **Difficulty UI & Comparisons:**
  - [batch2_difficulty_select.png](VISUAL_REVIEW/batch2_difficulty_select.png)
  - [batch2_pause_menu.png](VISUAL_REVIEW/batch2_pause_menu.png)
  - [batch2_settings_menu.png](VISUAL_REVIEW/batch2_settings_menu.png)
  - [batch2_diff_easy.png](VISUAL_REVIEW/batch2_diff_easy.png)
  - [batch2_diff_medium.png](VISUAL_REVIEW/batch2_diff_medium.png)
  - [batch2_diff_hard.png](VISUAL_REVIEW/batch2_diff_hard.png)

---

## 2. Remaining Missing Assets (Genuine Gaps Only)

| Priority | ID | Asset / Gap | Path / Target | Status |
|---|---|---|---|---|
| **A** | **A-01** | L09 comic panel 2 (`opening_02.webp`) | `assets/comics/season_1/level_09/opening_02.webp` | Missing from `raw_art/`; falls back to `bg_l10_aswan_quarry.png` |
| **B** | **B-01** | Kareem ally walk strip (L15) | `assets/sprites/enemies/boss_kareem_walk_strip.png` | Currently slides using `ally_idle` |
| **B** | **B-02** | Erased-face museum statue variant (L02) | `assets/sprites/props/prop_museum_statue_erased.png` | Uses gilded intact face statue |
| **B** | **B-04** | Sand Warden dedicated roar frames (L06) | `assets/sprites/enemies/boss_sand_warden_sheet.png` | Aliased cleanly to `stagger` |
| **B** | **B-05** | Gunship Rig wrecked hull overlay (L10) | `assets/sprites/enemies/boss_gunship_rig_wrecked.png` | Uses single clean hull sprite |
| **B** | **B-06** | Daylight Nile barge backdrop plate (L11) | `assets/textures/backgrounds/bg_l11_nile_barge_day.png` | Uses dusk `bg_l12_barge_on_nile.png` |
| **B** | **B-07** | Vertical timber mine post prop (L04,L07,L09–L11,L14) | `assets/sprites/props/prop_mine_timber_post.png` | Existing `prop_wood_support.png` is a crate |
| **B** | **B-08/B-09** | Extra enemy windup & NPC walk strips | `assets/sprites/enemies/*`, `npcs/*` | Functional fallbacks active |
| **C** | **C-01..C-05** | Claw-mark/wrapped mural decals, L07 canvas tent, L13 cup | Optional polish | Non-blocking |

*Resolved:* **B-03** (L04 Shard 1 = **AMBER**, L08 Shard 2 = **CYAN**).

---

## 3. Gameplay Bug & Regression Summary

1. **T-034 Parse Errors (`s1r_level_base.gd`):** Fixed empty audio `if/elif`, empty `if is_finale/else`, and bad indentation before `oath_stone_three_knocks`.
2. **Checkpoint vs Restart Lifecycle (`SaveManager`, `CheckpointManager`, `GameManager`, L01, L02, Base):** Fresh loads & Restart Level now clear persisted checkpoints and spawn at origin with 3 lives; normal death respawns at active checkpoint keeping defeated enemies & opened gates intact.
3. **Enemy Death Counter & Gate Persistence:** Unique `enemy_id` metadata and idempotent `record_enemy_defeated()` / `record_gate_opened()` prevent duplicate-kill skips or re-closing gates.
4. **3-Life System & Game Over:** Added `LivesBadge` (`LIVES X/3`), `player.revive_at_position()` (100% HP, 1.2s i-frames), respawn modal, and Game Over modal.
5. **AimReticle Modal Overlap:** Added `AimReticle.set_suppressed(bool)` tied to `HudMain.set_modal_overlay_active()` so DeathScreen, Pause, and Settings buttons are unobstructed.
6. **Trap Audio Throughout Gameplay & Novel:** Added `AudioManager.play_sfx_near()` gating all 7 trap scripts and L01 steam vents to active gameplay within `14–18 m`, silencing them during pause, spoken dialogue, and comic-novel sequences.
7. **Level 12 Combat Glitch & Boss Feel:**
   - **Root causes found:** (a) Rashid had `894 HP` (Hard) / `715 HP` (Medium) with 30% blocked light hits (`counter_parry_chance = 0.35`); (b) melee knockback (`2.8`) pushed Rashid outside attack range (`2.8`) and `_attack_cooldown` drifted negative; (c) Rashid's boss bar stayed stuck across W2/W3 even 200 m away; (d) `IronWingShield` blocked frontal bullets/slashes with zero explanation hint; (e) `w2_l12_e3`/`w3_l12_e2` sniper JSON `z` mismatched runtime (`-3.6` vs `-4.0`), `PerchPost` looked cut off/floating, and `FloorSpikeTrap` showed a bright neon-yellow block over the sprite.
   - **Fixes:** Balanced boss HP multipliers (`s1_l05: 1.65`, `s1_l15: 1.65`, `s1_l20: 1.85`) and counter-parry cadence (`0.20` Rashid / `0.25` Kareem, disabled below 25% HP); clamped cooldown >= 0, reduced knockback to `1.3`, widened strike check to `3.1`; hid boss bar outside `34 m`; added frontal shield flank/parry hint; anchored `PerchPost` `-2.6 m` below deck; replaced spike `warn_bar` box with subtle ember sprite pulse; aligned L12 rifle JSON `z = -4.0`.
   - **Bonus level-audit fix:** Shifted `L13` `l13_gren_1` from `x=86.0` -> `x=81.5` so it no longer spawns on top of `SinaiBlade_1`.

---

## 4. Difficulty Comparison (`systems/difficulty_config.gd`)

| Difficulty | Enemy HP | Enemy Damage | Detection | Attack Recovery | Resource Drops | L01 Chief Sample | L01 Guard Sample | L01 Sniper CD |
|---|---|---|---|---|---|---|---|---|
| **EASY** | 0.75x | 0.70x | 0.85x | 1.25x | 1.25x | 135 HP / 13 dmg / 75g,8a | 60 HP / 9.35 m | 3.00 s |
| **MEDIUM** *(Default)* | 1.00x | 1.00x | 1.00x | 1.00x | 1.00x | 180 HP / 18 dmg / 60g,6a | 80 HP / 11.00 m | 2.40 s |
| **HARD** | 1.25x | 1.35x | 1.15x | 0.85x | 0.80x | 225 HP / 24 dmg / 48g,5a | 100 HP / 12.65 m | 2.04 s |

*Invariant:* Base stats lock once inside entity metadata (`_diff_base_stats` / `_diff_base_chest`) so multipliers never compound across respawn, restart, or save/load. Fixed world `CoinPickup` values remain unscaled to protect D11/D12 economy invariants.

---

## 5. Consolidated Automated Test Report (15/15 Passed)

| Suite | Result | Exit | Errors | Time |
|---|---|---|---|---|
| `tests/test_l12_fixes.tscn` | PASS (20 checks) | 0 | 0 | 10.0s |
| `tests/test_batch2_difficulty.tscn` | PASS (49 checks) | 0 | 0 | 11.8s |
| `tests/test_batch1_stability.tscn` | PASS (49 checks) | 0 | 0 | 14.7s |
| `tests/test_s1_audio_pack.tscn` | PASS (89 checks) | 0 | 0 | 6.2s |
| `tests/test_dialogue_and_audio.tscn` | PASS (98 VO / 32 SFX / 12 UNITS / 20 LEVELS) | 0 | 0 | 36.8s |
| `tests/test_s1_production_assets.tscn` | PASS (1119 checks) | 0 | 0 | 14.1s |
| `tests/test_l01_pilot.tscn` | PASS (75 checks) | 0 | 0 | 10.3s |
| `tests/test_l02_reboot.tscn` | PASS (68 checks) | 0 | 0 | 14.2s |
| `tests/test_l01_to_l02_progression.tscn` | PASS (75 checks) | 0 | 0 | 20.4s |
| `tests/test_t022_real_puzzles.tscn` | PASS (26 checks) | 0 | 0 | 12.0s |
| `tests/test_aaa_pass1.tscn` | PASS (`run_hip_spread=0.68 px`) | 0 | 0 | 12.9s |
| `tests/test_s1_reboot_campaign.tscn` | PASS (356 checks across L02–L16) | 0 | 0 | 31.4s |
| `tests/test_ledge_grip.tscn` | PASS (37 checks) | 0 | 0 | 14.4s |
| `tests/test_eclipse_menu.tscn` | PASS | 0 | 0 | 4.6s |
| `tests/test_step2a.tscn` | PASS | 0 | 0 | 8.1s |

**Not Run (Require Human/Device):** PC live audio audition, Android APK build/audio audition, physical mobile touch layout check.

---

## 6. Unresolved Creative Decisions (Grouped for Single Approval)

1. **Generate `A-01` (`L09/opening_02.webp`)?** Currently falls back to `bg_l10_aswan_quarry.png`.
2. **Generate `B-01/B-02/B-06/B-07`?** Kareem walk strip (L15), erased-face statue (L02), daylight Nile backdrop (L11), vertical mine timber post (L04–L14). Existing fallbacks work cleanly if deferred.
3. **Should `Settings` allow mid-campaign difficulty switching?** Currently enabled and persisted; lock to New Game only if desired.
4. **Approve committing and pushing local changes to `ai/season1-production`?** Still local and uncommitted (`user_approved: false`) awaiting your sign-off.
