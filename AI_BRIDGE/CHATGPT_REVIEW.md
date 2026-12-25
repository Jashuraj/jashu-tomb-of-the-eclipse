# ChatGPT Review Notes

## Review #1 — Story-Canon Audit (2026-12-25) — RESOLVED ON BRANCH
1. **Non-lethal Boss Duelist (`boss_duelist.gd`):** FIXED. Added `non_lethal_defeat`, `is_surrendered`, `is_defeated`, `surrendered` signal, and `_surrender()`. Both Rashid (`L12`) and Kareem (`L16`) now stay alive (`is_dead = false`, `hp = 1`, `collision_layer = 0`, paused `stagger` stance, no death animation/dust/SFX).
2. **Level 12 Quarry Workers (`s1r_l12.json` + `s1r_level_base.gd`):** FIXED. Added 3 animated Quarry Worker NPCs (reusing `hold_worker_sheet.png`). Pulling `l12_cell_lever` frees them into the yard; disarming Rashid moves them to flank him alive with `"DISARMED & CAPTURED"`.
3. **Level 15 Kareem Fighting Ally (`s1r_l15.json` + `s1r_level_base.gd`):** FIXED. Replaced capsule stand-in with real `AnimatedSprite3D` (`boss_kareem_sheet.png`, `ally_idle` + `boss_attack`) that follows Jashu safely and strikes nearby shrine enemies (`18 dmg`, `14 posture`).

## How to Use
Paste ChatGPT's review comments, bug findings, layout adjustments, or approval decisions below this line. Antigravity will read this file before starting each task and respect `LOCKED_CANON.md` (including `D08` protection of `data/levels/s1_l02.json`).
