# JASHU: Tomb of the Eclipse — AI Bridge Project State

**Updated:** 2026-12-30 (Reference-led visual/traversal pass complete post-`323e0c9`: L10 relay beam removed, 52 floating rear props grounded with contact shadows, L01-L04 wall-runs gated to L05 + collapsing panels, 10 generic switches replaced, Jashu scale normalized, 37/37 D08-safe suites PASS, `PROP_SPATIAL_AUDIT` clean, art prompts delivered, `user_approved: false`, `PUBLIC_RELEASE_BLOCKED`)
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
- **Test Status:** **Two consecutive 36-suite D08-safe sweeps PASS (`36/36` each, `EXIT=0`)** incl. all 6 migrated legacy suites (`cbdb931`), `test_l10_pylon_d06` (`36/36`, `f34e965`), `test_vo_manifest_exact` (`190/190`, `0f927a3`), **70 real `gl_compatibility` frames** (`AI_BRIDGE/VISUAL_REVIEW/aaa_matrix/`) incl. `l10_pylon_powered/offline` & desktop-simulated `1170x540` touch frames, and **180-frame GPU soak** (`L01 45.1 / L06 46.6 / L10 46.6 / L16 46.7 FPS`, `p95 23.17–24.23 ms`, `peak static 107.8 MB`).
- **Next Pending Gates:** Creator human playtest & visual sign-off, physical Android device/AVD + release keystore, dedicated-GPU test, `T-008` / `D10` phone-mic test + final voice cast, PC/Android speaker audition, final comic art, legal URLs, Cloudflare D1 deployment, `release_out/` manifest refresh (`user_approved: false`, `PUBLIC_RELEASE_BLOCKED`). See `AI_BRIDGE/FINAL_GATE_REPORT.md`.
