# Comic-to-Game Visual Gap List — Season 1: THE SECOND CROWN

**Task:** T-033  
**Branch:** `ai/season1-production`  
**Status:** Phase C Inventory Complete (`user_approved: false`)  
**Policy:** Lists only genuine missing or mismatched assets verified against actual comic panels and runtime captures. Zero duplicate requests for assets already present.

---

## Priority A — Must Generate for Visual Identity

| ID | Asset / Filename | Reference Panel(s) | Dimensions / Format | Grid / Baseline / Facing | Destination Path | Why Current Asset Fails |
|---|---|---|---|---|---|---|
| **A-01** | `opening_02.webp` (L09 comic panel 2) | `s1_l09_opening.json` scene 2, `L09/opening_01.webp` | `2720x1530` PNG source -> `1280x720` WebP q86 | Full painted comic frame, no green screen, no text/watermark | `assets/comics/season_1/level_09/opening_02.webp` | Panel file was absent from `raw_art/STORY NOVELS/`; comic player currently falls back to `bg_l10_aswan_quarry.png`. |

---

## Priority B — Reusable / Retunable Existing Assets or Targeted Animation Gaps

| ID | Asset / System | Reference Panel(s) | Suggested Spec (if upgraded later) | Destination Path | Status / Why Flagged |
|---|---|---|---|---|---|
| **B-01** | Kareem ally walk animation | `L11/ending_03.webp`, `L15/opening_01..02.webp` | Optional `256x256` or `320x320` 4-frame horizontal walk strip (`#00FF00` or RGBA, right-facing, foot baseline flush to bottom -16 px) | `assets/sprites/enemies/boss_kareem_walk_strip.png` + `_meta.json` | `boss_kareem_sheet_meta.json` contains `ally_idle`, `boss_attack`, `stagger`, `death` (+ `boss_kareem_surrender_strip.png`). L15 fighting ally currently slides using `ally_idle` while moving. |
| **B-02** | Erased-face museum statue variant | `L02/opening_01.webp` | `512x768` RGBA PNG, front-3/4 standing statue matching `prop_museum_statue.png` silhouette with chiseled-off face | `assets/sprites/props/prop_museum_statue_erased.png` | Existing `prop_museum_statue.png` has an intact gilded face, whereas L02 story depicts erased royal faces. |
| **B-03** | Heart Scarab Shard color consistency | `L04/ending_01.webp` vs `L08/ending_01.webp` | **RESOLVED** — user confirmed L04 Shard 1 = **AMBER**, L08 Shard 2 = **CYAN** | `assets/sprites/props/prop_shard_1.png` | Recolored Shard 1 crystal facets to molten amber while preserving Shard 2 cyan and gold wing bezel. Verified in `final_l04.png` and `final_before_after_fixes.png`. |
| **B-04** | Sand Warden `roar` animation frames | `L06/opening_01..02.webp` | 4-frame `320x320` dedicated roar/taunt row | `assets/sprites/enemies/boss_sand_warden_sheet.png` | `boss_sand_warden.gd:299` explicitly aliases `roar` to `stagger` frames (no runtime error, though a dedicated roar pose adds phase-2 impact). |
| **B-05** | Gunship Rig wrecked/damage state | `L10/ending_02.webp` | `1024x512` RGBA damaged-hull overlay / smoking variant | `assets/sprites/enemies/boss_gunship_rig_wrecked.png` | `boss_gunship_rig.png` is a single clean chassis sprite animated via tilt/rotors/code. |
| **B-06** | Daylight Nile river barge plate | `L11/opening_01..02.webp`, `L11/ending_03.webp` | `1920x1080` RGB painted daylight Nile cliffs + sunlit water, zero characters/HUD/text | `assets/textures/backgrounds/bg_l11_nile_barge_day.png` | T-033 swapped L11 from dry pit `bg_l11_pink_stone_echo.png` to `bg_l12_barge_on_nile.png`, fixing water parity, though comic L11 is brighter daylight rather than moonlit dusk. |
| **B-07** | Vertical timber mine beam prop | `L14/opening_01..02.webp` | `256x768` RGBA vertical timber pit-prop strut + crossbeam | `assets/sprites/props/prop_mine_timber_post.png` | Existing `prop_wood_support.png` (`768x423`) is actually a horizontal wooden packing crate/barrier; T-033 downscaled it to waist height and swapped L03 instances to industrial barrels. |
| **B-08** | Secondary enemy telegraph/windup frames | `L05..L15` combat encounters | Per-sheet extra cells (`windup`, `hit1/2`, `throw_windup`, `slam_windup`) | `assets/sprites/enemies/*_sheet.png` | Runtime scripts cleanly fall back (`knife_flanker -> slash_combo`, `cultist_brute -> heavy_slam_red`, `saboteur_grenadier -> throw`). Functional now, polishable later. |
| **B-09** | Nour / Khaled walk & action strips | `L02`, `L07`, `L13`, `L16` | `256x256` 4-frame walk / scan strips | `assets/sprites/npcs/nour_walk_strip.png`, `khaled_tea_strip.png` | `nour_sheet.png` has idle/talk only; `tariq_khaled_sheet.png` has idle/talk only. Acceptable for stationary story beats; optional for moving cinematics. |

---

## Priority C — Optional Polish

| ID | Asset / Detail | Reference Panel(s) | Notes |
|---|---|---|---|
| **C-01** | Claw-mark wall decal (L06) & wrapped-mural stone panel (L08) | `L06/ending_02.webp`, `L08/ending_02.webp` | Current levels use carved `prop_wall_relief.png` safely respecting Mummy Lock. Dedicated 512x512 decals boost narrative clarity. |
| **C-02** | Canvas desert camp tent prop (L07) | `L07/opening_01..03.webp` | `bg_l8_red_dust_workbench.png` already paints tents behind the lane; a foreground canvas tent sprite adds depth. |
| **C-03** | Golden banquet vision cup prop (L13) | `L13/ending_01.webp` | Story-vision prop shown in `L13/ending_01.webp`; optional foreground glint/prop during the vision beat. |
| **C-04** | Multi-zone variant backdrop transition (L14/L15) | `L14/opening_01..02.webp` | Existing unused `bg_l18_turquoise_cave.png` can optionally crossfade in the final chamber of L14 or L15. |
| **C-05** | Steel sniper perch dressing | `L06`, `L09`, `L13`, `L16` | Sniper perches currently render as dark steel T-frames (`_mat_steel` `BoxMesh`); replacing with riveted scaffolding texture will blend better. |

---

## Verified Non-Gaps (Do Not Regenerate)
- **Jashu player atlas** (`assets/sprites/player/jashu_sheet.png` + `jashu_ledge_addon_sheet.png`) — locked per brief, intact.
- **Crate 09** (`prop_crate_09.png`) — matches `L01/opening_03` and `L02/opening_02`.
- **Oath Stone** (`prop_oath_stone.png`) — matches `L16/opening_01..02` cyan-runed monolith (re-grounded +0.36 m in T-033).
- **Heart Scarab Shards 1–4** (`prop_shard_1..4.png`) — clean chroma-keyed distinct quarters matching `L08/ending_01`.
- **Keycard** (`prop_keycard.png`) — matches `L15/ending_01`.
- **Boss sheets**: `boss_sand_warden_sheet.png`, `boss_gunship_rig.png`, `boss_rashid_sheet.png` + `boss_rashid_surrender_strip.png`, `boss_kareem_sheet.png` + `boss_kareem_surrender_strip.png` — all match comic character designs.
- **Enemy sheets**: `linen_husk_sheet.png`, `tomb_crawler_sheet.png`, `khopesh_guardian_sheet.png`, `scarab_swarm_sheet.png`, `smuggler_sheet.png`, `knife_flanker_sheet.png`, `ironwing_rifle_sheet.png`, `ironwing_shield_sheet.png`, `breacher_shotgun_sheet.png`, `cultist_brute_sheet.png`, `saboteur_grenadier_sheet.png`.
- **Exits**: `prop_metro_train.png` (L03), `prop_exit_zodiac_boat.png` (L04, L11), `prop_escape_van.png` (L01, L07), `prop_blast_shutter_side.png` (L09, L10), `prop_iron_gate_side.png` (L12), `prop_tomb_arch_exit.png` (L05, L06, L08, L13–L16).


---

## Final Traversal Pass — Updated `MUST GENERATE` Queue (`MG-01`..`MG-10`)

Full copy-paste prompts with all 11 required fields live in [FULL_L01_L16_VISUAL_TRAVERSAL_AND_ASSET_REQUESTS.md](file:///d:/JAHU%20THE%20TRESURE%20HUNTING%20GAME%20PROJECT%20WITH%20ANTIGRAVITY/AI_BRIDGE/FULL_L01_L16_VISUAL_TRAVERSAL_AND_ASSET_REQUESTS.md):
- `MG-01`: `bg_l01_cargo_hold_interior.png` (L01 interior cargo hold backdrop).
- `MG-02`: `bg_l04_ship_vault_interior.png` (L04 interior ship vault backdrop).
- `MG-03`: `prop_spike_trap.png` (flat orthographic side-view spike bar).
- `MG-04`: `prop_pendulum_blade.png` (clean vertical crescent blade, zero olive fringe).
- `MG-05`: `prop_pressure_plate.png` (flat orthographic side-view floor switch).
- `MG-06`: `prop_wood_support.png` (vertical timber mine/quarry support post replacing packing crate).
- `MG-07`: `bg_l08_red_pyramid_exterior.png` (L08 optional exterior entry approach).
- `MG-08`: `bg_l11_nile_quarry_daylight.png` (L11 daylight pink granite Nile river vista).
- `MG-09`: `assets/comics/season_1/level_09/opening_02.webp` (missing L09 comic panel 2; Jashu refs attached first/second).
- `MG-10`: `prop_crumbling_slab.png` (flat orthographic side-view cracked stone slab).
- **Resolved this pass:** `bg_l7_the_angle_breaks.png`, `bg_l6_two_doors.png`, and `bg_l18_turquoise_cave.png` are now actively wired via `backdrop_zones`. `user_approved` remains `false`.


---

## Resolution Status — After Creator-Supplied Asset Integration

- **Resolved:** `A-01 / MG-09` (`L09/opening_02.webp`), `B-01` (`boss_kareem_walk_strip.png`), `B-02` (`prop_museum_statue_erased.png`), `B-04` (`boss_sand_warden_roar_strip.png`), `B-06 / MG-08` (`bg_l11_nile_barge_day.png`), `B-07 / MG-06` (`prop_mine_timber_post.png`), `B-08` (3 windup strips staged; note newer `cultist_brute_windup_strip_67f7df9b.png` present in `raw_art/STORY NOVELS/`), `B-09` (`nour_walk_strip.png`, `khaled_tea_strip.png` staged), `C-01` (`prop_claw_marks_wall_decal.png`, `prop_wrapped_figure_mural.png`), `C-02` (`prop_desert_camp_tent.png`), `C-03` (`prop_vision_golden_cup.png`), **`MG-01`** (`bg_l01_cargo_hold_interior.png`), **`MG-02`** (`bg_l04_ship_vault_interior.png`), **`MG-03`** (flat 9-spike `prop_spike_trap.png`, full `1.0` reveal), **`MG-04`** (dead-center `prop_pendulum_blade.png`, `0.00 px` skew), **`MG-05`** (flat side-view `prop_pressure_plate.png`).
- **Remaining Optional Only (Category D — Zero Blocking Category A Assets):** `MG-07` (`bg_l08_red_pyramid_exterior.png`), `MG-10` (`prop_crumbling_slab.png`), `B-05` (`boss_gunship_rig_wrecked.png`). Minor visual follow-up: existing dark-blue corrugated shipping wall in L01 cargo hold covers the right half of `bg_l01_cargo_hold_interior.png`. `user_approved` remains `false`.
