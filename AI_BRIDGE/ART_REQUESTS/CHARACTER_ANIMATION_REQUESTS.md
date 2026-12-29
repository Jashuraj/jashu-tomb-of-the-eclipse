# Character Animation Add-On Requests

**Protection rule:** NEVER edit, overwrite, regenerate, crop, or re-pack `assets/sprites/player/jashu_sheet.png` (locked SHA-256 `484FF2044F2FCE88DED1730FF223B2BDB1577FCC99AE50146B8FD25F6DACC7D3`).
All new frames go into separate add-on sheets under `assets/sprites/player/addons/` with JSON metadata.

**Attach/tag:** Attach `JASHU EXACT.png` for face/hair identity and `Asset 04 — Jashu, the explorer.png` for outfit/full-body proportions. Never attach unrelated characters.

## Requested Add-On Strips (Alpha PNG, 256x256 per cell, baseline_y=246)
1. `jashu_walk_addon.png` (8 frames, 2048x256): relaxed explorer stride distinct from sprint `run` (currently walk reuses run at lower FPS).
2. `jashu_jump_fall_addon.png` (6 jump + 6 fall frames, 3072x256): smooth takeoff, tuck, apex hang, arm-balance descent, landing compression (currently 3 frames each).
3. `jashu_wallrun_addon.png` (8 frames, 2048x256): full-volume athletic lean along stone wall with clear boot contacts and scarf trail (replaces abrupt 6-frame loop).
4. `jashu_ledge_mantle_addon.png` (6 frames, 1536x256): hang idle breathing, shimmy reach, knee-drive pull-up, flush stand settle.

## Copy-Ready Prompt Template (Replace `<ACTION>`)
```
2D sprite sheet strip on pure transparent background, exact character identity and proportions from attached face and outfit references, young Egyptian ruin scout in tan field jacket, dark cargo trousers, leather harness and utility boots, stylized graphic-novel ink outlines matching locked master sheet, crisp consistent head-to-body ratio (~215px tall in each 256x256 cell, feet anchored on y=246), flat clean diffuse lighting, no drop shadows, no ground line, no text, no UI: <ACTION>.
```

## Runtime Scale Status (Already Applied in `Jashu.gd`)
Normalized `ANIM_VISUAL_SCALE_NORM` against read-only alpha pixel heights measured from the immutable master sheet (`idle=217.0, wall_run=214.5, run=208.4, jump=218.3, fall=236.7, lane_hop=229.3, dodge=191.0`):
- `jump`: `0.80 -> 0.98`
- `fall`: `0.78 -> 0.92`
- `lane_hop`: `0.79 -> 0.95`
- `wall_run`: `0.83 -> 1.00`
- `dodge`: `0.78 -> 0.93`
- `walk` / `run`: `0.93 -> 1.00`
