# Comic-to-Game Asset Crosswalk — Season 1: THE SECOND CROWN

**Task:** T-033  
**Branch:** `ai/season1-production`  
**Status:** Phase A + B Complete (reuse/retune applied; `user_approved: false`)  
**Scope:** Actual pixel-by-pixel audit of all 77 comic panels (`assets/comics/season_1/level_01..level_16/*.webp`), 22 backgrounds (`assets/textures/backgrounds/*.png`), 55 props (`assets/sprites/props/*.png`), 4 NPC sheets, 14 enemy/boss sheets, and 2 player sheets against runtime Godot captures.  
**D08 Protection:** `data/levels/s1_l02.json` was never opened, read, modified, or staged.

> Legend: **MATCH** = visually consistent location/landmark/identity; **RETUNED** = fixed in T-033 Phase B via backdrop swap, lighting/material tint, prop swap/downscale, or exit swap; **PARTIAL** = reusable now with documented minor gap in `COMIC_GAME_VISUAL_GAP_LIST.md`; **MISSING** = reference panel or art asset not yet present.

---

## L01 — Rain on Pier Nine
| Comic Panel ID | Location / Landmark | Background Layer(s) | Prop Asset(s) | Character / Enemy Sprite(s) | Runtime Scene / Node / Data | Status |
|---|---|---|---|---|---|---|
| `L01/opening_01.webp` | Rain-slick Alexandria harbor & moored cargo ship | `bg_l1_pier_nine.png` (`BackdropLayer`, `harbor`) | `prop_crane_container_load.png`, `prop_mooring_bollard.png`, `prop_shipping_barrels.png`, `prop_dock_lamp_wall.png` | `jashu_sheet.png` | `s1r_l01_pier_nine.tscn` | MATCH |
| `L01/opening_02.webp` | Dr. Tariq radio contract briefing in harbor rain | `bg_l1_pier_nine.png` | `prop_mooring_bollard.png`, `prop_signal_relay.png` | `tariq_khaled_sheet.png` (comic portrait only in L01) | `s1_l01_opening.json` | MATCH |
| `L01/opening_03.webp` | Dark wooden cargo hold & sealed iron Crate 09 | Interior hold box (`tex_barge_wood.png`, `prop_hanging_lantern.png`) | `prop_crate_09.png` | `hold_worker_sheet.png` + `hold_worker_walk_sheet.png` | `s1r_l01_pier_nine.gd` (`x=180..215`) | MATCH |
| `L01/opening_04.webp` | Jashu watching departing smuggler barge + exit van | `bg_l1_pier_nine.png` | `prop_escape_van.png`, `prop_iron_gate_side.png`, `prop_blast_shutter_side.png`, `prop_steam_vent_pipe.png` | `smuggler_sheet.png`, `knife_flanker_sheet.png`, `ironwing_rifle_sheet.png`, `ironwing_shield_sheet.png` | `s1r_l01_pier_nine.tscn` | MATCH |

## L02 — Hall of Erased Faces
| Comic Panel ID | Location / Landmark | Background Layer(s) | Prop Asset(s) | Character / Enemy Sprite(s) | Runtime Scene / Node / Data | Status |
|---|---|---|---|---|---|---|
| `L02/opening_01.webp` | Grand vaulted Cairo Museum skylight gallery | `bg_l2_cairo_museum.png` (`BackdropLayer`, `museum`) | `prop_museum_statue.png`, `prop_stone_pillar.png`, `prop_wall_sconce.png` | `jashu_sheet.png` | `s1r_l02_hall_of_erased_faces.tscn` | PARTIAL (statue face intact; see Gap B-02) |
| `L02/opening_02.webp` | Museum lower storage archive & sealed Crate 09 | `bg_l2_cairo_museum.png` + `tex_museum_wall.png` | `prop_crate_09.png`, `prop_workbench.png`, `prop_ancient_crate.png` | `nour_sheet.png`, `jashu_sheet.png` | `s1r_l02_hall_of_erased_faces.gd` | MATCH |
| `L02/opening_03.webp` | Chiseled limestone wall relief & erased king | `bg_l2_cairo_museum.png` | `prop_wall_relief.png`, `prop_stela.png` | `jashu_sheet.png` | `s1r_l02_hall_of_erased_faces.gd` | MATCH |
| `L02/opening_04.webp` | Museum courtyard arrival with Crate 09 truck | `bg_l2_cairo_museum.png` | `prop_crate_09.png`, `prop_ancient_crate.png` | `jashu_sheet.png` | `s1_l02_opening.json` | MATCH |
| `L02/stone_recall_mid_01..02.webp` | Golden Stone Recall echo (King Nesu-Nakht) | Mind Room overlay shader | `prop_wall_relief.png` | `jashu_sheet.png` | `s1_l02_stone_recall_mid.json` | MATCH |
| `L02/ending_01..03.webp` | Exterior scan of Crate 09 + service lift shaft | `bg_l2_cairo_museum.png` | `prop_crate_09.png`, `prop_iron_gate_side.png`, `prop_tomb_door_side.png` | `nour_sheet.png`, `smuggler_sheet.png`, `knife_flanker_sheet.png`, `ironwing_rifle_sheet.png` | `s1r_l02_hall_of_erased_faces.gd` | MATCH |

## L03 — The Night Viaduct
| Comic Panel ID | Location / Landmark | Background Layer(s) | Prop Asset(s) | Character / Enemy Sprite(s) | Runtime Scene / Node / Data | Status |
|---|---|---|---|---|---|---|
| `L03/opening_01..03.webp` | Rainy elevated Cairo metro station, tracks & red signal | `bg_l3_viaduct_chase.png` (`viaduct`) | `prop_signal_relay.png`, `prop_dock_lamp_wall.png`, `prop_shipping_barrels.png` (replaced 3 oversized wood crates), `prop_metro_train.png` | `jashu_sheet.png`, `nour_sheet.png` (comic only) | `s1r_l03_the_night_viaduct.tscn` / `s1r_l03.json` | RETUNED (cool storm-blue key + orange signal omni + barrels) |
| `L03/ending_01..02.webp` | Moving metro train rooftop chase & amber shard clue | `bg_l3_viaduct_chase.png` | Exit swapped from `prop_lane_portal_arch.png` to `prop_metro_train.png` | `smuggler_sheet.png`, `ironwing_shield_sheet.png`, `ironwing_rifle_sheet.png`, `knife_flanker_sheet.png` | `s1r_l03.json` (`meta.visual_parity`) | RETUNED (train exit + rain lighting) |

## L04 — The Auction Ship
| Comic Panel ID | Location / Landmark | Background Layer(s) | Prop Asset(s) | Character / Enemy Sprite(s) | Runtime Scene / Node / Data | Status |
|---|---|---|---|---|---|---|
| `L04/opening_01..03.webp` | Nighttime Nile river barge & lantern-lit steel deck | `bg_l4_auction_ship.png` (`ship`) | `prop_mooring_bollard.png`, `prop_shipping_barrels.png`, `prop_ancient_crate.png`, `prop_hanging_lantern.png`, downscaled `prop_wood_support.png` | `jashu_sheet.png`, `boss_kareem_sheet.png` (NPC), `breacher_shotgun_sheet.png`, `knife_flanker_sheet.png`, `ironwing_shield_sheet.png`, `smuggler_sheet.png` | `s1r_l04_the_auction_ship.tscn` / `s1r_l04.json` | RETUNED (cold Nile blue + warm amber lanterns + horizon y offset) |
| `L04/ending_01..02.webp` | Ship hold Shard 1 reveal + dark escape zodiac boat | `bg_l4_auction_ship.png` | `prop_shard_1.png`, exit swapped to `prop_exit_zodiac_boat.png` | `jashu_sheet.png`, `boss_kareem_sheet.png` | `s1r_l04.json` (`meta.visual_parity`) | RETUNED (boat exit; see Gap B-03 shard hue note) |

## L05 — The Bent Passage
| Comic Panel ID | Location / Landmark | Background Layer(s) | Prop Asset(s) | Character / Enemy Sprite(s) | Runtime Scene / Node / Data | Status |
|---|---|---|---|---|---|---|
| `L05/opening_01..03.webp` | Pale limestone Bent Pyramid exterior & slanted corridor | `bg_l5_bent_pyramid.png` (`desert`) | `prop_stone_pillar.png`, `prop_brazier.png`, `prop_wall_relief.png`, `prop_wall_sconce.png`, `prop_tomb_door_side.png` (replaced 2 flat front doors) | `jashu_sheet.png`, `scarab_swarm_sheet.png`, `saboteur_grenadier_sheet.png`, `smuggler_sheet.png`, `ironwing_rifle_sheet.png`, `cultist_brute_sheet.png` | `s1r_l05_the_bent_passage.tscn` / `s1r_l05.json` | RETUNED (warm dusk limestone floor tint + angled side doors + tomb exit) |
| `L05/ending_01..02.webp` | Hidden tomb door & descending torchlit stone shaft | `bg_l5_bent_pyramid.png` | `prop_tomb_arch_exit.png` (exit), `prop_tomb_door_side.png` | `jashu_sheet.png` | `s1r_l05.json` | RETUNED |

## L06 — The Sand Warden
| Comic Panel ID | Location / Landmark | Background Layer(s) | Prop Asset(s) | Character / Enemy Sprite(s) | Runtime Scene / Node / Data | Status |
|---|---|---|---|---|---|---|
| `L06/opening_01..02.webp` | Sunbeam-lit sandstone column hall & giant Anubis boss | `bg_l06_sand_warden_arena.png` (`tomb`) | `prop_tomb_door_side.png` (replaced 3 flat doors), `prop_stone_pillar.png`, `prop_brazier.png`, `prop_wall_relief.png`, `prop_tomb_arch_exit.png` | `boss_sand_warden_sheet.png`, `scarab_swarm_sheet.png`, `cultist_brute_sheet.png`, `ironwing_rifle_sheet.png` | `s1r_l06_the_sand_warden.tscn` / `s1r_l06.json` | RETUNED (warm sunbeam/brazier lighting + side doors; note Gap B-04 `roar` anim) |
| `L06/ending_01..02.webp` | Deep claw marks on carved tomb stone (no mummy yet) | `bg_l06_sand_warden_arena.png` | `prop_wall_relief.png` | None (Mummy Lock preserved) | `s1r_l06.json` | PARTIAL (claw-mark relief decal listed in Gap C-01) |

## L07 — The Red Dust Workbench
| Comic Panel ID | Location / Landmark | Background Layer(s) | Prop Asset(s) | Character / Enemy Sprite(s) | Runtime Scene / Node / Data | Status |
|---|---|---|---|---|---|---|
| `L07/opening_01..03.webp` | Dusk desert excavation camp, tents, lantern & workbench | `bg_l8_red_dust_workbench.png` (`desert`) | `prop_workbench.png`, `prop_brazier.png`, `prop_ancient_crate.png`, downscaled `prop_wood_support.png`, `prop_shipping_barrels.png`, `prop_stela.png` | `nour_sheet.png`, `tariq_khaled_sheet.png` (Khaled) | `s1r_l07_the_red_dust_workbench.tscn` / `s1r_l07.json` | RETUNED (warm desert dusk amber + escape van exit; see Gap C-02 tent prop) |
| `L07/ending_01..02.webp` | Camp workbench with wrapped iron + dusk Red Pyramid | `bg_l8_red_dust_workbench.png` | `prop_workbench.png`, `prop_escape_van.png` (exit) | `nour_sheet.png`, `tariq_khaled_sheet.png` | `s1r_l07.json` | RETUNED |

## L08 — Forty-Three Degrees
| Comic Panel ID | Location / Landmark | Background Layer(s) | Prop Asset(s) | Character / Enemy Sprite(s) | Runtime Scene / Node / Data | Status |
|---|---|---|---|---|---|---|
| `L08/opening_01..02.webp` | Red Pyramid terracotta corridor & backwards carved glyphs | `bg_l9_red_pyramid.png` (`tomb`) | `prop_stone_pillar.png`, `prop_wall_relief.png`, `prop_brazier.png`, `prop_mirror_plate.png`, `prop_stela.png`, `prop_tomb_arch_exit.png` | `cultist_brute_sheet.png`, `saboteur_grenadier_sheet.png`, `ironwing_rifle_sheet.png`, `scarab_swarm_sheet.png`, `ironwing_shield_sheet.png` | `s1r_l08_forty_three_degrees.tscn` / `s1r_l08.json` | RETUNED (terracotta muted floor + cool skylight vs warm brazier contrast) |
| `L08/ending_01..02.webp` | Glowing cyan-turquoise Shard 2 + wrapped-figure mural only | `bg_l9_red_pyramid.png` | `prop_shard_2.png`, `prop_wall_relief.png` | None (Mummy Lock preserved) | `s1r_l08.json` | MATCH (wrapped-mural decal noted in Gap C-01) |

## L09 — The Unfinished Obelisk
| Comic Panel ID | Location / Landmark | Background Layer(s) | Prop Asset(s) | Character / Enemy Sprite(s) | Runtime Scene / Node / Data | Status |
|---|---|---|---|---|---|---|
| `L09/opening_01.webp` | Open-air pink-granite Aswan Quarry, cranes & rail tracks | **SWAPPED** `bg_l13_quarry_kiln.png` (lava furnace!) -> `bg_l10_aswan_quarry.png` (`desert`) | `prop_obelisk.png`, `prop_mine_cart.png`, downscaled `prop_wood_support.png`, `prop_boulder.png`, `prop_signal_relay.png` | `breacher_shotgun_sheet.png`, `ironwing_shield_sheet.png`, `ironwing_rifle_sheet.png`, `saboteur_grenadier_sheet.png` | `s1r_l09_the_unfinished_obelisk.tscn` / `s1r_l09.json` | RETUNED (fixed severe lava-vs-quarry mismatch!) |
| `s1_l09_opening.json scene 2` | Second opening comic panel | Fallback `bg_l10_aswan_quarry.png` | N/A | N/A | `s1_l09_opening.json` | **MISSING** (Gap A-01: panel not in `raw_art/STORY NOVELS/`) |
| `L09/ending_01..02.webp` | Pink granite blocks on rail carts & heavy steel quarry gate | `bg_l10_aswan_quarry.png` | Exit swapped to `prop_blast_shutter_side.png` | `jashu_sheet.png` | `s1r_l09.json` | RETUNED (steel vault gate exit) |

## L10 — Iron Wing Down
| Comic Panel ID | Location / Landmark | Background Layer(s) | Prop Asset(s) | Character / Enemy Sprite(s) | Runtime Scene / Node / Data | Status |
|---|---|---|---|---|---|---|
| `L10/opening_01..02.webp` | Sunlit dusty Aswan Quarry & twin-ducted Gunship Rig | `bg_l10_gunship_rig_arena.png` (`desert`) | `prop_signal_relay.png`, `prop_mine_cart.png`, `prop_shipping_barrels.png`, `prop_obelisk.png`, downscaled `prop_wood_support.png`, `prop_dock_lamp_wall.png` | `boss_gunship_rig.png`, `ironwing_shield_sheet.png`, `ironwing_rifle_sheet.png`, `breacher_shotgun_sheet.png`, `cultist_brute_sheet.png` | `s1r_l10_iron_wing_down.tscn` / `s1r_l10.json` | RETUNED (golden dusty sunlight + steel shutter exit) |
| `L10/ending_01..02.webp` | Wrecked gunship in smoky quarry & Tariq funding dog tag | `bg_l10_gunship_rig_arena.png` | `prop_blast_shutter_side.png` (exit) | `jashu_sheet.png` | `s1r_l10.json` | PARTIAL (gunship uses single chassis texture; Gap B-05) |

## L11 — Pink Stone Echo
| Comic Panel ID | Location / Landmark | Background Layer(s) | Prop Asset(s) | Character / Enemy Sprite(s) | Runtime Scene / Node / Data | Status |
|---|---|---|---|---|---|---|
| `L11/opening_01..02.webp` | Nile river barge loaded with cut pink granite blocks | **SWAPPED** `bg_l11_pink_stone_echo.png` (dry pit!) -> `bg_l12_barge_on_nile.png` (`ship`) | `prop_mooring_bollard.png`, `prop_shipping_barrels.png`, downscaled `prop_wood_support.png`, `prop_ancient_crate.png`, `prop_stela.png` | `boss_kareem_sheet.png` (ally), `knife_flanker_sheet.png`, `ironwing_rifle_sheet.png`, `breacher_shotgun_sheet.png`, `smuggler_sheet.png` | `s1r_l11_pink_stone_echo.tscn` / `s1r_l11.json` | RETUNED (eliminated dry-pit-behind-ocean mismatch!) |
| `L11/ending_01..03.webp` | Kareem saving Jashu from rockfall & river fortress dock | `bg_l12_barge_on_nile.png` | Exit swapped to `prop_exit_zodiac_boat.png` | `jashu_sheet.png`, `boss_kareem_sheet.png` | `s1r_l11.json` | RETUNED (boat exit; note Gap B-06 daylight Nile variant) |

## L12 — The Captain's Decree
| Comic Panel ID | Location / Landmark | Background Layer(s) | Prop Asset(s) | Character / Enemy Sprite(s) | Runtime Scene / Node / Data | Status |
|---|---|---|---|---|---|---|
| `L12/opening_01..02.webp` | Stone prison courtyard, barred cells, overhead skylights & lever | `bg_l14_granite_cage.png` (`tomb`) | `prop_shipping_barrels.png`, `prop_wall_sconce.png`, `prop_stone_pillar.png`, `prop_brazier.png`, `prop_workbench.png`, `prop_cell_switch.png` | `boss_rashid_sheet.png`, `hold_worker_sheet.png` + `hold_worker_walk_sheet.png` (x3), `ironwing_shield_sheet.png`, `knife_flanker_sheet.png`, `ironwing_rifle_sheet.png`, `cultist_brute_sheet.png` | `s1r_l12_the_captains_decree.tscn` / `s1r_l12.json` | RETUNED (cool skylight shaft + iron gate exit) |
| `L12/ending_01..02.webp` | Rashid kneeling alive disarmed, surrounded by 3 freed workers | `bg_l14_granite_cage.png` | Exit swapped to `prop_iron_gate_side.png` | `boss_rashid_surrender_strip.png`, `hold_worker_sheet.png` | `s1r_l12.json` | MATCH (non-lethal D04 surrender verified) |

## L13 — The Bitter Cup
| Comic Panel ID | Location / Landmark | Background Layer(s) | Prop Asset(s) | Character / Enemy Sprite(s) | Runtime Scene / Node / Data | Status |
|---|---|---|---|---|---|---|
| `L13/opening_01..02.webp` | Cold twilight Sinai standing stones & warm orange campfire | `bg_l16_forest_of_stones.png` (`desert`) | `prop_brazier.png`, `prop_stela.png`, `prop_boulder.png` | `tariq_khaled_sheet.png` (Khaled), `ironwing_rifle_sheet.png`, `scarab_swarm_sheet.png`, `saboteur_grenadier_sheet.png`, `cultist_brute_sheet.png` | `s1r_l13_the_bitter_cup.tscn` / `s1r_l13.json` | RETUNED (cool twilight blue directional + warm fire omni) |
| `L13/ending_01..02.webp` | Vision of golden banquet cup + campfire debrief | `bg_l16_forest_of_stones.png` | `prop_tomb_arch_exit.png` (exit) | `tariq_khaled_sheet.png` (Mummy Lock preserved) | `s1r_l13.json` | PARTIAL (golden cup prop noted in Gap C-03) |

## L14 — The First Alphabet
| Comic Panel ID | Location / Landmark | Background Layer(s) | Prop Asset(s) | Character / Enemy Sprite(s) | Runtime Scene / Node / Data | Status |
|---|---|---|---|---|---|---|
| `L14/opening_01..02.webp` | Sinai turquoise mine, timber supports, rails & glowing cyan alphabet | `bg_l17_first_alphabet.png` (`tomb`) | `prop_mine_cart.png`, downscaled `prop_wood_support.png` (x4), `prop_wall_relief.png`, `prop_sarcophagus.png`, `prop_brazier.png` | `linen_husk_sheet.png` (FIRST physical mummy debut), `scarab_swarm_sheet.png` | `s1r_l14_the_first_alphabet.tscn` / `s1r_l14.json` | RETUNED (cyan-turquoise mine ambient + floor tint + tomb exit) |
| `L14/ending_01..02.webp` | Shard 3 chamber & first awakening Linen Husk | `bg_l17_first_alphabet.png` | `prop_shard_3.png`, `prop_tomb_arch_exit.png` (exit) | `linen_husk_sheet.png` | `s1r_l14.json` | MATCH |

## L15 — The Broken Seal
| Comic Panel ID | Location / Landmark | Background Layer(s) | Prop Asset(s) | Character / Enemy Sprite(s) | Runtime Scene / Node / Data | Status |
|---|---|---|---|---|---|---|
| `L15/opening_01..02.webp` | Deep carved turquoise shrine vault & broken circular stone seal | `bg_l19_broken_seal.png` (`tomb`) | `prop_stone_pillar.png`, `prop_sarcophagus.png`, `prop_brazier.png`, `prop_wall_relief.png`, `prop_tomb_arch_exit.png` | `boss_kareem_sheet.png` (fighting ally), `tomb_crawler_sheet.png`, `khopesh_guardian_sheet.png`, `linen_husk_sheet.png`, `ironwing_rifle_sheet.png` | `s1r_l15_the_broken_seal.tscn` / `s1r_l15.json` | RETUNED (turquoise vault ambient + torch fill + tomb exit) |
| `L15/ending_01..02.webp` | Dr. Tariq keycard clue + glowing cyan Oath Stone door | `bg_l19_broken_seal.png` | `prop_keycard.png`, `prop_shard_4.png`, `prop_tomb_arch_exit.png` | `boss_kareem_sheet.png` (note Gap B-01 no walk frames) | `s1r_l15.json` | RETUNED |

## L16 — The Oath Stone
| Comic Panel ID | Location / Landmark | Background Layer(s) | Prop Asset(s) | Character / Enemy Sprite(s) | Runtime Scene / Node / Data | Status |
|---|---|---|---|---|---|---|
| `L16/opening_01..02.webp` | Stormy Sinai summit, **Black Solar Eclipse**, stone colonnade & glowing cyan Oath Stone | `bg_l20_oath_stone.png` (`desert`) | `prop_oath_stone.png` (re-grounded +0.36m flush), `prop_stela.png`, `prop_brazier.png`, `prop_stone_pillar.png`, `prop_obelisk.png` | `boss_kareem_sheet.png`, `boss_kareem_surrender_strip.png`, `nour_sheet.png`, `linen_husk_sheet.png`, `tomb_crawler_sheet.png`, `khopesh_guardian_sheet.png` | `s1r_l16_the_oath_stone.tscn` / `s1r_l16.json` | RETUNED (**Black Sun lowered into sky frame!** + crimson-eclipse ambient + cyan Oath omni) |
| `L16/ending_01..06.webp` | Tariq betrayal reveals, cave collapse seal, west-ridge rescue | `bg_l20_oath_stone.png` | `prop_oath_stone.png`, `prop_tomb_arch_exit.png` | `boss_kareem_surrender_strip.png`, `nour_sheet.png` | `s1_l16_ending.json` | MATCH (non-lethal surrender + 3-knock echo D02 + D07 question) |

---

## Unused Existing Backgrounds Noted
- `bg_l13_quarry_kiln.png` — molten-lava furnace; replaced on L09 (did not match open-air granite quarry comic). Available for future volcanic/smelter biome.
- `bg_l11_pink_stone_echo.png` — dry pink-granite quarry pit; replaced on L11 (clashed with `ship` water strip). Available for future granite trench encounter.
- `bg_l18_turquoise_cave.png` — glowing flooded turquoise cavern; strong optional mid-level variant plate for L14/L15 deeper chambers.
- `bg_l6_two_doors.png`, `bg_l7_the_angle_breaks.png`, `bg_l15_climb_to_mefkat.png` — retained unused for future multi-zone level splits.


---

## Full L01–L16 Traversal Pass Update (Post-`7dc394c`)

- See [FULL_L01_L16_VISUAL_TRAVERSAL_AND_ASSET_REQUESTS.md](file:///d:/JAHU%20THE%20TRESURE%20HUNTING%20GAME%20PROJECT%20WITH%20ANTIGRAVITY/AI_BRIDGE/FULL_L01_L16_VISUAL_TRAVERSAL_AND_ASSET_REQUESTS.md) for the complete 44-zone runtime table, exact asset crosswalk, and 11-field prompt pack (`MG-01`..`MG-10`).
- **L05:** Now switches `bg_l5_bent_pyramid.png` (`-100..18`) -> `bg_l7_the_angle_breaks.png` (`18..122`) -> `bg_l6_two_doors.png` (`122+`) via `BackdropLayer.set_zone_backdrop()`.
- **L06:** Preserves `bg_l06_sand_warden_arena.png` (`-100..106`, `L06_ReliefClaw` shifted clear of rear doorway) -> `bg_l6_two_doors.png` (`106+`).
- **L14:** `bg_l17_first_alphabet.png` (`-100..124`) -> `bg_l18_turquoise_cave.png` (`124+`).
- **L15:** `bg_l18_turquoise_cave.png` (`-100..58`) -> `bg_l19_broken_seal.png` (`58+`).
- **L16:** `s1r_l16_cp_1` moved from `x=14.0` to `x=8.0` to clear `SummitOverlook`.
- **Traps & Props:** Straightened `prop_pendulum_blade.png` (`5.08° -> 0.00°`), grounded pendulum crossbar + rear anchor post, removed black `BoxMesh` slab on `FloorSpikeTrap` (replaced with flush slot + `0.42` region crop), grounded `"pressure"` plate + chained `CounterweightSlab`, sandstone falling-stone dust, stone ancient `ClimbableLedge` material, and purged `640,000+` neon-green mipmap bleed pixels across 24 props.


---

## Creator-Supplied Asset Integration & P0 Jashu Scale Consistency

- **Integrated 15 creator assets** from `raw_art/STORY NOVELS/` (removed corner Gemini sparkles, keyed `nour_walk_scan_strip.png` white bg, preserved all existing core sheets & `prop_museum_statue.png`):
  - `assets/comics/season_1/level_09/opening_02.webp` (`s1_l09_opening.json`, sparkle clone-filled).
  - `assets/textures/backgrounds/bg_l11_nile_barge_day.png` (`s1r_l11.json`, daylight lighting parity, switched to `"desert"` biome mode to remove dark night water/rain overlay).
  - `assets/sprites/props/prop_museum_statue_erased.png` (`s1r_l02_hall_of_erased_faces.gd` `ErasedStatue_1..2`).
  - `assets/sprites/props/prop_mine_timber_post.png` (replaced `prop_wood_support.png` crates in `L04, L07, L09, L10, L11, L14`).
  - `assets/sprites/props/prop_claw_marks_wall_decal.png` (`L06` `WardenClueHall` `x=88.5`).
  - `assets/sprites/props/prop_wrapped_figure_mural.png` (`L08` `RedShrine` `x=96.5`).
  - `assets/sprites/props/prop_desert_camp_tent.png` (`L07` `x=16.5`).
  - `assets/sprites/props/prop_vision_golden_cup.png` (`L13` `x=12.8`).
  - `assets/sprites/enemies/boss_kareem_walk_strip.png` + `_meta.json` (wired in `s1r_level_base.gd` L15 ally walk).
  - `assets/sprites/enemies/boss_sand_warden_roar_strip.png` + `_meta.json` (wired in `boss_sand_warden.gd` 4-frame `roar`).
  - `assets/sprites/npcs/nour_walk_strip.png` + `_meta.json`, `khaled_tea_strip.png` + `_meta.json`, plus 3 enemy windup strips (`cultist_brute`, `knife_flanker`, `saboteur_grenadier`) staged cleanly.
- **Skipped duplicate:** `raw_art/prop_museum_statue.png` (`402x1530` green-screen duplicate).
- **Unresolved assets (not supplied):** `B-05` (`boss_gunship_rig_wrecked.png`), `MG-01` (L01 cargo hold interior), `MG-02` (L04 ship vault interior), `MG-03` (flat side-view spike trap), `MG-04` (clean flat side-view pendulum blade), `MG-05` (flat side-view pressure plate), `MG-07` (L08 Red Pyramid exterior), `MG-10` (flat side-view crumbling slab).
- **P0 Jashu Sprite Size Consistency:** Locked `jashu_sheet.png` untouched (SHA256 `484FF2044F2FCE88DED1730FF223B2BDB1577FCC99AE50146B8FD25F6DACC7D3`). Root cause: non-upright frames in the locked atlas were packed to fill cell height (`wall_run` `1.241x`, `jump` `1.287x`, `fall` `1.309x`, `dodge` `1.338x` anatomical mass vs `idle[0]`), compounded by `_pulse_squash(0.88, 1.14)` and `camera_wall_run_z_offset = 13.0` vs `11.5`. Added `ANIM_VISUAL_SCALE_NORM` in `Jashu.gd`, clamped `_pulse_squash` to `±1.5%`, and unified `camera_wall_run_z_offset = 11.5` in `resources/tuning_config.gd`.
- **Proof sheets:** [jashu_scale_consistency_before_after.png](file:///d:/JAHU%20THE%20TRESURE%20HUNTING%20GAME%20PROJECT%20WITH%20ANTIGRAVITY/AI_BRIDGE/VISUAL_REVIEW/jashu_scale_consistency_before_after.png), [jashu_10_states_live_sheet.png](file:///d:/JAHU%20THE%20TRESURE%20HUNTING%20GAME%20PROJECT%20WITH%20ANTIGRAVITY/AI_BRIDGE/VISUAL_REVIEW/jashu_10_states_live_sheet.png), [creator_assets_integrated_sheet.png](file:///d:/JAHU%20THE%20TRESURE%20HUNTING%20GAME%20PROJECT%20WITH%20ANTIGRAVITY/AI_BRIDGE/VISUAL_REVIEW/creator_assets_integrated_sheet.png).
