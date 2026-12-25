# User-Generated Art Asset Requests — Season 1 (`T-017`)

**Status:** Audit complete against `ai/season1-production` (`aff745a`).
**Local drop folder created:** `D:\JAHU THE TRESURE HUNTING GAME PROJECT WITH ANTIGRAVITY\raw_art\user_generated_s1\` (local-only via `.gdignore`; never commit raw PNGs).
**Deferred (DO NOT generate now):** Final comic panels (`L02–L16`), final VO recordings (`D10`), and replacement level panoramas (all 20 painted backdrops already exist!).

## Summary Table

| ID | Priority | Asset | Local Drop Filename | Project Destination Path | Dimensions / Grid | Baseline / Cell | Runtime Consumer |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `UA-01` | **HIGH** | Jashu Ledge Grip & Climb Add-on Strip | `jashu_ledge_addon_sheet.png` | `res://assets/sprites/player/jashu_ledge_addon_sheet.png` | `2048x1024` (`8x4` cells) or separate strips | `256x256` cell, `baseline_y=246` | `scenes/player/Jashu.gd` (already wired at lines `27-28, 358-403`) |
| `UA-02` | **HIGH** | Quarry Worker Walk Strip (L12) | `hold_worker_walk_sheet.png` | `res://assets/sprites/npcs/hold_worker_walk_sheet.png` | `1536x256` (`6x1` horizontal) | `256x256` cell, `baseline_y=246` | `scenes/levels/s1_reboot/s1r_level_base.gd` (`_create_npc_sprite` + worker capture tween) |
| `UA-03` | **HIGH** | Captain Rashid Empty-Handed Surrender Strip (L12) | `boss_rashid_surrender_strip.png` | `res://assets/sprites/enemies/boss_rashid_surrender_strip.png` | `1280x320` (`4x1` horizontal) | `320x320` cell, `baseline_y=310` | `scenes/enemies/boss_duelist.gd` (`_surrender()`, needs small loader hook) |
| `UA-04` | **HIGH** | Kareem Empty-Handed Stand-Down Strip (L16) | `boss_kareem_surrender_strip.png` | `res://assets/sprites/enemies/boss_kareem_surrender_strip.png` | `1280x320` (`4x1` horizontal) | `320x320` cell, `baseline_y=310` | `scenes/enemies/boss_duelist.gd` (`_surrender()`, needs small loader hook) |
| `UA-05` | **OPTIONAL** | Seamless Quarry Steel Grate Tile (L09/L10) | `tex_quarry_steel_grate.png` | `res://assets/textures/aswan_quarry/tex_quarry_steel_grate.png` | `512x512` seamless tile | Full-bleed opaque | `scenes/levels/s1_reboot/s1r_level_base.gd` (`_mat_steel` currently reuses `tex_ship_steel_deck.png`) |

---

## Per-Asset Prompt-Ready Specifications

### `UA-01` — Jashu Ledge Grip & Climb Add-on Sheet (`jashu_ledge_addon_sheet.png`)
- **Priority:** HIGH (real gameplay polish; code already falls back to base atlas cells).
- **Local Drop Path:** `raw_art/user_generated_s1/jashu_ledge_addon_sheet.png`
- **Destination Path:** `res://assets/sprites/player/jashu_ledge_addon_sheet.png` (+ generated `res://assets/sprites/player/jashu_ledge_addon_meta.json`).
- **Why Separate Sheet:** `assets/sprites/player/jashu_sheet.png` is `2048x2048` (`8x8`, `256px` cells, `baseline_y=246`) with `59/64` cells used (only 5 free). Do NOT modify `jashu_sheet.png` or duplicate `idle`, `run`, `jump`, `fall`, `wall_run`, `slash_combo`, `shoot_aim`, `parry`, `dodge`, `death`, `stone_recall_kneel`, `mind_cast`, `hurt`, `lane_hop`.
- **Dimensions / Format:** `2048x1024` (`8` columns × `4` rows, `256x256` px per cell), RGBA PNG or flat `#00FF00` neon-green background (no shadows/floor/text/watermarks), `padding >= 6 px`, `baseline_y=246` (`pixel_size=0.008`, `ALPHA_CUT_DISCARD`).
- **Exact Runtime Animation Keys (`scenes/player/Jashu.gd:367`):**
  - Row 0 (`ledge_grab`, cols 0–3, 4f, `loop: false`): airborne reach -> hands catch lip -> slight swing settle.
  - Row 0 (`ledge_hang`, cols 4–7, 4f, `loop: true`): steady hanging idle breathing loop.
  - Row 1 (`ledge_shimmy_left`, cols 0–3, 4f, `loop: true`): hand-over-hand shimmy left.
  - Row 1 (`ledge_shimmy_right`, cols 4–7, 4f, `loop: true`): hand-over-hand shimmy right.
  - Row 2 (`ledge_pull_up`, cols 0–4, 5f, `loop: false`): mantle lift -> knee up -> standing ready.
  - Row 3 (`ledge_drop`, cols 0–2, 3f, `loop: false`): release lip -> controlled fall crouch.
  - Row 3 (`ledge_corner_transfer`, cols 3–5, 3f, `loop: false`): reach sideways from ledge edge to chain.
- **Style / Identity Authority:** Match `res://assets/sprites/player/jashu_sheet.png` (brown leather jacket, dark scarf, fingerless gloves, olive cargo pants, brown boots, side-profile comic-inked realistic shading, facing RIGHT).
- **Acceptance Test:** `tests/test_ledge_grip.tscn` (`37 checks`, exit `0`) + visual grab/shimmy/mantle check in L01/L03/L10.

### `UA-02` — Quarry Worker Walk Strip (`hold_worker_walk_sheet.png`)
- **Priority:** HIGH (fixes sliding worker capture march in L12).
- **Local Drop Path:** `raw_art/user_generated_s1/hold_worker_walk_sheet.png`
- **Destination Path:** `res://assets/sprites/npcs/hold_worker_walk_sheet.png` (separate strip; keep existing `hold_worker_sheet.png` untouched).
- **Why Separate Strip:** `hold_worker_sheet_meta.json` (`cell_size=256`, `4x1`, `baseline_y=246`, `pixel_size=0.008`) has ONLY `idle` (4f) and `warn` (2f), NO `walk`.
- **Dimensions / Format:** `1536x256` (`6` columns × `1` row, `256x256` px per cell), `#00FF00` neon-green background or clean alpha PNG, `baseline_y=246`, `padding >= 6 px`, facing RIGHT.
- **Exact Animation Key & Order:** `walk` (6 frames, `fps: 8.0`, `loop: true`): brisk determined walk cycle carrying the dim amber handheld lantern (matching `hold_worker_sheet.png` frames).
- **Style / Identity Authority:** Exact match to `res://assets/sprites/npcs/hold_worker_sheet.png` (dark beanie, dusty olive flannel/work shirt, cargo trousers, boots, yellow-glow work lantern).
- **Integration Note:** Small loader addition inside `s1r_level_base.gd:_create_npc_sprite()` for optional `walk` sheet (status: **ready once PNG drops**).
- **Acceptance Test:** L12 lever release & Rashid capture march visibly cycles `walk` legs instead of sliding.

### `UA-03` — Captain Rashid Empty-Handed Surrender Strip (`boss_rashid_surrender_strip.png`)
- **Priority:** HIGH (canon `D04`: disarmed Rashid currently holds sabre visually inside `stagger` frame 0!).
- **Local Drop Path:** `raw_art/user_generated_s1/boss_rashid_surrender_strip.png`
- **Destination Path:** `res://assets/sprites/enemies/boss_rashid_surrender_strip.png` (separate strip; do NOT modify `boss_rashid_sheet.png`).
- **Why Separate Strip:** `boss_rashid_sheet_meta.json` is `2048x2048` (`frame_size=320`, `baseline_y=310`) containing `idle` (2f), `walk` (4f), `sword_combo` (5f), `pistol_shot` (4f), `stagger` (2f — still holds sabre), `death` (4f — forbidden for Rashid!).
- **Dimensions / Format:** `1280x320` (`4` columns × `1` row, `320x320` px per cell), `#00FF00` chroma or transparent RGBA PNG, `baseline_y=310`, `padding >= 8 px`, facing RIGHT.
- **Animation Key & Frame Order:** `surrender` (4 frames, `fps: 6.0`, `loop: false`, hold frame 3):
  - Frame 0: releasing grip, empty hands opening waist-high (NO sword, NO pistol in hands!).
  - Frame 1: shoulders dropping, stepping down onto one knee.
  - Frame 2: kneeling upright with empty hands slightly raised in surrender.
  - Frame 3: settled disarmed kneeling hold (head bowed slightly, alive, defiant expression).
- **Style / Identity Authority:** Exact match to `res://assets/sprites/enemies/boss_rashid_sheet.png` (tan tactical trench coat, dark beard/hair, harness, boots, comic-inked proportions matching `320x320` cell height).
- **Integration Note:** Small loader addition inside `boss_duelist.gd` checking optional `boss_rashid_surrender_strip.png` inside `_surrender()` (falls back to `stagger` frame 0 until PNG lands).
- **Acceptance Test:** L12 fresh screenshot `canon_l12_rashid_captured.png` shows empty-handed kneeling Rashid with dropped sabre on stone floor, surrounded by walking workers.

### `UA-04` — Kareem Empty-Handed Stand-Down Strip (`boss_kareem_surrender_strip.png`)
- **Priority:** HIGH (canon L16 non-lethal duel: surrendered Kareem currently holds pistol visually inside `stagger` frame 0!).
- **Local Drop Path:** `raw_art/user_generated_s1/boss_kareem_surrender_strip.png`
- **Destination Path:** `res://assets/sprites/enemies/boss_kareem_surrender_strip.png` (separate strip; do NOT modify `boss_kareem_sheet.png`).
- **Why Separate Strip:** `boss_kareem_sheet_meta.json` is `2048x1024` (`frame_size=320`, `baseline_y=310`) containing `ally_idle` (6f), `boss_attack` (5f), `stagger` (2f — still holds pistol), `death` (4f — forbidden for Kareem!).
- **Dimensions / Format:** `1280x320` (`4` columns × `1` row, `320x320` px per cell), `#00FF00` chroma or transparent RGBA PNG, `baseline_y=310`, `padding >= 8 px`, facing RIGHT.
- **Animation Key & Frame Order:** `surrender` (4 frames, `fps: 6.0`, `loop: false`, hold frame 3):
  - Frame 0: lowering arm calmly, NO pistol in hand (empty open palms!).
  - Frame 1: stepping back, chest relaxing, eyes steady.
  - Frame 2: open-palm stand-down gesture (non-hostile).
  - Frame 3: settled standing/half-nodding calm pose (alive, ready to point toward Oath Stone).
- **Style / Identity Authority:** Exact match to `res://assets/sprites/enemies/boss_kareem_sheet.png` (crimson shirt, dark charcoal blazer/jacket, dark trousers, beard, comic-inked proportions matching `320x320` cell height).
- **Integration Note:** Small loader addition inside `boss_duelist.gd` checking optional `boss_kareem_surrender_strip.png` inside `_surrender()`.
- **Acceptance Test:** L16 fresh screenshot `canon_l16_kareem_surrender.png` shows empty-handed Kareem standing down cleanly beside dropped pistol.

### `UA-05` — Seamless Quarry Steel Grate Tile (`tex_quarry_steel_grate.png`, OPTIONAL)
- **Priority:** OPTIONAL (`_mat_steel` already uses real riveted `res://assets/textures/auction_ship/tex_ship_steel_deck.png`).
- **Local Drop Path:** `raw_art/user_generated_s1/tex_quarry_steel_grate.png`
- **Destination Path:** `res://assets/textures/aswan_quarry/tex_quarry_steel_grate.png`
- **Dimensions / Format:** `512x512` seamless tileable opaque PNG (dusty iron quarry catwalk grating with warm granite dust on bolts, matching Aswan palette).
- **Reason Optional:** `tex_ship_steel_deck.png` already resolved the flat dark grey deck defect (`l03_viaduct_parity.png`, `l10_gunship_arena.png`).

---

## Backdrop & NPC Verification Audit (No Replacements Requested)

### All 20 Painted Backdrops Exist Locally (`res://assets/textures/backgrounds/`)
- **Currently mapped L03–L16 (`exists=True` on all 14):**
  - L03: `bg_l3_viaduct_chase.png`
  - L04: `bg_l4_auction_ship.png`
  - L05: `bg_l5_bent_pyramid.png`
  - L06: `bg_l6_two_doors.png`
  - L07: `bg_l8_red_dust_workbench.png`
  - L08: `bg_l9_red_pyramid.png`
  - L09: `bg_l10_aswan_quarry.png` *(shares with L10 — can swap to unused `bg_l13_quarry_kiln.png` without generating new art!)*
  - L10: `bg_l10_aswan_quarry.png`
  - L11: `bg_l11_pink_stone_echo.png`
  - L12: `bg_l14_granite_cage.png`
  - L13: `bg_l16_forest_of_stones.png`
  - L14: `bg_l17_first_alphabet.png`
  - L15: `bg_l19_broken_seal.png`
  - L16: `bg_l20_oath_stone.png`
- **Unused existing backdrops available locally (zero generation needed):** `bg_l7_the_angle_breaks.png`, `bg_l12_barge_on_nile.png`, `bg_l13_quarry_kiln.png`, `bg_l15_climb_to_mefkat.png`, `bg_l18_turquoise_cave.png`.

### NPC Metadata Verified
- `nour_sheet_meta.json`: `256x256`, `8x1`, `baseline_y=248` (`nour_idle` 4f, `nour_talk` 2f) — complete for L07/L16.
- `tariq_khaled_sheet_meta.json`: `256x256`, `8x2`, `baseline_y=248` (`tariq_idle` 4f, `tariq_talk` 2f, `khaled_idle` 4f, `khaled_talk` 2f) — complete for L07/L13.
- `hold_worker_sheet_meta.json`: `256x256`, `4x1`, `baseline_y=246` (`idle` 4f, `warn` 2f) — **missing `walk` (`UA-02`)**.
- Zero capsule NPCs remain in L03–L16.

### Deferred / Not Requested Here
- Replacement painted level panoramas (all 20 already exist).
- Final comic panels (`L02–L16`) and final recorded voice lines (`D10`).
- Music stems (`T-016` tracks 11 missing score stems separately).
