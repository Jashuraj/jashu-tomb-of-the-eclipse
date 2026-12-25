# 11 — Asset Requirements & Honest Gap Inventory

## 1. ALREADY AVAILABLE — Reuse Immediately (0 Cost)
- **Player Atlas:** `assets/sprites/player/jashu_sheet.png` (`2048x2048`, 64-cell 8x8) + `jashu_sheet_meta.json`.
- **Character Identity Refs (All 7 Found on Disk — Do NOT Re-Upload):**
  - `raw_art/JASHU EXACT.png` (`1152x1536`) & `raw_art/Asset 04 — Jashu, the explorer.png` (`1817x2272`)
  - `raw_art/batch_3_refs/tariq_ref_right.png` (`2048x2048`)
  - `raw_art/batch_3_refs/khaled_ref_right.png` (`2048x2048`)
  - `raw_art/batch_5_refs/nour_ref_right.png` (`2048x2048`)
  - `raw_art/batch_6_refs/kareem_ref_right.png` (`2048x2048`)
  - `raw_art/rashid_ref_right.png` (`2048x2048`)
  - `raw_art/sand_warden_ref_right.png` (`2048x2048`)
- **Existing UI Portraits (`assets/sprites/ui/`):** `jashu_portrait_normal` (256x256), `jashu_portrait_low` (256x256), `nour_portrait`, `tariq_portrait`, `khaled_portrait`, `kareem_portrait` (128x128), `knife_flanker_portrait`.
- **Enemy & Boss Sprite Sheets (11 regular + 4 bosses):** ALL present in `assets/sprites/enemies/`.
- **NPC Sprite Sheets:** `tariq_khaled_sheet.png`, `nour_sheet.png`.
- **Background Panoramas:** ALL `20` painted `1920x1080` backdrops in `assets/textures/backgrounds/`.
- **Props & VFX:** `36` prop PNGs in `assets/sprites/props/`, including all 5 PoP traps + `prop_oath_stone`, `prop_escape_van`, `prop_exit_zodiac_boat`, `prop_tomb_arch_exit`, `prop_metro_train`, plus VFX sprites in `assets/sprites/vfx/`.
- **Biome Textures:** `10` region folders under `assets/textures/`.
- **Old Intro Slides (Optional Reference):** `assets/sprites/intro/slide_01..04.png` (keep untouched as legacy refs; do not confuse with final comic panels).
- **Music:** `19` looping OGG tracks in `assets/audio/music/`.
- **SFX:** `27` WAV + `32` OGG in `assets/audio/sfx/`.
- **Main Menu & UI:** 6-layer Eclipse Parallax Menu, sculpted icons, `eclipse_aaa_theme.tres`, Egyptian/Noir/Minimal HUD assets.

## 2. MISSING — Must Create Later (Zero Paid Credits Spent Now)
- **Comic Panel Art (`assets/comics/season_1/`):**
  - **Prologue:** `8/8` WebP panels **ALREADY EXIST** (`panel_01..08.webp`, WM cleaned) + `data/season_1_reboot/prologue_sequence.json` + 8 temp VO OGGs (`D10`).
  - **Level 01:** `0` comic panels yet (opening `3–5` panels + ending `2–4` panels required by Blueprint v2.0).
  - **Levels 02–16:** `0` comic panels yet (`3–5` opening + selective `1–3` mid + `2–4` ending per level; build strictly level by level after L01 approval!).
- **Missing Portraits:**
  - `assets/sprites/ui/rashid_portrait.png` (`128x128`, crop from existing `raw_art/rashid_ref_right.png` — **FREE, 0 credits!**)
  - `assets/sprites/ui/sand_warden_portrait.png` (`128x128`, crop from existing `raw_art/sand_warden_ref_right.png` — **FREE, 0 credits!**)
- **Missing Blueprint v2.0 Reusable Props (`assets/sprites/props/`):**
  - `prop_keeper_flame_statue.png` (twin hand-held fire bowls, unlit base + lit bowl/glow overlay; temporary fallback can combine `prop_museum_statue` + twin `prop_brazier` bowls)
  - `prop_signal_relay.png` (modern checkpoint visual for metro/dock/quarry/winch; fallback `prop_cell_switch` + `prop_checkpoint_lamp`)
  - `prop_climb_chain.png` (tileable marked climbable chain & iron anchor)
  - `prop_lever.png` (physical pull lever idle/pulled frames)
  - `prop_coin.png` (`128x128` Expedition Coin pickup icon/sprite)
  - `prop_crusher_gate.png` (falling stone can reuse `prop_boulder.png`)
  - `prop_mirror_plate.png` (L08 reflector/mirror puzzle prop)
- **Reboot Master Dialogue JSON:** `data/season_1_reboot/dialogue_master_s1.json` (not built yet; `level_01_pilot_dialogue.json` exists for L01 pilot only).
- **Comic Data JSONs:** `data/season_1_reboot/comics/*.json` (only `prologue_sequence.json` exists today).
- **Final Human Voice Acting:** `assets/audio/voice/s1/prologue/` (8 temp OGG) and `l01/` (13 temp OGG); `l02..l16/` not started (`D10`: all current TTS = dev placeholders only).
- **Completed Free SFX:** `crate_knock_three.wav` and `crate_knock_single.wav` **EXIST** in `assets/audio/sfx/`.
- **Remaining Free Synth SFX:** `comic_page_turn.wav`, `comic_panel_hit.wav`, `statue_ignite.wav`, `coin_pickup.wav`, `lever_pull.wav`, `chain_grab.wav`.
- **Crate 09 Hero Prop:** `assets/sprites/props/prop_crate_09.png` (`512x512`, `109 KB`) **EXISTS** and is wired into Reboot L01.

## 3. MUST VERIFY
- **Exact Web Pack Budget:** `index.pck` is currently `96.17 MB`. Plan WebP compression of comic panels (`~8–14 MB` total) AND check compressing `slide_01..04.png` / `title_bg.png` once replaced so Web deploy stays `< 95 MB` (GitHub limit `100 MiB`).
- **Pre-existing `data/levels/s1_l02.json`:** Check diff against HEAD (`214+/214-`) with user before Phase 6 touches Level 02.
- **Root Duplicate `jashu_sheet.png`:** Verify it can remain ignored or removed after user confirmation.
