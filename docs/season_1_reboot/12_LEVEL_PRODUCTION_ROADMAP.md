# 12 — Level Production Roadmap (Phases 0–7 Gated Workflow)

## Strict Safety Strategy Before Any Code Change
- Keep `master` at `3fd30c5` untouched during Phases 0–4 documentation & design.
- Before Phase 5 (Comic Player coding), create a dedicated branch: `git checkout -b feat/s1-reboot-16` (or isolated git worktree).
- Never delete `scenes/levels/s1_l01..s1_l20` until the replacement 16-level campaign passes full playthrough and tests.
- Never overwrite original assets in `raw_art/`.
- Never spend paid AI credits without explicit user approval.

## Milestones & Approval Gates

### PHASE 0 — Project Audit *(APPROVED — 2026-12-24)*
- Audited git state (`3fd30c5`), `data/levels/s1_l02.json` (preserved untouched per `D08`), `project.godot`, `export_presets.cfg`, `jashu_15k.glb` (0 bones/0 anims), 38 tests, 20 old levels, 19 BGM, 59 SFX, 98 placeholder VO, 7 character refs, 36 props. See `PHASE_0_BASELINE_AUDIT.md`.

### PHASE 1 — Lock The Story *(APPROVED — 2026-12-24)*
- Full `docs/season_1_reboot/` package locked with decisions `D01`–`D10` recorded in `APPROVAL_LOG.md` and `01_MASTER_STORY_BIBLE.md`.

### CURRENT STAGE — Written Graphic-Novel Story *(ACTIVE NOW — 2026-12-25)*
- **User:** Final creative director and decision-maker.
- **ChatGPT:** Lead story writer, narrative designer, continuity reviewer, and creative partner.
- **Antigravity / Helium:** Documentation maintainer, canon tracker, and technical implementation agent.
- **Active Creative Task:** **Level 03 — The Night Viaduct (Novel Draft 1)** per `JASHU_TOMB_OF_THE_ECLIPSE_WRITING_MASTER (2).md`. Prologue and L01 novels are accepted; **Level 02 — Hall of Erased Faces** novel (Draft 2), gameplay design, and production screenplay (`comic_scripts/level_02.md`, Draft 1) are **APPROVED**.
- **Level 02 Gate Status:** Novel, Gameplay Design, Screenplay = `APPROVED`; Comic artwork = `NOT STARTED` (reuses `bg_l2_cairo_museum.png`); Voice production = `NOT STARTED`; Godot implementation = `IMPLEMENTED — AWAITING USER PLAYTEST` (user explicitly authorized start without waiting for L01 playtest approval).
- **Hard stop:** Do NOT modify `data/levels/s1_l02.json` (`D08`), do NOT mark L01 or L02 approved without user playtesting, and do NOT spend paid credits.

### PHASE 2 — Build The Comic Foundation *(HOLD UNTIL WRITTEN NOVEL APPROVED)*
- Approve Prologue storyboard (`comic_scripts/prologue.md`) and Level 01 comic script (`comic_scripts/level_01.md`).
- Generate **only** free local assets first (`rashid_portrait.png`, `sand_warden_portrait.png`, comic SFX).
- Create/approve Prologue + Level 01 panel style (character consistency test before scaling!).
- **GATE:** Stop. User approves the comic look & feel.

### PHASE 3 — Produce Comic Pages Level By Level
Exact order — one level approved before starting the next:
`Prologue -> L01 -> L02 -> L03 -> L04 -> L05 -> L06 -> L07 -> L08 -> L09 -> L10 -> L11 -> L12 -> L13 -> L14 -> L15 -> L16`
- Per level: Story lock -> Comic screenplay -> Text-free prompts -> Art -> Consistency review -> WebP export -> Captions/bubbles/VO IDs -> Closing `?` panel -> Continuity check.

### PHASE 4 — Voice Acting
- Build unified `data/season_1_reboot/dialogue_master_s1.json`.
- Record/prepare separate `S1_LXX_SPEAKER_###.wav` files (Narrator + cast).
- Track `script_only` vs `tts_placeholder` vs `final_recorded` honestly.

### PHASE 5 — Build Reusable Godot Comic Player
- Branch `feat/s1-reboot-16`.
- Build ONE reusable `ui/comic_player/comic_player.tscn/.gd` reading JSON specs.
- Support: pages, transitions, bubbles, captions, VO sync, music ducking, subtitles, auto-play, pause, skip, replay without reset, Story Recap, PC & Android SafeArea, `gl_compatibility`.
- Automated Godot headless test suite verifying skip, replay, pause, missing-file guards, zero leaks.

### PHASE 6 — Level-By-Level Gameplay Implementation (Blueprint v2.0 Gated Order)
- **Strict Gate:** Do NOT mass-build Levels 02–16. **Level 01 remains the quality gate.**
- Step 1: Finish & review revised **Level 01** pilot (`s1r_l01_pier_nine`), adding Blueprint v2.0 pilot foundations once approved:
  - Opening 3–5 panel graphic-novel sequence via generalized `ComicSequencePlayer`.
  - Persistent `CoinPickup` + `SaveManager` v2 pickup-ID foundation.
  - One representative `UnstableFloorSegment` (upgraded from `crumbling_slab.gd`, no auto-reform until reset).
  - Reusable `CheckpointManager` with modern port safety relay visual in L01.
- Step 2: Build the remaining reusable shared systems **once** in a minimal pilot slice:
  - `ChainTraversal`, `LeverMechanism`, `PuzzleComponentKit`, `TrapSequenceController` (reusing spikes, blades, boulders), `UpgradeBenchUI`, and `KeeperFlameStatue` twin-bowl checkpoint visual (ancient skin from L02 onward).
- Step 3: **Level 02** (`s1r_l02_hall_of_erased_faces`) implemented under explicit user authorization (`63/63` automated checks passing, live GPU screenshots captured); awaiting manual user playtest review alongside **Level 01**. *(L02 custom comic panels & voice production remain NOT STARTED.)*
- Step 4: Test, verify, and obtain approval for each level strictly one at a time through **Level 16**.
- Preserve `data/levels/s1_l02.json` untouched (`D08`) and revisit `BLUEPRINT_V2_ARCHITECTURE_AND_REUSE_REPORT.md` whenever playtesting exposes balance, fairness, or clarity issues.

### PHASE 7 — Full Season 1 Testing & Release
- Story continuity audit (L01 -> L16 question-answer chain).
- Easy-English reading pass.
- VO & subtitle sync check.
- Comic panel & character consistency check.
- All headless Godot test suites (`FAILED=0`, `LEAK=0`, `BOOT_EXIT=0`).
- Save/load, Recap, Replay, Skip verification.
- Real Android APK test + Web pack budget check (`< 95 MB` before pushing to `jashuraj.github.io`).
