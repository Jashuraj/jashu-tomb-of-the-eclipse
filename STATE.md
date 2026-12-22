# STATE.md — Jashu: Tomb of the Eclipse

## Locked Metadata

- **Main Game Title:** `JASHU: TOMB OF THE ECLIPSE`
- **Public Season Titles:** S1 `The Second Crown` | S2 `Forty-Seven Days` | S3 `Twelve Hours of Silence`
- **Godot Project Name:** `Jashu: Tomb of the Eclipse`
- **Android Package ID:** `com.jashuraj.tomboftheeclipse`
- **Web Export Title:** `Jashu: Tomb of the Eclipse — Play Free`
- **Engine:** Godot `4.7.2.stable.official.ed1daf0bf` at `D:\tools\godot-4.7.2\Godot_v4.7.2-stable_win64_console.exe`
- **Renderer:** `gl_compatibility` (desktop, mobile, web) + `import_etc2_astc = true`

## Completed

### Milestone 1, Step 1 — Project Foundation & Greybox Test Room
- Extracted Godot 4.7.2 outside repo to `D:\tools\godot-4.7.2\`.
- Initialized Git repo with `.gitignore` ignoring `.godot/`, `exports/`, `*.keystore`, `*.jks`, and `export_presets.cfg`, while tracking `*.uid`.
- Locked public branding in `GDD_MASTER.md` (source bible preserved at `docs/jashu-design-bible.md`).
- Added workspace rules skill at `.agents/skills/godot-jashu-rules/SKILL.md`.
- Created autoload stubs: `GameManager`, `SaveManager`, `AudioManager`, `DialogueManager`, `CraftingDB`.
  - `GameManager.trigger_hit_stop()` uses `ignore_time_scale = true` and restores `Engine.time_scale = 1.0` on exit.
- Created `resources/tuning_config.gd` and `resources/tuning_config.tres` with Section 11 values.
- Built `scenes/player/Jashu.tscn` and `Jashu.gd`:
  - Z-lanes locked to `Z = 0.0` (Layer 1) and `Z = -4.0` (Layer 2) with raycast-checked `LanePortal` hops.
  - `AnimatedSprite3D` configured with `ALPHA_CUT_DISCARD`, `SHADOW_CASTING_SETTING_ON`, `pixel_size = 0.008`, `TEXTURE_FILTER_LINEAR_WITH_MIPMAPS`.
  - Placeholder transparent RGBA sprite sheet (`jashu_placeholder_sheet.png`) and portrait (`jashu_portrait_placeholder.png`).
  - Perspective `Camera3D` (`FOV 42°`, `Z +11.5 m`, `+13.0 m` wall-run, `Y +2.2 m`, `-7°` pitch, `2.2 m` look-ahead, trauma shake).
  - Run, variable Jump (`0.10 s` coyote + `0.10 s` buffer + `0.15 m` corner nudge), Wall-Run + Wall-Kick, Dodge Roll (`0.22 s` i-frames), 3-hit Slash, Frame-1 Parry (`0.20 s`), 360° Aim + Pistol (`12/36`), Gun Parry hook, pooled tracer meshes.
- Built `ui/hud_main.tscn`, `ui/hud_main.gd`, and `ui/components/touch_action_button.gd`:
  - `SafeAreaHUD` querying `DisplayServer.get_display_safe_area()`.
  - Non-interactive containers/labels/bars/spacers set to `MOUSE_FILTER_IGNORE`.
  - Signal-driven HUD updates (zero `_process()` polling of gameplay stats).
  - `VirtualJoystick` (`JOYSTICK_FIXED`) + multi-touch pointer-index `TouchActionButton`s (`>= 56 dp`, non-overlapping, `SHOOT` drag-to-aim, `MIND/POWER` `0.30 s` hold-to-cycle).
  - `F4` toggles Touch HUD on PC; `F3` toggles debug telemetry.
- Built `scenes/levels/test_room.tscn` with gap, low ledge, `WallRunPanel`, `LanePortal`, Layer 1 dummy, Layer 2 red-flash dummy, and 3 Compatibility lights.
- Verified with `tests/test_step1.tscn`: import, contract tests, and main scene boot passed with zero errors.

## Next Step

- **Milestone 1, Step 2A — Menus, Intro & Settings Persistence (DONE)**
  - Upgraded `SaveManager.gd` (`user://save_slot_1.json`, `settings_changed`, `has_campaign_progress()`, `reset_for_new_game()` preserving settings, `record_level_complete()`).
  - Upgraded `AudioManager.gd` (`apply_volume_settings()` safely adjusting `Master`, `Music`, `SFX` buses).
  - Upgraded `GameManager.gd` (campaign routing, spoiler-free season titles, `compute_rank()`, `prepare_level_complete()`, `apply_graphics_preset_to_lights()`, `cancel_time_scale_effects()`).
  - Added shared `ui/components/safe_area_helper.gd` and 4 placeholder `1920x1080` intro slides (`assets/sprites/intro/slide_01.png` .. `slide_04.png`).
  - Built `ui/title_screen.tscn/.gd` (slow-panning Compatibility 3D doorway, `Continue` hidden without campaign save, `New Game`, spoiler-free `Level Select` with L1 + Test Room debug, `Settings`, `Exit` hidden on Web).
  - Built `ui/intro_sequence.tscn/.gd` (4 slides, Ken Burns pan/zoom via `offset_transform_*`, `75 s` total, Section 8.2 subtitles honoring `subtitle_size`, `SKIP` -> Level 1).
  - Built `ui/settings_menu.tscn/.gd`, `ui/pause_menu.tscn/.gd`, `ui/death_screen.tscn/.gd` (`1.2 s` slow-mo with `ignore_time_scale = true`), and `ui/level_complete.tscn/.gd` (auto-save + Rank `S/A/B/C`).
  - Wired `ui/hud_main.gd` to live `touch_opacity`/`touch_scale`, Pause (`Esc` / `||`), and Settings (`OPT`).
  - Set `run/main_scene = "res://ui/title_screen.tscn"`; kept `scenes/levels/test_room.tscn` intact.
  - Verified: `test_step1.tscn`, `test_step2a.tscn` (includes UI scan asserting zero `"substitute"` strings), and Title boot check all passed under `gl_compatibility`.

- **Milestone 1, Step 2B — Enemies & Level 1 "Rain on Pier Nine" (DONE)**
  - Added `Uploads/` to `.gitignore` and created `Uploads/.gdignore` so Godot ignores raw/personal reference files.
  - Added placeholder transparent RGBA sprite sheets (`smuggler_sheet.png`, `ironwing_rifle_sheet.png`, `tariq_khaled_sheet.png`).
  - Extended `Jashu.gd` (`player` group, `died`, `weapon_changed`, `heal()`, `add_ammo()`, `unlock_sky_iron_dagger()`, `respawn_at()`).
  - Built `ui/dialogue_overlay.tscn/.gd` connected to `DialogueManager` (honors `subtitle_size`, `MOUSE_FILTER_IGNORE` backdrop).
  - Built `scenes/enemies/smuggler_melee.tscn/.gd` (Layer 1, `45 HP / 40 Posture / 4.2 m/s / 12 dmg`, deflectable combo + Red Unblockable Gun Parry stun) and `scenes/enemies/ironwing_rifle.tscn/.gd` (Layer 2, `40 HP / 30 Posture / 16 dmg`, `0.6 s` solid red laser telegraph).
  - Built interactables: `breakable_lock.gd`, `checkpoint_lamp.gd`, `loot_chest.gd`, `level_exit_van.gd`.
  - Built `scenes/levels/s1_l01_pier_nine.tscn/.gd` covering Zones 1–5 (`X = 0..230 m`, `<= 4` active lights via 10 Hz culling, 40-streak `MultiMeshInstance3D` rain, opening Khaled & Tariq dialogue, padlock gate, Zone 2 wall-run + `+150 Gold` hidden roof locker + Manifest Note, Checkpoint #1, Zone 3 ambush + `1.0 s` slow-mo combat tutorials with `ignore_time_scale = true`, Zone 4 Sky-Iron Dagger flashback dropping Lucidity `100 -> 78` + 2 clues, Zone 5 `45 s` harbor alarm escape + swinging cargo beam + Tariq's van -> `level_complete.tscn`).
  - Verified: `test_step1.tscn`, `test_step2a.tscn`, `test_step2b.tscn` (spoiler scan across `ui/` + `scenes/`), and Title boot check all passed under `gl_compatibility`.

- **Milestone 1, Step 2C — Batch 1 + Batch 2A Art Integration (DONE)**
  - Added `raw_art/` to `.gitignore` and created `raw_art/.gdignore` (alongside `Uploads/`).
  - Copied ONLY the 7 clean Batch 1 PNGs into `res://assets/sprites/`: `ui/title_bg.png`, `intro/slide_01..04.png`, `ui/jashu_portrait_normal.png`, `ui/jashu_portrait_low.png`.
  - Wired `title_bg.png` into `ui/title_screen.tscn/.gd` with `1.06x` minimum base scale (`offset_transform_*`), preventing edge gaps during pan.
  - Updated `ui/intro_sequence.gd` Ken Burns zooms to `1.06x` minimum across all 4 slides.
  - Updated `ui/hud_main.tscn/.gd` with a clipped circular Top-Left portrait (`corner_radius = 34`, zero content margin) swapping to `jashu_portrait_low.png` when `HP <= 35` or `Lucidity <= 35`.
  - Built reusable connected-component sprite packer `tools/pack_jashu_sprites.py` (outer-border flood-fill background removal, hard `ALPHA_CUT_DISCARD` alpha threshold, uniform per-strip scaling, `y = 248` bottom boot baseline in `256x256` cells, modular `8x6` grid reserving Rows 4–5 for Batch 2B).
  - Packed `assets/sprites/player/jashu_sheet.png` (`2048x1536`, `781 KB`) + `jashu_sheet_meta.json`: `idle` (4f), `run` (6f), `jump` (4f), `wall_run` (5f, skipped reversed index 3). Visually verified on dark preview; note one small enclosed bright-white gap between arm/waist remains untouched by strict outer-border flood-fill.
  - Wired real `jashu_sheet.png` metadata frames into `scenes/player/Jashu.gd` (`ALPHA_CUT_DISCARD`, `SHADOW_CASTING_SETTING_ON`, `pixel_size = 0.008`), retaining combat state fallbacks (`dodge`, `slash`, `parry`, `shoot`) until Batch 2B arrives.
  - Verified: `test_step1.tscn`, `test_step2a.tscn`, `test_step2b.tscn`, `test_step2c.tscn`, and Title boot check all passed under `gl_compatibility` with zero errors.

- **Milestone 1, Step 2D — Batch 2B Combat Sprites + Wall-Run Upgrade + Interior Hole Fix (DONE)**
  - Upgraded `tools/pack_jashu_sprites.py`:
    - Retained outer-border flood-fill for exterior background removal.
    - Added enclosed pure-white hole removal (`R>=245, G>=245, B>=245, area>=12 px`) strictly below the top `28%` of each character bbox (keeps eyes/face highlights intact, punched `114` interior arm-waist/leg/strap holes cleanly for `ALPHA_CUT_DISCARD`).
    - Locked uniform per-strip scale to an upright standing reference frame (`215.0 px` inside `256x256` cells, `y = 248` ground baseline, zero scale caps triggered).
    - Packed power-of-two `2048x2048` (`8x8`) atlas `assets/sprites/player/jashu_sheet.png` (`1.65 MB`) + `jashu_sheet_meta.json`:
      - `idle` (4f), `run` (6f), `jump` (4f), `wall_run` (6f from `strip_wall_run2.png`, all frames kept)
      - `dodge` (4f, ref 3), `shoot_aim` (4f, ref 0), `slash_combo` (6f, ref 0)
      - `parry` (2f), `stone_recall_kneel` (1f), `mind_cast` (1f)
      - `hurt` (2f), `death` (4f, non-looping)
  - Visually verified `raw_art/batch_2b_pack_preview.png` (`idle_h=215`, `roll_h=148`, `flat_h=63`).
  - Wired all animations cleanly into `scenes/player/Jashu.gd` (`slash_1/2/3`, `shoot_aim`, `stone_recall_kneel`, `mind_cast`, `hurt`, `death`, `wall_run` 6f, `dodge`, `parry`) with zero placeholder frames remaining on the player.
  - Verified: `test_step1`, `test_step2a`, `test_step2b`, `test_step2c`, `test_step2d`, and Title boot check all passed under `gl_compatibility` with zero errors.

- **Milestone 1, Step 2D Polish — Jashu Cutout & White-Halo Defringe Fix (DONE)**
  - Upgraded `tools/pack_jashu_sprites.py`:
    - Exterior flood-fill removes neutral near-white pixels (`min(R,G,B) >= 215` and `max-min <= 20`) connected to outer border.
    - All-body enclosed neutral hole cleanup (`min(R,G,B) >= 212`, `max-min <= 22`, `area >= 4 px`) runs across full character bbox, skipping only tiny eye spots (`area < 90 px`) in center-head eye band (`6%-19%` height, `35%-65%` width) on upright frames.
    - 2-pass border white-halo defringe (`min(R,G,B) >= 185`, `max-min <= 24`) plus 1 final pass post-resize for clean `ALPHA_CUT_DISCARD` silhouettes.
  - Repacked `assets/sprites/player/jashu_sheet.png` (`1.62 MB`, `2048x2048`): `828` interior holes cleared, `34,586` fringe pixels removed.
  - Generated dark-navy (`#10141F`) visual proof `raw_art/jashu_cutout_check.png` and verified clean armpits, shoulders, backpack straps, legs, and eyes.
  - Verified: headless import, `test_step1`, `test_step2a`, `test_step2b`, `test_step2c`, `test_step2d` (`idle_h=215 roll_h=148 flat_h=63`), and Title boot check all passed under `gl_compatibility`.

- **Milestone 1, Step 2E — Batch 3B Chroma-Key NPC & Enemy Packing + Live Prototype Launch (DONE)**
  - Built reusable chroma-key green-screen packer `tools/pack_chroma_sprites.py`:
    - Green-dominance key (`G >= 140` and `G - max(R, B) >= 45`), isolated noise and Flow watermark cleanup, 2-pass border defringe and green-despill (`G <= max(R, B)`, keeping orange muzzle fire intact).
    - Connected-component isolation with minimum-distance prop attachment (keeps Khaled's cane, Smuggler's dropped crowbars in frames 4–5, and Rifleman's muzzle flash intact) plus contour-following seam split on Tariq frames 4–5 (`x=2299` sleeve edge).
    - Uniform standing reference scale locked to `215.0 px` inside `256x256` cells (`y = 248` ground baseline).
  - Packed 3 power-of-two atlases + JSON metadata (zero neon-green leaks verified by `test_step2e.gd`):
    - `assets/sprites/npcs/tariq_khaled_sheet.png` (`2048x512`, `331 KB`): `tariq_idle` (4f), `tariq_talk` (2f), `khaled_idle` (4f), `khaled_talk` (2f).
    - `assets/sprites/enemies/smuggler_sheet.png` (`2048x2048`, `813 KB`): `idle` (4f), `walk` (6f), `attack` (5f), `red_attack` (4f), `stagger` (2f), `death` (4f).
    - `assets/sprites/enemies/ironwing_rifle_sheet.png` (`2048x512`, `353 KB`): `idle_cover` (2f), `aim` (2f), `fire` (2f), `hurt` (2f), `death` (4f).
  - Saved dark-navy (`#10141F`) proof sheet at `raw_art/batch3_cutout_check.png`.
  - Wired packed `AnimatedSprite3D` atlases (`ALPHA_CUT_DISCARD`, `SHADOW_CASTING_SETTING_ON`, `pixel_size = 0.008`) into `smuggler_melee.gd`, `ironwing_rifle.gd`, and `s1_l01_pier_nine.gd` (Dr. Tariq and Old Khaled animate `talk` during their active dialogue lines and cleanly disconnect `DialogueManager` signals in `_exit_tree()`).
  - Created 1-click launcher `PLAY_PROTOTYPE.bat` stripping trailing backslash safely for spaces in path and running Godot 4.7.2 with `--rendering-method gl_compatibility`.
  - Verified: `test_step1`, `test_step2a`, `test_step2b`, `test_step2c`, `test_step2d` (`idle_h=215 roll_h=148 flat_h=63`), `test_step2e` (`sm=215/85 rw=215/78`, 0 green leaks), and Title boot check all passed under `gl_compatibility`.

- **Milestone 1, Step 2E-Polish — NPC Dialogue Portraits (DONE)**
  - Added reusable portrait generator `tools/make_npc_portraits.py` using outer-border flood-fill (preserving Tariq's glasses, eyes, and Khaled's silver beard/hair) onto a smooth midnight-dock radial gradient with warm amber rim glow.
  - Exported `128x128` portraits `assets/sprites/ui/tariq_portrait.png` and `assets/sprites/ui/khaled_portrait.png`; verified framing side-by-side with `jashu_portrait_normal.png` in `raw_art/portraits_check.png`.
  - Upgraded `autoloads/DialogueManager.gd` (`SPEAKER_PORTRAIT_PATHS` + cached `get_portrait_for_speaker()`) mapping Jashu, Dr. Tariq, and Old Khaled (hiding portrait frame for non-character notes).
  - Upgraded `ui/dialogue_overlay.tscn/.gd` with a clipped circular `64x64` portrait slot inside a centered bottom row leaving `180 px` left and `330 px` right (`MOUSE_FILTER_IGNORE`) so Android touch controls are never blocked, plus clean signal disconnects in `_exit_tree()`.
  - Expanded `tests/test_step2e.gd` verifying portrait files, speaker portrait resolution, `NOTE` portrait hiding, and touch-clear spacers.
  - Verified: headless import, `test_step1`, `test_step2a`, `test_step2b`, `test_step2c`, `test_step2d`, `test_step2e`, and Title boot check all passed under `gl_compatibility`.

- **Milestone 1, Step 2F — Playtest Feel, Wall-Run, Aiming & Combat Fix Pass (DONE)**
  - **Point-Blank Combat & Overhead Bars:** Replaced `Jashu.gd` melee raycast with torso-centered `BoxShape3D` `intersect_shape` hitbox (`X = -0.45..+2.0 m`, generous `Y`/`Z` overlap), updated parry deflect similarly, moved pistol origin to chest center (`hit_from_inside = true`), and added explicit `< 1.6 m` point-blank shot & Gun Parry check. Verified `smuggler_melee.gd` and `ironwing_rifle.gd` die cleanly from every state. Added Compatibility-safe `scenes/interactables/enemy_bars.gd` (bright red HP top bar + amber/orange Posture bottom bar, flashing gold on stagger, hidden on death).
  - **Wall-Run Zones & Gaps:** Created `scenes/interactables/wall_run_zone.gd` (`Area3D`) placed along `Z = -0.6 m` (`Y = 0.9..3.7 m`) at Zone 2 (`10.5 m` gap) and Zone 5 (`10.0 m` gaps) with bright teal scuff-strip visual indicators. Auto-engages `wall_run` whenever airborne inside the zone while holding horizontal movement (`8.0 m/s`, `0.15x` gravity, `"WALL-RUNNING • TAP [JUMP] TO LEAP"`).
  - **Layer 2 Background Aiming & Reticle:** Added `ui/components/aim_reticle.gd` (`MOUSE_FILTER_IGNORE` diamond reticle) connected via `Jashu.reticle_updated`, forgiving `120 px` screen-space soft snap across Layer 1 & Layer 2 enemies, quick-tap auto-target for facing Layer 2 Riflemen when foreground is clear, bright angled `0.11 s` tracers, pooled hit-sparks, and updated Zone 3 hint to `"AIM AT BACKGROUND SNIPER & TAP [SHOOT] (F / RIGHT-HAND BUTTON)"`.
  - **Running Feel:** Updated `tools/pack_jashu_sprites.py` to align upright frames horizontally by upper-torso/head center of mass (`top 15%-50%`) and repacked `assets/sprites/player/jashu_sheet.png` (keeping all cutout fixes). Tuned `run` to `12 FPS` with velocity-synced `speed_scale` and pooled boot-contact dust puffs.
  - **Knife Fighting Feel:** Updated `slash_1/2/3` to overlapping 3-frame arcs at `15 FPS` (`[0,1,2]`, `[2,3,4]`, `[3,4,5]`), added `0.22 s` slash input buffering, collision-safe `+0.30 m` micro-step lunge, and a curved silver-white `0.12 s` slash-arc mesh VFX.
  - Verified: headless import, `test_step1`, `test_step2a`, `test_step2b`, `test_step2c`, `test_step2d`, `test_step2e`, `test_step2f`, and Title boot check all passed under `gl_compatibility` with zero errors.

- **Milestone 1, Step 2G — Batch 4 UI Icons, Title Logo, Dock Textures, BGM & Procedural Temp SFX (DONE — Milestone 1 Art & Audio Complete)**
  - Built reusable `tools/pack_batch4_assets.py` stripping Gemini sparkle watermarks cleanly:
    - Green-screen chroma-key + edge despill preserving gold, bronze, eclipse corona, and cyan scarab glow -> `assets/sprites/ui/title_logo.png` (`1024x454`), `icon_gold_coin.png`, `icon_scarab_shard.png`, `icon_lucidity.png` (`128x128`), `icon_mind_power.png` (`256x256`) with zero neon-green leaks.
    - Sliced `touch_icons_grid.png` (4x2 white-on-black) via luminance-to-alpha into 8 centered `128x128` RGBA PNGs: `icon_jump`, `icon_shoot`, `icon_sword`, `icon_dodge`, `icon_craft`, `icon_pause`, `icon_settings`, `icon_map`.
    - Template-patched interior Gemini watermarks, cropped 7% borders, resized to `512x512`, and half-offset feathered seam-blended `tex_dock_concrete.png`, `tex_warehouse_brick.png`, `tex_container_rust.png`, `tex_barge_wood.png`; mirrored clean bottom-left iron bracket over bottom-right corner on `tex_ancient_crate.png` (`512x512`).
    - Verified visually on dark-navy proof sheet `raw_art/batch4_check.png` (zero watermarks, zero halos, clean 2x2 seams).
  - Converted 3 BGM tracks from `raw_art/batch_4_audio/` via `ffmpeg` (`loudnorm=I=-16`, `libvorbis -q:a 5`, 44.1 kHz) into `assets/audio/music/{theme_title,l1_harbor_explore,l1_harbor_combat}.ogg`.
  - Built zero-dependency `tools/gen_temp_sfx.py` (`wave` + `math` stdlib) creating 14 temporary `.wav` SFX in `assets/audio/sfx/` (`pistol_shot`, `pistol_reload`, `dagger_slash`, `sword_parry_clang`, `gun_parry_boom`, `footstep_wet`, `dodge_swoosh`, `crowbar_swing`, `hit_thud`, `laser_lock_beep`, `gold_pickup`, `ui_click`, `rain_ambience_loop`, `harbor_alarm_loop`).
  - Added `default_bus_layout.tres` (`Master`, `Music`, `SFX` buses) wired in `project.godot` and upgraded `autoloads/AudioManager.gd` (dual-player OGG crossfade, looping rain & alarm ambience, 10-player pooled SFX with pitch jitter, live bus volumes, clean `_exit_tree()` teardown).
  - Wired `title_logo.png` + `theme_title.ogg` into `ui/title_screen.tscn/.gd`; extended `TouchActionButton` with `icon_texture` rendering; wired all 12 HUD/touch/menu icons (`BtnPower` `76x76` dp) into `ui/hud_main.tscn/.gd`; applied all 5 `512x512` textures (`StandardMaterial3D` world-scale UV tiling, wet concrete sheen `roughness = 0.34`, max `4` active lights) + `l1_harbor_explore`/`l1_harbor_combat` crossfade + rain/alarm ambience in `scenes/levels/s1_l01_pier_nine.gd`; wired combat/pickup/UI SFX triggers across `Jashu.gd`, `smuggler_melee.gd`, `ironwing_rifle.gd`, `loot_chest.gd`, and UI screens.
  - Updated `tests/test_step1.gd` HUD paths for icon rows and added `tests/test_step2g.tscn/.gd`.
  - Verified: headless `--import`, all 8 test suites (`test_step1`, `test_step2a..2g`), and Title boot check passed under `gl_compatibility`.

- **Milestone 1, Step 2G-Polish — NPC Intro Alignment + Dynamic Level 1 Tutorials & Controls Panel (DONE)**
  - Updated `tools/pack_chroma_sprites.py` with `align_torso=True` for Dr. Tariq and Old Khaled (upper-torso `15%-50%` X-center alignment locked to `CELL_SIZE/2` and strict `y=248` boot baseline). Repacked `assets/sprites/npcs/tariq_khaled_sheet.png` (`tariq` X spread `0.9 px`, `khaled` `1.0 px`, zero foot drift).
  - Updated `scenes/levels/s1_l01_pier_nine.gd`: calm NPC `idle` at `4.5 FPS` (frames `0–3`), `talk` at `5.5 FPS` (frames `4–5`), speaker-exclusive talk playback synced to `DialogueManager`, initial `flip_h=true` facing Jashu at spawn, and `0.6 m` horizontal facing deadzone.
  - Added reusable `ui/components/controls_panel.tscn/.gd` listing all PC and Touch controls (opened from `PauseMenu`'s new `CONTROLS` button or toggled anytime via `F1`).
  - Added `TutorialPromptBanner` pill (`MOUSE_FILTER_IGNORE`, dark obsidian + gold border) above `BottomArea` in `ui/hud_main.tscn/.gd` that auto-switches text live between Keyboard/Mouse and Touch (`F4` / mobile), plus pulsing sniper beacon reticle in `ui/components/aim_reticle.gd`.
  - Wired all 5 progression-gated Level 1 tutorials in `s1_l01_pier_nine.gd`: Zone 1 Move + Jump (after intro dialogue), Zone 2 Wall-Run (until completed), Zone 3 First Smuggler (until defeated), Zone 3 Red-Flash Gun Parry (`1.0 s` slow-mo), and Zone 3 Layer 2 Sniper (banner + pulsing beacon until killed).
  - Expanded `tests/test_step2g.gd` covering NPC torso spread, FPS, speaker-only talk, `0.6 m` deadzone, `F1`/`PauseMenu` ControlsPanel, `F4` live text swap, and all 5 progression-gated tutorials.

- **Milestone 2, Step 1 — Stone Recall, 3-Step Mind Room & Mind Lie Breaker (DONE)**
  - Updated `project.godot` input map: `power_activate` -> `Q`, `power_cycle` -> `X` (plus `1-4`), `interact` -> `E` and `C`.
  - Added `tools/gen_m2_sfx.py` generating `stone_recall_chime.wav`, `mind_lie_shatter.wav`, and `mind_lie_wrong.wav`; registered in `autoloads/AudioManager.gd`.
  - Extended `resources/tuning_config.gd` (`stone_recall_lucidity_cost=6`, `mind_lie_shatter_lucidity=12`, `mind_lie_wrong_lucidity=10`, `mind_low_lucidity_glitch=25`) and `autoloads/GameManager.gd` (`current_mind_lies_broken`, `current_mind_lie_ids`, `record_mind_lie_broken()`, `reset_level_mind_lies()`).
  - Created `shaders/mind_room_grade.gdshader` (lightweight Compatibility obsidian-indigo overlay + cyan vignette + scanlines + `<=25` Lucidity glitch bands, zero `hint_screen_texture`).
  - Built reusable `systems/stone_recall_zone.gd` (`Area3D`, pulsing cyan dust `MultiMeshInstance3D`, idempotent `is_lie_broken`, signals `recall_activated` and `mind_lie_broken`).
  - Built `ui/mind_room_overlay.tscn/.gd` (pauses world AI cleanly, 3-step bottom timeline scrubber `BEFORE` / `EVENT` / `AFTER`, `A/D`/arrows/tap/drag, `ALPHA_CUT_DISCARD` glowing Echo `Sprite3D` silhouettes, projected `60x60` Clue Hotspot buttons, `SHATTER LIE` `[E]` / Tap with `+12` Lucidity & secret reveal or `-10` Lucidity whisper glitch, `EXIT MIND ROOM` `[ESC / Q]`).
  - Wired `Jashu.gd` (`stone_recall_kneel` + cyan ripple + chime -> `mind_cast` -> open Mind Room, locks player movement while open), `s1_l01_pier_nine.gd` (`prepare_level_complete` mind lie stats), `ui/components/controls_panel.gd` (`[Q]` Recall, `[X]` Cycle, `[E]` Inspect/Shatter).
  - Added sandbox echo `"The Smuggler's Drop"` + unlocking `SecretHatch` (`+200 Gold`) inside `scenes/levels/test_room.gd`.
  - Added `tests/test_m2_step1.tscn/.gd` and relaxed `test_step2g.gd` SFX count check (`>= 14`).
  - Verified: headless import completed all 3 WAVs (note sporadic Godot 4.7 editor teardown exit code `-1073741819` post-`loading_editor_layout`); all 9 suites (`test_step1`, `test_step2a..2g`, `test_m2_step1`) and boot check passed under `gl_compatibility`.

- **Milestone 2, Step 2 — Level 2: Hall of Erased Faces + Nour + Batch 5 Art & VO (DONE)**
  - Built `tools/pack_batch5_assets.py` (with border-preserving museum tile mode so checkerboard marble, lotus frieze, hieroglyph blocks, and brass mahogany panels tile seamlessly with zero watermarks):
    - Exported `assets/sprites/ui/nour_portrait.png` (`128x128` dark-museum gradient) and wired into `DialogueManager.gd`.
    - Packed 6-frame `raw_art/batch_5b/strip_nour_idle_talk.png` into `assets/sprites/npcs/nour_sheet.png` (`2048x256`, upper-torso alignment, `y=248` baseline, zero neon-green leaks, Flow star dropped) + `nour_sheet_meta.json`.
    - Cleaned all 4 `512x512` textures in `assets/textures/cairo_museum/` (`tex_museum_marble`, `tex_museum_wall`, `tex_museum_pillar`, `tex_museum_wood_case`); visually verified in `raw_art/batch5_check.png`.
  - Converted 3 BGM tracks (`theme_mind_room.ogg`, `l2_museum_explore.ogg`, `l2_museum_combat.ogg`) via `ffmpeg` loudness-normalized OGG; added `push_music_override()`/`pop_music_override()` and `play_vo()`/`stop_vo()` in `AudioManager.gd`; wired `theme_mind_room.ogg` automatically into `MindRoomOverlay`.
  - Built `tools/gen_temp_vo.py` (Windows SAPI + `ffmpeg` pitch shaping: Tariq `0.86x` baritone, Jashu `1.07x` lead, Nour crisp female Zira voice) generating 7 spoken `.wav` clips in `assets/audio/vo/`; wired through `DialogueManager.gd` and `DialogueOverlay.gd`.
  - Built `scenes/levels/s1_l02_cairo_museum.tscn/.gd` (`X = 0..188 m`, max `4` active lights, `3` chiseled-face King Senet statues, calm `4.5/5.5 FPS` speaker-synced Nour & Tariq with `0.6 m` flip deadzone, carved sandstone `WallRunM2`, Mind Room #1 `"Vault Break-In"` unlocking `VaultGate` + `+200 Gold` secret relic case, Layer 2 sniper with pulsing beacon + 2-shot kill, optional `LanePortal` stealth flank, Stone Recall & Mind Room tutorial banners).
  - Registered `LEVEL_SCENES[2]` in `GameManager.gd` so Level 1 `Next Level` button and Level Select #2 launch Level 2 directly.
  - Added `tests/test_m2_step2.tscn/.gd`.
  - Verified: `IMPORT_EXIT=0`, all 10 test suites (`test_step1`, `test_step2a..2g`, `test_m2_step1`, `test_m2_step2`), and boot check passed under `gl_compatibility`.

- **Milestone 2, Step 3 — Level 3: Viaduct Chase + 25-Frame Shield Enforcer (DONE)**
  - Built `tools/pack_batch6_assets.py` using strict vivid chroma-key (`G >= 175` and `G - max(R,B) >= 85`) + greenish-pixel despill (`G <= max(R,B)`) so the ballistic shield's mint glass viewport stays 100% opaque frosted silver-grey, connected-component isolation keeping all batons and dropped batons (frames 4–5) intact, upper-torso X alignment, `222 px` bulky height, and `y = 248` baseline.
  - Packed `assets/sprites/enemies/ironwing_shield_sheet.png` (`2048x2048`, `25` frames) + metadata JSON; visually verified in `raw_art/shield_cutout_check.png`.
  - Cleaned 3 border-preserved `512x512` viaduct textures into `assets/textures/viaduct/` (`tex_metro_concrete`, `tex_metro_pillar`, `tex_metro_train`).
  - Extended `tools/gen_temp_vo.py` generating 5 spoken WAV clips (`l3_nour_cuff_plant`, `l3_jashu_cuff_reply`, `l3_nour_train_warn`, `l3_shield_bark`, `l3_nour_exit`).
  - Built `scenes/enemies/ironwing_shield.tscn/.gd` (`70 HP / 50 Posture / 16 dmg`, frontal bullet & slash block with clang + posture chip, dodge-flank full damage, baton parry deflect, red `shield_bash_red` Gun-Parry instant guard-break stagger + lethal finisher window, voiced bark, overhead `EnemyBars`).
  - Built `scenes/levels/s1_l03_viaduct_chase.tscn/.gd` (`X = 0..196 m`, max `4` active lights, `40`-streak rain MultiMesh, driving `l1_harbor_combat.ogg` music fallback, Nour wrist-cuff plant dialogue, chained `WallRunV1/V2`, passing Layer 2 `MetroTrain`, Shield + Smuggler + Sniper ambush with pulsing beacon & shield flank tutorial).
  - Registered `LEVEL_SCENES[3]` in `GameManager.gd` and added `Level3Btn` in `ui/title_screen.tscn/.gd`.
  - Added `tests/test_m2_step3.tscn/.gd`.
  - Verified: `IMPORT_EXIT=0`, all 11 suites (`test_step1`, `test_step2a..2g`, `test_m2_step1..3`), and boot check passed under `gl_compatibility`.

- **Milestone 2, Step 4 — Level 4: The Auction Ship + Retry Reset Fix + L1–L4 Backdrops (DONE — Milestone 2 Complete)**
  - **Urgent Fix 1 (Retry Reset to Zone 1 Start):** Added `GameManager.clear_level_run_state()` clearing `has_active_checkpoint`, `active_checkpoint_pos`, `checkpoint_position`, `current_zone_index`, `defeated_enemy_ids`, `triggered_flags`, and Mind Lie counters. Called on every Retry/Restart (`restart_level()` / `restart_checkpoint()`), New Game, Test Room, Level Select, and Next Level. Updated `s1_l01..s1_l04` to always spawn cleanly at Zone 1 `Vector3(2.0, 0.5, 0.0)` with full HP, Lucidity, and Ammo. Renamed Pause Menu button to `RESTART LEVEL`.
  - **Urgent Fix 2 (L1–L4 Atmospheric Backdrops + Panorama Auto-Swapper):** Added `shaders/sky_gradient.gdshader` (unshaded gradient + pale moon + storm clouds, zero extra lights), `systems/backdrop_layer.gd` (harbor cranes/freighters/warning dots/dark water plane in L1, vaulted museum arches in L2, Cairo skyline towers/viaduct piers in L3, Cairo shoreline & dark Nile horizon in L4), and `tools/pack_backgrounds.py` auto-swapping future `1920x1080` painted panoramas cleanly.
  - **Batch 6/7 Real Assets:** Built `tools/pack_batch7_assets.py` exporting `assets/sprites/ui/kareem_portrait.png` (`128x128` wired into `DialogueManager.gd`) and 3 border-preserved `512x512` ship textures in `assets/textures/auction_ship/` (`tex_ship_steel_deck`, `tex_ship_hull_panel`, `tex_auction_carpet`); proof saved to `raw_art/batch7_check.png`. Converted 3 OGG BGM tracks (`l3_viaduct_chase.ogg`, `l4_auction_explore.ogg`, `l4_auction_combat.ogg`) and wired `l3_viaduct_chase.ogg` into Level 3. Extended `tools/gen_temp_vo.py` with 5 spoken Level 4 WAVs including Kareem intercom PA profile.
  - **Level 4 Finale:** Built `scenes/levels/s1_l04_auction_ship.tscn/.gd` (`X = 0..192 m`, max `4` active lights, `LanePortal` stealth catwalk, `WallRunShip1`, combined `Shield_L4_1` + `Smuggler_L4_1` + `Rifle_L4_1`, Kareem PA cameo, `VaultCaptain` `90 HP` Shield Enforcer, `PadlockVault`, **Heart Scarab Shard #1** updating HUD `SHARDS: 1/4`, broken clay curse fragment bearing `"Nesu-Nakht"`, `ZodiacExit` unlocking **Level 5**). Registered `LEVEL_SCENES[4]` and added `Level4Btn` in `ui/title_screen.tscn/.gd`.
  - Added `tests/test_m2_step4.tscn/.gd` (includes Retry-to-Zone-1 proof and L1–L4 backdrop checks) and updated `test_m2_step3.gd` for `MUSIC_L3_CHASE`.
  - Verified: `IMPORT_EXIT=0`, all 12 test suites (`test_step1`, `test_step2a..2g`, `test_m2_step1..4`), and boot check passed under `gl_compatibility`.

- **Milestone 2, Step 4-Polish — Direct-Action Touch Controls + Universal `raw_art/` Scanner + L1–L3 Panoramas (DONE)**
  - Removed `VirtualJoystick` / `JoystickAnchor` and drag-to-aim stick mechanics completely from `ui/hud_main.tscn/.gd`, `ui/components/touch_action_button.gd`, and `scenes/player/Jashu.gd`.
  - Built `ui/components/direction_pad.gd` (`TouchDirectionPad`): two `84x84` dp direct-action `LEFT` / `RIGHT` buttons (`BtnLeft`, `BtnRight`) with obsidian fill, crisp white polygon arrows, gold active highlight, 100% digital run input, and seamless thumb-slide switching (`4 px` seam hysteresis + visibility/exit cleanup).
  - Added `BtnParry` to `ActionArc` (all 7 right-hand buttons single-tap, `>= 60x60` dp, `BtnPower` `76x76` dp, zero overlap), renamed `BtnSword` label to `SLASH`, added automatic facing Layer 1 / Layer 2 target acquisition in `Jashu.gd` for mobile/F4 single-tap `SHOOT`, and updated `ui/components/controls_panel.gd` plus L1/L2 touch tutorial strings.
  - Built `tools/sync_raw_art.py` scanning `raw_art/` recursively (newest-wins, skips `fails/`, `temp*`, proof sheets, and up-to-date destinations unless `--force`): routes `bg_l*.png` (watermark template patch + 6% crop -> `1920x1080`), `tex_*.png` (in-place update or `assets/textures/`, `512x512` seamless), `*_ref_right.png` (`128x128` dark circular portrait), and `l*_*.*/theme_*.*` (loudnorm OGG).
  - First scan automatically detected and packed `bg_l1_pier_nine.png`, `bg_l2_cairo_museum.png`, and `bg_l3_viaduct_chase.png` (`1920x1080`, zero visible watermarks); updated `systems/backdrop_layer.gd` to hide coarse box silhouettes behind loaded panoramas.
  - Updated `tests/test_step1.gd` (asserts zero `VirtualJoystick`, `BtnParry`, `84x84` `BtnLeft`/`BtnRight`, real touch press + thumb-slide `-1.0 -> +1.0 -> 0.0`), `test_step2g.gd`, `test_step2f.gd`, `test_m2_step2.gd`, and `test_m2_step4.gd`.
  - Verified: `IMPORT_EXIT=0`, all 12 test suites (`test_step1`, `test_step2a..2g`, `test_m2_step1..4`), and boot check passed (`FAILED_SUITES=0`, `BOOT_EXIT=0`) under `gl_compatibility`.

- **Milestone 2, Batch 6 Panorama Sync & Parallax Upgrade (DONE)**
  - Updated `tools/sync_raw_art.py` with exact per-level 16:9 watermark/foreground crops (`--rebuild-bg`) and proof contact sheet `raw_art/batch6_bg_check.png`:
    - `bg_l1_pier_nine.png`: bottom/right 10% crop (`2448x1377 -> 1920x1080`, zero watermark).
    - `bg_l2_cairo_museum.png`: bottom/right 11% crop (`2421x1362 -> 1920x1080`, zero watermark tip, balanced floor).
    - `bg_l3_viaduct_chase.png`: bottom 26% crop (`2012x1132 -> 1920x1080`, zero parapet/handrail sliver or watermark).
    - `bg_l4_auction_ship.png`: bottom 19% crop (`2203x1239 -> 1920x1080`, zero steel deck bollards or watermark).
  - Visually verified all 4 cropped panoramas and `kareem_portrait.png` (`128x128`, wired in `DialogueManager.gd`) on `raw_art/batch6_bg_check.png`.
  - Upgraded `systems/backdrop_layer.gd` `BackdropPlane` (`Z = -24.0`, `72x40.5 m` exact 16:9, unshaded `DEPTH_DRAW_OPAQUE_ONLY`, subtle `0.25x` bounded horizontal parallax drift, camera-matched vertical framing, zero extra lights, dark wet water planes preserved in L1 & L4).
  - Verified direct-action `LEFT`/`RIGHT` pad (`84x84` dp thumb-slide, zero `VirtualJoystick`), `BtnParry`, single-tap auto-target `SHOOT`, and `controls_panel.gd` remain active.
  - Updated `tests/test_m2_step4.gd` asserting `BackdropPlane` + `_has_panorama` on all 4 levels and zero legacy box silhouettes behind painted vistas.
  - Verified: `IMPORT_EXIT=0`, all 12 test suites (`FAILED_SUITES=0`), and boot check (`BOOT_EXIT=0`) under `gl_compatibility`.

- **Milestone 3, Step 1 — Level 5: Fifty-Four Degrees + Weight Shift Power + Boss 1: The Sand Warden (DONE)**
  - **Weight Shift Power & Direct-Action Touch HUD:** Implemented full `weight_shift` power inside `scenes/player/Jashu.gd` (cycles via `[X]` / `[2]`, toggled via `[Q]` / Mind Power button, `4.5 s` wall-run duration boost vs `1.8 s` base, golden-cyan rim aura, `22/s` stamina drain, `30/s` regen, active-only `WeightStaminaBar` in `ui/hud_main.tscn/.gd`). Added single-tap `BtnCyclePower` (`CYCLE`) beside `BtnPower` (`76x76` dp, zero overlap, zero `VirtualJoystick`). Updated `ui/components/controls_panel.gd`.
  - **Single-Folder Auto-Detect & Desert Backdrop:** Extended `tools/sync_raw_art.py` to auto-route `bg_l5_bent_pyramid.png`, `tex_pyramid_limestone.png`, `tex_desert_sand.png`, `tex_corbelled_stone.png`, `boss_*` audio, `sand_warden_ref_right.png`, and detect `strip_sand_warden_*.png`. First scan auto-detected and packed `raw_art/sand_warden_ref_right.png` into `assets/sprites/enemies/boss_sand_warden_sheet.png` (`256x256`, `45,036` transparent px, crisp bronze jackal guardian) + metadata JSON. Added `&"desert"` dusk mode (distant Red & Bent Pyramid silhouettes fallback) to `systems/backdrop_layer.gd` and `play_music_with_fallback()` to `autoloads/AudioManager.gd`.
  - **Boss 1 — The Sand Warden:** Built `scenes/enemies/boss_sand_warden.tscn/.gd` (`240 HP / 100 Posture`, dedicated centered top SafeArea Boss Bar in `HudMain`, Phase 1 Pillar Thrust Sword Parry deflect + Red Sweeping Sand Slam Gun-Parry posture break, Phase 2 `<=50%` HP roar/shake transition + 3 telegraphed vertical falling sand-wave hazard lanes, procedural multi-pose fallback when sheet absent).
  - **Level 5 Flow & VO:** Extended `tools/gen_temp_vo.py` (`warden` deep voice profile) generating 5 spoken clips (`l5_jashu_brief`, `l5_nour_brief`, `l5_nour_weight_hint`, `l5_warden_roar`, `l5_nour_exit`). Built `scenes/levels/s1_l05_bent_pyramid.tscn/.gd` (`X=0..192 m`, max `4` active lights, Zone 1 camp briefing, Zone 2 54° limestone casing `WallRunCasing54` + progression-gated Weight Shift tutorial, Zone 3 locked Boss Arena + side 54° evasion walls, Zone 4 corbelled chamber shaft unlocking **Level 6**). Registered `LEVEL_SCENES[5]` and added `Level5Btn` in `ui/title_screen.tscn/.gd`.
  - Added `tests/test_m3_step1.tscn/.gd` verifying Weight Shift stamina/duration boost, `BtnCyclePower`, Boss Phase 1->2 transition, sand waves, Boss defeat, door unlock, Retry reset (Boss HP=240, Phase=1, Zone 1 spawn), Level 4->5 handoff, and Level 6 unlock.
  - Verified: `IMPORT_EXIT=0`, all 13 test suites (`test_step1`, `test_step2a..2g`, `test_m2_step1..4`, `test_m3_step1`), and boot check passed (`FAILED_SUITES=0`, `BOOT_EXIT=0`) under `gl_compatibility`.

- **Milestone 3, Step 2 — Full 25-Frame Sand Warden + L5 Asset Sync + Level 6: Two Doors, One Grave (DONE)**
  - **25-Frame Boss 1 Atlas:** Built `tools/pack_sand_warden.py` packing all 5 chroma-key strips (`idle` 4f, `walk` 6f, `thrust` 5f, `slam_red` 4f, `stagger` 2f, `death` 4f) into a `2048x2048` power-of-two atlas using oversized `320x320` cells (`270 px` towering height vs Jashu's `215 px`, `y = 310` boot baseline, upper-torso X alignment, vivid green key `G>=165` + `G-max(R,B)>=75`, exact contour cut on `thrust` bridge `y=570..672, x=1784..1798`). Proof verified clean at `raw_art/sand_warden_cutout_check.png`. Wired all real animations into `scenes/enemies/boss_sand_warden.tscn/.gd` (`scale=1.0`, `y=1.2`, `ALPHA_CUT_DISCARD`, `SHADOW_CASTING_SETTING_ON`).
  - **L5 Asset Sync & L6 Auto-Detect:** Extended `tools/sync_raw_art.py` (`bg_l5_bent_pyramid.png` 12% crop -> `1920x1080`, `tex_pyramid_limestone.png`, `tex_corbelled_stone.png`, `boss_sand_warden.ogg`, `l5_pyramid_explore.ogg`, plus future L6 mappings) and added `&"tomb"` vaulted fallback mode to `systems/backdrop_layer.gd`.
  - **Level 6 — Two Doors, One Grave:** Registered `LEVEL_SCENES[6]` in `autoloads/GameManager.gd`, added `MUSIC_L6_EXPLORE` in `autoloads/AudioManager.gd`, added `Level6Btn` in `ui/title_screen.tscn/.gd`, generated 4 spoken L6 VO clips via `tools/gen_temp_vo.py` (`l6_nour_brief`, `l6_jashu_brief`, `l6_jashu_lie_broken`, `l6_nour_exit`), and built `scenes/levels/s1_l06_two_doors.tscn/.gd` (`X=0..192 m`, max `4` active lights, Twin-Door Crypt with West Clay spike warning & sealed North Gold Door, Stone Recall Mind Room #2 `"The Sealed Burial"` upward-falling dust lie granting `+12 Lucidity` & unlocking North Door, chained Weight Shift pit `WallRunCryptA/B`, `Shield_L6_1` + `Smuggler_L6_1`, Burial Shaft exit recording `Mind Lies: 1/1` & unlocking **Level 7**).
  - Added `tests/test_m3_step2.tscn/.gd` verifying 25-frame atlas counts, synced L5 assets, Mind Room #2 shatter (`+12 Lucidity`), North Door unlock, Retry reset, L5->L6 handoff, and Level 7 unlock.
  - Verified: `IMPORT_EXIT=0`, all 14 test suites (`FAILED_SUITES=0`), and boot check (`BOOT_EXIT=0`) under `gl_compatibility`.

- **Milestone 3, Step 2-Polish — Exact Reverse-Alpha Gemini Watermark Removal + L6 Assets Sync (DONE)**
  - Extracted the exact `102x102` float32 Gemini watermark alpha template (`tools/gemini_wm_alpha_102.npy`, `x=2414..2515, y=1224..1325`, `max_alpha=0.305`) inside `tools/remove_gemini_wm.py` using inverse alpha blending `(comp - alpha * 255) / (1 - alpha)` gated by high-pass correlation.
  - Wired `remove_gemini_watermark()` permanently into `tools/sync_raw_art.py`, `tools/pack_sand_warden.py`, and `tools/pack_chroma_sprites.py` so future backgrounds and sprite strips automatically deblend the diamond logo before cropping or keying.
  - Cleaned `title_bg.png`, `slide_01..04.png`, all 6 backgrounds (`bg_l1`..`bg_l6`, keeping L3 parapet and L4 bollard crops), and all 25 Sand Warden frames (restoring shin armor on `idle` F3 and obelisk runes on `slam_red` F3, plus keeping clean `thrust` F2/F3 split).
  - Auto-synced newly dropped Level 6 assets: `bg_l6_two_doors.png`, `tex_crypt_floor.png`, `tex_twin_door.png`, and `l6_crypt_explore.ogg`.
  - Visually verified zero marks and clean sprites across `raw_art/_diag_after_fix.png` (removed after check).
  - Verified: `IMPORT_EXIT=0`, all 14 test suites (`FAILED_SUITES=0`), and boot check (`BOOT_EXIT=0`) under `gl_compatibility`.

- **Milestone 3, Step 3 — Level 7: The Angle Breaks (DONE)**
  - Registered `LEVEL_SCENES[7]` in `autoloads/GameManager.gd`, added `MUSIC_L7_EXPLORE` in `autoloads/AudioManager.gd`, added `Level7Btn` in `ui/title_screen.tscn/.gd`, and added `bg_l7`/`bg_l8`/`tex_red_pyramid_stone` hooks in `tools/sync_raw_art.py`.
  - Built reusable `scenes/interactables/stressed_column.gd` (`StressedColumn` resists gunfire under crushing load, flips to stretching tension under Weight Shift, and snaps open in 1 shot).
  - Generated 4 spoken L7 voice clips via `tools/gen_temp_vo.py` (`l7_jashu_brief`, `l7_stone_whisper` `"Count to forty-seven."`, `l7_jashu_linen`, `l7_nour_exit`).
  - Built `scenes/levels/s1_l07_the_angle_breaks.tscn/.gd` (`X=0..192 m`, max `4` active lights, `&"tomb"` `BackdropLayer` fallback, `CrackedPillarL7` load-flip puzzle opening `ShaftSealGate`, stone whisper beat, `DryLinenClue`, chained `WallRunAngleA/B`, `Shield_L7_1` + `Smuggler_L7_1` + Layer 2 `Rifle_L7_1` beacon, Ridge exit unlocking **Level 8**).
  - Added `tests/test_m3_step3.tscn/.gd`.
  - Verified: `IMPORT_EXIT=0`, all 15 test suites (`FAILED_SUITES=0`), and boot check (`BOOT_EXIT=0`) under `gl_compatibility`.

- **Milestone 3, Step 4 — Level 8: Red Dust Workbench + Cold-Weld Crafting (DONE — Milestone 3 Complete)**
  - Upgraded `autoloads/CraftingDB.gd` with 4-slot Cold-Weld recipes (`air_dart_core`, `sky_iron_bayonet`, `extended_barrel`), permanent bond tracking, idempotent `weld_part()`, `buy_camp_supply()`, `reset_run_defaults()`, and `get_weapon_display_name()`.
  - Built `ui/cold_weld_workbench.tscn/.gd` (obsidian/gold SafeArea overlay wired to `CRAFT` button and `[E]`).
  - Registered `LEVEL_SCENES[8]` in `autoloads/GameManager.gd`, added `MUSIC_L8_CAMP` in `autoloads/AudioManager.gd`, added `Level8Btn` in `ui/title_screen.tscn/.gd`, and generated 5 spoken L8 voice clips (`khaled` profile) via `tools/gen_temp_vo.py`.
  - Built `scenes/levels/s1_l08_red_dust_workbench.tscn/.gd` (`X=0..108 m` quiet relief camp, max `4` active lights, `280` salvage gold, speaker-synced Nour & Old Khaled `"stiff fingers"` Plant, interactive Cold-Weld Workbench, Red Pyramid exit unlocking **Level 9**).
  - Added `tests/test_m3_step4.tscn/.gd`.
  - Verified: `IMPORT_EXIT=0`, all 16 test suites (`test_step1`, `test_step2a..2g`, `test_m2_step1..4`, `test_m3_step1..4`), and boot check (`FAILED_SUITES=0`, `BOOT_EXIT=0`) under `gl_compatibility`.

- **Milestone 4, Step 1 — Level 9: Forty-Three Degrees + Heart Scarab Shard #2 (DONE)**
  - Registered `LEVEL_SCENES[9]` in `autoloads/GameManager.gd`, added `MUSIC_L9_EXPLORE` in `autoloads/AudioManager.gd`, converted `S1Row` in `ui/title_screen.tscn` to a clean 5-column `GridContainer` and added `Level9Btn`, and added `bg_l9`/`bg_l10` hooks in `tools/sync_raw_art.py`.
  - Generated 4 spoken L9 VO clips via `tools/gen_temp_vo.py` (`l9_jashu_brief`, `l9_jashu_mural`, `l9_jashu_shard2`, `l9_nour_exit`).
  - Built `scenes/levels/s1_l09_red_pyramid.tscn/.gd` (`X=0..202 m`, max `4` active lights, iron-red corbelled walls, stepped `WallRunRedA/B`, `ScribeMuralClue`, `Shield_L9_1` + `Smuggler_L9_1` + Layer 2 `Rifle_L9_1` beacon, **Heart Scarab Shard #2** updating HUD `SHARDS: 2/4` + auto-saving `scarab_shards=2`, Aswan exit unlocking **Level 10**).
  - Stabilized `tests/test_step1.gd` gold signal check before `request_shoot()` hits `test_room` dummy (`+22g`).
  - Added `tests/test_m4_step1.tscn/.gd`.
  - Verified: `IMPORT_EXIT=0`, all 17 test suites (`FAILED_SUITES=0`), and boot check (`BOOT_EXIT=0`) under `gl_compatibility`.

- **Milestone 4, Step 2 — Level 10: The Unfinished Giant + Boss 2: Iron Wing Gunship Rig (DONE — Milestone 4 Batch 1 Complete)**
  - Registered `LEVEL_SCENES[10]` in `autoloads/GameManager.gd`, added `MUSIC_L10_BOSS` in `autoloads/AudioManager.gd`, and added `Level10Btn` (`"L10: Unfinished Giant"`) in `ui/title_screen.tscn/.gd`.
  - Generated 4 spoken L10 VO clips via `tools/gen_temp_vo.py` (`l10_jashu_brief`, `l10_nour_gunship`, `l10_jashu_down`, `l10_nour_exit`).
  - Built `scenes/enemies/boss_gunship_rig.tscn/.gd` (`BossGunshipRig`, `280 HP / 100 Posture`, Layer 2 aerial rig with sweeping red searchlight, procedural hull/rotor sprites + `boss_gunship_rig_sheet.png` auto-swap hook, Phase 1 weak-point `1.25x` bullet hits, Phase 2 `<= 50% HP` faster strafe + `reinforcement_requested` + red missile Gun-Parry stun lowering rig to `Y = 1.4`, full `reset_boss()`).
  - Built `scenes/levels/s1_l10_aswan_quarry.tscn/.gd` (`X = 0..204 m`, rose-granite materials reusing cleaned dock/pyramid/container textures, `<= 4` active lights, `&"desert"` `BackdropLayer` with `bg_l10_aswan_quarry.png` hook, `WallRunQuarryA/B`, `CraneArenaFloor`, `QuarryGateBack`/`QuarryGateFront`, Boss Bar + pulsing lock-on beacon, Phase 2 `ReinforceSmuggler` + `ReinforceRifle`, `DeepTrenchExit` unlocking **Level 11**).
  - Added `tests/test_m4_step2.tscn/.gd` verifying spoiler scan, L10 VO, `LEVEL_SCENES[10]`, L9->L10 handoff, Boss 2 weak-point damage, Phase 1->2 + 2 reinforcements, red missile Gun-Parry stun, defeat opening `QuarryGateFront` and hiding Boss Bar, Retry reset, and Level 11 unlock flag.
  - Verified: `IMPORT_EXIT=0`, all 18 test suites (`FAILED_SUITES=0`), and boot check (`BOOT_EXIT=0`) under `gl_compatibility` (only pre-existing Dummy audio exit notice: 2 resources in use).

- **AAA Overhaul — Pass 1: Cinematic Main Menu, Unified Studio UI & Jashu 60 FPS Feel (DONE)**
  - Built `ui/themes/eclipse_aaa_theme.gd` and generated `ui/themes/eclipse_aaa_theme.tres` (`#0B0E14` Obsidian, `#C8A45D` Antique Gold, `#D6CFC2` Parchment, `#FFF8EB` Ivory, `#B83232` Crimson, SystemFont serif/sans fallbacks) via `tools/build_aaa_theme.gd`. Applied across `title_screen`, `chapter_select_overlay`, `pause_menu`, `settings_menu`, `controls_panel`, `level_complete`, and `death_screen`.
  - Added `TransitionManager` autoload (`autoloads/TransitionManager.gd`) providing smooth `0.30 s` fade-to-black with an antique-gold eclipse crescent ring across scene transitions.
  - Rebuilt `ui/title_screen.tscn/.gd`: removed all legacy `Level1Btn..Level10Btn`, full-bleed `bg_l5_bent_pyramid.png` Ken Burns drift (`>= 1.06x`), left-to-right obsidian scrim, vignette, `CPUParticles2D` golden embers, breathing `title_logo.png`, 5 borderless hover-animated items (`CONTINUE` with level sub-label, `NEW GAME`, `CHAPTERS`, `SETTINGS`, `QUIT`), and studio footer.
  - Built `ui/components/chapter_select_overlay.tscn/.gd`: frosted obsidian overlay with 10 scrollable 16:9 mission cards showing real backdrop previews, chapter tags, best rank badges, lock veils, hover lift, `DEBUG: TEST ROOM`, and `ESC` back.
  - Upgraded `tools/pack_jashu_sprites.py` to align `run` frames by pelvis/hip band (`45%-62%`, `hip_cx spread = 0.56 px`, `bot spread = 0 px`) and repacked `assets/sprites/player/jashu_sheet.png`.
  - Upgraded `resources/tuning_config.gd` (`ground_accel=58.0`, `ground_decel=68.0`, `air_accel=40.0`, `coyote_time=0.11`, `jump_buffer=0.12`, `camera_look_ahead_x=1.5`, `hit_stop_heavy=0.04`).
  - Upgraded `scenes/player/Jashu.gd`: locked `idle` frame 0 + boot-pivot dual-sine breathing, forward run lean + skid-turn dust + stride rhythm, critically damped squash-and-stretch spring (jump/land/slash), `0.12 s` slash buffering, 3 pooled dodge afterimages, raycast `ContactShadow`, and framerate-independent exponential camera follow.
  - Eliminated all exit leaks across headless runs (`AudioManager` frees players + clears `EclipseAAATheme` cache and skips Dummy mixer submission); `test_aaa_pass1.tscn` added and `test_step1`/`test_step2a` updated.
  - Verified: `THEME_EXIT=0`, `IMPORT1_EXIT=0`, `IMPORT2_EXIT=0`, all 19 suites passed (`FAILED_SUITES=0`, `LEAK_SUITES=0`), and `BOOT_EXIT=0` under `gl_compatibility`.

- **AAA Overhaul — Interactive 4-Layer Parallax Title Diorama (DONE)**
  - Extended `tools/sync_raw_art.py` to auto-pack `title_layer0_sanctuary.png` (watermark deblended + balanced 8% crop -> `2112x1188`), `title_layer2_jashu_pillar.png` (`G>=175, G-max(R,B)>=85` preserving `1,094` pale-cyan fracture pixels, 2-pass edge despill, `0` leaks, `2112x1188`), and `title_layer3_left_monolith.png` (`0` leaks, `2112x1188`) into `assets/textures/title_parallax/`, plus dark-navy proof `raw_art/title_parallax_check.png`.
  - Added 3 `gl_compatibility`-safe shaders: `shaders/title_water_ripple.gdshader` (flooded sanctuary floor ripple & gold glint strictly on `UV.y > 0.80`), `shaders/title_monolith_light.gdshader` (`+24%` soft radial cursor relic-light reveal within `260 px` radius on Layer 3), and `shaders/title_cyan_pulse.gdshader` (pale-cyan pillar pulse on `CHAPTERS` hover).
  - Upgraded `ui/title_screen.tscn/.gd` to a 4-plane spring-damped parallax diorama (`10/6`, `24/12`, `46/18 + chest breathing`, `82/28`, menu counter-parallax `+4/+2`), Android gyroscope + breathing sway fallback, 2 pulsing `0.35 Hz` additive eclipse light shafts, far/near rain streaks + golden dust `CPUParticles2D`, and full menu hover world reactions.
  - Expanded `tests/test_aaa_pass1.gd` covering all 3 plates, shader safety, depth ordering, overscan bounds, rain/shafts, and hover world reactions.
  - Verified: `IMPORT_EXIT=0`, all 19 suites passed (`FAILED_SUITES=0`, `LEAK_SUITES=0`), and `BOOT_EXIT=0` under `gl_compatibility`.

- **AAA Overhaul — Pass 1.5: Grounding, Framing, Debrief & Word-Spacing Fixes (DONE)**
  - Fixed Title Screen Layer 2 framing (`L2_BASE_SCALE = 0.94`, `L2_BASE_OFFSET_Y = 14.0`, top-edge mist feather in `title_cyan_pulse.gdshader`, grounded boot contact shadow + pulsing water ripple directly beneath Jashu's boots).
  - Softened both diagonal `LightShaftA/B` edges (`sin(u*PI)^2.2` horizontal + vertical fade) and Layer 3's upper-right overhang in `title_monolith_light.gdshader`.
  - Fixed `EclipseAAATheme.format_tracked()` word gaps (`4` spaces between words, `1` space between letters) across Title, Chapter Select, Pause, Settings, Controls, Death, and Level Complete headers.
  - Added automatic floor/catwalk raycast grounding in `ironwing_rifle.gd` (`_snap_to_ground()` in `_ready()` and `_die()`, `0.064 m` boot baseline) and `loot_chest.gd` (`_snap_to_floor()`); corrected flush Y spawns across Levels 1–4.
  - Upgraded Level 1 (`s1_l01_pier_nine.gd` + `systems/backdrop_layer.gd`): lowered harbor panorama (`y = py + 1.4`, `76x44 m`), raised water plane to `Y = -1.6 m`, added concrete pier support pilings and brick wall foundation piers, built grounded industrial steel catwalks (`CatwalkL2`, `CatwalkZ5A`, `CatwalkZ5B`) with guardrails and pillars, replaced neon laser wall-run strips with distressed chalk/ochre scuff marks, rebuilt framed industrial steel `DockGate` with mounted wrought-iron & brass padlock (`PadlockZ1`), removed bright cyan tint from `BargeCrateTrigger` (subtle warm-gold lantern glow + floating `[E] INSPECT / LOOT`), hid permanent orange `aim_line` in `Jashu.gd`, darkened `TopCenterBanner` obsidian pill in `ui/hud_main.tscn`, and added `> 9.0 m` ambient NPC dialogue auto-dismiss.
  - Overhauled `ui/level_complete.tscn/.gd` into an AAA Mission Debrief screen: completed level backdrop behind 68% obsidian veil + vignette + drifting dust motes, two-column stat rows (`0.6 s` animated count-up in interactive play), sculpted Rank Medallion badge with overshoot stamp + chime SFX, and unified `EclipseAAATheme` buttons.
  - Expanded `tests/test_aaa_pass1.gd` covering L2 headroom scale, boot shadow/ripple, wide word spacing, flush sniper/locker/chest/crate grounding, aim-line hidden, non-cyan barge crate, and Level Complete debrief backdrop/medallion (preserving real save file).
  - Verified: `IMPORT_EXIT=0`, all 19 suites passed (`FAILED_SUITES=0`, `LEAK_SUITES=0`), and `BOOT_EXIT=0` under `gl_compatibility`.

- **AAA Overhaul — Pass 1.6: Full-Frustum Backdrops, Grounded Viaduct/Train & Unified Title Master Art (DONE)**
  - Extended `tools/sync_raw_art.py` to auto-pack `title_master_keyart.png` (watermark deblended + 8% trim -> `2112x1188` in `assets/textures/title_parallax/`) and `prop_metro_train.png` (chroma-keyed + green headlight flare removed + despilled -> `1536x399` in `assets/sprites/props/`, only `2` residual flare px).
  - Upgraded `ui/title_screen.gd` and `shaders/title_water_ripple.gdshader`: renders `title_master_keyart.png` as ONE unified grounded scene (zero detached cutout levitation), subtle 2.5D pan/zoom (`±18 px / ±8 px`, `1.06x` base overscan), live water ripple strictly on `UV.y > 0.80`, cursor warm relic-light over shadowed left stone wall, and pulsing cyan fracture veins on `CHAPTERS` hover; fallback 3-layer mode also floor-locks Layer 2 within `±6 px`.
  - Rebuilt `systems/backdrop_layer.gd` `BackdropPlane` to an enormous `120 m x 68 m` camera-tracking plane at `Z = -28.0` covering 100% of every camera frustum (eliminating all black horizon/under-pier voids) + scrolling UV rain-shimmer water texture at `Y = -1.6 m`.
  - Grounded `SkylightLedge` in `s1_l01_pier_nine.gd` with `SkylightSupportContainer` and steel girder legs to `Y = 0.0`, and extended pier pilings down to `Y = -7.0`.
  - Overhauled `s1_l03_viaduct_chase.gd`: added concrete viaduct support piers, arched cross-beam caps, steel rear safety parapet, grounded `SniperCatwalkV3`, steel rails, wall foundations, distressed chalk/ochre scuff marks, and real 2-car `prop_metro_train.png` `Sprite3D` train (`ALPHA_CUT_DISCARD`, gangway connector, warm headlight cone, red tail lamp, rail sparks).
  - Purged remaining neon-cyan horizontal laser wall-run bars from `s1_l02_cairo_museum.gd`, `s1_l04_auction_ship.gd`, and `s1_l10_aswan_quarry.gd`.
  - Shortened `Jashu.gd` momentary bullet tracer to `0.08 s` (`aim_line` permanently hidden) and added `4.5 s` / `> 4.5 m` auto-dismiss in `ui/dialogue_overlay.gd` for lore notes and standalone ambient lines.
  - Expanded `tests/test_aaa_pass1.gd` covering unified master keyart, `120x68` backdrops on L1 & L3, `SkylightSupportContainer`, zero neon-cyan wall bars in L3, engineered viaduct piers, `MetroTrain` headlight/sparks/sprites, hidden aim ray in L3, and lore-note auto-dismiss on movement.
  - Verified: `IMPORT_EXIT=0`, all 19 suites passed (`FAILED_SUITES=0`, `LEAK_SUITES=0`), and `BOOT_EXIT=0` under `gl_compatibility`.

- **AAA Overhaul — Pass 1.7: Animated Harbor Water, Dock Props, Sniper Camera Gate, Boss 1 Facing/Arena & Interactive Horror Mummy Menu (DONE)**
  - **Level 1 Void & Animated Water:** Set `s1_l01_pier_nine.tscn` `WorldEnvironment` background to `#0f1722` (never pitch black). Added `gl_compatibility`-safe `shaders/harbor_water.gdshader` (choppy waves, moonlit crests, vertical amber port-light streaks, circular raindrop impact rings, pure procedural). Aligned `BackdropLayer` `BackdropPlane` (`120x68`) with harbor horizon at `Y = +0.05 m` and bottom `<= -24 m`, mounted `HarborWaterPlane` (`260x34 m`, `Z = -26..+8 m`, `Y = -0.65 m`). Added wet dark waterline collars on pilings and `DockProps` (iron mooring bollards + ropes, cargo pallets/barrels, background railings, hanging amber lamp posts with billboard fog halos keeping `<= 4` lights, damp deck puddles).
  - **Sniper Gate & AAA Enemy Bars:** Gated `ironwing_rifle.gd` lock-on, charging, and firing on `cam.is_position_in_frustum(global_position)` and `absf(dx) <= 13.5 m`. Redesigned `scenes/interactables/enemy_bars.gd` (razor-thin `#0A0D12` obsidian frame, `#B59352` gold hairline border, diamond rank pip, crimson HP fill, `0.35 s` pale-gold drain trail, amber posture beneath, aggro-gated visibility across `smuggler_melee`, `ironwing_rifle`, `ironwing_shield`, smooth death fade via `fade_out_death()` + `is_hiding_or_dead()`).
  - **Boss 1 & Bent Pyramid Arena:** Deleted `RedTelegraphAura` square box in `boss_sand_warden.gd`. Fixed continuous player tracking with `sprite.flip_h = (_facing < 0)` and facing-mirrored strike hitbox. Replaced red telegraph with pulsing crimson sprite tint, flush `SlamDangerZoneFloor`, 4-point `MaulTipFlare`, and deep bass cue. Rebuilt `s1_l05_bent_pyramid.gd` replacing `10.6 m` `BossArenaBackWall` with `1.4 m` broken `BossArenaParapet`, darkened moody sandstone albedo, pebbly sand floor texture fallback, `DesertProps` (camp crates + lantern near Nour, obelisk stumps, buried blocks, cracked pillars, fire braziers with spark particles, drifting sand wisps), and added `DialogueOverlay.dismiss_all()` triggered on Boss Arena entry.
  - **Interactive Horror Mummy Main Menu:** Extended `tools/sync_raw_art.py` to auto-pack `menu_ruins_bg.png` (`2112x1188`, `wm_deblended=True`), `menu_mummy.png` (`765x1024`, `green_leak=0`), and `menu_hunter_back.png` (`666x1024`, `green_leak=0`) into `assets/textures/title_menu/`; proof at `raw_art/menu_mummy_check.png`. Added `tools/gen_menu_sfx.py` generating `menu_gunshot.wav`, `menu_mummy_rise.wav`, `menu_mummy_scream.wav` registered in `AudioManager.gd`. Rebuilt `ui/title_screen.tscn/.gd` as 4-layer spring-damped parallax (`0.2x`, `0.65x`, `0.90x`, `1.40x`) with all 5 non-spamming hover animations: `NEW GAME` dolly zoom + doorway torch, `CONTINUE` revolver shot + muzzle flash + tracer + spark + recoil (`1.2 s` cooldown), `SETTINGS` Mummy floor rise + dust + amber eye flares, `CHAPTERS` weather cycle (Storm + lightning -> Sandstorm -> Blood Eclipse + embers), and `QUIT` lunge jumpscare scream (`2.5 s` cooldown).
  - Expanded `tests/test_aaa_pass1.gd` and updated `test_step2f.gd`/`test_m2_step3.gd` for aggro-gated `EnemyBars`. Verified `IMPORT`, all 19 suites (`FAILED_SUITES=0`, `LEAK_SUITES=0`), and `BOOT_EXIT=0` under `gl_compatibility`.

- **AAA Overhaul — Pass 2: Smart Combat Director, Unmistakable Telegraphs, Hit-Stop/Finisher Juice & 2.5D Foreground Depth (DONE)**
  - **CombatDirector (`systems/combat_director.gd` autoload):** Reset cleanly in `GameManager.clear_level_run_state()`. Assigns inner melee engagement slots (`player.x ± 1.75 m`) and outer flank slots (`±3.6..4.8 m`), applies horizontal separation push preventing enemy overlap within `0.95 m`, enforces `1` active melee attack token with `0.55 s` stagger gap between strikes, and shares `is_visible_in_camera()` frustum gating.
  - **Telegraph FX (`systems/combat_telegraph_fx.gd`):** Reusable 4-point star glint flares (amber-gold `0.28 s` before parryable melee + steel draw cue; crimson-gold + crimson rim-tint + bass cue for red unblockables; zero colored boxes), pulsing gold `[E] / SLASH — EXECUTE` overhead prompt, and death dust puffs.
  - **Enemy & Boss Upgrades:** Wired `CombatDirector`, separation, white `0.08 s` hit-flash, knockback slide, `2.4 s` staggered finisher window, glints, and dust puffs across `smuggler_melee.gd`, `ironwing_shield.gd`, `boss_sand_warden.gd` (thrust amber glint + `execute_finisher()` `85` chunk), and `boss_gunship_rig.gd` (nose `MissileRedGlint`). Upgraded `ironwing_rifle.gd` to two-stage laser sightline (`0.75 s` amber tracking sweep -> `0.30 s` steady crimson lock + ping -> `0.09 s` bullet tracer, cancels off-screen).
  - **Impact, Finisher & Camera Juice (`scenes/player/Jashu.gd`):** Hit-stop freeze frames (`35 ms` slash, `55 ms` flank/posture break, `80 ms` parry/gun-parry/finisher, strictly `ignore_time_scale = true`), directional `CPUParticles3D` metallic spark bursts, posture-break `[E]`/`SLASH` lethal finisher (`+10 HP`, `+6 Lucidity`, `0.14 s` camera punch-in), and calibrated trauma shakes (`0.08` slash, `0.14` gunshot, `0.22` parry, `0.35` finisher).
  - **2.5D Foreground Depth & Biome Atmosphere (`systems/foreground_parallax_layer.gd`):** Auto-mounted across Levels 1–10 inside `BackdropLayer.setup()` at `Z = +2.3 m` (`1.25x` screen scroll), placing sparse matte edge silhouettes fading smoothly to `15%` alpha near Jashu (`<= 2.8 m`), plus standardized biome `CPUParticles3D` (harbor/ship/viaduct rain + splash ticks, museum pale-gold dust motes, desert/tomb sand wisps + sparse warm embers).
  - Added `tests/test_aaa_pass2.tscn/.gd` and updated `tests/test_step2b.gd` (`1.05 s` two-stage laser). Verified `IMPORT`, all `20` test suites (`FAILED_SUITES=0`, `LEAK_SUITES=0`), and `BOOT_EXIT=0` under `gl_compatibility`.

- **SEASON 1 (LEVELS 1–20: THE SECOND CROWN) — COMPLETE & AUDIT PASSED:**
  - `d06f1df` — `L11` `s1_l11_pink_stone_echo.tscn`: Pink Stone Echo (Aswan Deep Trench; wet-sand ramps, ricochet granite banks, Kareem falling-rock save reveal) + `run_pipeline.py`, `S1LevelKit`, `MummyEnemy`, and all L11–L20 SAPI VO WAVs.
  - `b95f25b` — `L12` `s1_l12_barge_on_nile.tscn`: Barge on the Nile (moving lantern barges, wet stone blocks Stone Recall, Mind Room #3 jacket Mind Lie).
  - `d1c3aec` — `L13` `s1_l13_quarry_kiln.tscn`: The Quarry Kiln (Cold-Weld jammed turrets, Piezo-Quartz Rail Core unlock, backward Spell 30B clue).
  - `6074419` — `L14` `s1_l14_granite_cage.tscn`: Granite Cage (sand-drain portcullis, silent stalkers, fresh claw scratches clue).
  - `a4c5897` — `L15` `s1_l15_climb_to_mefkat.tscn`: Climb to Mefkat (Sinai cliffs + **Boss 3: Captain Rashid** `BossDuelist`).
  - `98b1b6f` — `L16` `s1_l16_forest_of_stones.tscn`: Forest of Stones (stelae sniper hunt, Old Khaled bitter tea golden-cup vision).
  - `fcf8019` — `L17` `s1_l17_first_alphabet.tscn`: The First Alphabet (**Shard 3/4**, wakes `linen_husk` mummies, Mind Room #4 miner wall note lie).
  - `39d97fc` — `L18` `s1_l18_turquoise_cave.tscn`: Cave of the Turquoise Lady (`tomb_crawler` survival, Scarab Mimic chest, Electrum Strip, Kareem ally stand).
  - `676450f` — `L19` `s1_l19_broken_seal.tscn`: Broken Seal (rising mine fumes, collapsing bridge, dual-lane `khopesh_guardian`s, **Shard 4/4**, Tariq keycards).
  - `0edc050` — `L20` `s1_l20_oath_stone.tscn`: The Oath Stone (red sandstorm, **Boss 4: Kareem, The Framed Guard**, Oath Stone Recall Turn, Tariq seal-in cliffhanger, Season I Complete Debrief in `ui/level_complete.gd`).
- **Full Audit Results (`tools/run_pipeline.py --full --skip-vo`):**
  - `31/31` test suites PASSED (`FAILED=0`, `LEAK=0`), `BOOT_EXIT=0`, `PIPELINE OK`.
  - Passability & Gate Fix Pass (`6ced9be`): fixed wall-run spans and added safe mid-gap stepping ledges across L5–L20; narrowed L12 barge swing (`3..5 m`); extended L19 collapsing bridge grace (`0.85 s`) and added `VaultLanePortalFG/BG` at `X = 126.0` for Layer 2 `Khopesh_L19_BG` access.
  - Arkham Medium Rebalance, Pacing & Asset Hooks: slash `14/17/24`, pistol `20` body / `26` headshot (`1.3x`, quick-tap body-only), `8`-round mag, `0.38 s` cadence; Smuggler `90 HP`, Rifle `68 HP`, Shield `115 HP / 80 Posture` (2 parries to break), Mummies `70/100/145 HP`; chunk-damage finishers (`55%` standard, `38%` elites, lethal `<= 40% HP`, `+5 HP / +4 Lucidity`); `CombatDirector` `2` attackers (`0.45 s` launch offset); L6–L20 paced to `6–8` enemies on load; diegetic `SEAL: x/y` lock pips + gate ping in L12/L13/L14/L17/L20 + L13 turret label and cable; `sync_raw_art.py` wired for `bg_l7..l20`, biome textures (preserving turquoise veins), vivid neon-green props, `boss_gunship_rig.png`, enemy strip families, grouped BGM, and `sfx_*`.
  - Spoiler scan across `ui/`, `scenes/`, `systems/`, `shaders/`: CLEAN (zero `"substitute"` hits).
  - Hygiene: `raw_art/.gdignore = true`, `Uploads/.gdignore = true`, `.env` in `.gitignore`.
  - Android config ready in `project.godot`: `gl_compatibility` (desktop & mobile), `import_etc2_astc = true`, `run/main_scene = res://ui/title_screen.tscn`. (APK export not run yet.)
- **Season 1 Master Integration & Gameplay Fix Pass (COMPLETE):**
  - All `20` painted panoramas integrated (`bg_l1..bg_l20`, `1920x1080`, watermark deblended, `chapter_select_overlay.gd` filenames aligned).
  - All `4` new seamless biome tiles (`512x512`): `tex_red_pyramid_stone`, `tex_aswan_granite`, `tex_sinai_cliff`, `tex_turquoise_mine` (zero green despill preserving cyan veins).
  - All `7` chroma-keyed prop sprites wired via `S1LevelKit.add_prop_sprite()`: `prop_boulder`, `prop_hanging_lantern`, `prop_mine_cart`, `prop_obelisk`, `prop_sarcophagus`, `prop_stela`, `prop_turret` (plus `prop_metro_train` in L3).
  - All `5` new animated enemy/boss atlases packed via `tools/pack_season1_units.py` (`green_leaks=0`, proof sheets in `raw_art/_audit_sheets/`): `linen_husk_sheet`, `tomb_crawler_sheet`, `khopesh_guardian_sheet`, `boss_rashid_sheet`, `boss_kareem_sheet`; `MummyEnemy` and `BossDuelist` upgraded to `AnimatedSprite3D`.
  - Painted `boss_gunship_rig.png` (`1536x684`) wired with wingspan fit clamp (`~5.5 m`) inside `boss_gunship_rig.gd`.
  - All `7` biome BGM OGGs integrated (`l7_bent_interior`, `l9_red_kiln`, `l10_aswan_quarry`, `l12_nile_barge`, `l15_sinai_cliff`, `l17_turquoise_tombs`, `boss_duel_finale`) plus `3` synthesized OGG SFX (`sfx_mummy_groan`, `sfx_crawler_hiss`, `sfx_turret_jam`) via `tools/gen_sfx_fallbacks.py`.
  - Updated `tools/run_pipeline.py` to tolerate Godot 4.7 editor import teardown code `3221225477`, `tools/sync_raw_art.py` to skip duplicate `*_1` audio stems, `tests/test_step2g.gd` to accept WAV/OGG SFX, and `tests/test_passability_l1_l20.gd` to verify all integrated assets.
  - Verified: `31/31` test suites PASSED (`FAILED=0`, `LEAK=0`), `BOOT_EXIT=0`, `SPOILER_HITS=0`, `PIPELINE OK`.
- **5 New Regular Enemy Archetypes Integration (COMPLETE — 11 Regular Types + 4 Bosses):**
  - Added auto-pack hook in `tools/sync_raw_art.py` + `NEW_ENEMY_UNITS` in `tools/pack_season1_units.py` (`green_leaks=0`, connected-component grouping for humanoids, X-valley split for Scarab Swarm, proof sheets in `raw_art/_audit_sheets/`):
    - `knife_flanker_sheet.png` (`256`, `y=246`), `breacher_shotgun_sheet.png` (`256`, `y=246`), `cultist_brute_sheet.png` (`320`, `y=310`, `~275 px`), `saboteur_grenadier_sheet.png` (`256`, `y=246`), `scarab_swarm_sheet.png` (`256`, `y=246` flat).
  - Built `knife_flanker`, `breacher_shotgun`, `cultist_brute`, `saboteur_grenadier`, and `scarab_swarm` under `scenes/enemies/` with `CombatDirector`, `CombatTelegraphFX`, `ALPHA_CUT_DISCARD`, `EnemyBars` (`set_posture_visible(false)` on Scarab Swarm), camera-frustum firing gates, and Arkham Medium chunk-damage finishers.
  - Added `S1LevelKit.spawn_flanker/breacher/brute/saboteur/scarab` and redistributed L1–L20 waves cleanly while keeping all test anchors intact.
  - Added `tests/test_new_enemies.tscn/.gd`; verified `32/32` test suites PASSED (`FAILED=0`, `LEAK=0`), `BOOT_EXIT=0`, `SPOILER_HITS=0`, `PIPELINE OK`.
- **Level Architecture Fix, Expedition Map/Journal & Global 90-Frame Audit (COMPLETE):**
  - **Level 6 Root Cause & Rebuild (`s1_l06_two_doors.tscn/.gd`):** Spawn `(2.0, 0.5)` settled safely (`floor=true`, `hp=100->100`); real defects were `1.0 m` thin slabs with global `Y < -10` fall check, `6.75 m` gaps in Zone 3 (`90->96.75`, `101.25->108`), and enemies spawning directly on Stone Recall (`X=70/78`). Rebuilt strictly to `X=-4..110` (`1.6 m` thick slabs, top `Y=0.0`, `Z=-2..+2`, marked West Door `3.0 m` spike recess, `16.0 m` pit with `0.9 s` breakaway stones, isolated `KillZone` at `X=62.5..77.5, Y <= -6.0`, `7` enemies).
  - **Expedition Strip & Evidence Journal (`ui/components/expedition_map_overlay.tscn/.gd`):** Wired top-right Map icon and `[M]` / `[Esc]` in `HudMain` (pauses cleanly while open); renders 4-zone live strip, gate rules + hostiles left, and captured manifests/notes/Mind Lies via `GameManager.record_evidence()`, `DialogueManager`, and `LootChest`.
  - **L1–L20 Geometry, Gates & Roster Contract:** Split oversized wall-run zones on L5/L9/L10 (`<= 20.0 m`); added moored `8.0 m` center skiff + `WINCH LOCKS: 0/2` on L12; floor power conduit on L13; 2 lit `CELL LOCKS: 0/2` switches on L14; grounded `6.0 m` mine-track trestle island + `SEALS: 0/2` on L17; `[V] GUARDIAN LANE` portal signifier on L19; `ECLIPSE SEALS: 0/2` on L20. Verified Shards stay strictly `4/4` (L4, L9, L17, L19) and rosters match exact L1–L20 counts.
  - Added `tests/test_level_geometry_audit.tscn/.gd` (90-frame spawn + checkpoint settle, gap/wall-run caps, lane reach, map/journal open & close); verified `33/33` test suites PASSED (`FAILED=0`, `LEAK=0`), `BOOT_EXIT=0`, `PIPELINE OK`.
- **Season 1 Storytelling, Plain-English Dialogue, VO & Enemy Audio Pass (COMPLETE):**
  - Centralized `98` plain-English lines (`<= 18` words, spoiler-free, zero em-dashes) in `data/dialogue_s1.json` covering `intro_01..04` and 4-beat `open`/`mid`/`action`/`exit` hooks across Levels 1–20.
  - Regenerated all `98` mono `44.1 kHz` WAV VO clips via `tools/gen_temp_vo.py` (`Windows SAPI David/Zira` + ffmpeg polish chain + `.vo_manifest.json`, `0` orphans).
  - Added `VO` bus in `default_bus_layout.tres` and smooth `-5.5 dB` Music ducking (`0.18 s` attack, `0.35 s` release) in `autoloads/AudioManager.gd`.
  - Updated `autoloads/DialogueManager.gd` and dual-mode `ui/dialogue_overlay.gd` (`"card"` with `NextBtn` / walk-away dismiss vs non-blocking `"pill"` auto-hiding `0.60 s` after VO end; direct calls clear stale queued lines).
  - Added `systems/story_beats_director.gd` auto-mounted via `systems/backdrop_layer.gd` (infers level number from scene path `s1_lXX`) with `GameManager.played_beat_ids` dedupe/reset across all 20 levels.
  - Synthesized `32` mono `44.1 kHz` `-2 dBFS` OGG SFX via `tools/gen_sfx_fallbacks.py` registered in `AudioManager.SFX_PATHS`.
  - Built `systems/enemy_audio.gd` (`EnemyAudioComponent`, `AudioStreamPlayer3D`, `±5%` pitch jitter, `>= 0.08 s` cooldown, `6`-voice non-boss cap) wired into all `12` enemy/boss scripts (`smuggler_melee`, `knife_flanker`, `ironwing_shield`, `ironwing_rifle`, `breacher_shotgun`, `saboteur_grenadier`, `cultist_brute`, `mummy_enemy`, `scarab_swarm`, `boss_sand_warden`, `boss_gunship_rig`, `boss_duelist`).
  - Added `tests/test_dialogue_and_audio.tscn/.gd`; updated `tests/test_m3_step3.gd:80` (case-insensitive speaker) and `tests/test_step2a.gd:91` (`"sky went black"`).
  - Verified: `34/34` test suites PASSED (`27/34` in pipeline + `7/7` step2 re-run after subtitle check, `FAILED=0`, `LEAK=0`), `BOOT_EXIT=0`, `SPOILER_HITS=0`.
- **Props, VFX, Doors, Exits, Wall Props & Jump/Wall Rebalance Pass (COMPLETE):**
  - Generated & chroma-keyed `9` painted Nano Banana props (`green_leaks=0`) in `assets/sprites/props/`: `prop_escape_van`, `prop_exit_zodiac_boat`, `prop_tomb_arch_exit`, `prop_tomb_door`, `prop_iron_gate`, `prop_wall_sconce`, `prop_dock_lamp_wall`, `prop_loot_chest`, `prop_grenade_bomb` via `tools/pack_green_prop.py`.
  - Synthesized `6` soft-alpha RGBA VFX textures in `assets/sprites/vfx/`: `vfx_dust_cloud`, `vfx_explosion_burst`, `vfx_alert_flare`, `vfx_laser_beam`, `vfx_blast_ring`, `vfx_spark_streak` via `tools/gen_vfx_textures.py`.
  - Built `systems/world_sprite_dresser.gd` auto-run via `BackdropLayer` across L1–L20: replaces flat box exits (Van/Zodiac/Tomb Arch), solid doors/gates, and LootChests with painted `Sprite3D`s, raises `WallRun*_Wall` panels to `5.0 m`, and populates wall sconces/lamps periodically.
  - Tuned `resources/tuning_config.gd`: `jump_height = 2.35 m` (down from `3.2 m`), `wall_kick_up_speed = 10.4`.
  - Upgraded `CombatTelegraphFX`, `ForegroundParallaxLayer`, `S1LevelKit`, `ironwing_rifle.gd`, `saboteur_grenadier.gd`, `breacher_shotgun.gd`, and `s1_l01_pier_nine.gd` clues to use textured VFX sprites (zero colored square boxes).
  - Added `tests/test_props_vfx_and_jump.tscn/.gd`; verified `35/35` suites PASSED (`FAILED=0`, `LEAK=0`), `BOOT_EXIT=0`, `PIPELINE OK`.
- **4 Credit-Saving Atlas Sheets Sliced & Wired (14 Props + 6 Painted VFX — COMPLETE):**
  - Built `tools/pack_atlas_sheets.py` hooked into `tools/sync_raw_art.py` (watermark deblend, island/valley split, outer-border + pure-neon cavity flood-fill keeping `prop_cell_switch` emerald lamp intact, 2-pass boundary despill, 6% black VFX feather, luminance-to-alpha RGBA).
  - Sliced all `14` props into `assets/sprites/props/` (`wall_relief`, `museum_statue`, `stone_pillar`, `oath_stone`, `lane_portal_arch`, `shipping_barrels`, `ancient_crate`, `workbench`, `wood_support`, `brazier`, `checkpoint_lamp`, `mooring_bollard`, `padlock`, `cell_switch`) and all `6` painted VFX into `assets/sprites/vfx/` (`dust_cloud`, `poison_gas`, `explosion_burst`, `alert_flare`, `laser_beam`, `sand_wave`).
  - Visually verified proof sheets `raw_art/_audit_sheets/props_batch_check.png` and `raw_art/_audit_sheets/vfx_batch_check.png`.
  - Wired all `14` props (flush grounding, `ALPHA_CUT_DISCARD`) and `6` VFX across `WorldSpriteDresser`, `S1LevelKit`, and `BossSandWarden` (Phase 2 sand curtain + `vfx_blast_ring`, L18–L19 `vfx_poison_gas` plumes).
  - Expanded `tests/test_props_vfx_and_jump.gd` covering all `23` props, `8` VFX textures, and dressed nodes across L1/L2/L6/L8/L11/L14/L19/L20; verified `35/35` suites PASSED (`FAILED=0`, `LEAK=0`), `BOOT_EXIT=0`, `PIPELINE OK`.
- **Real-Time F9 Level & Prop Editor + Custom Layout Persistence (COMPLETE):**
  - Added `autoloads/LiveLevelEditor.gd` registered in `project.godot` (`process_mode = ALWAYS`, `F9` toggle across L1–L20 and `test_room.tscn`, pauses AI by default with live toggle).
  - Supports screen-space priority + physics picking inside `Geometry/`, `Interactables/`, `Enemies/`; `XY` drag, `Shift+drag` Z depth, `Ctrl+drag` cross-angle `Rot Y`, Arrow nudge, `RMB/WASD` camera pan, and wheel zoom.
  - Right-docked `EclipseAAATheme` inspector exposes `Pos X/Y/Z`, `Rot X/Y/Z` (`-35/0/+35/90` presets), `Scale`, `FLIP H`, `SNAP`, `DUP`, `DEL`, `UNDO` (30-step stack), dynamic `31`-prop spawner, and `SAVE`/`LOAD`/`RESET` to `custom_layouts/s1_lXX.json` (`user://` fallback on read-only builds).
  - Wired `LiveLevelEditor.apply_layout_for_node()` into `systems/backdrop_layer.gd` after `WorldSpriteDresser.dress_level()` so saved JSON overrides, deletions, and custom spawns apply automatically on load.
  - Added `tests/test_live_level_editor.tscn/.gd`; verified `IMPORT_EXIT=0`, `6/6` targeted suites (`test_live_level_editor`, `test_props_vfx_and_jump`, `test_step1`, `test_aaa_pass1`, `test_level_geometry_audit`, `test_dialogue_and_audio`) PASSED (`FAILED=0`), and `BOOT_EXIT=0`.
- **F9 Live Editor Polish: Viewport Fit, Bring-To-Front, Prop Preview & Object Behaviors (COMPLETE):**
  - Fixed edit panel overflow using compact button padding, `GROW_DIRECTION_BEGIN`, `clip_contents`, non-expanding `SpinBox`/`OptionButton`, and dynamic `_fit_panel_to_viewport()` on `size_changed` (clamped `248..296 px` wide, inside viewport height).
  - Added Depth & Layer Order controls (`BACK`, `Z-`, `Z+`, `FRONT`, `Priority` `-10..20`) setting `position.z`, `render_priority`, `sorting_offset`, and persisting `"priority"` in layout JSON.
  - Added `68x68` live `TextureRect` prop preview frame right beside the Prop Spawner dropdown updating immediately on selection.
  - Added reusable `systems/prop_behavior.gd` (`PropBehavior`: `static`, `bob_float`, `sway_hang`, `patrol_x`, `spin_y`, `flicker`, `hazard`, `breakable`, `solid` layer-1 body, `hidden_in_play`, `amp/speed/damage`), persisted in `"behavior"` JSON and active during gameplay.
  - Expanded `tests/test_live_level_editor.gd` verifying panel rect bounds, preview texture, `FRONT` `Z`/`render_priority`, `bob_float` + `solid`, `breakable` hit, and full JSON reload; verified `2/2` suites PASSED (`FAILED=0`) and `BOOT_EXIT=0`.
- **Level 1 Custom Layout Fix & Web HTML5 Portal Deployment (IN PROGRESS -> LIVE):**
  - Fixed `custom_layouts/s1_l01.json`: restored `WallRunZ2` to `Z = 0.0`, restored `SwingingCargoBeam` to `Y = 0.2`, restored `HiddenRoofLocker` flush on `SkylightLedge` (`64.0, 3.7, 0.0`), snapped `SupplyChestZ3` flush (`125.95, 0.35, 0.0`), and kept intentional deletes (`WallProp_28`, `WallProp_140`), cross-angled `TariqEscapeVan` (`-15°`), foreground bollards/lamps, and `CustomProp_3` workbench; `5/5` L1 suites PASSED (`L1_VERIFY_FAILED=0`).
  - Converted `65` large `.import` files (`>= 180 KB` in `backgrounds`, `intro`, `ui`, `title_menu`, `title_parallax`, `props`) to lossy WebP (`compress/mode=1, quality=0.72`), reducing Web export `index.pck` to `86.48 MB` (`< 100 MB` GitHub Pages limit) + `index.wasm` `37.68 MB` (`thread_support = false`, `s1_l01.json` + `dialogue_s1.json` + `jashu_sheet_meta.json` packed, `EXPORT_EXIT=0`).
  - Reorganized `jashuraj.github.io` into a two-game picker root (`Jashu Raj (The Game)` at `/the-game/` and `JASHU: Tomb of the Eclipse` at `/tomb-of-the-eclipse/`) while preserving root `index.png`, `about/`, `robots.txt`, SEO schemas, and `llms.txt`.
- **Shared JSON Level Save/Import Workflow & Client-Side Web Editor Hook (COMPLETE):**
  - Defined `data/levels/schema_v1.json` (JSON Schema Draft 2020-12: `meta`, `geometry`, `props`, `enemies`, `gates_and_switches`, `collectibles_and_story`).
  - Added `tools/generate_asset_catalog.py` -> `data/levels/asset_catalog.json` (`31` props, `12` enemies, `20` backdrops, `23` biome textures, `19` BGM tracks, `98` dialogue IDs).
  - Added `tools/export_levels_json.tscn/.gd` + `tools/export_level_json.py` exporting all 20 levels cleanly to `data/levels/s1_l01.json` .. `s1_l20.json` (`EXPORT_ALL_OK count=20`).
  - Added `tools/apply_level_json.py` validating finite numbers, catalog IDs, `<= 0.05 m` prop grounding, `<= 6.2 m` uncovered gaps, and KillZone-safe spawns, patching only `.tscn` metadata + Jashu spawn origin non-destructively (`VALIDATE_ALL_FAILED=0` across L1–L20).
  - Added `systems/level_json_applier.gd` (`LevelJsonApplier`, checks Web `localStorage` override `jashu_level_override_lXX` first) wired in `systems/backdrop_layer.gd`.
  - Gated Web `EDIT` pill behind `?dev=1`/`?edit=1` in `autoloads/LiveLevelEditor.gd` with strictly client-side `EXPORT` (Blob download + localStorage), `IMPORT` (`<input type="file">`), and `CLR` buttons (zero server write endpoints).
  - Verified full pipeline: `36/36` suites PASSED (`FAILED=0`, `LEAK=0`), `BOOT_EXIT=0`, `PIPELINE OK`.
- **AAA v1 Level Pack Local Integration (LOCAL ONLY — NOT PUSHED ONLINE):**
  - Replaced `data/levels/s1_l01.json` .. `s1_l20.json` and added `data/levels/boss_difficulty_tuning.json` from `raw_art/tomb_of_the_eclipse_levels_aaa_v1.zip` (all 20 passed strict `apply_level_json.py` validation with `errs=0`).
  - Archived old temporary `custom_layouts/s1_l01.json` to `raw_art/_old_test_s1_l01.json` so AAA v1 renders cleanly.
  - Upgraded `systems/level_json_applier.gd` to honor exact `sprite_half_h` scaling on spawned props and apply `boss_tuning` (`hp_mult`, `posture_mult`, `damage_mult`, `arena_bounds`) to Bosses 1–4.
  - Updated `tests/test_m3_step1.gd`, `tests/test_m4_step2.gd`, `tests/test_m4_l15.gd`, `tests/test_m4_l20.gd` to scale against `boss.max_hp`, and raised `tests/test_passability_l1_l20.gd` enemy cap to `12` for L20 finale reinforcements.
  - Verified locally: `26/26` + `10/10` = `36/36` suites PASSED (`FAILED=0`, `LEAK=0`), `BOOT_EXIT=0`. No online upload performed.
- **AAA Full JSON Sync & 3-Phase Hard Boss Tuning (LOCAL ONLY — NOT PUSHED ONLINE):**
  - Upgraded `systems/level_json_applier.gd`: syncs `meta` (`bgm_track`, `biome_texture`), removes stale `WallPropsLayer` nodes absent from JSON, spawns/updates `CustomProps`/`BiomeFloorProps`/`WallPropsLayer` with exact `sprite_half_h`/`rot_y_deg`/`priority`/`tint_hex`, creates missing `Interactables/Checkpoint*` nodes across L04–L20, re-wires `StoryBeatsDirector` (`apply_json_beats()` -> `DialogueManager.play_clip()`), and gates `wave_boss_p2` adds onto boss Phase 2 triggers.
  - Added `--all` and `metadata/bgm_track` + `metadata/biome_texture` sync in `tools/apply_level_json.py`.
  - Wired full `boss_difficulty_tuning.json` + `enemy.boss_tuning` 3-phase escalation across `boss_sand_warden.gd` (L05), `boss_gunship_rig.gd` (L10), and `boss_duelist.gd` (L15 Rashid & L20 Kareem): `hp_mult`, `posture_mult`, `damage_mult`, `attack_speed_mult`, `parry_window_scale`, `stagger_duration_s`, `finisher_damage_cap_pct` (`12–16%`), `enrage_combo_chain`, `unblockable_frequency`, `burst_round_count`, `missile_salvo_count`, `searchlight_sweep_mult`, `counter_parry_chance`, `pistol_feint_enabled`, `quickdraw_punish_enabled`, `heal_punish_dash`, and `GameManager.clear_level_run_state()` cleanup.
  - Fixed 4 unsafe AAA v1 checkpoints caught by 90-frame gravity settle audit: `L04` (`X=44.5`), `L11` (`X=12.0, Y=1.2`), `L19` (`X=101.5`, `Flanker_L19_1@120.0`), `L20` (`X=6.5`, `Scarab_L20_1@24.0`).
  - Updated `tests/test_m3_step1.gd` asserting hard-mode boss stats, `wave_boss_p2` gating/activation, and Phase 3 escalation.
  - Verified locally: `9/9` + `27/27` = `36/36` suites PASSED (`FAILED=0`, `LEAK=0`), `BOOT_EXIT=0`. No online upload performed.
- **Android APK Readiness:** `gl_compatibility` (desktop & mobile), `import_etc2_astc = true`, `run/main_scene = res://ui/title_screen.tscn`, `raw_art/.gdignore`, `Uploads/.gdignore`, `.env` ignored. APK export not run yet.
- **Next Step:** Playtest live from Title Screen, then run Android APK export when ready.

## Web Deployment Notes

- Existing game already lives on the user's GitHub Pages domain.
- Never overwrite the existing hosted game at the root.
- Build a game picker landing page titled `Jashu Raj (The Game)`.
- Place `Jashu Raj (Tomb of the Eclipse)` as option one.
- Route each option to its own subfolder build.
- Confirm exact domain spelling and repo path before pushing.
