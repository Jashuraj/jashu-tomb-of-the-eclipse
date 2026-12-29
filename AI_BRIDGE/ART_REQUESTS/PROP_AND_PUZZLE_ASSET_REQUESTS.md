# Prop & Biome Puzzle Mechanism Asset Requests

**Protection rule:** Keep `assets/sprites/props/prop_cell_switch.png` on disk for legacy test asset existence checks, but zero reboot puzzles reference it (replaced by sculpted stone/iron plinths + carved medallions in `s1r_level_base.gd`).
**Attach/tag:** None. Pure transparent background PNGs, 512x512 or 768x512, crisp bottom edge aligned with zero empty transparent bottom padding.

## Dedicated Puzzle Console Replacements (Replace Procedural Plinth Meshes Later)
| Level | Puzzle ID | Skin Key | Desired Authored Prop |
|---|---|---|---|
| L03 | `l03_manifest_cipher` | `relay_plate` | Weathered railway brass relay box with 3 recessed symbol slots |
| L04 | `l04_ballast_valve` | `ballast_valve` | Riveted iron nautical ballast wheel pedestal |
| L05 | `l05_sun_gallery_lock` | `sun_medallion` | Carved Dahshur limestone sun-dial altar |
| L06 | `l06_sanctum_seal_puzzle` | `sanctum_seal` | Cracked golden-sandstone sanctum stele |
| L09 | `l09_obelisk_cipher` | `obelisk_drum` | Heavy pink Aswan granite counter-drum pedestal |
| L10 | `l10_hangar_override_puzzle` | `pylon_override` | Industrial bronze/iron pylon breaker housing (no cyan circles!) |
| L11 | `l11_barge_manifest_lock` | `evidence_lock` | Brass-bound ship manifest strongbox stand |
| L12 | `l12_yard_decree_puzzle` | `prison_latch` | Barred iron cell decree lockbox |
| L15 | `l15_shrine_lock` | `shrine_socket` | Verdigris-copper turquoise shrine seal plinth |
| L16 | `l16_oath_seal_puzzle` | `oath_seal` | Dark basalt Oath Stone seal pedestal |

## Copy-Ready Prompt Template
```
Single 2.5D game prop sprite on pure transparent background, centered front-three-quarter view, bottom base perfectly flat and touching lower edge with zero floating shadow, stylized graphic-novel inked outlines, muted weathered Egyptian adventure palette, zero neon glow circles, zero floating text, zero characters: <DESIRED_PROP>.
```
