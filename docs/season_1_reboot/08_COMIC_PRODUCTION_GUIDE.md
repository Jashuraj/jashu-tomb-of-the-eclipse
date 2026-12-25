# 08 — Comic Production Guide & Reusable Godot Player Spec

## Panel Production Workflow (One Level At A Time)
1. Approve level story & dialogue script (`comic_scripts/level_XX.md`).
2. Write clean text-free image prompts referencing locked character files.
3. Generate or paint individual panel images into `raw_art/comics/s1_lXX/` (zero AI credits spent without approval!).
4. Inspect every panel for face, outfit, hand, and lighting consistency. Remove any watermark cleanly.
5. Export clean lossy WebP (`quality=0.72`) sized to match its layout slot:
   - Wide/Splash panels: `1280x720` (~70–130 KB WebP)
   - Medium/Tall panels: `720x720` or `640x900` (~40–80 KB WebP)
   - Small close-up panels: `512x512` (~25–50 KB WebP)
6. Wire panel filenames, captions, bubbles, VO IDs, and SFX into the level's comic JSON entry.
7. Test in Godot Comic Player on PC (`1280x720`) and Android touch aspect ratios.

## Web Size Budget (CRITICAL — Current `index.pck` = 96.17 MB)
- GitHub Pages hard limit: **100 MiB (104,857,600 bytes)**; warning at 50 MB.
- Estimated 16 levels + Prologue (~140 panels):
  - As raw PNGs: **~200–400 MB (WILL BREAK WEB PUSH!)**
  - As WebP `0.68–0.72` slot-sized: **~8–14 MB total!**
- Before adding comics to Web export, we must ALSO compress oversized existing lossless assets (`slide_01..04.png` if retired, duplicate/unused textures) so total `index.pck` stays comfortably below **95 MB** (ideally **< 80 MB**).

## Reusable Godot Comic Player Architecture (Blueprint v2.0 — Generalize `ui/intro_sequence.gd`)
**One single scene & script** (`res://ui/comic_player/comic_player.tscn` + `comic_player.gd`) — NEVER 16 separate comic scenes!

### Mandatory Blueprint v2.0 Level Sequence Rules
- **Every level (L01–L16)** opens with a concise **3–5 panel opening comic** (target `15–35 s`) setting location, purpose, immediate danger, and objective, then immediately hands control to the player.
- **Mid-level comic beats:** `1–3 panels` ONLY at major discoveries, turns, or reveals (use in-engine cinematics when stronger).
- **Ending comic beats:** `2–4 panels` for boss aftermath, reveals, and the approved closing `?` question.
- **Prologue compatibility:** The existing 8 Prologue panels (`assets/comics/season_1/prologue/panel_01..08.webp` + `data/season_1_reboot/prologue_sequence.json`) must load cleanly through the same `ComicSequencePlayer`.
- **Zero baked text:** Never bake captions, speech bubbles, or subtitles into generated panel artwork. All text, speaker labels, SFX captions, timing, and transitions live in UI + JSON.
- **Existing prototype to generalize:** `ui/intro_sequence.tscn/.gd` already supports VO playback, Ken Burns motion, `subtitle_size`, `crate_knock_three` timed SFX, Back/Pause/Next/Skip; generalize it instead of writing a second unrelated viewer.

### Data Input (`res://data/season_1_reboot/comics/s1_lXX_comic.json`)
- `level`, `sequence_type` (`"prologue"`, `"opening"`, `"mid"`, `"ending"`), `pages[]`
- Each page: `layout_template` (`"A_4panel"`, `"B_3panel"`, `"C_splash"`), `music`, `panels[]`
- Each panel: `image`, `slot`, `sfx`, `transition` (`"fade"`, `"slide_left"`, `"hard_cut"`, `"shake"`), `beats[]` (caption/bubble/speaker/line_id/auto_advance_sec)

### Required Player UX Features
- **Page-by-page & panel-by-panel reveal** (smooth `0.35 s` fade + gentle `1.04x` scale focus on active panel, zero harsh loading screens between panels).
- **Controls:** Tap anywhere / `NEXT` / `Space` / `Enter` to advance beat or page. `BACK` to re-read previous page.
- **Auto-Play Toggle:** Advances automatically `0.8 s` after each VO clip ends (or `3.5 s` without VO).
- **Skip Button:** Jumps cleanly straight into gameplay (or next menu) with zero broken mission flags or missing unlocks.
- **Pause Button (`Esc` / icon):** Freezes VO, music duck, and auto-timer cleanly.
- **Subtitles Toggle:** Mirrors spoken text in high-contrast bottom safe-area strip.
- **Audio Sliders (linked to Settings):** Master, Voice (VO), Music, SFX, UI.
- **Story Recap ("Previously on Jashu"):** Accessible from Pause, Chapter Select, and Title Menu. Shows completed chapters' short summary + closing question.
- **Replay Story:** Replays Prologue or any unlocked chapter's Opening/Ending Comic **without resetting** player HP, gold, shards, or level progress!
- **Safe Transition Out:** Calls `TransitionManager` `0.30 s` eclipse fade into gameplay with zero snap.

## Renderer & Compatibility Constraints
- Strictly `gl_compatibility` (zero `hint_screen_texture`, zero `VideoStreamPlayer`, zero heavy shaders).
- Non-interactive containers/labels use `MOUSE_FILTER_IGNORE`.
- Preload next page's textures in background during current page to avoid frame hiccups on mobile/Web.
