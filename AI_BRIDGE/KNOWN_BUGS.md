# Known Bugs & Deferred Polish Items

## Minor Technical Bugs
1. **L01 -> L02 transition lambda warning:** `test_l01_to_l02_progression.tscn` prints two nonfatal `ERROR: Lambda capture at index 0 was freed. Passed "null" instead.` lines during scene swap. Non-blocking; root lambda source not yet isolated.
2. **Legacy `test_m2_step2.tscn` failure:** `"Four body shots must kill 68-HP Wing 3 sniper"` (pre-existing legacy balance assertion unrelated to reboot campaign).
3. **`ChapterSelectOverlay` routing:** Chapter Select cards still call `GameManager.start_level()` which loads legacy `s1_l01..s1_l20` scenes. Title `Continue` and level-complete `NextLevelBtn` buttons route cleanly through reboot L01–L16.
4. **Old temp VO clip `S1_L01_COMIC_02.ogg`:** Still speaks `"my buyer won't wait"` while JSON subtitle reads `"There are people who may try to take it."` Also duplicated in `tools/gen_shared_v2_assets.py` lines 327 and 378.
5. **L02 dialogue/prompt overlap:** Bottom `dialogue_pill` can briefly overlap the hang prompt on Zone 4 entry banter.
6. **Dialogue preempt on instant boss surrender (verified fixed in L12/L16 fresh captures):** Surrender dialogue immediately replaces pre-fight taunt in fresh `canon_l12_rashid_captured.png` and `canon_l16_kareem_surrender.png`.

## Deferred Visual Redesign Items (Phase 2)
1. **T-016 Missing score stems (`assets/audio/music/` has 19 tracks):** L05 `l5_pyramid_combat`, L08 `l8_red_pyramid_combat`, L09 `l9_obelisk_combat`, L10 `boss_gunship_rig`, L11 `l11_barge_combat`, L12 `l12_prison_explore` + `boss_rashid`, L13 `l13_sinai_combat`, L14 `l14_mine_combat`, L15 `l15_shrine_combat`, L16 `l16_summit_approach`. L05/L08/L09/L13 still temporarily reuse `l1_harbor_combat.ogg`; ambience beds are separate and do not replace score.
2. Zero capsule NPC stand-ins remain across L03–L16 (`L04`/`L11`/`L15` Kareem, `L07`/`L13` Khaled, `L07`/`L16` Nour, `L12` workers use real sheets). `hold_worker_sheet_meta.json` still lacks a `walk` animation, so L12 workers slide during the capture tween until Phase 2 art arrives.
3. Surrendered duelist pose currently holds `stagger` frame 0 provisionally with a lowered/bowed tween and dropped `MeshInstance3D` weapon prop on the floor; sprite frames still show weapons in-hand until Phase 2 supplies dedicated empty-handed surrender/kneel frames (and Kareem's flat dark pistol prop reads small).
3. L02–L16 custom comic panel art and final VO recordings are not started (`vo_path: ""`, backdrops reused).
4. Jashu lacks a dedicated two-handed Crate 09 carry sprite animation (currently carries attached to `CarrySocket`).
5. Boss bar placement during airborne spawn drop slightly overlaps upper silhouette in technical screenshots.
6. Manual playtest verification and live PC/Android audio audition across L01–L16 have not yet been performed by the user.


## Bug Triage — 2026-12-25 (ChatGPT source review at `a319bf6`)

### B-001 — Chapter Select opens the legacy campaign (CONFIRMED, P1)
- **Source:** `ui/components/chapter_select_overlay.gd`, card `hit.pressed` handler calls `GameManager.start_level(lvl)`.
- **Root cause:** `GameManager.start_level()` resolves `LEVEL_SCENES`, which maps IDs 1–20 to legacy `scenes/levels/s1_l01..s1_l20*.tscn`. The reboot campaign is a separate 16-level set under `scenes/levels/s1_reboot/`.
- **Required fix:** Keep `LEVEL_SCENES` and legacy entry points intact for legacy compatibility. Add an explicit reboot-level resolver/entry point for IDs 1–16 (or an equivalent local mapping) and make Chapter Select use it. Chapter Select must present the reboot campaign's correct 16 names/order, not the old 20-level legacy card data. Respect `SaveManager.is_level_unlocked(level)`; locked cards must remain non-launchable. Set the reboot resume/checkpoint path consistently.
- **Acceptance:** Add tests that instantiate Chapter Select, verify exactly 16 reboot cards and correct L01/L02/L03/L16 paths, verify locked cards cannot launch, launch an unlocked L03 card into `s1r_l03`, and prove the legacy `GameManager.LEVEL_SCENES` mapping is unchanged. PC mouse + Android touch path must both work.

### B-002 — L01→L02 transition emits freed-lambda capture errors (OPEN, P2)
- **Evidence:** `tests/test_l01_to_l02_progression.tscn` exits 0 but logs two nonfatal `Lambda capture at index 0 was freed. Passed "null" instead.` errors during scene swap.
- **Required diagnosis:** Re-run the progression test with full Godot debugger/stack output and identify the exact closure(s), captured object(s), and signal/tween/timer lifetime. Do not silence the logger or merely change test output. Replace unsafe object captures with stable node paths/IDs, weak references with validity checks, or explicitly disconnect/cancel callbacks on owner teardown as appropriate.
- **Acceptance:** Same end-to-end progression test exits 0 with **zero** lambda-capture errors/warnings; add a repeated transition/re-entry test (at least 3 cycles) to catch stale callbacks. Verify signals are disconnected and tweens/timers do not call freed nodes.

### B-003 — Legacy sniper damage assertion fails (OPEN — DIAGNOSE BEFORE BALANCE CHANGE, P2)
- **Evidence:** `tests/test_m2_step2.tscn` exits 1 at `Four body shots must kill 68-HP Wing 3 sniper`.
- **Required diagnosis:** Inspect the actual `IronWingRifle` health/armor/damage-reduction logic, the player's current pistol body-shot damage, hit registration, cooldown and invulnerability frames. Determine whether four successful body shots are intended to total at least 68 damage or whether the assertion is stale. Report measured per-shot damage and actual hit count. Do not arbitrarily lower enemy HP, increase weapon damage, or alter reboot L01/L02 balance.
- **Acceptance:** Either fix a demonstrated hit/damage defect while preserving intended combat tuning, or update the test only with documented design rationale and a verified expected shot count. Add an explicit test for actual body-hit count and resulting HP. Re-run `test_m2_step2.tscn` and relevant L02/reboot combat suites.

### Review boundaries
- These are source-review findings, not local runtime reproductions by ChatGPT. Antigravity must reproduce and attach exact logs/test output.
- Do not edit L01/L02 gameplay or audio as part of these fixes unless a confirmed root cause requires it; preserve their canon and current feel.
- D08 remains protected: never open, read, edit, format, restore, migrate, rename, stage or commit `data/levels/s1_l02.json`.
