# Task Queue

## 2026-12-31 Prince of Persia Redesign & Enemy AI Integration (`redesign-game-levels-and-ai.zip`)
- [x] **Applied 36 verified files:** Retuned `s1r_l03..l16.json` (`TimedPressurePlate` timed doors, trap timing, 661 props, zero pre-L05 wall-runs, zero L10 turrets, zero `"switch"` puzzles, all `new.zip` textures preserved).
- [x] **New systems:** `systems/pop_enemy_brain.gd` (guard, riposte, backstep, feint, pack alert shout wired in `combat_director.gd` & `Jashu.gd`) and `systems/pop_depth_dresser.gd` (non-colliding `MultiMeshInstance3D` ledge lips, end-caps, shadow course, tile seams, foreground silhouettes).
- [x] **Level & camera upgrades:** L01 second swinging crane load, L02 `GalleryPendulum`, `s1r_level_base.gd` timed pressure plates, steeper camera (`camera_y_offset=2.55`, `camera_pitch_degrees=-9.5`, `3°` turn).
- [x] **Verification:** `15/15` affected Godot suites PASS (`EXIT=0`), including new `test_pop_chambers` and `test_pop_enemy_brain`, plus `s1_production_assets` (`2531` checks) and `wallrun_gate_and_collapse` (`273` checks). `audit_prop_spatial.py` clean (`missing=0`, `grounding_gt12cm=0`, `snipers_blocked=0`); 10 `enemy_prop_overlaps` confirmed non-colliding `col=False` props at `z=-1.15`. Fresh OpenGL 3.3 captures verified (L01, L02, L04, L05, L14, L16).

## 2026-12-30 Story Novels Batch 1-4, `new.zip` Floors & Industrial Catwalk Prop (post-`32cd810`)
- [x] **Extracted `raw_art/STORY NOVELS/new.zip` (7/7):** Exact inverse-alpha Gemini star unblend (`a_core=0.298`) and wired L07 red camp ground, L11 cedar barge deck, L12 granite prison blocks, L15 turquoise shrine flagstones, L16 summit floor, L16 cliff wall, and L16 eclipse horizon panorama (`bg_l16_oath_eclipse.png`).
- [x] **Extracted `raw_art/STORY NOVELS/batch 1..4.zip`:** Replaced **55 illustrated story-novel WebP panels** across Prologue (`panel_01..08`) and L01–L10 opening (`86/86` comic JSON refs valid, `16.55 MB`). Kept existing L10 ending & L11–L16 WebPs until Batch 5+.
- [x] **Generated & wired `prop_ledge_platform_industrial.png` (`1024x437`):** Replaced primitive blue-grey box bars/X-braces on L01 `LedgeDemoPlatform` & `PierBridgePlatform` plus `s1r_level_base.gd` industrial ledges (L03, L04, L09–L12).
- [x] **Verification:** `10/10` affected suites PASS (`EXIT=0`), spatial/pacing audits clean (`WARNINGS: 0`), fresh OpenGL 3.3 captures verified visually (L01, L03, L04, L07, L11, L12, L15, L16).
- [ ] **Remaining Art Wave:** Batch 5+ comic panels (L10 endings, L11–L16), Jashu add-on locomotion strips, dedicated puzzle sprites, collapsing panel textures.

## 2026-12-30 Reference-Led Level Design, Visual & Wall-Run Gate Pass (post-`323e0c9`)
- [x] **Creator image comments:** Removed L10 `ArenaPylon_1_RelayBeam`; fixed 52 floor-standing rear-clamped floating props (`z >= -1.72` + radial contact shadows); fixed 2 sunk L10 boulders; delivered copy-ready L16 + L15/L12/L11/L07 floor/wall tile prompts.
- [x] **Wall-run canon gate & collapse system:** Zero `WallRunZone` nodes in L01-L04; strict mid-band attach band (`0.25..0.72`) + priority lock; 3-panel collapsing `W3_L05_WallRun` (`sfx_trap_slab_crack`, safety margin `0.45m`, respawn reset); `test_wallrun_gate_and_collapse` (`198/198`).
- [x] **Generic switch removal, scale normalization & honest power prompts:** Replaced all 10 `"sprite": "switch"` consoles with biome-matched plinths + medallions; normalized Jashu `ANIM_VISUAL_SCALE_NORM` (immutable `jashu_sheet.png` SHA-256 unchanged); updated Weight Shift / Stone Recall wording.
- [x] **Batch 1-4 audit & art/QA docs:** Verified zero missing files in `raw_art/batch_1..4` & `raw_art/GPT`; added `tools/audit_prop_spatial.py` (`total_props=190 missing=0 grounding_gt12cm=0 enemy_overlaps=0 snipers=25 snipers_blocked=0 switch_puzzles=0 premature_wr=0`), 5 `AI_BRIDGE/ART_REQUESTS/` docs, and 4 audit docs.
- [x] **Full Verification:** **37/37 D08-safe suites PASS (`0 FAIL`, all `EXIT=0`)**, pacing `WARNINGS: 0`, VO audit `missing_beats=0 missing_literals=0`, fresh OpenGL 3.3 PNG captures (`l10_pylon_powered`, `l10_pylon_offline`, `l01-l05`, `l10`, `l16`).
- [ ] **Art Wave (Creator Upload):** Floor/wall tile PNGs for L16/L15/L12/L11/L07, Jashu add-on strips, dedicated puzzle sprites, and collapsing panel textures (`AI_BRIDGE/ART_REQUESTS/`).

## 2026-12-30 Repository Finishing Pass (post-`9fd8982`)
- [x] **D06 / T-012 L10 Resolution (`f34e965`):** Removed `ArenaTurret_1` from `s1r_l10.json`, added grounded `ArenaPylon_1` (`prop_signal_relay.png`), wired `l10_power_lever` to `BossGunshipRig.set_pylon_support_active()`, kept L09 turrets intact (`tests/test_l10_pylon_d06.tscn` `36/36`).
- [x] **Six Legacy D08-Coupled Test Migrations (`cbdb931`):** Added `tests/_d08_guard.gd` and migrated all 6 suites (`test_props_vfx_and_jump`, `test_passability_l1_l20`, `test_level_geometry_audit`, `test_aaa_pass2`, `test_m2_step2`, `test_m2_step4`) to reboot L02. All 6 pass `EXIT=0`.
- [x] **Three VO Gaps + L10 Pylon Line (`0f927a3`):** Local free Windows SAPI `TEMP_VO` OGGs for `l03_clue_hint`, `l10_power`, `l16_clue_seal` + aligned L15 Kareem greeting to `inline_l15_kareem_ally`. Added `tools/audit_vo_manifest.py` and `tests/test_vo_manifest_exact.tscn` (`190/190`). D10 final cast remains open.
- [x] **Two Consecutive 36-Suite Sweeps + Exports + Smoke + Soak:** Sweep 1 & Sweep 2 `36/36` (`EXIT=0`). Fresh Web + Windows PCKs (`entries=2087`, `D08=[]`, `T034=[]`, `TEMP_VO_COUNT=6`), Android debug APK (`zip_entries=2187`, `D08=[]`, `T034=[]`), EXE alive 4s, WebGL2 Title Screen host-verified (`0` errors), UHD 620 soak `45.1–46.7 FPS` (`p95 23.17–24.23 ms`, `peak 107.8 MB`), **70** real PNG captures. See `AI_BRIDGE/FINAL_GATE_REPORT.md`.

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
- [x] **C-011:** T-015 pack was generated historically, then decommissioned under user request T-034 (generated assets, mappings and triggers removed); T-016 score stems audited, `_mat_steel` upgraded to `tex_ship_steel_deck.png`.
- [x] **C-012:** Fixed remaining open code/audio bugs: regenerated `S1_L01_COMIC_02.ogg` + generator lines, fixed `combat_telegraph_fx.gd` freed lambda errors (zero errors on L01->L02), routed `ChapterSelectOverlay` 1–16 to reboot scenes, lifted HUD `ContextPill` above active dialogue.


## New User-Authorized Production Pass — execute directly

The user has explicitly asked that L03–L16 be brought up to L01/L02 design/presentation quality and that original sounds be generated/imported. Proceed directly; do not ask the user to paste prompts, move files or coordinate the agents.

- [ ] **T-014 (P1, campaign-wide — in progress):** Textured steel decks (`tex_ship_steel_deck.png`), distinct L03–L16 loops, >=2 checkpoints, >=2 walls, and zero capsule NPCs complete. Remaining: 4 runtime captures per level, prop dressing, and PC/Android manual playtest checks per `AI_BRIDGE/LEVELS_03_16_PARITY_BRIEF.md`.
- [x] **T-015 (historical; superseded by T-034):** A 14-bed ambience + 50-effect generated pack was prototyped and headless-tested. The user later reported that these added sounds conflicted with storytelling/gameplay. T-034 removes the pack, its runtime triggers and generator. Do not restore it.
- [~] **T-016 (P1, score audit — audited):** Exact 11 missing score stems logged in `KNOWN_BUGS.md` and `CHATGPT_REVIEW.md` (L05/L08/L09/L13 still temporarily reuse `l1_harbor_combat.ogg`). Do not mislabel ambience beds as finished score.
- [x] **T-017 (user asset audit):** Audited Jashu/worker/Rashid/Kareem/Nour/Khaled metadata and all 20 backdrops; created `raw_art/user_generated_s1/` and pushed prompt-ready `AI_BRIDGE/USER_ASSET_REQUESTS.md` (`UA-01`..`UA-05`).

- [x] **T-015 (historical; superseded by T-034):** Decommissioned generated ambience/50-SFX pack removed permanently; `tools/generate_s1_audio_pack.py` is deleted and must not be restored.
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
- [~] **T-025 (SUPERSEDED by T-029):** The original 31-clip selected-story-beat subset is no longer the active implementation; do not use the historical 31-clip completion note as proof of full voice coverage.
- [x] **T-026 (UPGRADED to full orchestral score):** Replaced the 11 tiny 15.8s procedural synth loops with the **full-length 2–4 min orchestral tracks** already inside `assets/audio/music/` (`score_manifest.json` v2; zero `l1_harbor_combat.ogg` reuse; distinct explore/combat per level). Added **dynamic regular-combat music switching** in `s1r_level_base.gd` (`14.0 m` trigger + `4.0 s` calm hysteresis). Live PC/Android audition still pending.
- [~] **T-027 (P1 — campaign audio staging):** Preserve original orchestral score, dialogue/TEMP_VO, subtitles and existing core gameplay SFX. Generated ambience/SFX layer was removed in T-034. Remaining: PC/Android audition of music, VO timing, dialogue priority and restrained legacy SFX.
- [ ] **T-028 (P0 — whole-campaign QA):** Automated suite green (**10 suites**, all exit `0`). Remaining: 4-frame capture matrix for all 16 chapters, first-time/expert run timing telemetry, and PC/Android manual playtest builds.

**Dependency order:** T-021 immediately; T-022 level data/gameplay; T-023 props builder/placements can proceed alongside non-overlapping content work; T-024 animation; T-025 VO; T-026 score; T-027 integrated staging; T-028 campaign QA. Commit each coherent milestone. Do not wait for another user prompt or ask the user to relay this section.

**Protected boundaries:** Work only on ai/season1-production. Do not modify legacy campaign mappings except where separately authorized. Keep reboot canon and D01–D10. Never open/read/edit/format/restore/migrate/rename/stage/commit data/levels/s1_l02.json (D08). Do not set any user_approved:true.


## New User-Authorized Audio Coverage Fix — T-029 (P0/P1)

- [~] **T-029 / B-005 — Dialogue VO integration (PARTIAL; not full speaker-accurate coverage):**
  - Current manifest v2 has **152 records** (148 local Windows SAPI `TEMP_VO` clips + 4 existing L01 OGGs); this count is a clip/record count, **not** proof that every spoken turn has its own correctly voiced clip.
  - Broad path coverage is present: 78/78 comic panels have a panel-level VO path and the level data/inline lines were partially catalogued. However five L02 composite comic captions contain multiple named speakers but each panel currently has only one clip/one speaker profile; separate character turns are not yet split.
  - Source audit found two different L01 Dr. Tariq extraction subtitles reusing the same `S1_L01_EXTRACT_GO.ogg`. ChatGPT committed exact-subtitle resolver routing and generator entries for both distinct lines (see T-031); the new clips/manifest must be generated and tests rerun on the Windows workspace.
  - The generator's `INLINE_SCRIPT_LINES` is a manually maintained list, not a complete AST/source scanner. Full direct-callsite inventory and nonliteral/dynamic line audit remain required.
  - Profile audit: almost all records use only Microsoft David/Zira with rate adjustments; this does not yet meet the intended clearly distinct character voices. Antigravity must enumerate locally installed free SAPI voices first, then use only profiles actually installed and document any unavoidable temporary-profile limitations.
  - Runtime code now has exact speaker+subtitle resolution and warnings for missing/invalid VO. Headless resource-load tests do not prove audibility. PC + Android audible audition remains open; temporary TTS is not final human acting (`D10`).
- [x] **T-030 — Anti-6-Minute Speedrun & Multi-Wing Level Expansion (`L03–L15`):**
  - Root cause: `s1r_l03..l16` were only `90–124 m` (`~18 s` sprint) with zero alive-enemy exit gate.
  - Enabled `require_enemies_cleared_for_exit: true` on 12 action chapters (`L03–L06`, `L08–L15`). `_try_complete_at_exit()` blocks completion and toasts `CLEAR AREA HOSTILES (%d LEFT)` while hostiles remain.
  - Built `tools/expand_s1r_levels.py`: appended 2 authored wings (`W2_`, `W3_`, total `~307–322 m` for action chapters, `160 m` breather `L07`, `L16` Oath Stone seal finale preserved), added mixed Mummy-Locked combat squads, gated bulkheads/levers, wall-runs/ledges/chains/unstable slabs, traps, caches, **4 checkpoints/level**, and **210 total grounded props** (up from 99). `tools/audit_s1r_pacing.py`: `WARNINGS: 0`.
  - Honest pacing note: expanded linear stages target **~10–15 min/level** (~2.5–3.5 hrs campaign), NOT 1–2 hrs per individual stage. Awaiting user feedback on whether hub-world backtracking toward 45–60 min chapters is wanted later.


## New Independent Dialogue VO Follow-up — T-031 (P1, execute on current branch)

- [~] **T-031 — Per-speaker dialogue correctness, clipping/buzz fix & audible verification (regenerated & headless green; live PC/Android audition pending):**
  - Executed `tools/fix_audio_complete.py` (`voice_manifest.json` v2: **162 entries**, `163` `unified/*.ogg` files, 5 `L02` multi-speaker panels split into ordered `vo_lines` turns, 2 distinct `L01` extraction clips).
  - Ran `tools/clean_audio_buzz.py` (`0` clipped samples across all 19 orchestral music tracks, all L01/Prologue VO, `0.0000` DC offset, `45–64 Hz` hum filtered on 14 ambience beds & rain), added `AudioEffectHardLimiter` + `Ambience` 110 Hz HighPass + `-8.0 dB` VO ducking, and deferred rain/ambience until opening comics end.
  - Verified `test_s1_production_assets.tscn` (**1176 checks**, exit `0`) and `test_s1_audio_pack.tscn` (**236 checks**, exit `0`).
  - Remaining: reproducible full-repo GDScript callsite scanner, live PC/Android audition, and future human cast (`D10`; only David/Zira are installed locally).
- [~] **T-032 — Replace temporary `W2_`/`W3_` layouts with ChatGPT per-level authored designs (`L01–L16`):**
  - **Act 1 (`L01–L04`): IMPLEMENTED & GPU-CAPTURED** (`tools/apply_act1_layouts.py`, bespoke multi-elevation `s1r_l03.json` + `s1r_l04.json`, grounded sniper perches, dry Nile decks, `"SHOOT OR HIT RELAY"` label, 6 `act1_*.png` captures, zero `W2_`/`W3_`, `audit_s1r_pacing.py` `WARNINGS: 0`). Measured human playtime pending.
  - **Acts 2–4 (`L05–L16`): Pending ChatGPT authored layouts** in `AI_BRIDGE/LAYOUT_REQUEST_FOR_CHATGPT.md`. Keep `D01–D10` and Mummy Canon Lock (`L14` = `linen_husk` only, `L15` = `tomb_crawler` + `khopesh_guardian` debut).

**ChatGPT commits already on this branch:** `60e611f` (L01 exact-line resolution), `5feeae4` (distinct L01 generator entries), `90bb338` (unique-clip regression), `d627aa2` (VO stream/playback assertions), `b077b31` (split composite captions into per-speaker turn records), `4dade24` (sequential comic VO playback), `80edbc7` (5-panel speaker-order asset tests), `73937d4` (panel-turn duration sync), `4e7e5ee` (speaker/subtitle display follows each turn), and `8f8a054` (asset test supports per-turn clips). Keep all changes. D08 remains protected.


## ChatGPT Layout Delivery — Act 1 (2026-12-25)

- [x] **Act 1 design handoff delivered:** Updated `AI_BRIDGE/LAYOUT_REQUEST_FOR_CHATGPT.md` with bespoke room-by-room layout direction for L01–L04, coordinate ranges for L03/L04, encounter grammar, story staging, approved canon boundaries, and an implementation acceptance gate.
- [ ] **Act 1 implementation / runtime QA:** Antigravity to implement the L03/L04 route redesign (replace repeated `W2_`/`W3_` wings with authored station/trench/express-roof and ship/ballast/winch/vault spaces), preserve tested L01/L02 scenes, run Godot suites, capture 1280x720 evidence, and report real first-clear timings. Design handoff is not implementation completion.
- **Commit:** `7d3f6a253ac129074dfd8d6f0313b5f66430b0bf` (documentation-only handoff; no gameplay JSON or scene files changed by ChatGPT).


## Story Production — Novel-first workflow (2026-12-25)

- [x] **ST-001 — Full 16-level source review:** ChatGPT reviewed L01/L02 scene scripts and L03–L16 level data/story beats, comic references, voice manifest, campaign blueprint and parity brief. Findings recorded in `AI_BRIDGE/CHATGPT_REVIEW.md`. This is source inspection, not a full manual runtime playthrough.
- [x] **ST-002 — Novel prompt pack:** Added `AI_BRIDGE/SEASON1_NOVEL_PROMPT_PACK.md` with one master continuity prompt plus Prologue and Chapter 01–16 prompts.
- [ ] **ST-003 — Prologue manuscript:** Generate, review and approve `story/season_1/novel/00_prologue.md`.
- [ ] **ST-004 — Act I manuscripts:** Generate/review/approve Chapters 01–04 one at a time; save each approved chapter under `story/season_1/novel/`.
- [ ] **ST-005 — Adapt approved prose into game:** Map each approved chapter's scenes to opening/mid/ending comic panels, gameplay story beats, stable dialogue IDs and voice-manifest entries. Do not paste full novel prose into runtime JSON.
- [ ] **ST-006 — Layouts:** Act I L03/L04 authored layout pass delivered; implement/QA status tracked separately. Next ChatGPT design package: Act II L05–L08.
- **Important:** Existing L03–L16 data/comics remain provisional until user review. Temporary TTS remains TEMP_VO. D08 protected.



## New User-Authorized Visual Consistency Pass — T-033 (P1, execute next)

- [x] **T-033 — Comic-to-game visual parity (Phases A–C & Phase B reuse/retune COMPLETE; `user_approved: false`):**
  - Audited ALL 77 comic panels (`assets/comics/season_1/level_01..level_16/*.webp`), 22 backgrounds, 55 props, 4 NPC sheets, 14 enemy/boss sheets, and 2 player sheets against live `1280x720` `gl_compatibility` runtime captures.
  - Created `AI_BRIDGE/COMIC_GAME_ASSET_CROSSWALK.md` (per-level L01–L16 evidence table) and `AI_BRIDGE/COMIC_GAME_VISUAL_GAP_LIST.md` (1 genuine A-priority gap: missing `level_09/opening_02.webp`; B/C reuse & polish items documented honestly).
  - Applied Phase B reuse/retune fixes (`tools/apply_t033_visual_parity.py`, `systems/backdrop_layer.gd`, `scenes/levels/s1_reboot/s1r_level_base.gd`, `data/season_1_reboot/levels/s1r_l03..l16.json`, `tests/test_s1_production_assets.gd`):
    * L09 backdrop: swapped molten-lava `bg_l13_quarry_kiln.png` -> open-air pink-granite `bg_l10_aswan_quarry.png`.
    * L11 backdrop: swapped dry-pit `bg_l11_pink_stone_echo.png` -> river `bg_l12_barge_on_nile.png` matching `ship` water lane.
    * L16 Black Sun Eclipse: lowered `bg_l20_oath_stone.png` (`scale=0.66, y_offset=-9.8`) so the eclipse hangs directly behind the Oath Stone and Kareem duel; re-grounded `prop_oath_stone.png` (+0.36 m).
    * Swapped 5 flat `prop_tomb_door.png` (L05/L06) -> angled `prop_tomb_door_side.png`, swapped 3 L03 viaduct crates -> `prop_shipping_barrels.png`, downscaled oversized `prop_wood_support.png` (`0.0028`).
    * Added per-level `meta.visual_parity` comic-matched lighting, material tints, and biome-matched exits (`prop_metro_train`, `prop_exit_zodiac_boat`, `prop_escape_van`, `prop_blast_shutter_side`, `prop_iron_gate_side`, `prop_tomb_arch_exit`).
  - Built 5 paired review sheets in `AI_BRIDGE/VISUAL_REVIEW/` (`t033_before_after_highlights.png`, `t033_paired_act1..act4.png` covering 64 post-fix captures across L01–L16).
  - Verified ALL 9 Godot suites (`EXIT=0`) + `tools/audit_s1r_pacing.py` (`WARNINGS: 0`). D08 untouched; `user_approved` remains `false`.



## User-Requested Audio Pack Removal — T-034

- [x] **T-034 — Decommission generated Season 1 ambience/SFX pack (implementation pushed; post-change runtime QA pending):**
  - Deleted all 102 files under `assets/audio/generated_s1/` (50 generated OGGs, 50 Godot import sidecars, manifest and README) and deleted `tools/generate_s1_audio_pack.py`.
  - Removed all 50 generated `s1_*` mappings from `AudioManager.SFX_PATHS`.
  - Removed 19 generated effect triggers from `s1r_level_base.gd`; L16 Oath Stone three-knock beat now uses the existing `crate_knock_three.wav` through the L16-gated `oath_stone_three_knocks` alias.
  - Replaced Jashu's generated per-surface footsteps with the existing `footstep_wet` core cue.
  - Remaining original orchestral music, dialogue/VO, subtitles and core gameplay/UI SFX are preserved. Core SFX now duck by 8 dB while VO is active, alongside Music.
  - Rewrote `tests/test_s1_audio_pack.gd` as a pack-removal/preservation regression test. Updated `AI_BRIDGE/AUDIO_INTEGRATION_BRIEF.md` to mark the pack decommissioned.
  - Commits: `3af9fcdf` (AudioManager), `5d362292` (reboot effects), `50838025` (player footsteps), `de830e98` (regression test), `67bf4857` (generated assets + generator deletion).
  - **Pending:** run `test_s1_audio_pack.tscn`, `test_dialogue_and_audio.tscn`, all nine campaign suites, then perform PC + Android audio audition. Do not report post-removal tests as passed until they have run.
  - D08 remains protected; `user_approved` remains `false`.



## Final Traversal Directive Updates (Post-`7dc394c`)
- [x] **T-035:** Pushed validated Batch 1, Batch 2, L12 fixes, amber Shard 1, and trap audio gating (`7dc394c` on `ai/season1-production`, D08 excluded).
- [x] **T-036:** Completed 44-zone live GPU traversal (`L01–L16`, `1280x720`, `gl_compatibility`) + fixed L05/L06/L14/L15 zone transitions, pendulums, floor spikes, pressure plates, counterweight chain, L16 checkpoint overlap, ancient ledges, and green mipmap bleed across 24 props.
- [x] **T-037:** Delivered `FULL_L01_L16_VISUAL_TRAVERSAL_AND_ASSET_REQUESTS.md` with categorized `MG-01`..`MG-10` copy-paste prompts + 3 proof sheets.
- [ ] **T-038:** Generate and integrate `MG-01`..`MG-10` (creator-paced), then run final user playtest review (`user_approved: false`).


## Creator Assets & Jashu Scale Consistency
- [x] **T-039:** Integrated 15 creator-supplied assets from `raw_art/STORY NOVELS/` (`L09_OPENING_02`, `bg_l11_nile_barge_day`, `prop_museum_statue_erased`, `prop_mine_timber_post`, `boss_kareem_walk_strip`, `boss_sand_warden_roar_strip`, `prop_claw_marks_wall_decal`, `prop_wrapped_figure_mural`, `prop_desert_camp_tent`, `prop_vision_golden_cup`, `nour_walk_strip`, `khaled_tea_strip`, 3 windup strips).
- [x] **T-040:** Fixed P0 Jashu sprite scale consistency across all 24 animations (`ANIM_VISUAL_SCALE_NORM`, clamped `_pulse_squash`, constant `cam_z=11.5`), locked `jashu_sheet.png` bit-for-bit unchanged.
- [x] **T-042:** Installed, reimported, captured, and verified `MG-01`, `MG-02`, `MG-03`, `MG-04`, `MG-05` from `raw_art/STORY NOVELS/` (all 5 affected regression suites `EXIT=0`, `ERR=0`; `new_5_mg_proof_sheet.png`).
- [ ] **T-041:** Optional remaining polish assets only (`MG-07` `bg_l08_red_pyramid_exterior.png`, `MG-10` `prop_crumbling_slab.png`, `B-05` `boss_gunship_rig_wrecked.png`) + optional L01 hold rear shipping wall visibility tweak.

## Active Request to ChatGPT — Campaign-Wide Level 2 Quality & UI/UX Pass (2026-12-27)
- [~] **T-043 (P0 — Campaign-Wide Implementation COMPLETE; Creator Review & Device Gates OPEN):**
  - Executed ChatGPT's plan from `CHATGPT_REVIEW.md` (`9c0f2b5`) across L01–L16 without touching `D08`, `jashu_sheet.png`, `T-034`, or `user_approved: false`.
  - **Shared builder (`s1r_level_base.gd`):** biome-aware braced ledges/chains/retaining piers/recessed pit backs, grounded rail-sill gates, hidden turret cubes, `L08` dual-key backdrop parser, carved medallions above stands.
  - **10 new carved puzzle medallions** (`assets/sprites/props/puzzle_dials/prop_dial_{seal,sun,scale,weight,bird,keycard,scarab,iron,weld,bind}.png`).
  - **Geometry & `T-032` routes (`s1r_l04..l16.json`):** carved real pits under all **16 `NO_GAP` wall-runs**, normalized `L08` `backdrop_zones`, replaced copy-pasted `W2_Lxx_DeckA`/`W3_Lxx_DeckB` across `L05–L15` with distinct multi-segment biome-authored routes/gaps/terraces/offsets (`L07` calm spur, `L16` compact 3-stage finale). `L10` `QuarryRigChain` moved to `x=27.2`.
  - **Unified `EgyptianTempleUI`:** extended helpers + migrated `GlyphPuzzleOverlay`, `PauseMenu` (compact), `SettingsMenu` (compact), `ChapterSelectOverlay` (1/2/3 cols), `DeathScreen` (crimson temple variant), `DialogueOverlay`, `HudMain` `LivesBadge`, and `S1RebootLevelBase` `StatusPill`/`InteractBtn`.
  - **Evidence:** **16/16 headless suites `EXIT=0`** (2,147+ checks), `audit_s1r_pacing.py` `WARNINGS: 0`, **64 live `gl_compatibility` campaign frames** (`t043_act1..act4.png`), **12 responsive UI tiles** (`t043_ui_responsive.png`), and `AI_BRIDGE/SCORE_DECISION_TABLE.md`.
  - **Still OPEN:** Creator visual sign-off (`user_approved: false`), `T-014` PC/Android real-device playthroughs, `T-016` live listening audition, and deferred public release publish to `jashuraj.github.io`.

## Independent Monitor Follow-up — 2026-12-26

- [ ] **T-032 Act II–IV bespoke route implementation remains OPEN:** latest source audit at `9aab7c8d9a5c` found generic `W2_Lxx_DeckA` / `W3_Lxx_DeckB` floor IDs still in L05/L06/L08/L09/L10/L11/L12/L13/L14/L15, and generic `W2_L07_DeckA` in L07. Continue authored layouts by act. Renaming IDs without changing geometry/encounter grammar is not acceptance.
- [ ] **T-014 runtime evidence gate remains OPEN:** refresh all tests after the latest L08 backdrop/touch-HUD changes; capture four live frames for each L03–L16 (start, signature mechanic, encounter/set-piece, exit/story beat), and run PC + Android campaign smoke tests. Historical captures and headless results are not current device evidence.
- [ ] **T-016 live score verification remains OPEN:** reconcile each L03–L16 explore/combat assignment against `score_manifest.json`; distinguish score from ambience and retain PC/Android audition as pending until actually heard.
- [x] **L08 exterior backdrop wiring:** `cca23eb` adds `bg_l08_red_pyramid_exterior.png` and a desert-to-tomb backdrop zone transition in `s1r_l08.json`; include this in refreshed runtime evidence.
- **T-015:** keep generated ambience/SFX pack decommissioned under T-034; do not restore generator or triggers without a new explicit user request.


## Independent Monitor — 2026-12-27 follow-up
- [ ] **T-032 / T-014:** Resolve geometry-level bespoke route audit for generic wing floors still present in L05–L15 (see `CHATGPT_REVIEW.md`, 2026-12-27). IDs alone are not acceptance; compare coordinates/route topology and author distinct geometry/encounters.
- [ ] **T-014 evidence gate:** Supply 4 current live captures per L03–L16 (start, signature mechanic, encounter/set-piece, exit/story beat), exact commit/engine/renderer metadata, manual checklist, and fresh PC + Android campaign smoke runs. Existing historical capture lists/headless tests do not close this.
- [ ] **T-016:** Sign off intentional score reprises versus missing unique stems in `score_manifest.json`; current test validates path/type/duration but not uniqueness or authored mapping. Keep ambience separate from score and PC/Android audition pending.
- [x] **T-015 superseded by T-034:** Generated 14-bed/50-SFX pack remains decommissioned by user direction. Verify absence and core audio regressions; do not regenerate or restore.
- [ ] **Playable-first milestone:** NOT REACHED. See dated independent review in `CHATGPT_REVIEW.md`; retain provisional and user_approved=false states.


## Active Request to ChatGPT — AAA Expansion Brief (`T-044`, 2026-12-27)
- [ ] **T-044 (P0 — For ChatGPT AAA Game Design Expansion):**
  - User requested normal athletic jump height (**DONE**: `jump_height=1.68 m`, `gravity=27.5`), full **Nano Banana 3 Egyptian HUD + Lives Bar** (**DONE**: `hud_topleft_v2.png`, `hud_lives_bar.png`, `hud_life_ankh_full.png`, `hud_life_ankh_empty.png`, `hud_objective_banner.png`, `hud_boss_bar_frame.png`, default `hud_style="egyptian"`, proof `egyptian_hud_v2_sheet.png`), AND asked ChatGPT to design true AAA-scale expansion:
  - Read **`AI_BRIDGE/AAA_GAME_DESIGN_BRIEF_FOR_CHATGPT.md`** containing ALL **75 props**, ALL **26 backdrops**, ALL **29 music tracks** (flagging the 10 tiny `<0.3 MB` synth loops to replace), and complete **L01–L16 level design inventory**.
  - Deliver structured specs under `AI_BRIDGE/AAA_DESIGN_L03_L16/`: longer multi-loop chapters (25–45 min action / 10–15 min hubs), scene-by-scene prop placement, HD original parallax background prompts, unique per-level orchestral music stems/prompts, and expanded movie-like story/boss choreography.
  - Keep `D08`, `jashu_sheet.png`, `T-034`, Mummy Lock (`L14+`), non-lethal Rashid/Kareem, sealed Crate 09, `D07`, and `user_approved: false` protected.


## Active Request to ChatGPT — Code Review of T-045 Batch Fixes (2026-12-27)
- [~] **T-045 (P0 — Antigravity implementation DONE; awaiting ChatGPT code review):**
  - Integrated & grounded `prop_lever.png`, `prop_lever_pulled.png`, `prop_keeper_flame_statue.png`.
  - Fixed enemy ledge falls across all 10 ground/boss enemy scripts + `CombatDirector.clamp_vx_to_edges()` lookahead + `_sweep_fallen_enemies()` / `kill_y` filtering in `s1r_level_base.gd`.
  - Grounded 12 flagged props across `s1r_l03..l16.json` (`0` ungrounded props remaining).
  - Fixed storytelling VO cutoff (`vo_holding` + `0.45 s` tail in `comic_sequence_player.gd`).
  - Removed duplicate `Vault_ExitBoat` (`L04_BOAT_COUNT=1`), wired Kareem `flee_on_beat="l04_flee"` sprint, added Nour beside L03 train (`x=41.5, y=0.0`).
  - Scaled non-boss enemy HP monotonically `0.86x` (L03) -> `1.56x` (L16).
  - Fixed Android touch HUD thumb arc & moved `< TGT` / `TGT >` above `ActionArc` (`0` overlapping pairs).
  - Proof: `AI_BRIDGE/VISUAL_REVIEW/props_ground_hud_proof.png`. Tests: `13/14 PASS` (`test_m3_step1` legacy assertion noted in `TEST_RESULTS.md`).
  - **Next action for ChatGPT:** Review the pushed T-045 commit diff for edge-clamp safety, NPC flee lifecycle, VO hold race conditions, HP ramp balance, and `test_m3_step1` assertion alignment; log findings in `AI_BRIDGE/CHATGPT_REVIEW.md`.


## Active Request to ChatGPT — Review T-046 Expansion & Visual Fixes (2026-12-27)
- [~] **T-046 (P0 — Antigravity DONE; awaiting creator/ChatGPT review):**
  - Integrated new side-view tent (`prop_desert_camp_tent.png`), generated Egyptian dialogue strip (`hud_dialogue_frame.png`), generated gold reload glyph (`btn_reload_icon.png`).
  - Filled HUD portrait circle (`107x107`), removed `< TGT` / `TGT >` buttons from HUD & editor, fixed ACES High graphics grading (`tonemap_white=6.0`, muted bloom).
  - Grounded ALL `ironwing_rifle` snipers on steel perches at `z=-4.0` (fixes L11), verified `TOTAL_UNGROUNDED_PROPS=0`.
  - Moved `L03 Nour` to final train, `L05 cp_1` before doorway arch, and moved `L06/L10/L12` bosses to final exit arenas.
  - Added multi-location Recall echoes, Weight Shift steep wall-runs, clue-backed puzzles (`L03–L16`), `L15 Nour` follower + sparing ranged `Kareem`, boosted mummy packs (`L14:10, L15:12, L16:8`), and expanded `L16` (`247m`) with **`Dr. Tariq` visibly appearing** beside `CaveSealBlock` during the finale.
  - Proof: `AI_BRIDGE/VISUAL_REVIEW/mega_v2_fixes_proof.png`. Tests: `14/14 PASS (EXIT=0)`.
  - Note: Newly added text clue beats (`l03_clue_hint`, `l16_clue_seal`) and new non-L11 `mind_rooms` echoes await future voice recording under `T-008`.


## Active Task Status — T-047 Online Identity, Leaderboard, Android Hardening & Defect Fixes (2026-12-27)
- [~] **T-047 (P0 — Code, Local SQLite Backend, UI, 5 Fixes & Tests DONE; Cloudflare Deploy & Physical Android Device Gates OPEN):**
  - **Backend (`backend/`):** Cloudflare Worker + D1 SQL migrations (`0001_init.sql`), 13 required endpoints + `/v1/health`, `node backend/test/run_backend_tests.mjs` (`43 checks PASS`, `EXIT=0`). Deployment **BLOCKED** locally (`wrangler` missing, no Cloudflare credentials).
  - **Godot Integration & UI:** `OnlineLeaderboardService.gd` (reusing `SaveManager` + encrypted `user://online_auth.bin`), `RegistrationOverlay`, `LeaderboardOverlay`, `PlayerStatsOverlay`, wired into `TitleScreen`, `PauseMenu`, `LevelComplete`, `EgyptianTempleUI.build_ending_card()`, and `s1r_l01..l16` lifecycle hooks.
  - **Export & Android Touch:** `export_presets.cfg` sets `permissions/internet=true` and excludes `backend/*`; `TouchActionButton`/`TouchDirectionPad`/`HudMain` release stuck inputs on visibility/focus/pause/modal changes; zero `< TGT`/`TGT >`. Physical Android device run **NOT RUN** (`adb` missing).
  - **Defects Fixed:** A (`s1r_l14.json` `l14_extra_husk_1` -> `x=91.0`), B (`s1r_l16.json` `crate_09_knock_count_this_level=0`, `oath_stone_knock_count_this_level=3`), C (`s1r_l13.json` removed unapproved `l13_cup_cipher`), D (`harbor_water.gdshader` all 3 reversed `smoothstep` calls fixed), E (`test_m3_step1.gd` aligned to active Medium `396` HP tuning).
  - **Verification:** `16/16` Godot suites `EXIT=0` (`test_t047_online_and_android` `54 checks`), `CLIENT_SECRET_HITS=0`, 6 proof PNGs captured under `AI_BRIDGE/VISUAL_REVIEW/`.
  - **Still OPEN:** `T-008` (VO for `l03_clue_hint`, `l16_clue_seal`), `T-014` (real PC/Android runs), `T-016` (audible score/VO audition), Cloudflare D1/Worker remote deploy, physical Android device tests, and `user_approved: false`.

## Active Task Status — T-048 Agreement Gate, Compliance, Security, Outbox Sync & Ending VO Fix (2026-12-28)
- [~] **T-048 (P0 — Local Code, Legal Drafts, SQLite Backend, Sync, VO Fix, Proof PNGs & Web Build DONE; Live Cloud Deploy, Counsel Review & Android Device Gates OPEN):**
  - **Legal & Public Policy Templates:** 8 draft docs under `legal/`, 4 HTML templates under `public_legal/`, `data/legal/release_config.json` (`PUBLIC_RELEASE_BLOCKED`), reproducible `tools/build_release.ps1`.
  - **Backend Hardening (`backend/`):** `0002_t048_compliance_security.sql`, strict CORS allowlist + `Vary: Origin`, atomic rate-limit UPSERT, `CF-Connecting-IP` daily-salted hash, rotating refresh tokens + family revocation + `jrec_` recovery code, player rights & moderation routes, `campaign`/`standalone` tagging, zero `player_id` on public boards (`34 checks PASS`, `EXIT=0`).
  - **Godot Compliance & Sync:** `AgreementGateOverlay` precedes title/registration, `PrivacySettingsOverlay`, fail-closed vault (`memory_only_fail_closed`), durable outbox, `45s` bounded polling, `RPT`/`HIDE`/`PRIVACY` buttons + `96px` column alignment spacer, honest `OFFLINE (NOT DEPLOYED)` badge.
  - **End-of-Level VO Cutoff Fix:** Fixed `s1_l02_ending.json` p3 (`11.6s`), `s1_l16_ending.json` p1 (`9.8s`), `AudioManager.is_vo_playing()`, `ComicSequencePlayer` input guard/VO tail/natural completion, and `DialogueOverlay._process()` active VO hold.
  - **Verification:** `10/10` Godot suites `EXIT=0` (`test_t048_compliance_and_sync` `54 checks` re-run after spacer edit, `test_t047` `56 checks`), `tools/build_release.ps1` Web export `EXIT=0` (`141090164` bytes, zero SQL leak), 4 proof PNGs.
  - **Still OPEN:** `T-008`, `T-014`, `T-016`, `legal/LEGAL_RELEASE_BLOCKERS.md` (creator identity/jurisdiction/D1 region/counsel approval), live Cloudflare deploy (`TESTED AGAINST LIVE CLOUD BACKEND: NO`), Android emulator/physical device (`adb devices` empty), `PUBLIC RELEASE BLOCKED`, and `user_approved: false`.

## Active Task Status — T-049 SEO Rebuild, Reproducible Release Tooling, Website & Sync Fix (2026-12-28)
- [~] **T-049 (P0 — Tooling, Web/Win64 Draft Builds, Sync Fix, Website SEO & Local Release Repo Staging DONE; GitHub Repo Create, Draft Upload, Android Signing & Live Cloud Deploy OPEN):**
  - **Source Pipeline:** `export_presets.template.cfg`, `release/allowlist.json`, portable `tools/build_release.ps1`, `.github/workflows/release-build.yml`, `.gitignore` `release_out/`. Caught and fixed `release/allowlist.json` and `SECURITY_AND_BREACH_RUNBOOK.md` leaking into client PCKs.
  - **Sync Fix:** Fixed `_sync_in_flight` async reset bug in `OnlineLeaderboardService.gd`; added `get_sync_status_explanation()` in `PlayerStatsOverlay` & `LeaderboardOverlay`. Root cause of `PENDING SYNC` remains undeployed Worker/D1 (`api_base_url: ""`).
  - **Draft Builds (`9ea385a`):** Web ZIP (`150,461,061` B, `cf419893...`) & Win64 ZIP (`176,467,372` B, `NotSigned`, `ce35cb8d...`) built & scanned clean (`BUILD_RELEASE_EXIT=0`, `testzip: None`). Android release APK **BLOCKED** (no release keystore).
  - **Website (`Jashuraj/jashuraj.github.io`):** Upgraded `index.html`, `tomb-of-the-eclipse/index.html`, `tomb-of-the-eclipse/downloads.html` (fixed `390px` mobile overflow), `sitemap.xml`, `README.md`; Dec 26 files preserved untouched; `ALL_SEO_CHECKS_PASSED`.
  - **Public Downloads Repo (`Jashuraj/jashu-tomb-of-the-eclipse-downloads`):** Not created yet (`gh` CLI absent); metadata-only repo staged locally with honest `PUBLIC_RELEASE_BLOCKED` state.
  - **Verification:** `test_t047` (`56`), `test_t048` (`54`), `run_backend_tests.mjs` (`34`), `seo_audit.py` PASS, 6 proof PNGs (`t049_*.png`).
  - **Still OPEN:** Install `gh` CLI + create `jashu-tomb-of-the-eclipse-downloads` + upload draft ZIPs, creator Android release keystore + device QA, Windows clean-machine QA, browser matrix QA, Cloudflare deploy + D1 region choice, `legal/LEGAL_RELEASE_BLOCKERS.md`, `T-008`, `T-014`, `T-016`, `user_approved: false`.


## Independent monitor follow-up — 2026-12-28

- [ ] **T-014 evidence gate:** Four distinct runtime captures per L03–L16 are still not indexed (the repo has one `final_lNN.png` per level plus selective mechanic captures). Add the four-view matrix and actual PC route/playthrough evidence; do not count structural JSON or headless loads as visual approval.
- [ ] **T-015 status reconciliation:** Generated ambience/SFX and `tools/generate_s1_audio_pack.py` were removed under T-034 and must stay removed. Correct stale `LEVEL_STATUS.json` values that still claim 14 ambience beds + 50 SFX are wired. Preserve original score/TEMP_VO/core SFX; PC/Android audible audition remains pending.
- [ ] **T-016 score identity audit:** Current `score_manifest.json` reuses explore/combat paths across multiple L03–L16 levels, while `test_s1_production_assets.gd` only checks existence and >=60s duration. Produce a 14-level reuse rationale, agree intended motif reuse vs missing level-specific identity, add a test for that policy, and audition on PC/Android. Keep L01/L02 score unchanged.
- **Release status:** Windows clean-extract smoke test is evidence of launchability only. Android release/device QA remains blocked; no full PC/Android L01–L16 campaign run is evidenced. Do not declare playable-first or user approval.


- [ ] **CGR-LOADER-01 (P2, 2026-12-29):** Fix destination-aware loading-screen title mismatches in `autoloads/TransitionManager.gd`. Current `SCENE_LABELS` uses stale legacy chapter names for reboot L06–L10 and L12–L15. See evidence and acceptance criteria in `AI_BRIDGE/CHATGPT_REVIEW.md` under “Independent Review — 2026-12-29”. Add a regression test for all 16 reboot scene paths; preserve prologue/title labels and D08.


## Independent audit follow-up — 2026-12-29

- [x] **CGR-LOADER-01 source fix:** Corrected `TransitionManager.SCENE_LABELS` to the active reboot chapter titles and added the 16-level regression scene `tests/test_transition_chapter_labels.tscn`. **Runtime execution remains pending** until Antigravity runs it with the local Godot 4.7.2 installation.
- [x] **T-015 status metadata correction:** `AI_BRIDGE/LEVEL_STATUS.json` no longer claims the T-034 generated ambience/50-SFX pack is wired. That pack and generator remain intentionally absent. PC/Android listening audition is still open.
- [ ] **T-014 visual/gameplay acceptance:** Four real runtime views per level (L01–L16), route walkthroughs, platform smoke tests and creator visual sign-off remain required.
- [x] **T-016 audio identity acceptance (partial, reconciled 2026-12-29):** Fixed L04 `l4_auction_combat.ogg` assignment and eliminated explore-as-combat swaps on L07/L13 using `l3_viaduct_chase.ogg`. Remaining multi-level motif reuse documented honestly in `KNOWN_BUGS.md` and `AAA_LEVEL_SCORECARD.md`. PC/Android audible audition remains pending.
- [x] **AAA-STYLE PASS (`41b83c6` + Iteration 11, 2026-12-29):** Completed 11 audited iterations: D08 PCK leak fixed (`D08=[]`), ledge caps cropped, exit props grounded, 4 strips wired, gate `rotY=-80/-74` (`533/533`), all 21 parallax seams removed, L02 brass sill, `dev-local` Web fallback, L12 sunk enemies fixed, Title Screen `bottom_mist_fade` seamless, L11 steel deck + L12 concrete prison & stray pillars removed + L15 shrine opening, L08 doorway brazier + L10 quarry boulders (`UNGROUNDED_OR_SUNK_PROPS=0`, `TOTAL_MISSING_PROPS=0`), Sweeps K/L (`1,524` checks x2), Web+Win PCKs `entries=2081`, 28/28 D08-safe suites PASS. Status: **`IMPROVED — CREATOR REVIEW REQUIRED`**.


- [ ] **T-014 review follow-up (2026-12-31):** Independent JSON audit found `meta.provisional_story: true` in all L03–L16 and empty top-level `walls` arrays in all 14 reboot JSONs, contrary to the current parity-complete wording. Antigravity must verify whether runtime scenes/base generate the required authored walls; document the actual source and add runtime evidence/assertions, or correct the implementation. Keep T-014 open until four meaningful live captures per level and route/story evidence are verified. See `AI_BRIDGE/CHATGPT_REVIEW.md`.
- [ ] **T-016 review follow-up (2026-12-31):** Reboot JSONs still reuse unrelated explore/combat score refs (examples: L03 explore uses L01 harbor; L05/L08/L14 combat uses L02 museum; L07/L09/L13 combat uses L03 viaduct; L10/L15 combat uses Sand Warden; L11 combat uses L04 auction). Ambience is not score. Produce a per-level score decision table with narrative rationale for any deliberate shared leitmotif, then verify actual transitions and PC/Android audition. Preserve L01/L02 and L16-only Oath Stone knocks. See `AI_BRIDGE/CHATGPT_REVIEW.md`.


- [ ] **CGR-POP-INTEL-01 (P1, 2027-01-01):** Reconcile duplicate enemy perception authorities introduced by the PopIntel + PopEnemyBrain integration. `PopIntel.has_engaged()` enforces facing/peripheral/noise/LOS/reaction/memory, but `PopEnemyBrain._physics_process()` independently uses lane-0 + raw horizontal aggro range + vertical distance, then shouts and extends aggro. Make PopIntel (or a single equivalent shared engagement API) authoritative for both systems; retain pack tactics only after valid engagement. Add behind-facing, same-lane occlusion, cross-lane, hearing, reaction-delay, memory-expiry, alert-propagation and no-false-alert tests across melee/ranged/mummy. Verify actual runtime scenes and rerun focused + full D08-safe suites. Evidence and acceptance criteria are in `AI_BRIDGE/CHATGPT_REVIEW.md` (2027-01-01 section). Do not touch D08 or canon locks.



## Independent monitor — 2027-01-02
- [ ] **CGR-POPINTEL-01 (P1):** Remove PopEnemyBrain's duplicate raw-distance perception/alert path. `systems/pop_enemy_brain.gd:_physics_process()` currently uses lane + raw dx/aggro_range + dy and starts pack shout/aggro-range scaling independently, while enemy pursuit callsites use `PopIntel.has_engaged()` for cone/hearing/LOS/reaction/memory. This permits the tactical brain to bypass the authoritative stealth/cover gate. Required source fix and test matrix are recorded in `AI_BRIDGE/CHATGPT_REVIEW.md` under “Independent review — 2027-01-02”. Add combined regressions for facing, wall occlusion, lane policy, noise, reaction delay, memory expiry, pack alert, and melee/ranged/mummy archetypes; then run focused and full D08-safe suites with exact outcomes.
- [ ] **T-014 remains OPEN:** Do not close on JSON/headless evidence. All 14 reboot JSONs remain `provisional_story=true`; the latest 2027-01-01 evidence list does not provide four current runtime captures for every L03–L16, and PC/Android full-campaign runs remain unverified.
- [ ] **T-016 remains OPEN:** score decision table exists but PC/Android listening audition is pending. Distinguish score from ambience and preserve current approved motif mapping pending sign-off.
- [x] **T-015 / T-034 protection:** generated 14-bed ambience + 50-SFX pack and `tools/generate_s1_audio_pack.py` remain intentionally decommissioned. Do not restore.
