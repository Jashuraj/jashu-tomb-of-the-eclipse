# Season 1 Reboot — Asset Tracker

| Asset Group | Location | Count | Status | Notes |
| --- | --- | ---: | --- | --- |
| Character Identity Refs | `raw_art/` | 7 | AVAILABLE | Jashu, Tariq, Khaled, Nour, Kareem, Rashid, Sand Warden |
| Jashu Sprite Atlas | `assets/sprites/player/jashu_sheet.png` | 1 | REUSE | `2048x2048`, 8x8, 256px cells, wall_run intact |
| Jashu 3D GLB | `assets/models/jashu_15k.glb` | 1 | NOT READY | 0 bones, 0 animations, 7.14 MB |
| UI Portraits (Existing) | `assets/sprites/ui/*_portrait*.png` | 7 | REUSE | Jashu x2, Nour, Tariq, Khaled, Kareem, Flanker |
| UI Portraits (Missing) | `rashid_portrait.png`, `sand_warden_portrait.png` | 2 | TO CREATE (FREE) | Crop from existing refs in Phase 2 |
| Enemy & Boss Atlases | `assets/sprites/enemies/` | 15 | REUSE | 11 regular + 4 bosses |
| NPC Atlases | `assets/sprites/npcs/` | 2 | REUSE | `tariq_khaled_sheet`, `nour_sheet` |
| Painted Backgrounds | `assets/textures/backgrounds/` | 20 | REUSE | `1920x1080` panoramas |
| Props & Traps | `assets/sprites/props/` | 37 | REUSE | Includes 5 PoP traps, `prop_crate_09.png`, van, boat, arch, train |
| VFX Textures | `assets/sprites/vfx/` | 8 | REUSE | Dust, gas, explosion, flare, laser, sand |
| Music Loops | `assets/audio/music/` | 19 | REUSE | OGG Vorbis |
| SFX | `assets/audio/sfx/` | 61 | REUSE | Includes `crate_knock_three.wav` & `crate_knock_single.wav` (`D02`) |
| New Shared SFX | `comic_page_turn`, `comic_panel_hit`, `statue_ignite`, `coin_pickup`, `lever_pull`, `chain_grab` | 6 | TO CREATE (FREE) | Local Python synth |
| Blueprint v2.0 Shared Props | `prop_keeper_flame_statue`, `prop_signal_relay`, `prop_climb_chain`, `prop_lever` (+ pulled), `prop_coin`, `prop_crusher_gate`, `prop_mirror_plate`, `prop_iron_gate_side`, `prop_blast_shutter_side`, `prop_tomb_door_side`, `prop_steam_vent_pipe`, `prop_crane_container_load`, `prop_crate_09` | 14 | EXISTS (PAINTED) | Keyed, WM-cleaned, proofed in `v2_raw_art_check.png` |
| Hold Worker NPC Atlas | `assets/sprites/npcs/hold_worker_sheet.png` | 1 | EXISTS (PAINTED) | 4x1 (`256x256` cells, idle + warning gesture) |
| Comic Panels — Prologue | `assets/comics/season_1/prologue/` | 8 | EXISTS (WebP) | `panel_01..08.webp` cleaned + wired in `ComicSequencePlayer` |
| Comic Panels — Level 01 | `assets/comics/season_1/level_01/` | 4 | EXISTS (PAINTED WebP) | `opening_01..04.webp` user-illustrated, white border + WM cleaned |
| Comic Panels — L02 | `assets/comics/season_1/level_02/` | 0 | NOT STARTED | Runtime JSONs reuse `bg_l2_cairo_museum.png`; custom panels pending |
| Comic Panels — L03–L16 | `assets/comics/season_1/level_03..16/` | ~120 | NOT CREATED | Held behind L01 quality gate & style approval |
| Legacy Placeholder VO | `assets/audio/vo/` | 98 | DEV PLACEHOLDER ONLY | Per `D10`: temporary dev TTS only, never final acting |
| Reboot Temp VO (Prologue + L01) | `assets/audio/voice/s1/` | 25 | DEV PLACEHOLDER ONLY | 8 Prologue + 17 L01 temp OGGs (`D10`); `l02/` NOT STARTED; `l03..l16/` not started |
