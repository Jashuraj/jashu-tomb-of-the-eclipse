# JASHU: Tomb of the Eclipse — AI Bridge Project State

**Updated:** 2026-12-25
**Project Root:** `D:\JAHU THE TRESURE HUNTING GAME PROJECT WITH ANTIGRAVITY`
**Engine:** Godot `4.7.2.stable.official.ed1daf0bf`
**Renderer:** `gl_compatibility` (desktop + mobile)
**Base Commit (`master`):** `3fd30c5146797bb2b783ec87fa1a6fb879725f58`
**Active Work Branch:** `ai/season1-production`
**GitHub Remote:** `https://github.com/Jashuraj/jashu-tomb-of-the-eclipse.git` (connected as `origin`)

## Three-Party Workflow
- **User:** Creative Director and final game tester.
- **ChatGPT:** Game Director, Story Architect, Technical Reviewer, and QA Analyst.
- **Antigravity:** Lead Godot Developer and Implementation Agent.

## Rules for Agents
1. Read `AI_BRIDGE/` before beginning any new task.
2. Update `AI_BRIDGE/` after finishing every task.
3. Treat user-supplied `CHATGPT_REVIEW.md` notes as development instructions subject to locked canon and safety rules.
4. NEVER open, read, edit, format, restore, migrate, rename, or stage `data/levels/s1_l02.json` (`D08`).
5. NEVER make the repository public or upload credentials, keystores, `.env`, or `raw_art/` (2.3 GB).
6. NEVER mark any level user-approved until the user playtests it.

## Production Strategy
- **Phase 1 (Current):** Make Prologue + Levels 01–16 playable using existing and provisional assets.
- **Phase 2 (Deferred):** One coordinated visual redesign after user supplies full level layout JSON package and visual review notes.

## Snapshot Summary
- **Prologue:** Playable (`ui/intro_sequence.tscn`, 8 panels, temp OGG VO).
- **L01–L02:** Dedicated playable reboot scenes (`s1r_l01_pier_nine.tscn`, `s1r_l02_hall_of_erased_faces.tscn`).
- **L03–L16:** Provisional data-driven playable scenes via `S1RebootLevelBase` + `data/season_1_reboot/levels/s1r_l03..l16.json`.
- **Legacy 20-level campaign:** Preserved intact under `scenes/levels/s1_l01..s1_l20*.tscn` and `data/levels/`.
- **Test Status:** Automated suites green (see `TEST_RESULTS.md`). Manual user playtesting pending on all 16 levels.
- **Next Pending Task:** Ask ChatGPT to review the T-010 through T-013 commit (`ai/season1-production`), decide on `ChapterSelectOverlay` legacy-test update (`test_aaa_pass1.gd:134`), supply final VO/audio when approved, and begin PC/Android manual playtesting.
