# JASHU: TOMB OF THE ECLIPSE — Final L01–L16 Visual Traversal & Missing Asset Confirmation

**Branch:** `ai/season1-production`  
**Pushed baseline:** `7dc394c` (Batch 1, Batch 2, L12 combat, amber Shard 1, trap audio gating)  
**Engine / Renderer:** Godot `4.7.2.stable.official.ed1daf0bf` / `gl_compatibility` (`1280x720`)  
**D08 Lock:** `data/levels/s1_l02.json` untouched and unstaged.  
**Jashu Atlas Lock:** `assets/sprites/player/jashu_sheet.png` untouched (`2048x2048`, `8x8`, `256x256`, baseline `Y=246`, SHA256 `484FF2044F2FCE88DED1730FF223B2BDB1577FCC99AE50146B8FD25F6DACC7D3`).  
**Audio Pack:** `assets/audio/generated_s1/` remains removed (`T-034`).  
**Creative Approval:** `user_approved: false` pending creator review.  

---

## 1. Visual Evidence Sheets

- Final 14-shot integrated asset proof sheet (includes **actual L09 comic panel 2**): [final_integrated_assets_sheet.png](file:///d:/JAHU%20THE%20TRESURE%20HUNTING%20GAME%20PROJECT%20WITH%20ANTIGRAVITY/AI_BRIDGE/VISUAL_REVIEW/final_integrated_assets_sheet.png)
- Jashu 10-state live pixel-height verification (`cam_z=11.5m`): [jashu_pixel_height_verification.png](file:///d:/JAHU%20THE%20TRESURE%20HUNTING%20GAME%20PROJECT%20WITH%20ANTIGRAVITY/AI_BRIDGE/VISUAL_REVIEW/jashu_pixel_height_verification.png)
- Jashu 1:1 before/after scale consistency sheet: [jashu_scale_consistency_before_after.png](file:///d:/JAHU%20THE%20TRESURE%20HUNTING%20GAME%20PROJECT%20WITH%20ANTIGRAVITY/AI_BRIDGE/VISUAL_REVIEW/jashu_scale_consistency_before_after.png)
- Full 44-zone runtime traversal contact sheet: [final_traversal_contact_sheet.png](file:///d:/JAHU%20THE%20TRESURE%20HUNTING%20GAME%20PROJECT%20WITH%20ANTIGRAVITY/AI_BRIDGE/VISUAL_REVIEW/final_traversal_contact_sheet.png)
- L05 & L06 interior before/after proof: [l05_l06_interior_fix_proof.png](file:///d:/JAHU%20THE%20TRESURE%20HUNTING%20GAME%20PROJECT%20WITH%20ANTIGRAVITY/AI_BRIDGE/VISUAL_REVIEW/l05_l06_interior_fix_proof.png)
- Trap alignment before/after proof (pendulums + spikes): [trap_alignment_proof.png](file:///d:/JAHU%20THE%20TRESURE%20HUNTING%20GAME%20PROJECT%20WITH%20ANTIGRAVITY/AI_BRIDGE/VISUAL_REVIEW/trap_alignment_proof.png)

---

## 2. Verification of All 15 Integrated Creator-Supplied Assets

All 15 files passed dimension, transparency, sparkle-removal, Godot reimport, and runtime inspection. Duplicate green-screen `raw_art/prop_museum_statue.png` (`402x1530`) was skipped to preserve existing `prop_museum_statue.png`.

| # | Asset Path | Dims / Mode | Meta / Grid | Runtime Location & Depth | Status & Evidence |
|---|---|---|---|---|---|
| 1 | `assets/comics/season_1/level_09/opening_02.webp` | `1280x720` RGB | Comic panel 2 | `s1_l09_opening.json` scene 2 (`slide_index=1/2`) | **ACTIVE & VERIFIED** — `v_l09_comic_p02.png` (fixed capture shows Jashu + Nour at quarry lever!) |
| 2 | `assets/textures/backgrounds/bg_l11_nile_barge_day.png` | `1920x1080` RGB | Full panorama | `s1r_l11.json` (`mode=desert`, `water_vis=false`) | **ACTIVE & VERIFIED** — `v_l11_daylight_barge_clean.png` (sunlit Nile river unobstructed) |
| 3 | `assets/sprites/props/prop_museum_statue_erased.png` | `237x768` RGBA | Single prop | `s1r_l02_hall_of_erased_faces.gd` `ErasedStatue_1..2` (`z=-1.25`) | **ACTIVE & VERIFIED** — `v_l02_erased_statue.png` (existing `prop_museum_statue.png` preserved) |
| 4 | `assets/sprites/props/prop_mine_timber_post.png` | `183x768` RGBA | Single post | Replaces `prop_wood_support.png` in `L04, L07, L09, L10, L11, L14` (`14` instances, `y=1.92`) | **ACTIVE & VERIFIED** — `v_l04_timber_post.png`, `v_l07_camp_tent_post.png`, `v_l09_timber_post.png`, `v_l10_timber_post.png`, `v_l14_timber_post.png` |
| 5 | `assets/sprites/props/prop_claw_marks_wall_decal.png` | `481x512` RGBA | Single decal | `s1r_l06.json` `L06_ReliefClaw` (`x=88.5, z=-2.50`, background) | **ACTIVE & VERIFIED** — `v_l06_claw_marks_x88.png` (clear of Keeper Flame; fully revealed once boss bar hides) |
| 6 | `assets/sprites/props/prop_wrapped_figure_mural.png` | `415x512` RGBA | Single mural | `s1r_l08.json` `L08_WrappedMural` (`x=96.5, z=-2.45`, background) | **ACTIVE & VERIFIED** — `v_l08_wrapped_mural.png` |
| 7 | `assets/sprites/props/prop_desert_camp_tent.png` | `768x465` RGBA | Single prop | `s1r_l07.json` `L07_CampTent` (`x=16.5, z=-2.45`, background) | **ACTIVE & VERIFIED** — `v_l07_camp_tent_post.png` |
| 8 | `assets/sprites/props/prop_vision_golden_cup.png` | `345x512` RGBA | Single prop | `s1r_l13.json` `L13_VisionGoldenCup` (`x=12.8, z=-1.45`, midground) | **ACTIVE & VERIFIED** — `v_l13_golden_cup_x12.png` (clear of brazier) |
| 9 | `assets/sprites/enemies/boss_kareem_walk_strip.png` | `1280x320` RGBA | 4×`320`, `base_y=310` | `s1r_level_base.gd` L15 Kareem ally `"walk"` | **ACTIVE & VERIFIED** — `v_l15_kareem_walk.png` + `test_jashu_scale_consistency` |
| 10 | `assets/sprites/enemies/boss_sand_warden_roar_strip.png` | `1280x320` RGBA | 4×`320`, `base_y=310` | `boss_sand_warden.gd` 4-frame `"roar"` | **ACTIVE & VERIFIED** — `v_l06_warden_roar.png` + `test_jashu_scale_consistency` |
| 11 | `assets/sprites/npcs/nour_walk_strip.png` | `1024x256` RGBA | 4×`256`, `base_y=248` | Loaded into Nour `SpriteFrames` (`"walk"`) in `s1r_level_base.gd` | **LOADED / READY** (Nour stays stationary in current L02/L16 scenes; white bg keyed cleanly) |
| 12 | `assets/sprites/npcs/khaled_tea_strip.png` | `1024x256` RGBA | 4×`256`, `base_y=248` | Staged beside `tariq_khaled_sheet.png` | **STAGED** (no runtime `"tea"` state hook added yet) |
| 13 | `assets/sprites/enemies/cultist_brute_windup_strip.png` | `1024x256` RGBA | 4×`256`, `base_y=246` | Staged beside `cultist_brute_sheet.png` | **STAGED** (script currently uses `heavy_slam_red`) |
| 14 | `assets/sprites/enemies/knife_flanker_windup_strip.png` | `1024x256` RGBA | 4×`256`, `base_y=246` | Staged beside `knife_flanker_sheet.png` | **STAGED** (script currently uses `slash_combo`) |
| 15 | `assets/sprites/enemies/saboteur_grenadier_windup_strip.png` | `1024x256` RGBA | 4×`256`, `base_y=246` | Staged beside `saboteur_grenadier_sheet.png` | **STAGED** (script currently uses `throw`) |

---

## 3. Individual Classification of the 8 Remaining Asset Candidates

Decision key: **A** = Genuinely missing & must generate; **B** = Existing asset can be reused; **C** = Existing asset needs code/position/animation fix; **D** = Optional polish.

| Candidate | Decision | Comic Panel Ref | Runtime Evidence | Rationale |
|---|---|---|---|---|
| **MG-01** `bg_l01_cargo_hold_interior.png` | **A — MUST GENERATE** | `L01/opening_03.webp` | `l01_z3_cargo_combat.png` (`mode=harbor`, `bg_l1_pier_nine.png`, `water_vis=true`) | No enclosed barge cargo hold background exists in `assets/textures/backgrounds/`. Night harbor sky and water show behind the interior cargo hold combat. |
| **MG-02** `bg_l04_ship_vault_interior.png` | **A — MUST GENERATE** | `L04/ending_01.webp` | `l04_z3_vault_shard1.png`, `v_l04_timber_post.png` (`mode=ship`, `bg_l4_auction_ship.png`, `water_vis=true`) | No steel ship-vault interior background exists. Open night Nile water and sky show behind Shard 1's enclosed vault room. |
| **MG-03** `prop_spike_trap.png` | **A — MUST GENERATE** (code workaround active) | `L02/ending_02.webp`, `L05/ending_01.webp`, `L12/ending_02.webp` | `trap_alignment_proof.png` (`before_l12_spike.png` vs `after_l12_spike.png`) | Existing sprite is drawn in 3/4 top-down tilt, not flat orthographic side view. Code now removes the black slab and crops to top `42%`, making it usable, but a true flat side-view spike bar eliminates perspective mismatch permanently. |
| **MG-04** `prop_pendulum_blade.png` | **C + D — FIXED IN CODE; Optional Clean Re-gen** | `L05/ending_01.webp`, `L08/opening_02.webp` | `trap_alignment_proof.png` (`after_l05_pendulum.png`, `after_l06_pendulum.png`, `after_l08_pendulum.png`) | Originally tilted `5.08°` with floating black cylinder stub. Code straightened it to `0.00°` dead plumb, added grounded crossbar/rear post, and aligned hitbox/clearance. Only a faint olive edge blur remains on the lower crescent edge (`D` optional polish). |
| **MG-05** `prop_pressure_plate.png` | **A — MUST GENERATE** (code grounded) | `L05/ending_01.webp` | `after_l05_pendulum.png` (`x=71`) | Grounding fix lowered the console flush to the floor, but the sprite itself is heavily tilted 3/4 perspective rather than flat side view. |
| **MG-10** `prop_crumbling_slab.png` | **D — OPTIONAL POLISH** | `L05/ending_01.webp`, `L10/ending_02.webp` | `l05_z4_twin_doors_w2.png`, `l02_z4_traps.png` | Current slab is functional with dust telegraph and collapse states; a flat orthographic side-view replacement improves alignment on close-ups. |
| **MG-07** `bg_l08_red_pyramid_exterior.png` | **B / D — OPTIONAL** | `L08/opening_01.webp` | `l08_z1_red_entry.png` (`mode=tomb`, `bg_l9_red_pyramid.png`) | Existing `bg_l5_bent_pyramid.png` or `bg_l8_red_dust_workbench.png` already provide desert exterior context; L08 currently opens cleanly inside the Red Pyramid vault matching `opening_02.webp`. Only generate if a distinct exterior Red Pyramid approach is desired. |
| **B-05** `boss_gunship_rig_wrecked.png` | **D — OPTIONAL POLISH** | `L10/ending_02.webp` | `l10_z1_gunship_arena.png` | Live gunship battle sprite matches comic cleanly; wrecked fuselage overlay is only used for optional post-fight debris dressing. |

**Confirmed Category A (`MUST GENERATE` — zero duplicates):**
1. **`MG-01`** — `bg_l01_cargo_hold_interior.png`
2. **`MG-02`** — `bg_l04_ship_vault_interior.png`
3. **`MG-03`** — `prop_spike_trap.png` (flat side-view)
4. **`MG-05`** — `prop_pressure_plate.png` (flat side-view)

---

## 4. Complete L01–L16 Live Runtime Traversal Matrix

All background paths and modes below were **printed directly from the live Godot `BackdropLayer` scene tree** (not read from JSON).

| Level | Zone(s) Tested | Runtime `BackdropLayer` (`mode` / `tex` / `water_vis`) | Comic Ref(s) | Traps / Props / Status |
|---|---|---|---|---|
| **L01** | `x=5.0`, `x=66.0` | `harbor` / `bg_l1_pier_nine.png` / `true` | `L01/opening_01..04.webp` | Pier OK; Cargo Hold interior needs **`MG-01`** |
| **L02** | `x=44.0` (+ 4 zones) | `museum` / `bg_l2_cairo_museum.png` / `false` | `L02/opening_01..04`, `mid_01..02`, `ending_01..03` | Erased statues updated & verified (`v_l02_erased_statue.png`); zero spirit orbs |
| **L03** | `x=8.0` (+ 3 zones) | `viaduct` / `bg_l3_viaduct_chase.png` / `false` | `L03/opening_01..03`, `ending_01..02` | Viaduct, train, anchored pendulum OK |
| **L04** | `x=150.0` (+ 3 zones) | `ship` / `bg_l4_auction_ship.png` / `true` | `L04/opening_01..03`, `ending_01..02` | Amber Shard 1 + timber post OK; interior vault needs **`MG-02`** |
| **L05** | `x=6.0` (EXT) | `desert` / `bg_l5_bent_pyramid.png` / `false` | `L05/opening_01.webp` | **VERIFIED** exterior entry + `L05_EntryArch` |
| **L05** | `x=58.0` (INT) | `tomb` / **`bg_l7_the_angle_breaks.png`** / `false` | `L05/opening_02..03`, `ending_01` | **VERIFIED FIXED** interior shaft before all combat/traps + plumb pendulum + chained slab |
| **L05** | `x=150.0` (INT W2/W3) | `tomb` / **`bg_l6_two_doors.png`** / `false` | `L05/ending_02.webp` | **VERIFIED FIXED** corbelled twin doors + stone ledge |
| **L06** | `x=52.0`, `x=88.5` (INT) | `tomb` / **`bg_l06_sand_warden_arena.png`** / `false` | `L06/opening_01..02`, `ending_01` | **VERIFIED** interior arena, clean doorway, 4f roar, claw marks decal at `x=88.5` |
| **L06** | `x=145.0` (INT W2/W3) | `tomb` / **`bg_l6_two_doors.png`** / `false` | `L06/ending_02.webp` | **VERIFIED FIXED** deeper twin-door chamber + plumb anchored pendulum |
| **L07** | `x=16.5` (+ 2 zones) | `desert` / `bg_l8_red_dust_workbench.png` / `false` | `L07/opening_01..03`, `ending_01..02` | **VERIFIED** camp tent + timber post + stone ledge |
| **L08** | `x=97.0` (+ 3 zones) | `tomb` / `bg_l9_red_pyramid.png` / `false` | `L08/opening_01..02`, `ending_01..02` | **VERIFIED** plumb pendulum, cyan Shard 2, wrapped mural; optional `MG-07` exterior |
| **L09** | `x=18.0` + comic p02 | `desert` / `bg_l10_aswan_quarry.png` / `false` | `L09/opening_01..02`, `ending_01..02` | **VERIFIED** actual `opening_02.webp` comic panel + quarry timber posts + turret laser |
| **L10** | `x=16.0` (+ 2 zones) | `desert` / `bg_l10_gunship_rig_arena.png` / `false` | `L10/opening_01..02`, `ending_01..02` | **VERIFIED** gunship arena + timber posts; optional `B-05` wrecked overlay |
| **L11** | `x=16.0` (+ 2 zones) | `desert` / **`bg_l11_nile_barge_day.png`** / `false` | `L11/opening_01..02`, `ending_01..03` | **VERIFIED FIXED** sunlit Nile gorge, zero dark water/rain overlay, timber posts |
| **L12** | `x=54.0` (+ 3 zones) | `tomb` / `bg_l14_granite_cage.png` / `false` | `L12/opening_01..02`, `ending_01..02` | **VERIFIED** cells, Rashid non-lethal capture, cropped spike slot (`MG-03` optional upgrade) |
| **L13** | `x=12.8` (+ 2 zones) | `desert` / `bg_l16_forest_of_stones.png` / `false` | `L13/opening_01..02`, `ending_01..02` | **VERIFIED** Sinai pillars + golden cup prop (`x=12.8`) |
| **L14** | `x=18.0` (INT) | `tomb` / `bg_l17_first_alphabet.png` / `false` | `L14/opening_01..02.webp` | **VERIFIED** mine tunnel, timber posts, Mummy debut (`linen_husk`) |
| **L14** | `x=160.0` (INT W2/W3) | `tomb` / **`bg_l18_turquoise_cave.png`** / `false` | `L14/ending_01..02.webp` | **VERIFIED** glowing turquoise cave |
| **L15** | `x=14.0` (INT) | `tomb` / **`bg_l18_turquoise_cave.png`** / `false` | `L15/opening_01..02.webp` | **VERIFIED** turquoise shrine + Kareem 4-frame `"walk"` ally |
| **L15** | `x=88.0` (INT) | `tomb` / `bg_l19_broken_seal.png` / `false` | `L15/ending_01..02.webp` | **VERIFIED** broken seal wheel chamber + Shard 4 |
| **L16** | `x=10.5` (+ 3 zones) | `desert` / `bg_l20_oath_stone.png` / `false` | `L16/opening_01..02`, `ending_01..06` | **VERIFIED** eclipse summit, `s1r_l16_cp_1` clear of `SummitOverlook`, Oath Stone 3-knock (`D02`) |

### Trap Geometry & Orientation Audit
- **Floor Spike Traps (`floor_spike_trap.gd`):** Bulky black `BoxMesh` slab removed; replaced with `0.018 m` flush floor slot and `region_rect` vertical rise capped at `0.42`. Zero hovering or underside clipping.
- **Pendulum Blades (`pendulum_blade_trap.gd`):** Sprite straightened `5.08° -> 0.00°` plumb around pivot pin. Floating black cylinder stub replaced with bolted crossbar, axle housing, rear anchor post, and strut. `_blade_area` aligned to crescent arc (`-arm_length_m * 0.78`), bottom clears dodge-roll height cleanly.
- **Falling Stone (`falling_stone_trap.gd`):** Sandstone dust material applied (no white quad squares).
- **Pressure Plate & Counterweight (`s1r_level_base.gd`, `timed_pressure_plate.gd`):** Plate seated flush on floor (`y=0.12`), `CounterweightSlab` connected to vertical iron guide chain.

---

## 5. Jashu Live Screen-Space Pixel Verification (`1280x720`, `cam_z = 11.5 m`)

Measured directly from the rendered framebuffer by subtracting a blank Jashu-hidden background reference frame (`jashu_00_bg_ref.png`), identical camera position `(11.5, 2.25, 11.5)`. See [jashu_pixel_height_verification.png](file:///d:/JAHU%20THE%20TRESURE%20HUNTING%20GAME%20PROJECT%20WITH%20ANTIGRAVITY/AI_BRIDGE/VISUAL_REVIEW/jashu_pixel_height_verification.png).

| State | `sprite.scale` | Visible `h` (px) | Visible `w` (px) | `top_y` | `bot_y` | Foreground Area (px²) | `sqrt(area)` vs `idle` |
|---|---|---|---|---|---|---|---|
| `01_idle` | `(0.991, 1.018)` | `148` | `72` | `278` | `425` | `3702` | `1.000 (+0.0%)` |
| `02_run` | `(0.930, 0.930)` | `135` | `106` | `290` | `424` | `4307` | `1.079 (+7.9%)` |
| `03_jump` | `(0.800, 0.800)` | `131` | `111` | `294` | `424` | `4184` | `1.063 (+6.3%)` |
| `04_fall` | `(0.780, 0.780)` | `130` | `106` | `296` | `425` | `3931` | `1.030 (+3.0%)` |
| `05_wall_run` | `(0.830, 0.830)` | `120` | `111` | `306` | `425` | `4110` | `1.054 (+5.4%)` |
| `06_landing` | `(0.991, 1.018)` | `148` | `72` | `278` | `425` | `3711` | `1.001 (+0.1%)` |
| `07_melee` | `(0.920, 0.920)` | `134` | `100` | `292` | `425` | `3676` | `0.996 (-0.4%)` |
| `08_pistol_aim` | `(0.910, 0.910)` | `133` | `100` | `293` | `425` | `3854` | `1.020 (+2.0%)` |
| `09_dodge` | `(0.780, 0.780)` | `96` | `110` | `330` | `425` | `4235` | `1.070 (+7.0%)` |
| `10_death` | `(0.900, 0.900)` | `61` | `143` | `365` | `425` | `4133` | `1.057 (+5.7%)` |

- **Boot baseline lock:** `bot_y = 424–425 px` across ALL 10 states (`<= 1 px` drift).
- **Camera lock:** `camera_z_offset == camera_wall_run_z_offset == 11.5 m`.
- **Wall-run intact:** Confirmed via `test_jashu_scale_consistency.tscn` (67 checks PASS).
- **Atlas integrity:** `jashu_sheet.png` SHA256 unchanged (`484FF2044F2FCE88DED1730FF223B2BDB1577FCC99AE50146B8FD25F6DACC7D3`).
- *(Note: remaining `+3%..+7.9%` area delta on side-running/dodging silhouettes comes from outstretched limbs & visible backpack compared to narrow tucked upright `idle[0]`; before the fix, `jump` was `+32.7%`, `fall` `+32.2%`, `wall_run` `+25.5%`, and `dodge` `+35.9%`.)*

---

## 6. Confirmed `MUST GENERATE` Copy-Paste Prompt Pack (Google Flow / Nano Banana)

> **Reference rule:** All four confirmed missing assets below are environment-only or prop-only. Strictly use `Attach/tag: none`.

### MG-01 — L01 Smuggler Barge Cargo Hold Interior Backdrop
- **Asset ID:** `MG-01` (Category A)
- **Level + Panel:** `L01` — `assets/comics/season_1/level_01/opening_03.webp`
- **Current Bad/Missing Asset:** Missing (`bg_l1_pier_nine.png` harbor exterior shows behind hold combat)
- **Exact Output:** Wide 2.5D interior cargo hold background
- **Dimensions / Format:** `1920x1080`, PNG (opaque)
- **Grid / Baseline / Facing:** Full-bleed panorama, flat floor line at bottom 15%, straight-on side view
- **Transparency:** Opaque
- **Destination Path:** `assets/textures/backgrounds/bg_l01_cargo_hold_interior.png`
- **Reference Images to Attach/Tag:** `Attach/tag: none`
- **Authority Ref:** `assets/comics/season_1/level_01/opening_03.webp`
- **Copy-Paste Prompt:**
```
2.5D side-scrolling game background panorama, interior steel-and-timber cargo hold of a weathered night smuggler barge at Alexandria harbor, riveted dark iron ribs and damp wooden plank bulkheads, warm amber hanging oil lanterns casting soft golden light through humid mist, stacked tied wooden shipping crates and coiled wet mooring ropes in dark recessed midground, no text, no watermark, no logos, no characters, no people, clear uncluttered lower corridor band, strict straight-on horizontal side-view orthographic parallax composition, gritty painterly archaeological thriller comic art style, deep teal-slate shadows and warm tungsten highlights, 16:9 widescreen 1920x1080.
```

### MG-02 — L04 Auction Ship Vault Interior Backdrop
- **Asset ID:** `MG-02` (Category A)
- **Level + Panel:** `L04` — `assets/comics/season_1/level_04/ending_01.webp`
- **Current Bad/Missing Asset:** Missing (`bg_l4_auction_ship.png` open night Nile water shows inside Shard 1 vault)
- **Exact Output:** Wide 2.5D enclosed ship-vault interior background
- **Dimensions / Format:** `1920x1080`, PNG (opaque)
- **Grid / Baseline / Facing:** Full-bleed panorama, flat floor line at bottom 15%, straight-on side view
- **Transparency:** Opaque
- **Destination Path:** `assets/textures/backgrounds/bg_l04_ship_vault_interior.png`
- **Reference Images to Attach/Tag:** `Attach/tag: none`
- **Authority Ref:** `assets/comics/season_1/level_04/ending_01.webp`
- **Copy-Paste Prompt:**
```
2.5D side-scrolling game background panorama, enclosed riveted steel lower-deck vault inside a vintage Nile steamer auction ship, heavy bolted bulkhead doorway at far right, warm brass cage wall sconces glowing amber against damp olive-grey steel panels, dark velvet-draped artifact shelves and wooden smuggling crates along rear wall, subtle warm golden reflection across steel plates, no characters, no people, no shards, no text, no watermark, no logos, clear uncluttered lower corridor band, straight-on side-view parallax game art, moody painterly archaeological thriller graphic novel style, 16:9 widescreen 1920x1080.
```

### MG-03 — Flat Side-View Floor Spike Trap Sprite
- **Asset ID:** `MG-03` (Category A)
- **Level + Panel:** `L02/ending_02.webp`, `L05/ending_01.webp`, `L12/ending_02.webp`
- **Current Bad/Missing Asset:** `assets/sprites/props/prop_spike_trap.png` (heavy 3/4 tilted grate; currently code-cropped to top 42%)
- **Exact Output:** Flat horizontal orthographic side-view row of sharp bronze/iron spikes
- **Dimensions / Format:** `512x256`, PNG (RGBA transparent)
- **Grid / Baseline / Facing:** Bottom bar flush at `Y = 248`, tips pointing straight UP (`90°`)
- **Transparency:** Clean transparent RGBA (zero green fringe)
- **Destination Path:** `assets/sprites/props/prop_spike_trap.png`
- **Reference Images to Attach/Tag:** `Attach/tag: none`
- **Authority Ref:** None
- **Copy-Paste Prompt:**
```
2D side-scrolling game trap prop sprite, STRICT FLAT ORTHOGRAPHIC SIDE-VIEW (ZERO 3/4 perspective tilt, camera completely level with floor), horizontal row of 9 sharp tapered ancient Egyptian rusted bronze-and-iron vertical spikes emerging straight up from a thin flat dark iron base bar along the bottom edge, aged verdigris patina and honed metallic needle tips, symmetrical straight-on front profile, crisp sharp edges, isolated centered on pure transparent background, no cast shadows, no floor, no text, no watermark, painterly realistic graphic novel game asset, 512x256.
```

### MG-05 — Flat Side-View Egyptian Pressure Plate Sprite
- **Asset ID:** `MG-05` (Category A)
- **Level + Panel:** `L05/ending_01.webp` (`l05_counterweight_puzzle`), `L08`, `L12`, `L15`
- **Current Bad/Missing Asset:** `assets/sprites/props/prop_pressure_plate.png` (heavy 3/4 diagonal tilt)
- **Exact Output:** Flat horizontal side-view stone/gold floor switch slab with cyan glyph seam
- **Dimensions / Format:** `512x160`, PNG (RGBA transparent)
- **Grid / Baseline / Facing:** Flat bottom line at `Y = 152`, straight-on side profile
- **Transparency:** Clean transparent RGBA
- **Destination Path:** `assets/sprites/props/prop_pressure_plate.png`
- **Reference Images to Attach/Tag:** `Attach/tag: none`
- **Authority Ref:** None
- **Copy-Paste Prompt:**
```
2D side-scrolling game prop sprite, STRICT FLAT ORTHOGRAPHIC SIDE-VIEW (ZERO 3/4 top-down perspective tilt), low wide carved sandstone ancient Egyptian floor pressure plate slab recessed in a bronze bezel frame, subtle glowing pale cyan glyph seam lining the narrow horizontal gap beneath the stepped gilded cap stone, aged chipped limestone texture, level flat bottom edge, isolated centered on pure transparent background, no floor, no cast shadows, no text, no watermark, painterly realistic graphic novel game asset, 512x160.
```

---

## 7. Optional Polish Prompts (Category D — Non-Blocking)

- **`MG-04` Clean Vertical Pendulum Blade (`512x768` RGBA, `assets/sprites/props/prop_pendulum_blade.png`, `Attach/tag: none`):** Replaces the slight olive fringe on the code-straightened (`0.00°`) blade.
- **`MG-07` Red Pyramid Exterior (`1920x1080` RGB, `assets/textures/backgrounds/bg_l08_red_pyramid_exterior.png`, `Attach/tag: none`):** Optional exterior intro before `L08` descends into `bg_l9_red_pyramid.png`.
- **`MG-10` Flat Crumbling Stone Slab (`512x160` RGBA, `assets/sprites/props/prop_crumbling_slab.png`, `Attach/tag: none`):** Flat side-view upgrade over current 3/4 tile.
- **`B-05` Wrecked Gunship Rig (`1024x512` RGBA, `assets/sprites/enemies/boss_gunship_rig_wrecked.png`, `Attach/tag: none`):** Optional post-boss debris matching `L10/ending_02.webp`.

*(Full copy-paste prompt bodies for `MG-04`, `MG-07`, and `MG-10` are preserved in Git/previous revision; `B-05` only requires a smoking/broken side-view variant matching `raw_art/boss_gunship_rig.png`.)*

---

## 8. Regression Suite Summary (`gl_compatibility` Headless)

- `tests/test_jashu_scale_consistency.tscn`: **67 checks**, `EXIT=0`, `ERR=0` — **PASS**
- `tests/test_aaa_pass1.tscn`: `run_hip_spread=0.68 px`, `EXIT=0`, `ERR=0` — **PASS**
- `tests/test_s1_reboot_campaign.tscn`: **356 checks** (`L02–L16`), `EXIT=0`, `ERR=0` — **PASS**
- `tests/test_s1_production_assets.tscn`: **1131 checks**, `EXIT=0`, `ERR=0` — **PASS**
- `tests/test_ledge_grip.tscn`: **37 checks**, `EXIT=0`, `ERR=0` — **PASS**
- `tests/test_l02_reboot.tscn`: **68 checks**, `EXIT=0`, `ERR=0` — **PASS**
- `tests/test_l12_fixes.tscn`: **20 checks**, `EXIT=0`, `ERR=0` — **PASS**
- `tests/test_batch1_stability.tscn`: **49 checks**, `EXIT=0`, `ERR=0` — **PASS**
- `tests/test_batch2_difficulty.tscn`: **49 checks**, `EXIT=0`, `ERR=0` — **PASS**
- `tests/test_l01_pilot.tscn`: **75 checks**, `EXIT=0`, `ERR=0` — **PASS**
- `tests/test_shared_v2_systems.tscn`: **43 checks**, `EXIT=0`, `ERR=0` — **PASS**
- `tests/test_pop_traps_and_quit_scare.tscn`: `EXIT=0`, `ERR=0` — **PASS**

---

## 9. Updated `MG-01..MG-05` Integration & Verification (2026-12-26)

**Status:** All 4 Category A assets (`MG-01`, `MG-02`, `MG-03`, `MG-05`) plus clean `MG-04` are **INSTALLED, REIMPORTED, CAPTURED, AND VERIFIED**. Proof sheet: [new_5_mg_proof_sheet.png](file:///d:/JAHU%20THE%20TRESURE%20HUNTING%20GAME%20PROJECT%20WITH%20ANTIGRAVITY/AI_BRIDGE/VISUAL_REVIEW/new_5_mg_proof_sheet.png).

| ID | Asset | Processed Output | Wiring & Live Verification |
|---|---|---|---|
| **MG-01** | `assets/textures/backgrounds/bg_l01_cargo_hold_interior.png` | `1920x1080` RGB PNG | Wired in `s1r_l01_pier_nine.gd` (`in_hold` `180.5..215.5`). Live capture `01_l01_cargo_hold.png` confirms backdrop active on left half; opaque dark-blue corrugated shipping wall covers right half behind Crate 09 (optional future tweak). |
| **MG-02** | `assets/textures/backgrounds/bg_l04_ship_vault_interior.png` | `1920x1080` RGB PNG | Wired in `s1r_l04.json` `backdrop_zones` (`86..184`, `232+`, `tomb` mode). Live capture `02_l04_ship_vault.png` clean; zero night Nile water or rain. |
| **MG-03** | `assets/sprites/props/prop_spike_trap.png` | `512x256` RGBA (flat 9-spike row) | Restored full `1.0` reveal height in `floor_spike_trap.gd` (`warning=0.24`, `extended=1.0`). Live capture `03_l12_flat_spikes.png` flush at `y=0.0`. |
| **MG-04** | `assets/sprites/props/prop_pendulum_blade.png` | `512x768` RGBA (`0.00 px` skew) | Replaced straightened blade. Live captures `04_l05_plate_pendulum.png` and `05_l08_clean_pendulum.png` dead-center, zero olive smudge. |
| **MG-05** | `assets/sprites/props/prop_pressure_plate.png` | `512x160` RGBA (flat side-view slab) | Wired flush on stone floor. Live capture `04_l05_plate_pendulum.png` crisp cyan seam, zero 3/4 tilt. |

**Re-run regression suites after `MG-01..MG-05` install (`gl_compatibility` headless):**
- `tests/test_l01_pilot.tscn`: **75 checks**, `EXIT=0`, `ERR=0` — **PASS**
- `tests/test_l12_fixes.tscn`: **20 checks**, `EXIT=0`, `ERR=0` — **PASS**
- `tests/test_pop_traps_and_quit_scare.tscn`: `EXIT=0`, `ERR=0` — **PASS**
- `tests/test_s1_reboot_campaign.tscn`: **356 checks** (`L02–L16`), `EXIT=0`, `ERR=0` — **PASS**
- `tests/test_s1_production_assets.tscn`: **1131 checks**, `EXIT=0`, `ERR=0` — **PASS**

**Remaining optional assets only:** `MG-07` (`bg_l08_red_pyramid_exterior.png`, `16:9`), `MG-10` (`prop_crumbling_slab.png`, `4:1`), `B-05` (`boss_gunship_rig_wrecked.png`). Also note `raw_art/STORY NOVELS/cultist_brute_windup_strip_67f7df9b.png` differs in hash from the staged `cultist_brute_windup_strip.png`; windup strips remain staged. `data/levels/s1_l02.json` untouched (`D08`). `jashu_sheet.png` SHA256 unchanged (`484FF2044F2FCE88DED1730FF223B2BDB1577FCC99AE50146B8FD25F6DACC7D3`). `user_approved: false`.
