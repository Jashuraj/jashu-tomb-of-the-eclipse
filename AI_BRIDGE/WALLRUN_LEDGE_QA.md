# Wall-Run, Ledge Grip & Canon Gate QA

## Canon Wall-Run Gate (Zero Before L05)
| Level | Previous Wall-Runs | Current Wall-Runs | Replacement / Teaching Role |
|---|---|---|---|
| L01 Pier Nine | 1 (`WallRunPierZone`) | **0** | Grounded steel `PierBridgeLedge` (`x=59.5, y=1.15, w=6.6`) with X-braces |
| L02 Hall of Erased Faces | 1 (`GalleryWallRunZone`) | **0** | Stone/brass `GalleryBridgeLedge` (`x=60.0, y=1.1, w=5.8`) + linked `GalleryBridgeChain` |
| L03 Midnight Viaduct | 2 (`Platform9_BridgeWall`, `ExpressRoof_GapRun`) | **0** | `Platform9_BridgeChain` (`x=36.0`) + `ExpressRoof_BeamLedge` (`x=178.0`) |
| L04 Auction Ship | 2 (`Rigging_SideRun`, `Ballast_RiseRun`) + `weight_shift` puzzle gate | **0** | `Rigging_SideChain` (`x=53.5`) + `Ballast_CraneLedge` (`x=186.8`); removed premature `requires_power` |
| L05 Bent Pyramid | 2 (`BentSteepWall`, `W3_L05_WallRun`) | **2** | First canonical lesson: `BentSteepWall` (safe teaching band) + `W3_L05_WallRun` (`collapsing: true`, 3 panels) |
| L06-L16 | Preserved | Preserved | All zones upgraded to strict mid-band attach strips with visual grip trim |

## Mid-Band Attach & State Priority (`wall_run_zone.gd`, `Jashu.gd`, `s1r_level_base.gd`)
- `run_band_min_y = base_y + height * 0.25`, `run_band_max_y = base_y + height * 0.72`.
- `WallRunZone.contains_mid_band(world_pos)` checks `x_min..x_max` and `torso_y = world_pos.y + 0.85` strictly inside the mid-band.
- Rejects top-cap approaches, below-band approaches, outside-X approaches, and grounded contact.
- Priority lock blocks wall-run attach while `_is_ledge_hanging`, `_mantle_active`, `_active_chain`, `_carry_item`, or `_in_mind_room`.
- Ledge grip system remains strictly opt-in (`ClimbableLedge` nodes only; solid walls are not auto-climbable).

## Collapsing Wall-Run Panel Rules (`W3_L05_WallRun`)
- Segmented into 3 independent `StaticBody3D` panels with crack/wobble telegraph.
- Plays permitted existing `AudioManager.SFX_PATHS[&"sfx_trap_slab_crack"]` (zero T-034 audio).
- Panel remains physically solid while player occupies `[x_start, x_end + 0.45m]`.
- Falls only after player clears trailing edge + `0.45m` safety margin and `0.34s` crack delay expires.
- `_reset_collapsing_wall_panels()` deterministically restores all panels and `collision_layer = 32` on checkpoint respawn.

## Honest Power Prompts
- `Weight Shift`: `"WEIGHT SHIFT [Q] — EXTEND GRIP (STAMINA)"` (wall sign gated to `level_num >= 5` only).
- `Stone Recall`: `"STAND AT ECHO STONE TO REVIEW MEMORY (-LUCIDITY)"` (never claims rewind or healing).
