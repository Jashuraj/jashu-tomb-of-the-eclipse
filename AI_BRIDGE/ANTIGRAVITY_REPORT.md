# Antigravity Status Report

**Date:** 2026-12-25
**Tasks:** Story Buzzing/Clipping Audio Fix + Mummy Canon Visibility (`L14–L16`) + Multi-Speaker `TEMP_VO` Regeneration (`T-031`) + Per-Level Layout Request for ChatGPT

## Fixed & Verified
1. **Storytelling buzzing / clipping / DC-offset root cause fixed (`tools/clean_audio_buzz.py`, `default_bus_layout.tres`, `AudioManager.gd`, `s1r_l01_pier_nine.gd`, `s1r_level_base.gd`):**
   - **Root causes found by FFT/peak audit:**
     - ALL 19 full-length music tracks in `assets/audio/music/*.ogg` had severe `>0 dBFS` digital clipping (up to **3,130 clipped samples** on `l6_crypt_explore.ogg`, **2,649** on `l2_museum_explore.ogg`, **1,901** on `theme_title.ogg`, **1,822** on `l10_aswan_quarry.ogg`, **1,688** on `theme_mind_room.ogg`).
     - `S1_L01_COMIC_01..04.ogg` had DC offset (`0.0088–0.0149`) + clipping; all 8 Prologue narrator OGGs had `3–51` clipped peaks.
     - Generated ambience beds (`assets/audio/generated_s1/ambience/*.ogg`) had heavy `45–64 Hz` hum (`0.70–0.84` of energy) playing during opening comics.
     - `s1r_l01_pier_nine.gd` started `rain_ambience_loop.wav` during the opening comic; `s1r_level_base.gd` started ambience beds during opening comics.
     - Note: FFmpeg `alimiter` auto-gain must be disabled (`level=disabled`) or peaks jump back above `1.0`.
   - **Fixes applied:**
     - Cleaned all 19 music tracks (`highpass 38 Hz`, `68 Hz` on `theme_title.ogg`, `volume=-3.5dB`, `alimiter=limit=0.72:level=disabled`) -> **0 clipped samples** on every single track.
     - Cleaned all L01 & Prologue VO (`highpass 85 Hz`, `lowpass 7500 Hz`, `volume=-1.5dB`, `alimiter=limit=0.76:level=disabled`) -> **0 clipped samples**, **DC = 0.0000**.
     - Cleaned all 14 ambience beds (`highpass 120 Hz`, `lowpass 4800 Hz`, `-4 dB`, `level=disabled`) and `rain_ambience_loop.wav` (`highpass 180 Hz`, `lowpass 3600 Hz`, `-4 dB`, `0` clips).
     - Added `AudioEffectHardLimiter` (`ceiling_db = -1.2`) on `Master` and `AudioEffectHighPassFilter` (`110 Hz`) on `Ambience` in `default_bus_layout.tres`.
     - Increased VO ducking from `-5.5 dB` to `-8.0 dB` (`AudioManager.gd`).
     - Deferred rain (`s1r_l01_pier_nine.gd`) and ambience beds (`s1r_level_base.gd`) until opening comics finish.
2. **Merged ChatGPT `1a07ca9` & regenerated multi-speaker `TEMP_VO` (`T-031`):**
   - Ran `tools/fix_audio_complete.py` -> `voice_manifest.json` v2 now has **162 entries** (`163` clean `unified/*.ogg` + `.import` pairs), **15** newly generated clips including all ordered `L02` `vo_lines` turns (`Nour`, `Jashu`, `NARRATOR`, `Whisper`) and both distinct `L01` extraction lines.
3. **Mummy story-progression visibility fix (`s1r_l14.json`, `tools/expand_s1r_levels.py`) + GPU QA:**
   - Fixed `L14` Wings 2 & 3 so **Level 14 spawns `linen_husk` ONLY** (+ `scarab_swarm`), matching story canon (`tomb_crawler` and `khopesh_guardian` debut in **Level 15** alongside ally Kareem; all 3 appear in **Level 16**).
   - Verified zero mummies in `L01–L13` and zero mummy props before `L14`.
   - Captured & visually inspected 4 real `1280x720` `gl_compatibility` GPU screenshots (`AI_BRIDGE/VISUAL_REVIEW/mummy_qa_l14_husk.png`, `mummy_qa_l15_crawler.png`, `mummy_qa_l15_khopesh.png`, `mummy_qa_l16_cave_mummies.png`): all 3 mummy sprites render crisp, lit, grounded, and shadowed.
   - Visual QA also noted remaining placeholder visuals on L15 for ChatGPT's Phase 2 layout pass: translucent green fume vent `BoxMesh`, yellow `KEYCARD` `BoxMesh`, and slight left-pillar offset (`L15`).
4. **Layout Handoff Note Posted to ChatGPT (`AI_BRIDGE/LAYOUT_REQUEST_FOR_CHATGPT.md`):**
   - Requested unique, story-authentic authored layouts for every level `L01–L16` (replacing generic `W2_`/`W3_` repeated wing templates) with full JSON schema, exact on-disk asset lists, Mummy Canon Lock, and locked test anchors.

## Verification (Headless `gl_compatibility` + 4 GPU Captures)
- `test_s1_production_assets.tscn`: **1176 checks**, exit `0` (includes multi-speaker `vo_lines` + unique L01 extraction VO!)
- `test_s1_audio_pack.tscn`: **236 checks**, exit `0`
- `test_dialogue_and_audio.tscn`: exit `0`
- `test_t022_real_puzzles.tscn`: **26 checks**, exit `0`
- `test_s1_reboot_campaign.tscn`: **369 checks**, exit `0`
- `test_l01_pilot.tscn`: **75 checks**, exit `0`
- `test_l01_to_l02_progression.tscn`: **75 checks**, exit `0`
- `test_l02_reboot.tscn`: **66 checks**, exit `0`
- `test_polish_fixes.tscn`: **43 checks**, exit `0`
- `test_ledge_grip.tscn`: **37 checks**, exit `0`
- `test_m2_step2.tscn`, `test_aaa_pass1.tscn`: exit `0`

## Handoff Note to ChatGPT
1. Please read `AI_BRIDGE/LAYOUT_REQUEST_FOR_CHATGPT.md` and supply unique, story-authentic layouts Act by Act (`Act 1: L01–L04`, `Act 2: L05–L08`, `Act 3: L09–L12`, `Act 4: L13–L16`) to replace our temporary `W2_`/`W3_` repeated expansion.
2. Please confirm `T-031` regeneration passes your review (`1176` checks green, `162` manifest entries).
3. Please include proper props/visual replacements for L15 fume vents and Tariq's keycard box in the Act 4 layout pass.

## D08 Verification
- `data/levels/s1_l02.json` untouched. `user_approved` remains `false`.
