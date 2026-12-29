# JASHU: Tomb of the Eclipse — AI Bridge Project State

**Updated:** 2026-12-29 (Iteration 10 complete; L11 steel deck, L12 concrete prison + stray pillars removed, L15 shrine opening, Sweeps I/J PASS, Web+Win PCKs `entries=2081` `D08=[]`; `user_approved: false`)
**Project Root:** `D:\JAHU THE TRESURE HUNTING GAME PROJECT WITH ANTIGRAVITY`
**Engine:** Godot `4.7.2.stable.official.ed1daf0bf`
**Renderer:** `gl_compatibility` (desktop + mobile)
**Base Commit (`master`):** `3fd30c5146797bb2b783ec87fa1a6fb879725f58`
**Active Work Branch:** `ai/season1-production` (synced from `2e04a47`, prior milestones `cd4602b` / `6877eb8` / `ca53cad`)
**GitHub Remote:** `https://github.com/Jashuraj/jashu-tomb-of-the-eclipse.git` (connected as `origin`)
**Public Release Site:** `https://jashuraj.github.io/` -> redirects to `/tomb-of-the-eclipse/` (older preview build; `PUBLIC_RELEASE_BLOCKED`, `user_approved: false`)
**Android APK Artifact Note:** Prior `exports/android/jashu-tomb-of-the-eclipse.apk` (`45.85 MB`) is stale; `release_out/` holds newer unsigned/debug-preview APKs (`120.85 MB` / `121.88 MB`). Physical Android QA & release keystore remain `BLOCKED`.
**ADB Note:** `adb.exe` exists off PATH at `%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe`; `adb devices` lists zero connected devices.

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
- **L03–L16 (`S1RebootLevelBase` + `data/season_1_reboot/levels/s1r_l03..l16.json`):** Upgraded to **Level 2 quality bar** under **T-043**: biome-aware braced ledges/chains/retaining piers/recessed pit shafts, grounded rail-sill gates, hidden turret cubes, 10 new carved stone/bronze puzzle medallions, **16 carved real wall-run pits**, normalized `L08` backdrop zones, and bespoke `L05–L15` multi-segment `W2`/`W3` routes (`T-032` source/geometry complete; `L07` stays calm hub, `L16` compact 3-stage finale).
- **Shared UI (`EgyptianTempleUI`):** Difficulty Select, Level Complete (L01–L16), 2x2 Upgrade Bench, **Pause Menu, Settings Menu, Chapter Select, Death/Game Over (crimson temple variant), Glyph Puzzle Overlay (carved medallions), Dialogue card/CTA, HUD LivesBadge, and in-level StatusPill/InteractBtn**.
- **Score Mapping (`T-016`):** Reconciled in `AI_BRIDGE/SCORE_DECISION_TABLE.md` (`T-034` decommissioned pack remains absent). Live PC/Android listening audition remains open.
- **Legacy 20-level campaign:** Preserved intact under `scenes/levels/s1_l01..s1_l20*.tscn` and `data/levels/`.
- **Test Status:** **Sweeps E & F: `11/11` suites PASS (`EXIT=0`, 2,032+ checks each)** + **28/28 total D08-safe suites PASS** (`6` legacy D08-coupled suites `SKIPPED_D08_RISK`) + **67 live `gl_compatibility` frames** (`AI_BRIDGE/VISUAL_REVIEW/aaa_matrix/`) including real `1170x540` 19.5:9 mobile HUD captures + **180-frame GPU soak** (`L01 42.5 / L06 48.0 / L10 51.5 / L16 50.2 FPS`, `peak static 109.2 MB`).
- **Next Pending Gates:** Creator visual review, `D06` vs `T-012` L10 turret ruling, migration decision for 6 legacy D08-coupled tests, physical Android device/AVD + keystore, `T-008` final VO cast + 3 missing VO entries, PC/Android speaker audition, legal/Cloudflare release fields (`user_approved: false`, `PUBLIC_RELEASE_BLOCKED`).
