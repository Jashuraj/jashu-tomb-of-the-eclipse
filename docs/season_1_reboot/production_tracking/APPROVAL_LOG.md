# Season 1 Reboot — Approval Log

| ID | Milestone / Decision | Status | Date | Notes |
| --- | --- | --- | --- | --- |
| M0 | Phase 0 Project Audit (`PHASE_0_BASELINE_AUDIT.md`) | APPROVED | 2026-12-24 | Verified HEAD `3fd30c5`, 52 dialogue mismatches, 84 MB audio, 0 banned shaders, 0 bones GLB |
| M1 | Phase 1 Story Bible, 16-Level Map & Rules | APPROVED | 2026-12-25 | Officially confirmed locked with `D01`–`D10`, 16-level structure, comic-first direction |
| M2 | Prologue & Level 01 Draft Storyboards | DRAFT ONLY | 2026-12-24 | Draft references only; NOT approved canon |
| M3 | Creative Leadership Split & Active Task | LOCKED | 2026-12-25 | User: Final Director | ChatGPT: Lead Writer & Reviewer | Antigravity: Docs, Canon & Tech |
| C00 | Prologue — The Fall of Nesu-Nakht | WAITING FOR MATERIAL | 2026-12-25 | Current active creative task; awaiting user-approved prose |
| D01 | Crate 09 sealed status after L01 | APPROVED | 2026-12-24 | Keep sealed in Cairo Museum all season; nobody opens it; contents hidden |
| D02 | Crate 09 knocking motif | APPROVED | 2026-12-24 | L01 inside box -> L02 1 isolated knock during scan -> L03–L15 silent -> L16 Oath Stone echoes exact 3-knock rhythm (unexplained) |
| D03 | Four Heart Scarab Shards ancient origin | APPROVED | 2026-12-24 | Created under Nesu-Nakht with loyal keepers; broken & hidden into 4 pieces by royal court; preserves true history |
| D04 | Captain Rashid's fate in L12 | APPROVED | 2026-12-24 | Survives boss fight; disarmed; captured by freed quarry workers; warns about Tariq before taken away (do NOT kill) |
| D05 | Kareem's false-memory timing | APPROVED | 2026-12-24 | Full reveal in L11; subtle L02 clue that Stone Recall can show changed/incomplete memories (do NOT reveal Kareem in L02) |
| D06 | Old L13 turret reuse | APPROVED | 2026-12-24 | Reuse selected turret mechanics/assets in L09 only; L10 keeps Gunship boss; do NOT copy entire old L13 |
| D07 | Level 16 single final `?` wording | APPROVED | 2026-12-24 | Exact: `"Can Nour and Kareem save Jashu before the mountain closes?"` (Second Crown stays unresolved) |
| D08 | Existing `data/levels/s1_l02.json` | APPROVED | 2026-12-24 | Preserve untouched as-is; compare semantically with HEAD only during future migration |
| D09 | Level 10 Gunship rig sponsor | APPROVED | 2026-12-24 | Dr. Tariq secretly funded L10 gunship; subtle quarry clues; Rashid confirms in L12 |
| D10 | Final voice production method | APPROVED | 2026-12-24 | Existing TTS = dev placeholders only; phone-mic test 1 Narrator + 1 Jashu line -> review -> full cast; 0 paid credits without approval |
| M4 | Gameplay Blueprint v2.0 Audit & Reuse Report | RECORDED — AWAITING APPROVAL | 2026-12-25 | Recorded in `BLUEPRINT_V2_ARCHITECTURE_AND_REUSE_REPORT.md`; L02–L16 builds remain held behind L01 quality gate |
| L02-N | Level 02 Novel — Hall of Erased Faces (Draft 2) | APPROVED | 2026-12-25 | Approved in `JASHU_TOMB_OF_THE_ECLIPSE_WRITING_MASTER (2).md`; exact ending `?`: `"Who wanted this king to be forgotten?"` |
| L02-G | Level 02 Gameplay Design — Hall of Erased Faces | APPROVED | 2026-12-25 | Approved design doc (Part B of Writing Master); Crate 09 exterior scan only, 1 isolated knock (`D02`), Nour agency, incomplete Stone Recall (`D05`), zero mummies |
| L02-S | Level 02 Production Screenplay (Draft 1) | APPROVED | 2026-12-25 | Canonical copy saved at `docs/season_1_reboot/comic_scripts/level_02.md`; 10 sequences; no competing screenplay files |
| L02-A | Level 02 Comic Artwork | NOT STARTED | 2026-12-25 | Do not generate artwork yet; held behind production gate |
| L02-V | Level 02 Voice Production | NOT STARTED | 2026-12-25 | Held behind full dialogue/script lock & `D10` phone-mic test gate |
| L02-I | Level 02 Godot Implementation | IMPLEMENTED — AWAITING USER PLAYTEST | 2026-12-25 | User explicitly authorized L02 start overriding L01 gate for L02 only (L01 playtest still pending). Built at `scenes/levels/s1_reboot/s1r_l02_hall_of_erased_faces.tscn/.gd`; 63/63 automated checks pass; `data/levels/s1_l02.json` untouched (`D08`) |
| L01-L02 | Level 01 to Level 02 Continue Progression | ENABLED — AWAITING USER PLAYTEST | 2026-12-25 | Replaced hardcoded disabled `NextLockedBtn` with enabled `NextLevelBtn` via `TransitionManager` per user authorization. Does NOT mark L01 manually approved or quality-gate passed. Only Levels 1-2 unlocked. |
| L03-L16 | Reboot Levels 03-16 Playable-First Build | PROVISIONAL — AWAITING USER PLAYTEST | 2026-12-25 | Data-driven `S1RebootLevelBase` + `data/season_1_reboot/levels/s1r_l03..l16.json`; provisional dialogue/comics; D01-D10 & Mummy Lock enforced; 209/209 automated checks pass; major visual redesign deferred |
| D11 | Unstable-floor sprint sequences | APPROVED DIRECTION | 2026-12-25 | Upgrade `crumbling_slab.gd` to `stable/warning/collapse/collapsed/reset`; no auto-reform unless configured; safe checkpoint retry |
| D12 | Expedition Coins & persistent upgrades | DIRECTION APPROVED / NUMBERS PROPOSED | 2026-12-25 | Unique saved pickup IDs, earned-only 3-tier bench (Vitality, Combat Training, Sidearm Handling, Explorer's Grip). Gold unification & exact prices awaiting approval |
| D13 | Opening comic sequence per level | APPROVED DIRECTION | 2026-12-25 | Every level L01–L16 opens with 3–5 panels (15–35 s target); selective 1–3 mid panels; 2–4 ending panels keeping approved `?` |
| D14 | Keeper Flame Statue twin-bowl checkpoints | APPROVED DIRECTION | 2026-12-25 | Shoot marked chest/torso ignition point OR melee either bowl -> both ignite together & persist lit. Modern skins share `CheckpointManager` |
| D15 | Reusable chain, lever, puzzle & trap kit | APPROVED DIRECTION | 2026-12-25 | Build once and configure per level; reuse existing spikes, blades, boulders, `WallRunZone`, `TimedPressurePlate`, `StressedColumn`, `BreakableLock` |
| D16 | One reusable `ComicSequencePlayer` | APPROVED DIRECTION | 2026-12-25 | Generalize `ui/intro_sequence.gd` for Prologue + L01–L16; zero baked text in art; support replay without progress reset |
| V002-BUILD | V.0.0.2 Prep, Web Preview Build & GitHub Pages Deploy | DEPLOYED AS PREVIEW — PENDING HUMAN QA | 2026-12-30 | Bumped version to `0.0.2` (`project.godot`, `export_presets*.cfg`, `OnlineLeaderboardService.gd`, `build_release.ps1`). Includes M1 L04 jump/chain fix, M2 Season 1 editable level lighting + 4-light 10 Hz culling, M3 bottom-left Egyptian loading ring, and M4 Web PCK size mitigation (`index.pck = 91,747,792 B <= 99,614,720 B`, 0 PCK entries for `s1_l02.json`). Pushed Web preview runtime files to `jashuraj.github.io` `main` (`58c0501d647749cbbe6333e8c11601e3f24cf210`). `PUBLIC_RELEASE_BLOCKED` & `UNDECIDED_CREATOR_REQUIRED` remain intact; no physical Android QA, release signing, or human playtest performed. |
