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
