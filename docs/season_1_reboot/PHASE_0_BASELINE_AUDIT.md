# PHASE 0 — Complete Verified Baseline Audit

*All observations verified directly from files on disk at commit `3fd30c5146797bb2b783ec87fa1a6fb879725f58`.*

---

## 1. Git & Working-Tree Safety State
- **Branch:** `master`
- **HEAD Commit:** `3fd30c5146797bb2b783ec87fa1a6fb879725f58` (`fix(3d): read dynamic GLB normal and metallicRoughness indices`)
- **Pre-existing Modified File (Preserved Untouched):**
  - `data/levels/s1_l02.json` (`214` insertions / `214` deletions). `git diff -w` confirmed JSON object keys re-sorted alphabetically (`beat_type`, `dialogue_id`, `id`, `x_trigger`) plus formatting/line-ending difference.
- **Pre-existing Untracked Files (Preserved Untouched):**
  - `STORY_AND_DIALOGUE_COMPLETE.md`, `tools/compile_story_bible.py`
  - `jashu_sheet.png` (root duplicate of `assets/sprites/player/jashu_sheet.png`) + `jashu_sheet.png.import`
  - `assets/models/jashu_15k_0.jpg`, `jashu_15k_1.jpg`, `jashu_15k_1.png`, `jashu_15k_2.png` (+ `.import` files)
- **New Documentation Folder Created This Milestone:** `docs/season_1_reboot/` (21 `.md` files total, zero code/assets altered).
- **Ignore Hygiene Verified (`Test-Path` = `True`):**
  - `raw_art/.gdignore`, `Uploads/.gdignore`, `backups/.gdignore`, `exports/.gdignore`
  - `.gitignore` excludes `.godot/`, `exports/`, `*.apk`, `*.aab`, `*.pck`, `*.wasm`, `*.exe`, `*.zip`, `*.keystore`, `*.jks`, `export_presets.cfg`, `.env`, `Uploads/`, `raw_art/`, `backups/`, while keeping `!*.uid` tracked.
- **Last Live Web Deploy:** `f180318` on `jashuraj.github.io` (`/tomb-of-the-eclipse/`, `index.pck` = `100,846,532` bytes / `96.17 MB`).

---

## 2. Verified Engine & Export Configuration
- **Godot Version:** `4.7.2.stable.official.ed1daf0bf` (`D:\tools\godot-4.7.2\Godot_v4.7.2-stable_win64_console.exe`)
- **`project.godot`:**
  - `config/name = "Jashu: Tomb of the Eclipse"`
  - `run/main_scene = "res://ui/title_screen.tscn"`
  - `renderer/rendering_method = "gl_compatibility"`
  - `renderer/rendering_method.mobile = "gl_compatibility"`
  - `textures/vram_compression/import_etc2_astc = true`
  - `window/size = 1280x720`, stretch `canvas_items` / `expand`, `orientation = 4` (landscape)
  - `buses/default_bus_layout = "res://default_bus_layout.tres"` (`Master`, `Music`, `SFX`, `VO` — verified no separate `UI` bus yet)
- **Autoloads (8):** `GameManager`, `SaveManager`, `AudioManager`, `DialogueManager`, `CraftingDB`, `TransitionManager`, `CombatDirector` (`systems/combat_director.gd`), `LiveLevelEditor`
- **Renderer Safety Scan (`shaders/`, `ui/`, `scenes/`, `systems/`, `autoloads/`):**
  - **`0` active occurrences** of `hint_screen_texture`, `VideoStreamPlayer`, `VoxelGI`, `SDFGI`, `FogVolume`, or `forward_plus`.
- **`export_presets.cfg` (local, gitignored):**
  - Preset 0 (`Web`): `exports/web/index.html`, `thread_support=false`, excludes `raw_art/*,Uploads/*,backups/*,assets/models/*,assets/menu/*,jashu_sheet.png,tests/*,tools/*,docs/*,*.md` and unused old menu PNGs.
  - Preset 1 (`Android`): `com.jashuraj.tomboftheeclipse`, `arm64-v8a`, signed APK already exported earlier at `exports/android/jashu-tomb-of-the-eclipse.apk` (`116.39 MB`).

---

## 3. Verified Asset Inventory & Reuse Verdict

| Category | Actual Path / Files | Count / Size | Reuse Verdict |
| --- | --- | --- | --- |
| **Player Sprite Atlas** | `assets/sprites/player/jashu_sheet.png` + `jashu_sheet_meta.json` | `2048x2048`, `8x8` grid, `256x256` cells (`2,412 KB`) | **REUSE** (`idle`, `run`, `jump`, `fall`, `lane_hop`, `wall_run [0,3..5,3]`, `shoot_aim`, `parry`, `slash_1/2/3`, `dodge`, `death`, `stone_recall_kneel`, `mind_cast`, `hurt`) |
| **Jashu 3D GLB** | `assets/models/jashu_15k.glb` | `7.14 MB`, `1` mesh, **`0` skins, `0` animations** | **DO NOT USE FOR GAMEPLAY** (static unrigged mesh) |
| **Character Refs (`raw_art/`)** | `JASHU EXACT.png` (`1152x1536`), `Asset 04 — Jashu, the explorer.png` (`1817x2272`), `batch_3_refs/tariq_ref_right.png`, `khaled_ref_right.png`, `batch_5_refs/nour_ref_right.png`, `batch_6_refs/kareem_ref_right.png`, `rashid_ref_right.png`, `sand_warden_ref_right.png` (`2048x2048` each) | 8 high-res source refs | **REUSE** as locked visual identity refs for comics |
| **UI Portraits** | `assets/sprites/ui/{jashu_portrait_normal,jashu_portrait_low,nour_portrait,tariq_portrait,khaled_portrait,kareem_portrait,knife_flanker_portrait}.png` | 7 portraits (`256x256` Jashu, `128x128` NPCs) | **REUSE** (Rashid & Sand Warden portraits missing) |
| **NPC Atlases** | `assets/sprites/npcs/tariq_khaled_sheet.png` (`2048x512`), `nour_sheet.png` (`2048x256`) | 2 atlases | **REUSE** |
| **Enemy & Boss Atlases** | `assets/sprites/enemies/` (`smuggler`, `ironwing_rifle`, `ironwing_shield`, `knife_flanker`, `breacher_shotgun`, `cultist_brute`, `saboteur_grenadier`, `scarab_swarm`, `linen_husk`, `tomb_crawler`, `khopesh_guardian`, `boss_sand_warden`, `boss_gunship_rig.png`, `boss_rashid`, `boss_kareem`) | 11 regular + 4 bosses | **REUSE** |
| **Props & Traps** | `assets/sprites/props/prop_*.png` (includes `van`, `zodiac_boat`, `tomb_arch_exit`, `tomb_door`, `iron_gate`, `metro_train`, `oath_stone`, `spike_trap`, `pendulum_blade`, `crumbling_slab`, `rolling_boulder`, `pressure_plate`, `ancient_crate`, etc.) | 36 PNGs | **REUSE** |
| **VFX Sprites** | `assets/sprites/vfx/vfx_*.png` | 8 PNGs | **REUSE** |
| **Background Panoramas** | `assets/textures/backgrounds/bg_l1..bg_l20*.png` | 20 panoramas (`1920x1080`) | **REUSE** across 16 levels |
| **Biome Textures** | `assets/textures/{pier_nine,cairo_museum,viaduct,auction_ship,bent_pyramid,two_doors,red_pyramid,aswan_quarry,sinai_cliff,turquoise_mine}/` | 10 biome sets | **REUSE** |
| **Legacy Intro Slides** | `assets/sprites/intro/slide_01..04.png` | `25.05 MB` source (`compress=1`) | **REFERENCE ONLY** (do not mix with comic panels) |
| **Title Menu Art** | `assets/textures/title_menu/eclipse_*.png`, `menu_bar_active.png`, `menu_icon_*.png` (`compress=0`!) + unused `menu_ruins_bg`, `menu_hunter_back`, `menu_mummy` | 15 PNGs | **REUSE active 12**; compress lossless PNGs if Web budget tightens |
| **Legacy Title Parallax** | `assets/textures/title_parallax/` (`1` ref found) | 4 PNGs | **VERIFY/ARCHIVE** (not delete yet) |
| **Music Loops** | `assets/audio/music/*.ogg` | **19 OGGs (`52.82 MB`!)** | **REUSE** (re-encode candidate for Web size!) |
| **SFX** | `assets/audio/sfx/` | 27 WAV + 32 OGG | **REUSE** (add 4 free comic/knock SFX later) |
| **Legacy VO** | `assets/audio/vo/*.wav` + `.vo_manifest.json` | **98 WAVs (`31.42 MB`!)** | **RECREATE** (old SAPI TTS draft, huge PCM size) |
| **Comic Art** | `assets/comics/` | **DOES NOT EXIST** | **CREATE** level by level after approval |
| **Reboot Dialogue Data** | `data/season_1_reboot/` | **DOES NOT EXIST** | **CREATE** in Phase 4 |
| **Reboot Voice Folder** | `assets/audio/voice/` | **DOES NOT EXIST** | **CREATE** in Phase 4 |

---

## 4. Feature Classification (Strict Evidence Status)

### A. Verified Existing Features (Confirmed Directly in Source Files)
- **Player Controller (`scenes/player/Jashu.gd`, `1,972` lines; `resources/tuning_config.gd`):** Dual-lane (`Z = 0.0` / `lane_back_z = -4.0`), `wall_run`, `dodge`, `afterimage`, `slash_1` combo, `parry`, `gun_parry`, `request_shoot`, `stone_recall`, `weight_shift`, `coyote`, `jump_buffer`.
- **Combat Director (`systems/combat_director.gd`, `183` lines):** `MAX_CONCURRENT`, horizontal `separation`, `request_attack`, `is_visible_in_camera`, `reset`.
- **Mind Room (`ui/mind_room_overlay.gd`, `434` lines + `.tscn`):** Verified `BEFORE` / `EVENT` / `AFTER` timeline scrubber, `shatter`, `low_lucidity` glitch.
- **Cold-Weld DB (`autoloads/CraftingDB.gd`, `113` lines):** `cold_weld`, `weld_part`, `air_dart`, `sky_iron`, `extended_barrel`.
- **Audio Engine (`autoloads/AudioManager.gd`, `475` lines):** `VO` bus, music `duck`, `play_vo`, `stop_vo`, `play_music`, `play_sfx`, `apply_volume_settings`.
- **Transitions (`autoloads/TransitionManager.gd`, `181` lines):** `transition_to`, `fade`, `eclipse` ring.
- **HUD & Touch (`ui/hud_main.gd`, `1,426` lines):** `direction_pad` (zero virtual stick), `BtnCyclePower`, `BtnParry`, `BtnPower`, `touch_mode`, `hud_style`, `SafeArea`.
- **Main Menu (`ui/title_screen.gd`, `780` lines):** `eclipse_menu_bg`, `trigger_quit_scare`, `ChapterSelect`, `SettingsMenu`, `Continue`.
- **Level Complete (`ui/level_complete.gd`, `325` lines):** Reads `data/story_debriefs_s1.json`, `Rank`, `NextBtn`, `ReplayBtn`, `TitleBtn`.
- **Expedition Map (`ui/components/expedition_map_overlay.gd`, `367` lines):** `evidence`, `zone`, `pause`.
- **12 Enemy/Boss Scripts (`scenes/enemies/`):** `smuggler_melee` (490), `ironwing_rifle` (380), `ironwing_shield` (533), `knife_flanker` (465), `breacher_shotgun` (452), `cultist_brute` (433), `saboteur_grenadier` (501), `scarab_swarm` (229), `mummy_enemy` (622), `boss_sand_warden` (829), `boss_gunship_rig` (492), `boss_duelist` (549).
- **14 Interactable/Trap Scripts (`scenes/interactables/`):** Includes all 5 PoP-style traps (`floor_spike_trap`, `pendulum_blade_trap`, `crumbling_slab`, `rolling_boulder_trap`, `timed_pressure_plate`) + `wall_run_zone`, `lane_portal`, `stressed_column`, etc.
- **20 Legacy Levels (`scenes/levels/s1_l01..s1_l20`) + `test_room.tscn` + `38` `.tscn` test scenes.**

### B. Partially Implemented Features (Gaps Found on Disk)
- **Single Source of Truth Dialogue:** `DialogueManager.gd` reads `data/dialogue_s1.json` (`98` keys), **BUT `52` inline script lines** inside `scenes/levels/s1_l*.gd` disagree with `data/dialogue_s1.json`, AND `ui/intro_sequence.gd` slides differ from `intro_01..04` in JSON.
- **Settings Audio & Subtitles (`autoloads/SaveManager.gd`, `ui/settings_menu.gd`):** Has `music_volume`, `sfx_volume`, `subtitle_size`, `hud_style`, `touch_mode`, **BUT is missing `vo_volume` slider and `subtitle_enabled` on/off toggle**.
- **Audio Buses (`default_bus_layout.tres`):** Has `Master`, `Music`, `SFX`, `VO`, **BUT no dedicated `UI` bus**.
- **Character Portraits (`DialogueManager.SPEAKER_PORTRAIT_PATHS`):** Only `jashu`, `tariq`, `khaled`, `nour`, `kareem` wired; **Rashid and Sand Warden portraits missing**.
- **Voice Acting (`assets/audio/vo/`):** Only legacy Windows SAPI TTS WAV placeholders (`31.42 MB`), NOT final recorded voice acting.
- **Campaign Structure:** Currently **20** legacy levels with mixed pacing, NOT the approved **16-level, 4-act** continuous reboot.
- **3D Model (`assets/models/jashu_15k.glb`):** Imports cleanly in Godot 4.7.2, **BUT has 0 bones / 0 animations**.

### C. Missing Features (Do Not Exist Yet)
- Reusable data-driven **Comic Presentation System** (`ui/comic_player/`).
- Individual text-free **Comic Panel Assets** (`assets/comics/season_1/prologue/`, `level_01..level_16/`).
- Unified reboot **Master Dialogue JSON** (`data/season_1_reboot/dialogue_master_s1.json`).
- **Story Recap / "Previously on Jashu"** menu overlay.
- **Replay Opening / Ending Comic** without resetting level progress.
- Final human **Voice Recordings** (`assets/audio/voice/s1/`).
- Comic SFX (`comic_page_turn.wav`, `comic_panel_hit.wav`, `crate_knock_three.wav`, `crate_knock_single.wav`).

### D. Features Requiring Runtime Testing (Not Re-Run During Documentation-Only Phase 0)
- Full `38` Godot headless test suites on current HEAD `3fd30c5` (remember: avoid calling `tools/run_pipeline.py` without disabling `sync_raw_art.py`).
- Live Web playback at `https://jashuraj.github.io/tomb-of-the-eclipse/` (build `f180318`) across desktop and mobile browsers.
- Real Android device touch responsiveness, SafeArea cutouts, audio ducking, and FPS on `jashu-tomb-of-the-eclipse.apk`.
- Exact behavior of the uncommitted key-sorted `data/levels/s1_l02.json` inside Level 2.
- Verification that the root stray `jashu_sheet.png` is safe to remove once approved.

---

## 5. Technical Risks (Godot 4.7.2, `gl_compatibility`, Android & Web)

| Risk | Severity | Evidence | Mitigation Plan |
| --- | --- | --- | --- |
| **Web `index.pck` nearing GitHub 100 MiB hard cap** | **HIGH** | Live `index.pck` = `96.17 MB`; `assets/audio/music/` = `52.82 MB` OGG + `assets/audio/vo/` = `31.42 MB` raw PCM WAV | Convert reboot VO to mono OGG Vorbis (`~3–4 MB` instead of `31 MB`), optionally tighten music bitrate, export comic panels strictly as slot-sized lossy WebP (`quality=0.68–0.72`, `~8–14 MB`). Target `< 80 MB`. |
| **Lossless menu PNGs inflating Web/APK** | **MEDIUM** | `eclipse_menu_bg.png` (`3.50 MB`, `compress=0`) and 5 other active menu plates use lossless mode | Switch active menu plates to high-quality WebP (`0.85`) only if visual test stays crisp. |
| **Godot 4.7 headless teardown noise / `sync_raw_art.py` overwrite risk** | **MEDIUM** | Known prior incident: `tools/run_pipeline.py` triggered `sync_raw_art.py` and overwrote tracked assets | Run Godot tests directly or disable `sync_raw_art.py` flag inside scripts before Phase 5 tests. |
| **Audio memory & loading stalls on mobile Web** | **MEDIUM** | Preloading ~140 comic panels + large WAVs at startup could freeze mobile Safari/Chrome | Stream/preload only current comic page + next page textures; convert VO to OGG; avoid `VideoStreamPlayer`. |
| **Old inline strings breaking dialogue sync** | **MEDIUM** | `52` inline mismatches in `scenes/levels/s1_l*.gd` | Enforce single-source JSON loader in Comic Player & gameplay (`dialogue_master_s1.json`) with automated test check. |
| **Small Android landscape readability** | **MEDIUM** | `1280x720` comic bubbles can shrink on 6-inch phones | Enforce `<= 10 words` per bubble, SafeArea insets, `subtitle_size` option, and persistent bottom subtitle mirror. |
| **`gl_compatibility` shader restrictions** | **LOW** | `0` banned shaders currently active | Keep comic player pure 2D `Control`/`TextureRect`/`CanvasItem` with zero `hint_screen_texture`. |
| **Accidental data loss during 20 -> 16 reboot** | **LOW** | Old `s1_l01..s1_l20` still exist; `s1_l02.json` is dirty | Branch `feat/s1-reboot-16` before Phase 5 coding; keep legacy levels untouched until Phase 6 completes. |

---

## 6. First Milestone Completion Status
All Phase 0 audit facts and Phase 1 story/comic/voice/roadmap design docs sit cleanly inside `docs/season_1_reboot/`.
**STOPPED here awaiting user review and approval (`D01`–`D10` in `APPROVAL_LOG.md`).**
