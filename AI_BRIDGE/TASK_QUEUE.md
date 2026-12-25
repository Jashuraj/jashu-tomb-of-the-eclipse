# Task Queue

## Active / Blocking
- [x] **T-001:** Connected `origin` (`https://github.com/Jashuraj/jashu-tomb-of-the-eclipse.git`) and pushed `ai/season1-production`.

## Active Campaign Execution — proceed without waiting for another user prompt


**Coordination rule:** Antigravity should execute T-010 through T-013 in order, update the bridge with evidence, and push after each coherent milestone. Do not wait for the user to paste review text or authorize the next already-approved campaign task. Keep D08 protected. Final comic art, final voice recording and broad Phase 2 visual redesign remain deferred.
- [x] **T-010 (`CGR-001-D` P0):** Added reusable `mind_rooms` loader in `s1r_level_base.gd` and L11 full 3-step Mind Room Lie Breaker false-memory reveal (`D05`; L02 kept subtle).
- [x] **T-011 (`CGR-001-E` P0):** Expanded L16 Oath Stone betrayal sequence (5 Tariq revelations, `CaveSealBlock`, 6-panel collapse/rescue ending, exact 3-knock echo `D02`, exact `D07`).
- [x] **T-012 (`CGR-001-F` P1):** Expanded L10 quarry/gunship encounter (cover walls, chain/ledge, wall-run, power lever, 5-slab gantry, post-boss collapsing escape, arena + escape screenshots).
- [x] **T-013 (`CGR-001-G/H` P1):** Upgraded L03–L09 and L12–L15 to distinct authored loops, >=2 checkpoints, >=2 walls, varied coins/chests, traps/traversals, and zero capsule NPCs.
- [ ] **T-002:** User manual playtest of L01–L02 and full PC + Android runs of L01–L16.
- [ ] **T-003:** Resolve any gameplay, collision, combat, or boss-tuning issues logged in `CHATGPT_REVIEW.md` and `KNOWN_BUGS.md`.
- [x] **T-004 (B-001, P1):** Wired `ChapterSelectOverlay` to 16 Season I Reboot cards + `GameManager.start_reboot_level()` (`REBOOT_LEVEL_SCENES`). Kept legacy `LEVEL_SCENES` intact. Added lock-gating + L03 launch checks in `test_l01_to_l02_progression.gd` and `test_aaa_pass1.gd`.
- [x] **T-005 (B-002, P2):** Fixed root cause of two freed lambda capture errors in `systems/combat_telegraph_fx.gd` using node-owned tweens. Added 3-cycle L01<->L02 repeated transition regression in `test_l01_to_l02_progression.gd`.
- [ ] **T-006 (Deferred Phase 2):** Coordinated visual redesign across L01–L16 using user's complete layout JSON package.
- [x] **T-007:** Replaced stale `"my buyer won't wait"` line in `tools/gen_shared_v2_assets.py` lines 327/378 and regenerated temp `S1_L01_COMIC_02.ogg` (`8.08s`, bumped `duration_sec` to `8.4`). Final human VO remains under `T-008`.
- [ ] **T-008 (Deferred):** Final comic panel art (`L02–L16`) and approved voice recordings (`D10`).
- [ ] **T-009:** Export and test PC and Android builds under `gl_compatibility`.

## Completed Recently
- [x] **C-001:** Level 01 Crate 09 drop tutorial, exact drop transform, unsafe drop block, secret teleport removed, beacon added.
- [x] **C-002:** Level 01 swinging crane loads and steam vents upgraded to 3D body AABB overlap with warning shadows.
- [x] **C-003:** Level 01–02 gun auto target-lock, cycling, Android target buttons, and edge safety (including `ScarabSwarm`).
- [x] **C-004:** Crate 09 resized to `0.70 m x 1.17 m` (41% of Jashu `1.72 m`).
- [x] **C-005:** Level 02 unwanted additive dust puff replaced with `0.08 m` non-additive motes.
- [x] **C-006:** Continuous reboot progression wired (`L01 -> L02 -> L03 -> ... -> L16`) + `S1RebootLevelBase` data-driven engine + boss arena bounds override fix.
- [x] **C-007:** Local branch `ai/season1-production` and `AI_BRIDGE/` created without touching `data/levels/s1_l02.json`.
- [x] **C-008:** ChatGPT Review #1 resolved: non-lethal `boss_duelist.gd` surrender for Rashid & Kareem (`D04` + L16), 3 animated Quarry Workers in L12 capturing Rashid alive, real fighting ally Kareem sprite in L15, real Nour sprite in L16.
- [x] **C-009:** CGR-001 A/B/C follow-up complete: `_is_enemy_targetable()` across all `Jashu.gd` selector/fire paths + stale lock clearing, provisional disarm/dropped-weapon tweens, animated L12 worker capture approach (no teleport), strengthened L12/L15/L16 tests (**275 checks**), fresh L12/L16 GPU captures.
- [x] **C-010:** T-010 through T-013 completed (**331 campaign checks**, exit `0`): reusable `mind_rooms` + L11 Lie Breaker, L16 5-beat betrayal/seal/6-panel ending, L10 quarry arena + collapsing escape, L03–L15 distinct loops & zero capsule NPCs, 4 fresh GPU captures.
- [x] **C-011:** T-015 audio pack generated & wired (14 ambience + 50 SFX, `Ambience` bus, crossfade, 3D pool, `D02` L16-only guard, `test_s1_audio_pack` **220 checks**), T-016 score stems audited, `_mat_steel` upgraded to `tex_ship_steel_deck.png`.
- [x] **C-012:** Fixed remaining open code/audio bugs: regenerated `S1_L01_COMIC_02.ogg` + generator lines, fixed `combat_telegraph_fx.gd` freed lambda errors (zero errors on L01->L02), routed `ChapterSelectOverlay` 1–16 to reboot scenes, lifted HUD `ContextPill` above active dialogue.


## New User-Authorized Production Pass — execute directly

The user has explicitly asked that L03–L16 be brought up to L01/L02 design/presentation quality and that original sounds be generated/imported. Proceed directly; do not ask the user to paste prompts, move files or coordinate the agents.

- [ ] **T-014 (P1, campaign-wide — in progress):** Textured steel decks (`tex_ship_steel_deck.png`), distinct L03–L16 loops, >=2 checkpoints, >=2 walls, and zero capsule NPCs complete. Remaining: 4 runtime captures per level, prop dressing, and PC/Android manual playtest checks per `AI_BRIDGE/LEVELS_03_16_PARITY_BRIEF.md`.
- [x] **T-015 (P1, audio — implemented & headless tested):** Generated 14 ambience loops + 50 SFX via `tools/generate_s1_audio_pack.py`, imported in Godot 4.7.2, added `Ambience` bus, crossfade ambience players, 3D SFX pool, surface footsteps, VO ducking, warning-first turret cue, L16-only Oath Stone 3-knock guard, and `tests/test_s1_audio_pack.tscn` (**220 checks**, exit `0`). Live PC/Android audio audition still pending.
- [~] **T-016 (P1, score audit — audited):** Exact 11 missing score stems logged in `KNOWN_BUGS.md` and `CHATGPT_REVIEW.md` (L05/L08/L09/L13 still temporarily reuse `l1_harbor_combat.ogg`). Do not mislabel ambience beds as finished score.
- [x] **T-017 (user asset audit):** Audited Jashu/worker/Rashid/Kareem/Nour/Khaled metadata and all 20 backdrops; created `raw_art/user_generated_s1/` and pushed prompt-ready `AI_BRIDGE/USER_ASSET_REQUESTS.md` (`UA-01`..`UA-05`).

**Asset generator:** `tools/generate_s1_audio_pack.py`  
**Audio integration spec:** `AI_BRIDGE/AUDIO_INTEGRATION_BRIEF.md`  
**Visual/gameplay parity spec:** `AI_BRIDGE/LEVELS_03_16_PARITY_BRIEF.md`

Continue T-010 through T-016 in a dependency-aware order and push after each coherent milestone. Do not wait for another user instruction. Update `LEVEL_STATUS.json`, `TEST_RESULTS.md`, `KNOWN_BUGS.md` and `CHATGPT_REVIEW.md` with evidence, not claims. Keep D08 protected, do not overwrite hand-edited level data via the generator, and keep final comic art/voice separate from this pass.


## New Bug-Fix Sprint — user-authorized (2026-12-25)

- [x] **T-018 (B-003, P2):** Diagnosed legacy L02 Wing 3 sniper failure: HP/dmg math intact (`68 HP`, `20 dmg`). Root cause was missing `_update_aim_direction()` in `Jashu.request_shoot()`. Fixed in `scenes/player/Jashu.gd`; measured `68 -> 48 -> 28 -> 8 -> 0` in `test_m2_step2.tscn` (exit `0`).
- [x] **T-019 (P1):** Verified all 16 `REBOOT_LEVEL_SCENES` exist, Chapter Select launches unlocked reboot L03 (`s1r_l03`), locked L04 has zero connections, L01->L02->Title Continue routes to reboot L02, and legacy `LEVEL_SCENES[2]` stays intact (automated headless).
- [x] **T-020 (P1):** Found and fixed ambience bed leak (`stop_all_ambience(include_bed = true)`) + added `stop_all_sfx_3d()` teardown in `s1r_level_base._exit_tree()`. Added VO ducking, retry bed preservation, scene-leave stop, and 3D stop checks to `test_s1_audio_pack.gd`.

**Execution rule:** Antigravity should pick up T-004/T-005/T-018 directly, work on `ai/season1-production`, reproduce before fixing, add focused tests, update `KNOWN_BUGS.md` + `TEST_RESULTS.md` + `CHATGPT_REVIEW.md`, and push each coherent fix. Do not wait for the user to relay this note. Keep D08 untouched.


## User-Authorized Full Campaign Production Sprint — execute without waiting (2026-12-25)

Primary design specification: AI_BRIDGE/CAMPAIGN_PRODUCTION_BLUEPRINT.md

The user has played through the campaign and reports clearing all levels in roughly five minutes. This is a critical production issue. Do not interpret it as a request to increase enemy HP only. Build authored routes, encounter grammar, optional content, mechanics, boss phases, environmental dressing, story staging, VO and score.

- [x] **T-021 (P0 — L01 progression blocker):** Fixed retryable `LevelExitVan` trigger (`validator` Callable + `_physics_process()` overlap polling; `_done` latches only on approved delivery). Added full `B-004` regression in `test_l01_pilot.tscn` (**75 checks**, exit `0`).
- [x] **T-022 (P0 — entire season pacing/difficulty — real puzzles & grounding COMPLETE):** Eliminated one-press puzzle auto-solve bypass with interactive `GlyphPuzzleOverlay` (shuffled choices, wrong-symbol reset, mouse/touch/keyboard). Wired `L05` Weight Shift power gate + physical `CounterweightSlab`/`CounterweightBridge`, `L08` reversed `30B` trap-trauma puzzle, and `L15` collectible `l15_tariq_keycard` + shrine glyph lock. Added 13 optional discovery caches, deep `FloorSkirt` slabs, elevated wall-run support posts, `tools/audit_s1r_pacing.py` (`WARNINGS: 0`), and `tests/test_t022_real_puzzles.tscn`. Live human playtime telemetry remains in `T-028`.
- [x] **T-023 (P1 — data-driven art/props):** Added validated non-colliding `props` loader in `s1r_level_base.gd` and authored **99 grounded decorative props** across L03–L16 via `tools/apply_s1r_production_pass.py`. Verified in `test_s1_production_assets.tscn` (**471 checks**, exit `0`).
- [x] **T-024 (P1 — player/NPC/enemy animation):** Processed & integrated all **6 user-dropped `raw_art/` PNGs** (`UA-01` Jashu 7-key ledge addon, `UA-02` worker walk + fixed `flip_h` direction, `UA-03` 6f empty-handed Rashid surrender, `UA-04` 6f empty-handed Kareem stand-down, `bg_l06_sand_warden_arena.png`, `bg_l10_gunship_rig_arena.png`) + `DialogueManager`-synced NPC `talk` animations. Visually verified in 4 fresh GPU captures.
- [~] **T-025 (PARTIAL — selected story-beat VO only, NOT full-game coverage):** Generated **31 local `TEMP_VO` OGG clips** (Windows SAPI + FFmpeg, D10 compliant) for selected L03–L16 `story_beats` and wired them into `s1r_level_base._update_story_beats()`. All 31 clips load cleanly. Inline dialogue, many comic panels, some L01/L02 gameplay lines and L16 finale lines remain unvoiced. See **T-029 / B-005**. Do not label dialogue VO complete until T-029 reaches 100% coverage.
- [x] **T-026 (P1 — score completion / `T-016`):** Synthesized **11 distinct 48 kHz stereo looping `TEMP_PROCEDURAL_SCORE` stems** + `data/season_1_reboot/score_manifest.json`, eliminated all `l1_harbor_combat.ogg` reuse, switched L09 to unique `bg_l13_quarry_kiln.png`, and gave every level L03–L16 distinct explore vs combat contrast. Live PC/Android audition still pending.
- [ ] **T-027 (P1 — campaign staging & audio events):** Integrated per-level ambience, SFX, props, `TEMP_VO`, and score hooks. Remaining: runtime per-chapter audio/timing verification alongside `T-022`.
- [ ] **T-028 (P0 — whole-campaign QA):** Automated suite green (**10 suites**, all exit `0`). Remaining: 4-frame capture matrix for all 16 chapters, first-time/expert run timing telemetry, and PC/Android manual playtest builds.

**Dependency order:** T-021 immediately; T-022 level data/gameplay; T-023 props builder/placements can proceed alongside non-overlapping content work; T-024 animation; T-025 VO; T-026 score; T-027 integrated staging; T-028 campaign QA. Commit each coherent milestone. Do not wait for another user prompt or ask the user to relay this section.

**Protected boundaries:** Work only on ai/season1-production. Do not modify legacy campaign mappings except where separately authorized. Keep reboot canon and D01–D10. Never open/read/edit/format/restore/migrate/rename/stage/commit data/levels/s1_l02.json (D08). Do not set any user_approved:true.


## New User-Authorized Audio Coverage Fix — T-029 (P0/P1)

- [ ] **T-029 / B-005 — Full Season I Reboot Dialogue Voice Coverage (P0):** Audit and voice EVERY player-heard spoken dialogue line in active P00/L01–L16 content: opening/ending/mid-level comic panels, every level JSON `story_beats` entry, inline `DialogueManager.show_line()` calls, NPC interactions, boss introductions/taunts/surrenders, player reactions, story revelations and ending/cliffhanger dialogue. Do not count SFX, ambience or music as voice-over.
- Existing coverage is partial: the reboot `voice_manifest.json` has **31 TEMP_VO OGG entries** for selected L03–L16 story beats. The separate legacy `data/dialogue_s1.json` has **98 WAV entries** in `assets/audio/vo/`; those play through `DialogueManager.play_clip()` / `trigger_level_beat()`, but they are NOT automatically selected by direct `show_line()` calls and must not be reused unless speaker + wording exactly match the current reboot line.
- **Confirmed silent content examples:** L01 Crate 09 carry tutorial line passes empty VO path; L02 reboot script has two direct Jashu lines with empty paths; L02 and L03 opening comic panels and L15 opening panels have empty `vo_path`; all 6 L16 ending comic panels have empty `vo_path`. Other gaps must be found by a complete scan, not assumed absent.
- **Root cause:** `DialogueManager.show_line(speaker, line, vo_path="", mode="")` calls `AudioManager.stop_vo()` whenever `vo_path` is empty; it does not resolve a matching clip by subtitle. `AudioManager.play_vo()` silently returns when a path is missing or cannot load. `ComicSequencePlayer._show_slide()` only plays the panel's explicit `vo_path`; empty paths remain silent. This is why subtitles appear with no speech.
- **Implementation:** create/extend one authoritative manifest keyed by stable dialogue ID with level/scene/panel, exact speaker, exact subtitle, VO path, duration, voice profile, status (`TEMP_VO` or final). Reuse an existing exact-match WAV/OGG only after verifying the wording and speaker. Generate missing clips locally/free under D10 with distinct consistent speaker profiles. Keep every subtitle's wording and canon exact; do not invent lines or replace dialogue with unrelated generic audio. Split multi-speaker subtitle blocks into sequential speaker turns where necessary so every speaker is voiced correctly.
- **Runtime routing:** route every current callsite through a stable dialogue ID or explicit manifest VO path; keep backwards compatibility for existing callers. Empty VO on a spoken line must emit a loud actionable warning and fail automated coverage, not silently stop audio. Missing/unloadable resource must be logged with dialogue ID, scene and path. Preserve VO ducking and ensure a new line cleanly stops/replaces the previous clip.
- **QA:** add a coverage validator that scans every active level JSON story beat and every comic scene/panel, plus all direct spoken-dialogue callsites. Require 100% of spoken dialogue to resolve to a nonempty resource path; require all files to load as AudioStream and have duration >0.1s. Add playback tests for DialogueManager + ComicSequencePlayer, exact subtitle/speaker/manifest matching, no missing/duplicate IDs, no stale audio, voice duration vs subtitle display, and stop-on-transition. Run on PC and Android; headless resource-load tests alone do not prove audible playback.
- Update `DIALOGUE_TRACKER.md`, `voice_manifest.json`, `TEST_RESULTS.md`, `KNOWN_BUGS.md`, `CHATGPT_REVIEW.md` and `TASK_QUEUE.md` with audited counts. Keep generated clips clearly labelled TEMP_VO until human recordings replace them. Do not mark T-025/T-029 complete or claim 100% until the coverage validator reports zero gaps and PC/Android playback has been auditioned. Keep D08 protected.
