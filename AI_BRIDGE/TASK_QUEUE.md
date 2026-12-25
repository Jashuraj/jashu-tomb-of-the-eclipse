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

- [ ] **T-021 (P0 — L01 progression blocker):** Fix van delivery trigger in scenes/interactables/level_exit_van.gd. Current _on_body_entered() sets _done = true before the L01 callback verifies the crate. A rejected early entry (no crate nearby) permanently consumes the Area trigger. Make the exit retryable while the player remains in overlap; poll/re-evaluate readiness while inside, and only latch the trigger after successful completion. Preserve extraction_started, the single Crate 09 instance, six-metre delivery rule, safe drop and no-teleport logic. Add regression test exact sequence: defeat all final enemies → enter van without crate (reject) → retrieve/pick up Crate 09 while still overlapping → delivery completes → save persists reboot L02 resume and Next/Continue route correctly. Test entering after already carrying crate, crate within 6m, crate >6m away, leaving/re-entering and duplicate events. Exactly one completion. No D01/D02 change.
- [ ] **T-022 (P0 — entire season pacing/difficulty):** Audit and rebalance every L01–L16 runtime chapter against the blueprint. Build first-clear and expert speedrun timing evidence. The current user reports ~5-minute full-campaign clear; this must not remain possible for a normal first-time run. Use 8–12 minutes for early onboarding, 10–15 minutes for standard action chapters, 12–18 minutes for boss/finale chapters, and 7–10 minutes for intentional L07/L13 breathers as design targets. Add real objectives, routes, puzzles, encounters, optional secrets and boss phases. Do not add empty running, repetitive waves, artificial waiting or HP sponges. Adjust only after measuring DPS/TTK and playtesting. Use the planned difficulty curve; L07/L13 may be breathers but need meaningful mechanics.
- [ ] **T-023 (P1 — data-driven art/props):** Implement a safe decorative props schema/builder for S1RebootLevelBase and author a purposeful prop placement pass for every level L03–L16 at the anchor coordinates/themes in the blueprint. Reuse existing project prop sprites/textures first. Default decoration to no collision; keep functional geometry/interactables separate. Ensure grounded scale, depth, shadows, occlusion and camera readability. No props may obstruct player, bullets, camera, boss silhouettes, prompts, traversal edges, hazards or NPCs. Add path/unique-ID parse tests and per-level runtime captures. Keep L01/L02 dressing stable except verified defects.
- [ ] **T-024 (P1 — player/NPC/enemy animation):** Audit actual runtime animation state for every move across L01–L16; do not just test metadata. Add automated animation-coverage report with requested state vs displayed SpriteFrames key/frame/FPS/facing/loop completion. Keep existing Jashu animations and wall-run mapping unchanged. Check local raw_art/user_generated_s1/ for UA-01 ledge addon, UA-02 worker walk, UA-03 Rashid empty-hand surrender and UA-04 Kareem empty-hand stand-down; import exact files/metadata if present, otherwise report missing dependency and preserve fallback. Add proper NPC talk animation synced to DialogueManager signals, worker walk (no sliding), non-lethal surrender poses, and fallback error reporting when an animation is absent. Test Android touch and PC input.
- [ ] **T-025 (P1 — dialogue VO):** Complete a dialogue voice manifest mapping every story beat in L03–L16 to exact speaker/subtitle and temporary per-line VO. Current _update_story_beats() passes an empty VO path to DialogueManager.show_line(); subtitles appear but no story VO plays. Use free/local TTS or local generation only (D10), separate consistent speaker profiles, preserve exact current canon subtitles, normalize and validate clips, connect talk animations, duck/restore music and prevent overlap. Clearly label temporary VO; final recorded acting remains reviewable. Include exact line/resource tests and PC/Android listening evidence. Check whether L02 VO is still missing and produce temporary VO only for existing approved lines.
- [ ] **T-026 (P1 — score completion):** Resolve T-016 music gaps with a per-level score manifest. At minimum give L03–L16 distinct appropriate exploration/combat transitions where encounters require them, plus dedicated boss cues for L06/L10/L12/L16. Fix harbor combat reuse for L05/L08/L09/L13, wrong reused L04 track for L11, inappropriate Sinai exploration score in L12, and same-track explore/combat mappings in L03/L07/L10/L14/L15/L16. Use original free/local-generated stems or intentionally reassign fitting existing tracks with rationale; do not call ambience beds finished score. Add resource/load/transition tests and live PC/Android listening evidence.
- [ ] **T-027 (P1 — campaign staging & audio events):** Apply per-level event/foley/telegraph/dialogue/prop directions in the blueprint. Use the existing 14 ambience + 50 SFX pack; do not duplicate it. Every important hazard/boss attack must have a distinct warning cue before damage; every lever/gate/puzzle/shard gets contextual cue; every story beat plays matching temporary VO and NPC talk animation. Capture exploration, signature interaction, combat/boss and story-transition audio evidence per chapter.
- [ ] **T-028 (P0 — whole-campaign QA):** Add a first-time campaign flow test and a separate expert-run timing/telemetry pass. Validate P00→L01→L16 and back-to-menu/resume, Chapter Select, Continue, Next, checkpoint/retry, save/unlock persistence, all boss gates/shards/puzzles, no softlocks, animation coverage, prop assets and dialogue/score manifests. Run all existing regression suites. Capture four 1280×720 live runtime frames per chapter. Smoke test PC and Android builds/audio/touch. Update LEVEL_STATUS.json, TEST_RESULTS.md, KNOWN_BUGS.md and CHATGPT_REVIEW.md with exact evidence.

**Dependency order:** T-021 immediately; T-022 level data/gameplay; T-023 props builder/placements can proceed alongside non-overlapping content work; T-024 animation; T-025 VO; T-026 score; T-027 integrated staging; T-028 campaign QA. Commit each coherent milestone. Do not wait for another user prompt or ask the user to relay this section.

**Protected boundaries:** Work only on ai/season1-production. Do not modify legacy campaign mappings except where separately authorized. Keep reboot canon and D01–D10. Never open/read/edit/format/restore/migrate/rename/stage/commit data/levels/s1_l02.json (D08). Do not set any user_approved:true.
