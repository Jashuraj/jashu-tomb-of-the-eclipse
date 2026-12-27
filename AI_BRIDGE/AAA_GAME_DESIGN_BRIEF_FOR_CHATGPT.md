# JASHU: TOMB OF THE ECLIPSE — AAA Game Design, Prop, Background & Music Brief for ChatGPT

**Purpose:** Complete factual inventory of all current props, backgrounds, music tracks, and L01–L16 level designs so ChatGPT can author an AAA-grade expansion: longer multi-loop chapters (20–45 min target), richer scene-by-scene storytelling & environmental dressing, HD original backgrounds, and unique per-level orchestral music stems.
**Baseline Commit:** `099b25a` (`ai/season1-production`) | **Engine:** Godot `4.7.2` (`gl_compatibility`)
**Hard Protections:** NEVER access `data/levels/s1_l02.json` (`D08`). Keep `assets/sprites/player/jashu_sheet.png` bit-for-bit locked. Keep `assets/audio/generated_s1/` decommissioned (`T-034`). Keep `user_approved: false`. Mummy Lock: zero physical mummies before L14. Rashid (L12) and Kareem (L16) survive non-lethally. Crate 09 stays sealed all Season 1 (3 knocks L01, 1 knock L02, 3 echo knocks L16 only). Exact L16 final question (`D07`).

## 1. Complete Props Inventory (75 PNGs under `assets/sprites/props/`)

| File | Size (px) | Visible BBox (px) | Reboot L03-L16 Uses |
|---|---|---|---|
| `prop_ancient_crate.png` | 768x477 | (5,5)-(763,472) | 3 |
| `prop_blast_shutter_side.png` | 511x560 | (8,8)-(503,552) | 2 |
| `prop_boulder.png` | 918x768 | (0,0)-(918,768) | 2 |
| `prop_brazier.png` | 405x768 | (2,2)-(403,766) | 9 |
| `prop_cell_switch.png` | 471x672 | (6,6)-(465,666) | 0 |
| `prop_checkpoint_lamp.png` | 183x768 | (2,2)-(181,766) | 0 |
| `prop_claw_marks_wall_decal.png` | 481x512 | (0,0)-(481,512) | 1 |
| `prop_climb_chain.png` | 128x512 | (2,0)-(126,512) | 0 |
| `prop_coin.png` | 256x256 | (16,16)-(240,239) | 0 |
| `prop_crane_container_load.png` | 556x512 | (8,8)-(548,504) | 0 |
| `prop_crate_09.png` | 640x388 | (8,8)-(632,380) | 0 |
| `prop_crumbling_slab.png` | 512x160 | (3,5)-(509,76) | 0 |
| `prop_crusher_gate.png` | 520x521 | (8,8)-(512,513) | 0 |
| `prop_desert_camp_tent.png` | 768x465 | (0,0)-(768,465) | 1 |
| `prop_dock_lamp_wall.png` | 362x768 | (7,7)-(355,761) | 2 |
| `prop_escape_van.png` | 768x412 | (5,5)-(763,407) | 1 |
| `prop_exit_zodiac_boat.png` | 768x299 | (4,4)-(764,295) | 2 |
| `prop_grenade_bomb.png` | 447x768 | (7,7)-(440,761) | 0 |
| `prop_hanging_lantern.png` | 256x768 | (0,0)-(256,768) | 1 |
| `prop_iron_gate.png` | 453x768 | (4,5)-(449,763) | 0 |
| `prop_iron_gate_side.png` | 521x560 | (8,8)-(513,552) | 1 |
| `prop_keeper_flame_statue.png` | 594x600 | (8,8)-(586,592) | 0 |
| `prop_keycard.png` | 240x256 | (0,0)-(240,256) | 0 |
| `prop_lane_portal_arch.png` | 495x768 | (3,3)-(492,765) | 0 |
| `prop_lever.png` | 346x384 | (8,8)-(338,376) | 0 |
| `prop_lever_pulled.png` | 345x384 | (8,8)-(337,376) | 0 |
| `prop_loot_chest.png` | 756x643 | (10,10)-(746,633) | 0 |
| `prop_metro_train.png` | 1536x399 | (0,0)-(1536,399) | 1 |
| `prop_mine_cart.png` | 870x768 | (0,0)-(870,768) | 3 |
| `prop_mine_timber_post.png` | 183x768 | (0,0)-(183,768) | 6 |
| `prop_mirror_plate.png` | 432x540 | (8,8)-(424,532) | 1 |
| `prop_mooring_bollard.png` | 585x738 | (6,6)-(579,732) | 2 |
| `prop_museum_statue.png` | 254x768 | (2,2)-(252,766) | 0 |
| `prop_museum_statue_erased.png` | 237x768 | (0,0)-(237,768) | 0 |
| `prop_oath_stone.png` | 317x768 | (2,2)-(315,766) | 0 |
| `prop_obelisk.png` | 327x768 | (0,0)-(327,768) | 3 |
| `prop_padlock.png` | 277x768 | (3,3)-(274,765) | 0 |
| `prop_pendulum_blade.png` | 512x768 | (18,4)-(494,764) | 0 |
| `prop_pressure_plate.png` | 512x160 | (2,91)-(510,160) | 0 |
| `prop_rolling_boulder.png` | 410x447 | (10,10)-(410,437) | 0 |
| `prop_sarcophagus.png` | 750x768 | (0,0)-(750,768) | 2 |
| `prop_shard_1.png` | 249x256 | (2,2)-(247,254) | 0 |
| `prop_shard_2.png` | 244x256 | (2,2)-(242,254) | 0 |
| `prop_shard_3.png` | 237x256 | (2,2)-(235,254) | 0 |
| `prop_shard_4.png` | 247x256 | (2,2)-(245,254) | 0 |
| `prop_shipping_barrels.png` | 609x636 | (6,6)-(603,630) | 6 |
| `prop_signal_relay.png` | 369x540 | (8,8)-(361,532) | 3 |
| `prop_spike_trap.png` | 512x256 | (2,8)-(510,256) | 0 |
| `prop_steam_vent_pipe.png` | 345x384 | (8,8)-(337,376) | 0 |
| `prop_stela.png` | 356x768 | (0,0)-(356,768) | 5 |
| `prop_stone_pillar.png` | 229x768 | (2,2)-(227,766) | 6 |
| `prop_tomb_arch_exit.png` | 712x764 | (10,10)-(702,754) | 7 |
| `prop_tomb_door.png` | 752x768 | (6,7)-(746,761) | 0 |
| `prop_tomb_door_side.png` | 537x560 | (8,8)-(529,552) | 2 |
| `prop_turret.png` | 952x768 | (0,0)-(952,768) | 0 |
| `prop_vision_golden_cup.png` | 345x512 | (0,0)-(345,512) | 1 |
| `prop_wall_relief.png` | 601x750 | (6,6)-(595,744) | 5 |
| `prop_wall_sconce.png` | 334x768 | (6,6)-(328,762) | 2 |
| `prop_wood_support.png` | 768x423 | (3,3)-(765,420) | 0 |
| `prop_workbench.png` | 768x532 | (3,3)-(765,529) | 2 |
| `prop_wrapped_figure_mural.png` | 415x512 | (0,0)-(415,512) | 1 |
| `puzzle_dials/prop_dial_bind.png` | 256x256 | (0,0)-(256,256) | 0 |
| `puzzle_dials/prop_dial_bird.png` | 256x256 | (0,0)-(256,256) | 0 |
| `puzzle_dials/prop_dial_chisel.png` | 256x256 | (0,0)-(256,256) | 0 |
| `puzzle_dials/prop_dial_crown.png` | 256x256 | (0,0)-(256,256) | 0 |
| `puzzle_dials/prop_dial_empty_face.png` | 256x256 | (0,0)-(256,256) | 0 |
| `puzzle_dials/prop_dial_iron.png` | 256x256 | (0,0)-(256,256) | 0 |
| `puzzle_dials/prop_dial_keycard.png` | 256x256 | (0,0)-(256,256) | 0 |
| `puzzle_dials/prop_dial_reset.png` | 256x256 | (0,0)-(256,256) | 0 |
| `puzzle_dials/prop_dial_scale.png` | 256x256 | (0,0)-(256,256) | 0 |
| `puzzle_dials/prop_dial_scarab.png` | 256x256 | (0,0)-(256,256) | 0 |
| `puzzle_dials/prop_dial_seal.png` | 256x256 | (0,0)-(256,256) | 0 |
| `puzzle_dials/prop_dial_sun.png` | 256x256 | (0,0)-(256,256) | 0 |
| `puzzle_dials/prop_dial_weight.png` | 256x256 | (0,0)-(256,256) | 0 |
| `puzzle_dials/prop_dial_weld.png` | 256x256 | (0,0)-(256,256) | 0 |

## 2. Complete Backgrounds Inventory (26 PNGs under `assets/textures/backgrounds/`)

| File | Size (px) | Size (MB) | Used In Reboot Levels |
|---|---|---|---|
| `bg_l01_cargo_hold_interior.png` | 1920x1080 | 3.39 | L01 |
| `bg_l04_ship_vault_interior.png` | 1920x1080 | 3.28 | L04 |
| `bg_l06_sand_warden_arena.png` | 1920x1080 | 2.90 | L06 |
| `bg_l08_red_pyramid_exterior.png` | 1920x1080 | 3.62 | L08 |
| `bg_l10_aswan_quarry.png` | 1920x1080 | 3.26 | L09 |
| `bg_l10_gunship_rig_arena.png` | 1920x1080 | 3.65 | L10 |
| `bg_l11_nile_barge_day.png` | 1920x1080 | 3.36 | L11 |
| `bg_l11_pink_stone_echo.png` | 1920x1080 | 3.16 | unused/legacy |
| `bg_l12_barge_on_nile.png` | 1920x1080 | 2.49 | unused/legacy |
| `bg_l13_quarry_kiln.png` | 1920x1080 | 2.88 | unused/legacy |
| `bg_l14_granite_cage.png` | 1920x1080 | 3.35 | L12 |
| `bg_l15_climb_to_mefkat.png` | 1920x1080 | 3.08 | unused/legacy |
| `bg_l16_forest_of_stones.png` | 1920x1080 | 3.00 | L13 |
| `bg_l17_first_alphabet.png` | 1920x1080 | 3.07 | L14 |
| `bg_l18_turquoise_cave.png` | 1920x1080 | 3.11 | L14, L15 |
| `bg_l19_broken_seal.png` | 1920x1080 | 2.93 | L15 |
| `bg_l1_pier_nine.png` | 1920x1080 | 3.00 | L01 |
| `bg_l20_oath_stone.png` | 1920x1080 | 2.33 | L16 |
| `bg_l2_cairo_museum.png` | 1920x1080 | 3.10 | L02 |
| `bg_l3_viaduct_chase.png` | 1920x1080 | 2.77 | L03 |
| `bg_l4_auction_ship.png` | 1920x1080 | 2.61 | L04 |
| `bg_l5_bent_pyramid.png` | 1920x1080 | 2.73 | L05 |
| `bg_l6_two_doors.png` | 1920x1080 | 3.01 | L05, L06 |
| `bg_l7_the_angle_breaks.png` | 1920x1080 | 2.94 | L05 |
| `bg_l8_red_dust_workbench.png` | 1920x1080 | 3.00 | L07 |
| `bg_l9_red_pyramid.png` | 1920x1080 | 3.13 | L08 |

## 3. Complete Music Tracks Inventory (`assets/audio/music/*.ogg`)

| File | Size (MB) | Quality Note | Assigned In `score_manifest.json` |
|---|---|---|---|
| `boss_duel_finale.ogg` | 4.02 | FULL STUDIO (2-4 min) | L12 cmb, L16 cmb |
| `boss_gunship_rig.ogg` | 0.16 | TINY SYNTH LOOP (<0.3 MB — REPLACE!) | unassigned / menu / L01-L02 |
| `boss_rashid.ogg` | 0.16 | TINY SYNTH LOOP (<0.3 MB — REPLACE!) | unassigned / menu / L01-L02 |
| `boss_sand_warden.ogg` | 3.63 | FULL STUDIO (2-4 min) | L06 cmb, L10 cmb, L15 cmb |
| `l10_aswan_quarry.ogg` | 2.93 | FULL STUDIO (2-4 min) | L09 exp, L10 exp |
| `l11_barge_combat.ogg` | 0.13 | TINY SYNTH LOOP (<0.3 MB — REPLACE!) | unassigned / menu / L01-L02 |
| `l12_nile_barge.ogg` | 3.30 | FULL STUDIO (2-4 min) | L11 exp |
| `l12_prison_explore.ogg` | 0.11 | TINY SYNTH LOOP (<0.3 MB — REPLACE!) | unassigned / menu / L01-L02 |
| `l13_sinai_combat.ogg` | 0.14 | TINY SYNTH LOOP (<0.3 MB — REPLACE!) | unassigned / menu / L01-L02 |
| `l14_mine_combat.ogg` | 0.17 | TINY SYNTH LOOP (<0.3 MB — REPLACE!) | unassigned / menu / L01-L02 |
| `l15_shrine_combat.ogg` | 0.16 | TINY SYNTH LOOP (<0.3 MB — REPLACE!) | unassigned / menu / L01-L02 |
| `l15_sinai_cliff.ogg` | 2.86 | FULL STUDIO (2-4 min) | L13 exp |
| `l16_summit_approach.ogg` | 0.11 | TINY SYNTH LOOP (<0.3 MB — REPLACE!) | unassigned / menu / L01-L02 |
| `l17_turquoise_tombs.ogg` | 3.42 | FULL STUDIO (2-4 min) | L14 exp, L15 exp |
| `l1_harbor_combat.ogg` | 2.69 | FULL STUDIO (2-4 min) | unassigned / menu / L01-L02 |
| `l1_harbor_explore.ogg` | 2.84 | FULL STUDIO (2-4 min) | L03 exp |
| `l2_museum_combat.ogg` | 4.78 | FULL STUDIO (2-4 min) | L04 cmb, L05 cmb, L08 cmb, L14 cmb |
| `l2_museum_explore.ogg` | 2.91 | FULL STUDIO (2-4 min) | unassigned / menu / L01-L02 |
| `l3_viaduct_chase.ogg` | 3.02 | FULL STUDIO (2-4 min) | L03 cmb, L09 cmb |
| `l4_auction_combat.ogg` | 2.72 | FULL STUDIO (2-4 min) | L11 cmb |
| `l4_auction_explore.ogg` | 2.72 | FULL STUDIO (2-4 min) | L04 exp |
| `l5_pyramid_combat.ogg` | 0.14 | TINY SYNTH LOOP (<0.3 MB — REPLACE!) | unassigned / menu / L01-L02 |
| `l5_pyramid_explore.ogg` | 4.72 | FULL STUDIO (2-4 min) | L05 exp |
| `l6_crypt_explore.ogg` | 2.12 | FULL STUDIO (2-4 min) | L06 exp, L07 cmb, L12 exp |
| `l7_bent_interior.ogg` | 2.35 | FULL STUDIO (2-4 min) | L07 exp, L13 cmb |
| `l8_red_pyramid_combat.ogg` | 0.15 | TINY SYNTH LOOP (<0.3 MB — REPLACE!) | unassigned / menu / L01-L02 |
| `l9_obelisk_combat.ogg` | 0.14 | TINY SYNTH LOOP (<0.3 MB — REPLACE!) | unassigned / menu / L01-L02 |
| `l9_red_kiln.ogg` | 3.29 | FULL STUDIO (2-4 min) | L08 exp |
| `theme_mind_room.ogg` | 3.44 | FULL STUDIO (2-4 min) | L16 exp |
| `theme_title.ogg` | 3.60 | FULL STUDIO (2-4 min) | unassigned / menu / L01-L02 |

## 4. Current Level-by-Level Design Inventory (L01-L16)

- **L01 — Rain on Pier Nine (`s1r_l01_pier_nine.tscn`):** Bespoke harbour pilot (Alexandria Pier 9 + cargo hold interior). Timed dock traversal, Crate 09 carry/drop tutorial, combat, crane containers, modern twin-LED relay, swinging chains, sniper towers, 3 knocks.
- **L02 — Hall of Erased Faces (`s1r_l02_hall_of_erased_faces.tscn`):** Bespoke Cairo Museum visual benchmark. Unobstructed statues/sphinxes, Crate 09 pallet & 1 knock, archive lift, dolly cargo, 9 m real pit wall-run, crumbling slab, 4 carved medallions (`RESET`/`CROWN`/`CHISEL`/`EMPTY_FACE`), grounded gates, braced gantries.

### L03 — THE NIGHT VIADUCT (Cairo Metro Viaduct)
- **Length:** `314 m` | **Objective:** `CHASE THE STOLEN MANIFEST` | **Ending Q:** "Who is selling the king's secret tonight?"
- **Backdrops:** `['bg_l3_viaduct_chase.png']` | **Music:** exp=`l1_harbor_explore.ogg`, cmb=`l3_viaduct_chase.ogg`
- **Floors (6):** Platform9_Approach(-3-34,y=0.0), TrainRoof_Crossing(38-62,y=0.0), SignalCabin_Deck(74-116,y=0.0), Switchyard_Trench(116-176,y=-1.2), ExpressRoof_Chase(180-224,y=0.8), Manifest_Platform(224-314,y=0.0)
- **Mechanics:** wall_runs=2, ledges=4, chains=3, unstable=3, gates=3, levers=2, puzzles=[]
- **Traps (5):** `{'spikes': 2, 'falling_stone': 2, 'pendulum': 1}` | **Checkpoints:** 4 | **Props:** 16
- **Enemies (13):** `{'smuggler_melee': 2, 'ironwing_shield': 4, 'ironwing_rifle': 3, 'knife_flanker': 4}` | **NPCs:** [] | **Chests:** 4 | **Coins:** 240
- **Story Beats (3):** x=6.0 Nour: "Shipping records show the stolen manifest left on tonight's viaduct tr"; x=77.0 Jashu: "Iron Wing guards locked the express car. Hit the signal lever ahead."; x=274.0 Jashu: "Got the manifest! It names Kareem's auction barge on the Nile."

### L04 — THE AUCTION SHIP (Nile River)
- **Length:** `320 m` | **Objective:** `FIND SHARD 1 ON THE SHIP` | **Ending Q:** "Why does Kareem fear this old stone?"
- **Backdrops:** `['bg_l4_auction_ship.png', 'bg_l04_ship_vault_interior.png', 'bg_l4_auction_ship.png', 'bg_l04_ship_vault_interior.png']` | **Music:** exp=`l4_auction_explore.ogg`, cmb=`l2_museum_combat.ogg`
- **Floors (7):** SternBoarding_Deck(-3-44,y=0.4), CraneRigging_Takeoff(48-50,y=0.0), CraneRigging_Lane(57-82,y=0.0), Auction_Hold(86-122,y=0.4), Ballast_Crawlspace(122-184,y=0.0), Winch_Gallery(190-226,y=1.2), NesuNakht_Vault(232-320,y=0.4)
- **Mechanics:** wall_runs=2, ledges=3, chains=3, unstable=5, gates=3, levers=1, puzzles=[('l04_cargo_lock', ['seal', 'crown'])]
- **Traps (5):** `{'pendulum': 2, 'fumes': 1, 'spikes': 1, 'falling_stone': 1}` | **Checkpoints:** 4 | **Props:** 12
- **Enemies (11):** `{'breacher_shotgun': 3, 'knife_flanker': 3, 'ironwing_shield': 3, 'smuggler_melee': 2}` | **NPCs:** ['Kareem'] | **Chests:** 5 | **Coins:** 215
- **Story Beats (2):** x=6.0 Jashu: "The manifest pointed right here. Shard 1 is locked in Kareem's cargo v"; x=279.0 Nour: "That clay tag reads Nesu-Nakht! And Kareem just ran — he looked terrif"

### L05 — THE BENT PASSAGE (Bent Pyramid, Dahshur)
- **Length:** `320 m` | **Objective:** `USE WEIGHT SHIFT TO CROSS` | **Ending Q:** "What is hidden behind the stone wall?"
- **Backdrops:** `['bg_l5_bent_pyramid.png', 'bg_l7_the_angle_breaks.png', 'bg_l6_two_doors.png']` | **Music:** exp=`l5_pyramid_explore.ogg`, cmb=`l2_museum_combat.ogg`
- **Floors (9):** BentEntry(-3-36,y=0.0), BentMid(46-78,y=0.0), BentSealDeck(88-122,y=0.0), BentApproach_Chamber(122-153,y=0.0), CorbelledSqueeze_Deck(156-184,y=0.55), HiddenSeal_Landing(187-214,y=0.0), LimestoneDrop_Takeoff(226-245,y=0.0), BentExit_Gallery(253-289,y=0.0), HiddenThreshold_Deck(289-320,y=0.4)
- **Mechanics:** wall_runs=2, ledges=3, chains=2, unstable=6, gates=4, levers=2, puzzles=[('l05_counterweight_puzzle', ['sun', 'scale', 'weight'])]
- **Traps (7):** `{'spikes': 3, 'pendulum': 2, 'falling_stone': 1, 'boulder': 1}` | **Checkpoints:** 4 | **Props:** 17
- **Enemies (12):** `{'scarab_swarm': 4, 'saboteur_grenadier': 1, 'smuggler_melee': 3, 'ironwing_rifle': 2, 'cultist_brute': 2}` | **NPCs:** [] | **Chests:** 4 | **Coins:** 315
- **Story Beats (2):** x=7.0 Nour: "Kareem's Dahshur map marks steep stone ahead. Use Weight Shift [Q] to "; x=94.0 Jashu: "Fresh air leaks through that hidden seal. Something big is behind this"

### L06 — THE SAND WARDEN (Bent Pyramid — Boss Arena)
- **Length:** `304 m` | **Objective:** `DEFEAT THE SAND WARDEN` | **Ending Q:** "What is hiding deeper inside the tomb?"
- **Backdrops:** `['bg_l06_sand_warden_arena.png', 'bg_l6_two_doors.png']` | **Music:** exp=`l6_crypt_explore.ogg`, cmb=`boss_sand_warden.ogg`
- **Floors (9):** WardenEntry(-3-26,y=0.0), WardenArena(26-78,y=0.0), WardenClueHall(78-106,y=0.0), QuarryVault_Approach(106-135,y=0.0), WardenHall_Terrace(138-171,y=0.45), DeepCrypt_Threshold(174-198,y=0.0), ChasmBrink_Takeoff(210-226,y=0.0), ClueShaft_Bridge(234-264,y=0.35), SanctumExit_Deck(264-304,y=0.0)
- **Mechanics:** wall_runs=1, ledges=4, chains=1, unstable=3, gates=3, levers=1, puzzles=[]
- **Traps (6):** `{'spikes': 3, 'pendulum': 1, 'falling_stone': 1, 'boulder': 1}` | **Checkpoints:** 4 | **Props:** 16
- **Enemies (10):** `{'boss_sand_warden': 1, 'scarab_swarm': 5, 'cultist_brute': 2, 'ironwing_rifle': 2}` | **NPCs:** [] | **Chests:** 4 | **Coins:** 305
- **Story Beats (2):** x=28.0 Jashu: "Watch its shield slam — wait for the amber spark to deflect!"; x=84.0 Jashu: "Look at those deep claw marks inside sealed rock... no tool carved tha"

### L07 — THE RED DUST WORKBENCH (Red Pyramid Camp)
- **Length:** `160 m` | **Objective:** `LEARN COLD-WELD AT CAMP` | **Ending Q:** "Why is Khaled so afraid of the old iron?"
- **Backdrops:** `['bg_l8_red_dust_workbench.png']` | **Music:** exp=`l7_bent_interior.ogg`, cmb=`l6_crypt_explore.ogg`
- **Floors (3):** CampFloor(-3-96,y=0.0), TrainingSpur_Approach(96-124,y=0.0), MaintenanceSpur_Deck(124-160,y=0.35)
- **Mechanics:** wall_runs=0, ledges=1, chains=1, unstable=0, gates=1, levers=0, puzzles=[('l07_cold_weld_bench', ['iron', 'weld', 'bind'])]
- **Traps (0):** `{}` | **Checkpoints:** 3 | **Props:** 11
- **Enemies (3):** `{'scarab_swarm': 1, 'knife_flanker': 1, 'smuggler_melee': 1}` | **NPCs:** ['Nour', 'Khaled'] | **Chests:** 3 | **Coins:** 175
- **Story Beats (2):** x=11.0 Nour: "Those claw rubbings from the Warden's chamber don't match iron or ston"; x=53.0 Old Khaled: "Don't pass me bare Dahshur iron, Jashu. Keep it wrapped and keep your "

### L08 — FORTY-THREE DEGREES (Red Pyramid)
- **Length:** `322 m` | **Objective:** `RECOVER HEART SCARAB SHARD 2` | **Ending Q:** "Why was this warning carved backwards?"
- **Backdrops:** `['bg_l08_red_pyramid_exterior.png', 'bg_l9_red_pyramid.png']` | **Music:** exp=`l9_red_kiln.ogg`, cmb=`l2_museum_combat.ogg`
- **Floors (9):** RedEntry(-3-52,y=0.0), RedBridge(56-92,y=0.0), RedShrine(92-124,y=0.0), ObliqueBridge_Chamber(124-151,y=0.0), ReliefThreshold_Deck(154-182,y=0.0), ReversedHall_Landing(186-216,y=0.5), SandstoneShaft_Takeoff(228-248,y=0.0), SpellChamber_Walk(256-292,y=0.45), RedExit_Terrace(292-322,y=0.0)
- **Mechanics:** wall_runs=2, ledges=3, chains=1, unstable=4, gates=3, levers=1, puzzles=[('l08_reversed_puzzle', ['seal', 'crown', 'bird'])]
- **Traps (8):** `{'spikes': 3, 'pendulum': 3, 'falling_stone': 1, 'boulder': 1}` | **Checkpoints:** 4 | **Props:** 17
- **Enemies (12):** `{'cultist_brute': 3, 'saboteur_grenadier': 3, 'ironwing_rifle': 1, 'scarab_swarm': 2, 'ironwing_shield': 3}` | **NPCs:** [] | **Chests:** 4 | **Coins:** 315
- **Story Beats (2):** x=8.0 Nour: "That old iron came straight from this Red Pyramid room. Khaled went si"; x=93.0 Nour: "Look at Spell 30B on the back of Shard 2 — it's carved backwards!"

### L09 — THE UNFINISHED OBELISK (Aswan Granite Quarry)
- **Length:** `320 m` | **Objective:** `DISABLE QUARRY TURRETS` | **Ending Q:** "What are they building with this stone?"
- **Backdrops:** `['bg_l10_aswan_quarry.png']` | **Music:** exp=`l10_aswan_quarry.ogg`, cmb=`l3_viaduct_chase.ogg`
- **Floors (8):** QuarryStart(-3-44,y=0.0), QuarryDeck(58-122,y=0.0), CutStone_Trench(122-155,y=0.0), ObeliskHaul_Lane(158-185,y=0.6), TurretRidge_Deck(188-214,y=0.0), GraniteCut_Takeoff(226-241,y=0.0), HaulLine_Deck(250-280,y=0.0), QuarryExit_Landing(280-320,y=0.3)
- **Mechanics:** wall_runs=2, ledges=3, chains=2, unstable=4, gates=3, levers=2, puzzles=[]
- **Traps (8):** `{'turret': 2, 'boulder': 2, 'spikes': 2, 'pendulum': 1, 'falling_stone': 1}` | **Checkpoints:** 4 | **Props:** 11
- **Enemies (12):** `{'breacher_shotgun': 3, 'ironwing_shield': 3, 'ironwing_rifle': 4, 'saboteur_grenadier': 2}` | **NPCs:** [] | **Chests:** 5 | **Coins:** 315
- **Story Beats (2):** x=7.0 Nour: "Those flipped stone shipments track right into Aswan Quarry. Watch the"; x=62.0 Jashu: "Massive cut blocks staged for a hidden vault... someone rich is paying"

### L10 — IRON WING DOWN (Aswan Quarry — Gunship Pit)
- **Length:** `318 m` | **Objective:** `DISABLE PYLON & DOWN THE GUNSHIP RIG` | **Ending Q:** "Who sent this machine to guard the quarry?"
- **Backdrops:** `['bg_l10_gunship_rig_arena.png']` | **Music:** exp=`l10_aswan_quarry.ogg`, cmb=`boss_sand_warden.ogg`
- **Floors (10):** GunshipEntry(-3-24,y=0.0), GunshipArena_West(24-30,y=0.0), GunshipArena(38-84,y=0.0), GunshipEscapeDeck(106-120,y=0.0), RigGantry_West(120-148,y=0.0), WreckageSpan_Deck(152-180,y=0.5), EscapeSpur_Landing(184-212,y=0.0), CliffDrop_Takeoff(224-243,y=0.0), Derailment_Bridge(252-285,y=0.3), QuarryEscape_Deck(285-318,y=0.0)
- **Mechanics:** wall_runs=2, ledges=3, chains=2, unstable=8, gates=3, levers=2, puzzles=[]
- **Traps (7):** `{'turret': 1, 'falling_stone': 2, 'spikes': 2, 'pendulum': 1, 'boulder': 1}` | **Checkpoints:** 4 | **Props:** 12
- **Enemies (10):** `{'boss_gunship_rig': 1, 'ironwing_shield': 2, 'ironwing_rifle': 3, 'breacher_shotgun': 2, 'cultist_brute': 2}` | **NPCs:** [] | **Chests:** 4 | **Coins:** 330
- **Story Beats (3):** x=18.0 Jashu: "Kill that support turret from the power switch before jumping into the"; x=26.5 Jashu: "Gunship overhead! Use the chains and shoot it during the red flare!"; x=107.0 Nour: "That radio tag isn't local — its funding seal came straight out of Cai"

### L11 — PINK STONE ECHO (Pink Granite Nile Barge)
- **Length:** `318 m` | **Objective:** `SURVIVE BARGE & BREAK THE FALSE MEMORY` | **Ending Q:** "Why did Kareem save the man he was chasing?"
- **Backdrops:** `['bg_l11_nile_barge_day.png']` | **Music:** exp=`l12_nile_barge.ogg`, cmb=`l4_auction_combat.ogg`
- **Floors (9):** PinkDeckA(-3-41,y=0.0), PinkDeckA_Bow(50-54,y=0.0), PinkDeckB(58-120,y=0.0), BargeHull_Midship(120-150,y=0.0), EchoThreshold_Deck(154-186,y=0.35), EvidenceGallery_Landing(189-212,y=0.0), SternHull_Takeoff(224-239,y=0.0), RiverDrop_Walk(247-283,y=0.0), RockfallEscape_Deck(283-318,y=0.5)
- **Mechanics:** wall_runs=2, ledges=3, chains=2, unstable=4, gates=3, levers=1, puzzles=[]
- **Traps (7):** `{'falling_stone': 3, 'spikes': 2, 'pendulum': 1, 'boulder': 1}` | **Checkpoints:** 4 | **Props:** 14
- **Enemies (13):** `{'knife_flanker': 4, 'ironwing_rifle': 3, 'breacher_shotgun': 3, 'smuggler_melee': 3}` | **NPCs:** ['Kareem'] | **Chests:** 5 | **Coins:** 305
- **Story Beats (2):** x=8.0 Jashu: "That radio order came from Cairo. Check the dry pink granite ahead."; x=72.0 Kareem: "Get down! That rock's loose! Touch the dry stone — the memory they fed"

### L12 — THE CAPTAIN'S DECREE (Granite Prison)
- **Length:** `312 m` | **Objective:** `FREE WORKERS & DISARM RASHID` | **Ending Q:** "How long has Tariq been lying to Jashu?"
- **Backdrops:** `['bg_l14_granite_cage.png']` | **Music:** exp=`l6_crypt_explore.ogg`, cmb=`boss_duel_finale.ogg`
- **Floors (9):** PrisonCells(-3-36,y=0.0), PrisonYard(36-92,y=0.0), PrisonExit(92-114,y=0.0), PrisonService_Entry(114-146,y=0.0), DrainageTrench_Deck(150-180,y=0.0), YardControl_Landing(184-206,y=0.4), DrainageShaft_Takeoff(218-236,y=0.0), DefenseCorridor_Deck(245-275,y=0.45), CaptureExit_Deck(275-312,y=0.0)
- **Mechanics:** wall_runs=1, ledges=2, chains=1, unstable=3, gates=4, levers=2, puzzles=[]
- **Traps (6):** `{'spikes': 3, 'pendulum': 1, 'falling_stone': 1, 'boulder': 1}` | **Checkpoints:** 4 | **Props:** 14
- **Enemies (10):** `{'boss_rashid': 1, 'ironwing_shield': 2, 'knife_flanker': 3, 'ironwing_rifle': 2, 'cultist_brute': 2}` | **NPCs:** ['Quarry Worker 1', 'Quarry Worker 2', 'Quarry Worker 3'] | **Chests:** 4 | **Coins:** 315
- **Story Beats (2):** x=16.0 Quarry Worker 1: "Captain Rashid keeps the kill orders! Pull that lever to open our cell"; x=40.0 Captain Rashid: "You should have stopped asking questions, scout."

### L13 — THE BITTER CUP (Sinai Forest of Stones)
- **Length:** `312 m` | **Objective:** `CROSS THE STONES TO THE MINE` | **Ending Q:** "Why did Jashu see the golden cup?"
- **Backdrops:** `['bg_l16_forest_of_stones.png']` | **Music:** exp=`l15_sinai_cliff.ogg`, cmb=`l7_bent_interior.ogg`
- **Floors (8):** SinaiCamp(-3-46,y=0.0), SinaiRidge(52-114,y=0.0), StandingStone_Path(114-142,y=0.0), CupVision_Terrace(145-174,y=0.55), ExposedRidge_Deck(177-206,y=0.2), CliffShadow_Takeoff(218-233,y=0.0), RidgeRun_Walk(242-275,y=0.0), SinaiReturn_Deck(275-312,y=0.35)
- **Mechanics:** wall_runs=1, ledges=3, chains=1, unstable=4, gates=2, levers=1, puzzles=[]
- **Traps (7):** `{'falling_stone': 2, 'pendulum': 2, 'spikes': 2, 'boulder': 1}` | **Checkpoints:** 4 | **Props:** 16
- **Enemies (12):** `{'ironwing_rifle': 3, 'scarab_swarm': 3, 'saboteur_grenadier': 4, 'cultist_brute': 2}` | **NPCs:** ['Khaled'] | **Chests:** 4 | **Coins:** 300
- **Story Beats (2):** x=14.0 Old Khaled: "Drink up, boy. The Sinai night turns cold... wait — why are you starin"; x=52.0 Jashu: "My head is spinning... I just saw a golden banquet cup and wrapped sha"

### L14 — THE FIRST ALPHABET (Turquoise Mines)
- **Length:** `322 m` | **Objective:** `TAKE SHARD 3 & ESCAPE` | **Ending Q:** "What else has woken up beneath the mine?"
- **Backdrops:** `['bg_l17_first_alphabet.png', 'bg_l18_turquoise_cave.png']` | **Music:** exp=`l17_turquoise_tombs.ogg`, cmb=`l2_museum_combat.ogg`
- **Floors (9):** MineStart(-3-46,y=0.0), MineWard(50-94,y=0.0), MineEscape(98-124,y=0.0), MineGallery_West(124-154,y=0.0), WardSeal_Chamber(157-188,y=0.4), CrystalBridge_Deck(191-216,y=0.0), TurquoiseShaft_Takeoff(228-247,y=0.0), MineRail_Walk(255-291,y=0.5), HuskEscape_Deck(291-322,y=0.0)
- **Mechanics:** wall_runs=2, ledges=2, chains=1, unstable=5, gates=3, levers=1, puzzles=[('l14_alphabet', ['bird', 'crown', 'seal'])]
- **Traps (6):** `{'boulder': 2, 'spikes': 2, 'pendulum': 1, 'falling_stone': 1}` | **Checkpoints:** 4 | **Props:** 16
- **Enemies (11):** `{'linen_husk': 8, 'scarab_swarm': 3}` | **NPCs:** [] | **Chests:** 4 | **Coins:** 325
- **Story Beats (2):** x=7.0 Jashu: "Cold air pours from these turquoise tunnels. Old letters glow right of"; x=76.0 Jashu: "The ward just snapped — something wrapped in linen just stood up!"

### L15 — THE BROKEN SEAL (Inner Turquoise Shrine)
- **Length:** `322 m` | **Objective:** `TAKE SHARD 4 & ALLY WITH KAREEM` | **Ending Q:** "What will the Oath Stone show us?"
- **Backdrops:** `['bg_l18_turquoise_cave.png', 'bg_l19_broken_seal.png']` | **Music:** exp=`l17_turquoise_tombs.ogg`, cmb=`boss_sand_warden.ogg`
- **Floors (8):** ShrineEntry(-3-54,y=0.0), ShrineInner(58-124,y=0.0), ShrineVestibule_Entry(124-156,y=0.0), CrawlerGallery_Deck(159-186,y=0.0), GuardianBridge_Landing(189-216,y=0.45), ShrineChasm_Takeoff(228-243,y=0.0), BrokenSeal_Walk(251-281,y=0.35), ShardChamber_Exit(281-322,y=0.0)
- **Mechanics:** wall_runs=1, ledges=3, chains=2, unstable=4, gates=3, levers=1, puzzles=[('l15_shrine_lock', ['keycard', 'scarab', 'seal'])]
- **Traps (8):** `{'fumes': 2, 'spikes': 3, 'pendulum': 1, 'falling_stone': 1, 'boulder': 1}` | **Checkpoints:** 4 | **Props:** 16
- **Enemies (12):** `{'tomb_crawler': 5, 'khopesh_guardian': 3, 'linen_husk': 2, 'ironwing_rifle': 2}` | **NPCs:** ['Kareem'] | **Chests:** 5 | **Coins:** 305
- **Story Beats (2):** x=8.0 Jashu: "More dead waking inside the shrine... stay close, Kareem."; x=100.0 Jashu: "Dr. Tariq's museum keycards... right here beside Shard 4."

### L16 — THE OATH STONE (Oath Stone Summit)
- **Length:** `124 m` | **Objective:** `FACE KAREEM & TOUCH THE OATH STONE` | **Ending Q:** "Can Nour and Kareem save Jashu before the mountain closes?"
- **Backdrops:** `['bg_l20_oath_stone.png']` | **Music:** exp=`theme_mind_room.ogg`, cmb=`boss_duel_finale.ogg`
- **Floors (4):** SummitStart(-3-20,y=0.0), SummitTakeoff_Ledge(28-30,y=0.0), SummitArena(38-92,y=0.0), SummitOath(92-124,y=0.0)
- **Mechanics:** wall_runs=1, ledges=1, chains=0, unstable=2, gates=1, levers=0, puzzles=[]
- **Traps (1):** `{'falling_stone': 1}` | **Checkpoints:** 2 | **Props:** 7
- **Enemies (4):** `{'boss_kareem': 1, 'linen_husk': 1, 'tomb_crawler': 1, 'khopesh_guardian': 1}` | **NPCs:** ['Nour'] | **Chests:** 3 | **Coins:** 130
- **Story Beats (3):** x=11.0 Nour: "All four shards hum together. Kareem waits on the summit shelf."; x=44.0 Kareem: "Show me you're ready for what Tariq buried."; x=106.0 Jashu: "The stone is pulsing... three slow knocks inside the rock."

## 5. What We Need From ChatGPT (AAA Design Expansion Package)

1. **Increase True Game Length (Target 25–45 min per action chapter, 10–15 min hub chapters):** Design multi-wing interconnected loops (keys, shortcuts, vertical balconies, optional relic vaults, environmental storytelling alcoves, stealth/flank lanes, and distinct Act II–IV encounter grammars). Avoid flat linear hallways or HP-sponge padding.
2. **Scene-by-Scene AAA Environmental Storytelling & Prop Placement:** For each room in L03–L16, specify foreground/midground/background composition using the 75 props above (plus call out any genuinely missing bespoke props with dimensions & camera angle).
3. **HD Original Backgrounds (`2560x1080` or `1920x1080` layered parallax):** Audit which of the 26 existing backdrops should be replaced with crisp original parallax plates (far sky, mid architecture, near silhouette) matching the approved comic panels — especially L03, L05, L06, L09, L10, L12, L13, L14, L15, L16.
4. **Unique Per-Level Orchestral Music Specs (16 Explore + 16 Combat/Boss Stems):** Replace all 10 tiny `<0.3 MB` synth loops (`boss_gunship_rig`, `boss_rashid`, `l5_pyramid_combat`, `l8_red_pyramid_combat`, `l9_obelisk_combat`, `l11_barge_combat`, `l12_prison_explore`, `l13_sinai_combat`, `l14_mine_combat`, `l15_shrine_combat`, `l16_summit_approach`) and remove unwanted stem reuse. Provide target BPM, key, instrumentation, loop transition cues, and Suno/Udio/composer prompts for every level.
5. **Dialogue, Pacing & Boss Phase Choreography:** Expand thin 2-beat chapters into rich movie-like micro-scenes (briefings, mid-level discoveries, combat barks, post-boss consequences) matching locked canon `D01–D10` and `user_approved: false`.
6. **Delivery Format:** Commit structured per-level design specs under `AI_BRIDGE/AAA_DESIGN_L03_L16/` (JSON-friendly coordinates + prop tables + music sheet + backdrop prompts) so Antigravity can implement directly without guessing.
