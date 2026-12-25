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
- [ ] **T-004:** Wire `ChapterSelectOverlay` to reboot scenes once approved (currently points to legacy `GameManager.LEVEL_SCENES`).
- [ ] **T-005:** Remove two nonfatal freed lambda capture errors during L01 -> L02 transition.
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


## New User-Authorized Production Pass — execute directly

The user has explicitly asked that L03–L16 be brought up to L01/L02 design/presentation quality and that original sounds be generated/imported. Proceed directly; do not ask the user to paste prompts, move files or coordinate the agents.

- [ ] **T-014 (P1, campaign-wide):** Complete the per-level design parity gate in `AI_BRIDGE/LEVELS_03_16_PARITY_BRIEF.md` for L03–L16. Give every stage a distinct visual identity, route, signature traversal/environmental mechanic, authored encounter pacing, readable hazards, optional route/reward, story staging, correct camera/lighting/materials/props, polished prompts/HUD and four runtime captures. Use the currently available repository references/assets; the supplied layout package is not a prerequisite for this user-authorized pass. Preserve L01/L02 and all canon locks.
- [ ] **T-015 (P1, audio):** Run `python tools/generate_s1_audio_pack.py --out assets/audio/generated_s1 --ambience-seconds 22`, then wire all 14 level-specific ambience loops and 50 one-shot SFX using `AI_BRIDGE/AUDIO_INTEGRATION_BRIEF.md`. Add buses, pooled players, scene transitions/crossfades, animation/contact-driven steps, dialogue ducking, warning-first hazard cues, resource-load tests and PC/Android playback checks. Keep L01/L02 audio untouched. The L16 three-knock cue is Oath Stone only; never use it for Crate 09.
- [ ] **T-016 (P1, score audit):** After T-015 ambience/SFX integration, replace accidental reused combat/explore music assignments with distinct level-appropriate states where actual tracks exist; if the required score is not available, log the exact missing score stems/tracks rather than reusing L01 harbor combat or the same track for both exploration/combat. Do not mislabel ambient beds as a finished score.

**Asset generator:** `tools/generate_s1_audio_pack.py`  
**Audio integration spec:** `AI_BRIDGE/AUDIO_INTEGRATION_BRIEF.md`  
**Visual/gameplay parity spec:** `AI_BRIDGE/LEVELS_03_16_PARITY_BRIEF.md`

Continue T-010 through T-016 in a dependency-aware order and push after each coherent milestone. Do not wait for another user instruction. Update `LEVEL_STATUS.json`, `TEST_RESULTS.md`, `KNOWN_BUGS.md` and `CHATGPT_REVIEW.md` with evidence, not claims. Keep D08 protected, do not overwrite hand-edited level data via the generator, and keep final comic art/voice separate from this pass.


- [ ] **T-017 (user asset audit):** Audit exact runtime asset gaps and create `AI_BRIDGE/USER_ASSET_REQUESTS.md` with prompt-ready specifications for assets the user can create in Google Flow / Nano Banana 3. Verify animation keys, sprite grid dimensions, baselines, transparency, destination paths, and reference filenames; verify existing backgrounds before requesting replacements. Create/verify local drop folder `raw_art/user_generated_s1/`. The user cannot upload into ChatGPT, so assets will be placed directly into the local project. Do not request existing assets again; do not request final comics/VO now. Push the manifest and update the queue when complete.
