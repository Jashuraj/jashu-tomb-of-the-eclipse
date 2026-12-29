# Visual Defect Audit (Creator Image Feedback & Campaign Scan)

Generated against post-`323e0c9` working tree (`gl_compatibility`, Godot `4.7.2`).

## Resolved Direct Visual Defects
| Defect | Source / Capture | Root Cause | Fix Applied |
|---|---|---|---|
| Floating cyan/yellow circles on L16 props | `l16_01_establish.png` | `KeeperFlameStatue` spawned `IgnitionCue` `SphereMesh` | Removed in `323e0c9` (`keeper_flame_statue.gd`) |
| Unnecessary cyan/red solid dots on L10 pylon | `l10_pylon_offline.png` | `ArenaPylon_1` rendered solid `SphereMesh` dots | Replaced with soft radial lantern glows in `323e0c9` |
| Diagonal cyan relay beam across L10 sky | `l10_pylon_powered.png` | `ArenaPylon_1_RelayBeam` `BoxMesh` stretched diagonally | Removed completely from `_build_pylons()` & `_apply_pylon_node_visuals()`; locked in `test_l10_pylon_d06.gd` |
| Levitating gap beneath rear props (L16 & 52 floor-standing entries across L03-L16) | `l16_01_establish.png` | Every floor slab ends at `z_min=-2.0`, while `s1r_level_base.gd` clamped `"background"` floor-standing props to `pz=-2.4` (0.4m behind deck edge) | Clamped floor-standing props onto deck (`z >= -1.72` when `pz < -1.78`) and added grounded radial contact shadow quad at `floor_y + 0.012` |
| Two sunk L10 boulders (`-0.202m`) | `s1r_l10.json` `L10_LampExit`, `W3_L10_Prop5` | Authored `y=0.72` placed visible bottom below `y=0.0` | Raised `y` to `0.922` (`diff=0.000m`) |
| Generic `prop_cell_switch.png` in 10 reboot puzzles | `s1r_l03..l16.json` | `"sprite": "switch"` routed all 10 puzzles to one cell-switch sprite | Replaced all 10 with biome-matched sculpted stone/iron plinths + front-mounted carved medallions (`z=-0.49`) |
| Thin / shrunk airborne Jashu silhouette | `scenes/player/Jashu.gd` | `ANIM_VISUAL_SCALE_NORM` shrank `jump=0.80, fall=0.78, lane_hop=0.79, wall_run=0.83, dodge=0.78` | Normalized against immutable master sheet alpha heights (`jump=0.98, fall=0.92, lane_hop=0.95, wall_run=1.00, dodge=0.93, walk/run=1.00`) |

## Open Art-Wave Defects (Require Creator Artwork — Prompts Provided)
- **Floor/wall/backdrop mismatch (L16, L15, L12, L11, L07):** `s1r_l16.json` uses pale beige `tex_pyramid_limestone.png` top deck + bright orange-brown `tex_turquoise_mine.png` side face behind dark slate `bg_l20_oath_stone.png`. Exact copy-ready seamless tile prompts written to `AI_BRIDGE/ART_REQUESTS/BACKGROUND_ASSET_REQUESTS.md`.
- **Walk/jump/wall-run frame count:** Immutable master sheet `jashu_sheet.png` remains untouched (SHA-256 locked). Add-on strip prompts written to `AI_BRIDGE/ART_REQUESTS/CHARACTER_ANIMATION_REQUESTS.md`.
- **Dedicated puzzle console sprites & collapsing panel debris textures:** Prompts in `PROP_AND_PUZZLE_ASSET_REQUESTS.md` and `COLLAPSING_WALL_ASSET_REQUESTS.md`.

## Minor Visual Polish Notes Spotted in Fresh Captures
- `l02_02_traversal.png`: `GalleryBridgePlatform` sits cleanly across the gap with zero wall-run; downward shadow darkens the pit beneath the ledge.
- `l05_02_traversal.png`: `BentStepLedge` balcony visually overlaps the `BentSteepWall` mid-band center; `WEIGHT SHIFT [Q] — EXTEND GRIP (STAMINA)` clips slightly behind the top banner; `LEDGE` prompt touches Nour's dialogue box when dialogue plays simultaneously.

## Spatial Audit Summary (`tools/audit_prop_spatial.py` -> `AI_BRIDGE/PROP_SPATIAL_AUDIT.json`)
- `total_props=190`, `missing=0`, `grounding_gt12cm=0`, `rear_z_clamped=52`, `enemy_overlaps=0`, `snipers=25`, `snipers_blocked=0`, `switch_puzzles=0`, `premature_wr=0`.
