# Batch 1-4 & Art Upload Checklist

## Existing Repository Extraction Audit (Verified Directly)
Read-only inventory confirmed **zero missing files** between `raw_art/` and `assets/`:
- `raw_art/batch_4_textures` -> `assets/textures/`: **5/5 packed**.
- `raw_art/batch_4_audio` -> `assets/audio/`: **3/3 `.ogg` packed**.
- `raw_art/batch_4_ui` -> `assets/textures/title_menu/` + `assets/textures/ui/`: **5/5 icons + logo + all 8 sliced `icon_*.png` touch icons packed**.
- `raw_art/batch_1`, `batch_2a`, `batch_2b`, `batch_3b`, `batch_3_refs`: source frames already packed into locked `jashu_sheet.png`, portraits, slides, and enemy/NPC sheets.
- `assets/comics/season_1/`: **86 WebP panels** present across prologue and `level_01..level_16`.
- `raw_art/GPT/JASHU_TOMB_OF_THE_ECLIPSE_COMPLETE_OVERHAUL/PROJECT_SOURCE/assets/`: **0 missing PNG/WebP/OGG/WAV files** compared to live `assets/`.

## Integrated From `raw_art/STORY NOVELS/` (2026-12-30)
- [x] `new.zip`: 7/7 assets cleaned (exact inverse-alpha Gemini star unblend `a_core=0.298`, zero residual sparkles) & wired:
  - `assets/textures/oath_stone/tex_oath_summit_floor.png` (`s1r_l16.json`)
  - `assets/textures/oath_stone/tex_oath_summit_wall.png` (`s1r_l16.json`)
  - `assets/textures/backgrounds/bg_l16_oath_eclipse.png` (`s1r_l16.json`)
  - `assets/textures/turquoise_shrine/tex_shrine_floor.png` (`s1r_l15.json`)
  - `assets/textures/granite_prison/tex_prison_floor.png` (`s1r_l12.json`)
  - `assets/textures/nile_barge_day/tex_barge_sun_timber.png` (`s1r_l11.json`)
  - `assets/textures/red_camp/tex_red_camp_ground.png` (`s1r_l07.json`)
- [x] `batch 1.zip`..`batch 4.zip`: **55 illustrated story-novel WebP panels** watermark-cleaned and replaced across Prologue (`panel_01..08`) and L01–L10 opening (`86/86` comic JSON references valid, `16.55 MB`). Existing L10 ending and L11–L16 panels preserved pending Batch 5+.
- [x] `assets/sprites/props/prop_ledge_platform_industrial.png` (`1024x437` RGBA): riveted steel harbor catwalk gantry wired into L01 (`LedgeDemoPlatform`, `PierBridgePlatform`) and `s1r_level_base.gd` industrial ledges (L03, L04, L09–L12).

## Pending Creator Uploads (Optional Next Art Wave)
- [ ] Batch 5+ story-novel comic panels for L10 endings and L11–L16
- [ ] Jashu add-on locomotion strips under `assets/sprites/player/addons/` (do NOT alter `jashu_sheet.png`)
- [ ] Dedicated biome puzzle console sprites (10 items in `PROP_AND_PUZZLE_ASSET_REQUESTS.md`)
- [ ] Collapsing wall-run panel & debris textures (`COLLAPSING_WALL_ASSET_REQUESTS.md`)
