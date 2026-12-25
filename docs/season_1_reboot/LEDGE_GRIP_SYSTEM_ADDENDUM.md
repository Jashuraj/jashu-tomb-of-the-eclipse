# Addendum — Ledge Grip & Wall Climb System

**Status:** Reusable shared system implemented; integrated with existing `WallRunZone` and `ChainTraversal` without replacing either system.  
**Player Atlas Rule:** `assets/sprites/player/jashu_sheet.png` (`2048x2048`, 8x8, **59/64 cells used**, **5 free**) is **NOT** regenerated or enlarged.

---

## 1. Existing vs Missing Jashu Animations (Verified `jashu_sheet_meta.json`)

| Animation Needed | In `jashu_sheet.png`? | Current Runtime Behavior | Optional Addon Sheet Slot |
| --- | --- | --- | --- |
| Jump-to-grab (`ledge_grab`) | Missing | Existing `jump` frame 2 pose + upward snap squash | `strip_jashu_ledge_climb.png` cell 0 |
| Hanging idle (`ledge_hang`) | Missing | Existing `fall` frame 0 pose + subtle breathing bob | `strip_jashu_ledge_climb.png` cells 1–2 |
| Shimmy left (`ledge_shimmy_left`) | Missing | Existing `wall_run` frame 0 + gentle sway, flipped left | `strip_jashu_ledge_climb.png` cell 3 |
| Shimmy right (`ledge_shimmy_right`) | Missing | Existing `wall_run` frame 0 + gentle sway, flipped right | `strip_jashu_ledge_climb.png` cell 4 |
| Pull-up / mantle (`ledge_pull_up`) | Missing | Existing `stone_recall_kneel` crouch-rise interpolation | `strip_jashu_ledge_climb.png` cells 5–6 |
| Controlled drop (`ledge_drop`) | Missing | Existing `fall` frames with `0.38 s` regrab cooldown | `strip_jashu_ledge_climb.png` cell 7 |
| Corner transfer (`ledge_corner_transfer`) | Missing | Smooth position lerp to linked adjacent ledge/chain | Optional future 2-frame strip |

When `res://assets/sprites/player/jashu_ledge_addon_sheet.png` + `jashu_ledge_addon_meta.json` are placed on disk later, `Jashu._build_packed_frames()` automatically loads them into the exact same `SpriteFrames` with zero code rewrites.

---

## 2. Optional Future Addon Sprite Prompt (0 Credits Spent Now)

Save as `raw_art/strip_jashu_ledge_climb.png` (8 frames in 4x2 grid, `#00FF00` background, matching `JASHU EXACT.png`):
```text
4x2 horizontal-row sprite sheet (8 evenly spaced frames total) of Jashu Raj, athletic young South Asian explorer with short dark tousled hair, light beard, grey neck scarf, brown leather jacket over dark henley, diagonal bullet bandolier, olive tactical cargo pants, brown lace boots, fingerless gloves. Strictly consistent proportions and scale matching 2.5D side-view dark-noir comic game style. Row 1: frame 1 jumping hands outstretched reaching upward to grab a ledge; frames 2-3 hanging straight down idle gripping an invisible horizontal ledge overhead; frame 4 shimmying sideways left while gripping overhead. Row 2: frame 5 shimmying sideways right while gripping overhead; frames 6-7 pulling chest and knee up mantling over the ledge edge; frame 8 releasing cleanly downward into a controlled drop. Solid flat #00FF00 neon green chroma-key background, zero ledge drawn, zero floor, zero shadows, zero text, zero watermark.
```

---

## 3. Reusable Architecture & Designer Metadata

- **Node:** `ClimbableLedge` (`scenes/interactables/climbable_ledge.gd`), dedicated `collision_layer = 64`, `collision_mask = 2`.
- **Never auto-grabs solid walls:** Only explicitly placed `ClimbableLedge` markers are catchable.
- **Validation checks in `ClimbableLedge.can_player_grab(...)` & `Jashu._try_catch_ledge()`:**
  1. Airborne only (`not is_on_floor()`), not dodging, not dead, not on chain, regrab cooldown expired.
  2. Hand reach window: `ledge_left_x - 0.35 <= x <= ledge_right_x + 0.35` and `ledge_top_y - 0.70 <= player_hand_y <= ledge_top_y + 0.65`.
  3. Approach side & facing validation (`BOTH`, `LEFT`, `RIGHT`).
  4. Line-of-sight wall check (`MASK_WORLD = 1`) from player chest to grip point (prevents grabbing through walls or ceilings).
  5. Stand-clearance check (`intersect_shape` against `MASK_WORLD = 1`) at target landing spot on top of the platform (prevents mantling into ceilings/walls).
- **Transfers:**
  - `connected_ledge_left` / `connected_ledge_right` transfer smoothly at ledge ends.
  - `connected_chain` transfers cleanly to `ChainTraversal` via `interact`, and `ChainTraversal.connected_ledge` transfers cleanly back onto a ledge when jumping near it.
- **Controls (PC + Android Direct-Action Touch — Zero New Buttons):**
  - Catch: jump or fall into marked chalk edge.
  - Shimmy: `A / D` or Touch `LEFT / RIGHT`.
  - Pull up / Mantle: `Space / W` or Touch `JUMP`.
  - Controlled Drop: `S / K / Shift` or Touch `DODGE`.
  - Chain Transfer: `E` / `interact` when linked.
