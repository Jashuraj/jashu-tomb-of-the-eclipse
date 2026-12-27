# JASHU: Tomb of the Eclipse — AI Bridge Project State

**Updated:** 2026-12-27
**Project Root:** `D:\JAHU THE TRESURE HUNTING GAME PROJECT WITH ANTIGRAVITY`
**Engine:** Godot `4.7.2.stable.official.ed1daf0bf`
**Renderer:** `gl_compatibility` (desktop + mobile)
**Base Commit (`master`):** `3fd30c5146797bb2b783ec87fa1a6fb879725f58`
**Active Work Branch:** `ai/season1-production`
**GitHub Remote:** `https://github.com/Jashuraj/jashu-tomb-of-the-eclipse.git` (connected as `origin`)
**Public Release Site:** `https://jashuraj.github.io/tomb-of-the-eclipse/` (last published from `cca23eb`; rebuild pending after L01–L16 pass)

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
- **Phase 1 (Complete):** Prologue + Levels 01–16 playable end-to-end with `< 45 MB` Android APK (`43.73 MB`), EXE, Web, and editable touch HUD editor.
- **Phase 2 (Active Quality Bar — Level 2 Reference Standard):** User reviewed live Web build (`?edit=1`), completed L01 + L02 visual/prop/gameplay overhauls plus unified Egyptian Temple UI, and requested **Levels 01–16** be brought up to **Level 2's visual & UI/UX quality bar**.

## Snapshot Summary
- **Prologue:** Playable (`ui/intro_sequence.tscn`, 8 panels, unified `en-US-ChristopherNeural` narrator VO).
- **L01 (`s1r_l01_pier_nine.tscn`):** 8 live-review fixes complete (steel ledges, smaller swinging chains, removed black silhouette floaters, removed first gate, raised crane loads, twin-LED modern relay, scaffolding sniper towers, damp concrete + transition plates).
- **L02 (`s1r_l02_hall_of_erased_faces.tscn`):** 8 live-review fixes complete — **NEW VISUAL & UI/UX REFERENCE** (full unobstructed Cairo Museum vista, pallet-grounded Crate 09, brass-and-iron archive lift, rolling wooden maintenance crate, real 9 m wall-run pit + recessed stone shaft, 4 carved stone/bronze puzzle dials, fixed crumbling slabs, framed grounded gates, braced brass/iron chain gantries, priority lever guard).
- **L03–L16 (`S1RebootLevelBase` + `data/season_1_reboot/levels/s1r_l03..l16.json`):** Playable; sniper scaffolding perch & Level Complete Egyptian stele upgraded globally; full Level 2–grade environment/prop/pit/UX sweep queued under **T-043**.
- **Shared UI:** `ui/components/egyptian_temple_ui.gd` + upgraded Difficulty Select (`CHOOSE YOUR TRIAL`), Level Complete cards (L01–L16), and 2x2 Egyptian Relic Upgrade Bench.
- **Legacy 20-level campaign:** Preserved intact under `scenes/levels/s1_l01..s1_l20*.tscn` and `data/levels/`.
- **Test Status:** All affected suites green (`test_l02_reboot` 68, `test_l01_to_l02_progression` 75, `test_l01_pilot` 74, `test_ledge_grip` 37, `test_polish_fixes` 43, `test_shared_v2_systems` 43, `test_batch2_difficulty` 49, `test_s1_production_assets` 1131 — all `EXIT=0`).
- **Next Pending Task:** **T-043** — ChatGPT review of latest push + plan/audit bringing **all remaining levels (01–16)** to the **Level 2 visual, prop, framing, pit, and UI/UX standard** (`user_approved: false`).
