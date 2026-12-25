# 00 — Project Vision & Phase 0 Project Audit

## Project Identity
- **Game Title:** JASHU: TOMB OF THE ECLIPSE
- **Season 1 Title:** THE SECOND CROWN (16 Levels, 4 Acts)
- **Official Tagline:** "Forty-seven days to break the curse."
- **Future Public Titles:** Season 2 — FORTY-SEVEN DAYS | Season 3 — TWELVE HOURS OF SILENCE
- **Rule:** Keep future plot twists out of public menus, trailers, dialogue, and Season 1 files.
- **Core Priority:** Story first. Comic art second. Voice acting third. Gameplay fourth. Polish last.

## Phase 0 Baseline Audit (Verified on Disk)
*Full line-by-line evidence table, feature matrix, and Web/Android risk analysis: see `PHASE_0_BASELINE_AUDIT.md`.*
- **Git Branch:** `master`
- **Base Commit (HEAD):** `3fd30c5` (`fix(3d): read dynamic GLB normal and metallicRoughness indices`)
- **Last Live Web Deploy:** `f180318` on `jashuraj.github.io` (`/tomb-of-the-eclipse/`, `index.pck` = 96.17 MB)
- **Engine:** Godot `4.7.2.stable.official.ed1daf0bf`
- **Renderer:** `gl_compatibility` (desktop and mobile), `import_etc2_astc=true`
- **Viewport:** `1280x720`, stretch `canvas_items` / `expand`, landscape handheld
- **Audio Buses:** `res://default_bus_layout.tres` (Master, Music, SFX, VO)
- **Main Scene:** `res://ui/title_screen.tscn`
- **Existing Test Suites:** `38` `.tscn` test scenes under `tests/`
- **Pre-existing Uncommitted File (Preserved Untouched):**
  - `M data/levels/s1_l02.json` (`214` insertions / `214` deletions; LF/CRLF or user level edit)
- **Untracked Local Files (Preserved Untouched):**
  - `STORY_AND_DIALOGUE_COMPLETE.md`, `tools/compile_story_bible.py`
  - `jashu_sheet.png` (root duplicate of `assets/sprites/player/jashu_sheet.png`)
  - `assets/models/jashu_15k_0.jpg`, `jashu_15k_1.jpg`, `jashu_15k_1.png`, `jashu_15k_2.png` (and `.import` files)

## 3D Model Audit (`assets/models/jashu_15k.glb`)
- Inspected binary glTF JSON chunk directly: `meshes=1`, `skins=0`, `animations=0`, `nodes=1`, `7.14 MB`.
- **Verdict:** NOT ready for gameplay. No skeleton, no bone weights, no animations.
- **Decision:** Keep the 2.5D sprite foundation (`assets/sprites/player/jashu_sheet.png`, `2048x2048`, `8x8` grid, `256x256` cells, `64` cells).

## Reuse vs Redesign vs Create Matrix

### REUSE (Working Foundation — Do Not Delete)
- **Player Controller:** `scenes/player/Jashu.gd/.tscn` (dual-lane `Z=0 / Z=-4`, wall-run, jump, coyote time, dodge roll, afterimages, 3-hit slash, parry, pistol, Gun Parry, Stone Recall, Weight Shift).
- **Core Sprite Atlas:** `assets/sprites/player/jashu_sheet.png` + `jashu_sheet_meta.json` (`idle`, `run`, `jump`, `fall`, `lane_hop`, `wall_run` `[0,3..5,3]`, `shoot_aim`, `parry`, `slash_combo`, `dodge`, `death`, `stone_recall_kneel`, `mind_cast`, `hurt`).
- **Autoload Systems:** `GameManager.gd`, `SaveManager.gd`, `AudioManager.gd`, `DialogueManager.gd`, `CraftingDB.gd`, `TransitionManager.gd`, `LiveLevelEditor.gd`, `CombatDirector` (`systems/combat_director.gd`).
- **Gameplay Systems:** `stone_recall_zone.gd`, `combat_telegraph_fx.gd`, `enemy_audio.gd`, `backdrop_layer.gd`, `foreground_parallax_layer.gd`, `s1_level_kit.gd`, `world_sprite_dresser.gd`, `level_json_applier.gd`, `prop_behavior.gd`.
- **UI & Theme:** `eclipse_aaa_theme.gd/.tres`, `title_screen.tscn/.gd` (6-layer Eclipse menu + Mummy quit scare), `hud_main.tscn/.gd`, `dialogue_overlay.tscn/.gd`, `mind_room_overlay.tscn/.gd`, `cold_weld_workbench.tscn/.gd`, `expedition_map_overlay.tscn/.gd`, `chapter_select_overlay.tscn/.gd`, `settings_menu.tscn/.gd`, `pause_menu.tscn/.gd`, `death_screen.tscn/.gd`, `level_complete.tscn/.gd`, `controls_panel.tscn/.gd`, `direction_pad.gd` (direct-action touch buttons, zero virtual stick).
- **Enemies (11 regular + 4 bosses):** `smuggler_melee`, `ironwing_rifle`, `ironwing_shield`, `knife_flanker`, `breacher_shotgun`, `cultist_brute`, `saboteur_grenadier`, `scarab_swarm`, `mummy_enemy` (`linen_husk`, `tomb_crawler`, `khopesh_guardian`), `boss_sand_warden`, `boss_gunship_rig`, `boss_duelist` (Rashid & Kareem).
- **Traps & Interactables (14 scripts):** `floor_spike_trap`, `pendulum_blade_trap`, `crumbling_slab`, `rolling_boulder_trap`, `timed_pressure_plate`, `breakable_lock`, `checkpoint_lamp`, `loot_chest`, `lane_portal`, `level_exit_van`, `stressed_column`, `wall_run_zone`, `enemy_bars`, `target_dummy`.
- **Audio Library:** `19` OGG music tracks (`assets/audio/music/`), `27` WAV + `32` OGG SFX (`assets/audio/sfx/`).
- **Character Identity Art:** `raw_art/JASHU EXACT.png`, `raw_art/Asset 04 — Jashu, the explorer.png`, `tariq_ref_right.png`, `khaled_ref_right.png`, `nour_ref_right.png`, `kareem_ref_right.png`, `rashid_ref_right.png`, `sand_warden_ref_right.png`, plus 5 circular portraits (`jashu`, `tariq`, `khaled`, `nour`, `kareem`).
- **Environment Art:** `20` painted `1920x1080` panoramas (`assets/textures/backgrounds/`), `36` prop sprites (`assets/sprites/props/`), biome tile sets across 10 regions.
- **Export Config:** `export_presets.cfg` (local/gitignored; Web + Android `com.jashuraj.tomboftheeclipse`).

### REDESIGN (Upgrade Without Losing Working Code)
- **Campaign Order:** Reorganize old 20-level campaign into the continuous 16-level, 4-act reboot (`docs/season_1_reboot/02_16_LEVEL_CAMPAIGN_MAP.md`). Keep old `s1_l01..s1_l20` intact until each new chapter replaces it safely.
- **Dialogue Single Source of Truth:** Unify all narration, comic captions, gameplay subtitles, and VO IDs into one master JSON. Fix current mismatch where old inline lines inside `scenes/levels/s1_l*.gd` and `ui/intro_sequence.gd` differ from `data/dialogue_s1.json`.
- **Story Language:** Simplify every line to easy 2nd-standard English (4–10 words per spoken line).
- **Intro & Storytelling:** Replace 5-slide `intro_sequence.gd` with the reusable Comic Presentation System supporting Prologue + all 16 Opening and Ending Comics + Recap + Replay + Skip.
- **Mummy Timeline:** Lock mummies strictly to L06 clue -> L08 mural -> L13 vision -> L14 first physical Linen Husk -> L15 active Crawlers & Khopesh -> L16 finale.
- **Chapter Select & Objectives:** Update menu cards from 20 chapters to 16 chapters with simple objectives and Story Recap access.

### CREATE (New Systems & Assets Needed)
- **Comic Presentation System:** One data-driven Godot player (`ui/comic_player/`) reading JSON specs and per-panel PNG/WebP images.
- **Comic Panel Art:** `assets/comics/season_1/prologue/` and `level_01/` .. `level_16/` (does NOT exist yet). Zero text burned into panel art.
- **Missing Portraits:** `rashid_portrait.png`, `sand_warden_portrait.png` (and optional `guard_portrait.png`).
- **Voice Acting Recordings:** Replace `98` temporary Windows SAPI TTS files (`assets/audio/vo/`) with consistent final recordings using new `S1_LXX_SPEAKER_###.wav` naming.
- **Master Reboot Dialogue JSON:** `res://data/season_1_reboot/dialogue_master_s1.json` (draft schema ready; do not replace old `dialogue_s1.json` until Phase 5/6).
- **Story Recap & Replay Hooks:** Menu access to replay Prologue or any unlocked chapter comic without resetting progress.

### VERIFY BEFORE CODING (Phase 5/6 Gates)
- **Web Size Budget:** Current `index.pck` is `96.17 MB` (GitHub hard limit is `100 MiB = 104,857,600 bytes`; warning at `50 MB`). New comic panels MUST use compressed WebP (`1024x576` or `1280x720`, quality `~0.68`) and prune unused duplicate packs before deploying.
- **Missing Portrait Check:** Verify `DialogueManager.SPEAKER_PORTRAIT_PATHS` when adding Rashid and Sand Warden.
- **Safe Branching:** Create a clean branch or git worktree before modifying any `.gd`, `.tscn`, or asset files in Phase 5.
- **Preserve `data/levels/s1_l02.json`:** Review local modification with user before committing or editing.

## Approved Decisions (`D01`–`D10` Locked)
- Phase 0 and Phase 1 are **APPROVED** (2026-12-24). See `APPROVAL_LOG.md` and `01_MASTER_STORY_BIBLE.md` Section 7.
- Per `D08`, `data/levels/s1_l02.json` stays strictly untouched as-is until future semantic comparison during migration.
- Next stage: **Written Graphic-Novel Story** (authored chapter by chapter by user & ChatGPT; Antigravity maintains canon & trackers).
