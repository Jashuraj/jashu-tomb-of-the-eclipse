# Batch 1-4 & Art Upload Checklist

## Existing Repository Extraction Audit (Verified Directly)
Read-only inventory confirmed **zero missing files** between `raw_art/` and `assets/`:
- `raw_art/batch_4_textures` -> `assets/textures/`: **5/5 packed**.
- `raw_art/batch_4_audio` -> `assets/audio/`: **3/3 `.ogg` packed**.
- `raw_art/batch_4_ui` -> `assets/textures/title_menu/` + `assets/textures/ui/`: **5/5 icons + logo + all 8 sliced `icon_*.png` touch icons packed**.
- `raw_art/batch_1`, `batch_2a`, `batch_2b`, `batch_3b`, `batch_3_refs`: source frames already packed into locked `jashu_sheet.png`, portraits, slides, and enemy/NPC sheets.
- `assets/comics/season_1/`: **86 WebP panels** present across prologue and `level_01..level_16`.
- `raw_art/GPT/JASHU_TOMB_OF_THE_ECLIPSE_COMPLETE_OVERHAUL/PROJECT_SOURCE/assets/`: **0 missing PNG/WebP/OGG/WAV files** compared to live `assets/`.

## Pending Creator Uploads (Optional Next Art Wave)
- [ ] `assets/textures/oath_stone/tex_oath_summit_floor.png` (L16 floor matching dark slate eclipse bg)
- [ ] `assets/textures/oath_stone/tex_oath_summit_wall.png` (L16 slab side matching floor)
- [ ] `assets/textures/turquoise_shrine/tex_shrine_floor.png` & `tex_shrine_wall.png` (L15)
- [ ] `assets/textures/granite_prison/tex_prison_floor.png` & `tex_prison_wall.png` (L12)
- [ ] `assets/textures/nile_barge_day/tex_barge_sun_timber.png` (L11)
- [ ] `assets/textures/red_camp/tex_red_camp_ground.png` (L07)
- [ ] Jashu add-on locomotion strips under `assets/sprites/player/addons/` (do NOT alter `jashu_sheet.png`)
- [ ] Dedicated biome puzzle console sprites (10 items in `PROP_AND_PUZZLE_ASSET_REQUESTS.md`)
- [ ] Collapsing wall-run panel & debris textures (`COLLAPSING_WALL_ASSET_REQUESTS.md`)
