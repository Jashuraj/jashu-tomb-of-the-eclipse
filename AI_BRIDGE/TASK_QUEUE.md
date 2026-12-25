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
- [ ] **T-004 (B-001, P1 — CONFIRMED):** Fix Chapter Select legacy routing. Use a dedicated reboot L01–L16 resolver; keep legacy `LEVEL_SCENES` unchanged. Replace stale 20-card legacy campaign content with the reboot 16-level names/order/backgrounds; preserve unlock gating and resume/checkpoint state. Add PC/touch launch tests.
- [ ] **T-005 (B-002, P2):** Trace and remove the two L01→L02 freed-lambda capture errors at source. Capture full stack/log evidence, fix callback owner lifetimes, and add 3-cycle transition regression.
- [ ] **T-006 (Deferred Phase 2):** Coordinated visual redesign across L01–L16 using user's complete layout JSON package.
- [ ] **T-007 (Deferred):** Replace temp VO line `S1_L01_COMIC_02.ogg` and update `tools/gen_shared_v2_assets.py` lines 327/378 matching `"There are people who may try to take it."`.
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

- [ ] **T-018 (B-003, P2):** Diagnose the legacy L02 Wing 3 sniper four-shot assertion. Measure real body-hit damage/count and decide whether code or test is wrong; do not blindly retune HP/damage.
- [ ] **T-019 (P1):** After T-004, run full route regression: fresh start → Prologue → reboot L01–L16, Chapter Select, Continue, level-complete Next, retry/checkpoint, save/resume. Confirm no unintended legacy scene entry.
- [ ] **T-020 (P1):** Audio/runtime smoke regression after T-015: ambience transitions, surface footsteps, combat cues, dialogue ducking, pooled 3D SFX and L16-only Oath Stone three-knock cue. Verify no duplicate playback or audio continuing after scene teardown.

**Execution rule:** Antigravity should pick up T-004/T-005/T-018 directly, work on `ai/season1-production`, reproduce before fixing, add focused tests, update `KNOWN_BUGS.md` + `TEST_RESULTS.md` + `CHATGPT_REVIEW.md`, and push each coherent fix. Do not wait for the user to relay this note. Keep D08 untouched.
