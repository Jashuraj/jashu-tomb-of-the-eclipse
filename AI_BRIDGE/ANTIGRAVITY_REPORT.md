# Antigravity Status Report

**Date:** 2026-12-25
**Task:** ChatGPT Review #1 Fixes — Non-Lethal Duels, L12 Freed Workers & L15 Kareem Fighting Ally

## Fixed in This Commit
1. **`scenes/enemies/boss_duelist.gd`:** Added `non_lethal_defeat`, `is_surrendered`, `is_defeated`, `surrendered` signal, and `_surrender()`. Auto-enabled `non_lethal_defeat = true` for `unit_id == &"rashid"` and `unit_id == &"kareem"` (canon lock `D04` + non-lethal L16 duel). Zero death animation, dust puff, or death SFX on surrender; `is_dead` stays `false`, `hp` stays `1`.
2. **`scenes/player/Jashu.gd` + legacy L15/L20 guards:** Added `is_surrendered` exclusion to target lock and melee hit scans plus legacy L15/L20 re-engage guards. Updated `tests/test_m4_l15.gd` to assert Rashid surrenders alive.
3. **`scenes/levels/s1_reboot/s1r_level_base.gd` + `tools/gen_s1_reboot_levels.py` + `s1r_l12/l15/l16.json`:**
   - Added `_create_npc_sprite()` supporting `hold_worker`, `nour`, and `kareem_ally` animated sheets (`ALPHA_CUT_DISCARD`, `pixel_size=0.008`, `SHADOW_CASTING_SETTING_ON`).
   - Added 3 animated Quarry Worker NPCs to L12 freed by `l12_cell_lever` and flanking Rashid alive upon surrender (`"DISARMED & CAPTURED"`). Auto-opens `CellGate` on surrender if lever was bypassed so `D04` always holds visually.
   - Replaced L15 Kareem capsule with real fighting ally sprite using `boss_kareem_sheet.png` (`ally_idle` / `boss_attack`) that follows Jashu within floor bounds and deals real melee damage (`18 dmg`, `14 posture`).
   - Upgraded L16 Nour NPC to use real `nour_sheet.png` sprite.
4. **Tests & Captures:** All 6 suites green (`test_s1_reboot_campaign` **221 checks**, `test_m4_l15`, `test_m4_l20`, `test_polish_fixes` **39**, `test_l01_pilot` **68**, `test_l02_reboot` **66**). Added 3 GPU runtime screenshots to `AI_BRIDGE/VISUAL_REVIEW/`: `canon_l12_rashid_captured.png`, `canon_l15_kareem_ally.png`, `canon_l16_kareem_surrender.png`.

## Provisional Notes
- L12 workers reuse `hold_worker_sheet.png` as provisional stand-ins until dedicated quarry-worker sprites are made.
- Surrendered duelist pose currently holds `stagger` frame 0 (Phase 2 art can supply dedicated kneeling/disarmed frames).

## D08 Verification
- `data/levels/s1_l02.json` was NEVER opened, read, edited, formatted, restored, migrated, renamed, or staged.
- Its local modified state (` M data/levels/s1_l02.json`) remains preserved.
