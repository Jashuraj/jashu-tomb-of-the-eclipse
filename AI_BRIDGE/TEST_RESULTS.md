# Automated Test Results

**Engine:** Godot `4.7.2.stable.official.ed1daf0bf` | **Renderer:** `--rendering-method gl_compatibility` (headless unless noted)
**Recorded:** 2026-12-25

| Test Suite | Checks | Exit | Result | Notes |
| --- | --- | --- | --- | --- |
| `tests/test_polish_fixes.tscn` | 39 | 0 | PASS | Crate tutorial, exact drop transform, unsafe drop block, no teleport, AABB crane dmg + i-frames, Crate 09 41% height, target lock/LOS, Android target buttons |
| `tests/test_l01_pilot.tscn` | 68 | 0 | PASS | Full 7-zone L01, knocks, seal check, chief shield/flank, Crate 09 van load, enabled `NextLevelBtn`, L3 locked |
| `tests/test_l01_to_l02_progression.tscn` | 41 | 0 | PASS | L01 -> TransitionManager -> L02 opening comic, coins/upgrades/unlocks persisted, Title Continue routes to reboot L02. **Zero lambda errors** (fixed in `combat_telegraph_fx.gd`) |
| `tests/test_l02_reboot.tscn` | 66 | 0 | PASS | L02 zones, Stone Recall, puzzle, Keeper Flame, 1 isolated knock (`D02`), zero mummies, `NextLevelBtn` -> L03 |
| `tests/test_ledge_grip.tscn` | 37 | 0 | PASS | ClimbableLedge grab, shimmy, mantle, drop, chain transfers |
| `tests/test_s1_audio_pack.tscn` | 220 | 0 | PASS | All 64 `AUDIO_MANIFEST.json` OGGs (14 ambience + 50 SFX) exist and load, all 5 buses (`Master`, `Music`, `SFX`, `VO`, `Ambience`) present, no-restart ambience crossfade, 3D SFX pool, `D02` Oath Stone 3-knock guard L16-only, unique L03–L16 ambience map |
| `tests/test_s1_reboot_campaign.tscn` | 331 | 0 | PASS | L02->L03 + ALL L03–L16 load, comics, exact `?` questions, Mummy Lock, 4-light cap, pit recovery, >=2 checkpoints, >=2 walls, zero capsule NPCs, L10 power lever + collapsing crane escape, L11 3-step Mind Room Lie Breaker (`D05`) + `EchoSealGate`, L12 real lever -> animated worker capture + non-lethal Rashid + Tariq warning, L15 Kareem follow/attack/no-block/no-friendly-dmg, L16 non-lethal Kareem + OathGate + 3-knock echo (`D02`) + 5-part Tariq betrayal + `CaveSealBlock` + 6-panel rescue ending (`D07`) |
| `tests/test_m4_l15.tscn` | — | 0 | PASS | Legacy L15 updated to assert Rashid surrenders alive (`is_surrendered && !is_dead`) |
| `tests/test_m4_l20.tscn` | — | 0 | PASS | Legacy L20 Oath Stone duel & spoiler-free debrief verified |
| `tests/test_shared_v2_systems.tscn` | 43 | 0 | PASS | Save v1->v2 migration, upgrades, coin anti-duplication, Keeper Flame (run before Part B commit) |
| `tests/test_eclipse_menu.tscn` | — | 0 | PASS | Parallax menu layers, zero `hint_screen_texture` (run before Part B commit) |
| `tests/test_aaa_pass1.tscn` | — | 0 | PASS | Menu/ChapterSelect 20 cards, run hip spread check |
| `tests/test_m2_step2.tscn` | — | 1 | KNOWN LEGACY FAIL | 1 unrelated failure: `"Four body shots must kill 68-HP Wing 3 sniper"`; `LEVEL_SCENES[2]` check passed |

## GPU Runtime Screenshot Captures (`1280x720`, `gl_compatibility`)
Saved into `AI_BRIDGE/VISUAL_REVIEW/`:
- `l03_viaduct_parity.png`
- `l10_gunship_arena.png`
- `l10_collapsing_escape.png`
- `l11_mind_room_reveal.png`
- `l16_oath_stone_sealed.png`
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
