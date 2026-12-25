# Automated Test Results

**Engine:** Godot `4.7.2.stable.official.ed1daf0bf` | **Renderer:** `--rendering-method gl_compatibility` (headless unless noted)
**Recorded:** 2026-12-25

| Test Suite | Checks | Exit | Result | Notes |
| --- | --- | --- | --- | --- |
| `tests/test_polish_fixes.tscn` | 39 | 0 | PASS | Crate tutorial, exact drop transform, unsafe drop block, no teleport, AABB crane dmg + i-frames, Crate 09 41% height, target lock/LOS, Android target buttons |
| `tests/test_l01_pilot.tscn` | 68 | 0 | PASS | Full 7-zone L01, knocks, seal check, chief shield/flank, Crate 09 van load, enabled `NextLevelBtn`, L3 locked |
| `tests/test_l01_to_l02_progression.tscn` | 41 | 0 | PASS | L01 -> TransitionManager -> L02 opening comic, coins/upgrades/unlocks persisted, Title Continue routes to reboot L02. Note: 2 nonfatal freed lambda capture errors logged |
| `tests/test_l02_reboot.tscn` | 66 | 0 | PASS | L02 zones, Stone Recall, puzzle, Keeper Flame, 1 isolated knock (`D02`), zero mummies, `NextLevelBtn` -> L03 |
| `tests/test_ledge_grip.tscn` | 37 | 0 | PASS | ClimbableLedge grab, shimmy, mantle, drop, chain transfers |
| `tests/test_s1_reboot_campaign.tscn` | 275 | 0 | PASS | L02->L03 + ALL L03–L16 load, comics, exact `?` questions, Mummy Lock, 4-light cap, pit recovery, levers/puzzles/shards, L12 real lever -> yard march -> non-teleporting worker capture + non-lethal Rashid + Tariq warning + targeting exclusion, L15 Kareem follow/attack/no-block/no-friendly-dmg, L16 non-lethal Kareem + targeting exclusion + OathGate + 3-knock echo (`D02`), `D07` finale, boss arena bounds |
| `tests/test_m4_l15.tscn` | — | 0 | PASS | Legacy L15 updated to assert Rashid surrenders alive (`is_surrendered && !is_dead`) |
| `tests/test_m4_l20.tscn` | — | 0 | PASS | Legacy L20 Oath Stone duel & spoiler-free debrief verified |
| `tests/test_shared_v2_systems.tscn` | 43 | 0 | PASS | Save v1->v2 migration, upgrades, coin anti-duplication, Keeper Flame (run before Part B commit) |
| `tests/test_eclipse_menu.tscn` | — | 0 | PASS | Parallax menu layers, zero `hint_screen_texture` (run before Part B commit) |
| `tests/test_m2_step2.tscn` | — | 1 | KNOWN LEGACY FAIL | 1 unrelated failure: `"Four body shots must kill 68-HP Wing 3 sniper"`; `LEVEL_SCENES[2]` check passed |

## GPU Runtime Screenshot Captures (`1280x720`, `gl_compatibility`)
Saved into `AI_BRIDGE/VISUAL_REVIEW/`:
- `canon_l12_rashid_captured.png`
- `canon_l15_kareem_ally.png`
- `canon_l16_kareem_surrender.png`
- `camp_l01_drop_pad.png`
- `camp_l03_viaduct.png`
- `camp_l06_warden.png`
- `camp_l10_gunship.png`
- `camp_l14_husk.png`
- `camp_l16_oath.png`
- `polish_l01_carry_crate09.png`
- `polish_l01_gun_lock.png`
- `polish_l02_gallery_nospirit.png`
- `polish_l02_keeper_nospirit.png`
