"""Generate data-driven Season 1 Reboot Levels 03-16 JSONs, provisional comics, and .tscn scenes.
Preserves D01-D10, exact approved ending questions, Mummy Lock (<14 zero physical mummies),
four Heart Scarab Shards, and zero modification to protected data/levels/s1_l02.json.
"""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LEVELS_DIR = ROOT / "data" / "season_1_reboot" / "levels"
COMICS_DIR = ROOT / "data" / "season_1_reboot" / "comics"
SCENES_DIR = ROOT / "scenes" / "levels" / "s1_reboot"

LEVELS_DIR.mkdir(parents=True, exist_ok=True)
COMICS_DIR.mkdir(parents=True, exist_ok=True)
SCENES_DIR.mkdir(parents=True, exist_ok=True)

MUMMY_TYPES = {"linen_husk", "tomb_crawler", "khopesh_guardian"}

LEVEL_SPECS = [
    {
        "num": 3, "slug": "the_night_viaduct", "title": "THE NIGHT VIADUCT",
        "location": "Cairo Metro Viaduct", "biome": "viaduct",
        "bg": "res://assets/textures/backgrounds/bg_l3_viaduct_chase.png",
        "floor_tex": "res://assets/textures/viaduct/tex_metro_concrete.png",
        "wall_tex": "res://assets/textures/viaduct/tex_metro_pillar.png",
        "music_e": "res://assets/audio/music/l3_viaduct_chase.ogg",
        "music_c": "res://assets/audio/music/l3_viaduct_chase.ogg",
        "objective": "CHASE THE STOLEN MANIFEST",
        "q": "Who is selling the king's secret tonight?",
        "summary": "Provisional playable route. Shipping records point to a Nile auction barge.",
        "open_lines": [
            ("NARRATOR", "Cairo Museum records point north. Someone is moving stolen files tonight."),
            ("NOUR", "Check the viaduct train roof. The manifest left minutes ago."),
            ("JASHU", "I'll cut across the track and stop whoever holds it."),
        ],
        "end_lines": [
            ("JASHU", "Got the manifest. It names Kareem's barge on the Nile."),
            ("NARRATOR", "Who is selling the king's secret tonight?"),
        ],
        "cp_skin": "METRO_RELAY",
        "floors": [
            {"id": "ViaductEntry", "x_start": -3.0, "x_end": 34.0, "top_y": 0.0, "thickness": 1.2, "style": "floor"},
            {"id": "ViaductMid", "x_start": 38.0, "x_end": 62.0, "top_y": 0.0, "thickness": 1.2, "style": "steel"},
            {"id": "ViaductRunEnd", "x_start": 74.0, "x_end": 116.0, "top_y": 0.0, "thickness": 1.2, "style": "floor"},
        ],
        "unstable": [
            {"id": "TrainRoof_1", "x": 64.0, "y": -0.25, "w": 3.0, "h": 0.65, "delay_s": 0.72, "skin": "train_roof"},
            {"id": "TrainRoof_2", "x": 68.0, "y": -0.25, "w": 3.0, "h": 0.65, "delay_s": 0.72, "skin": "train_roof"},
            {"id": "TrainRoof_3", "x": 71.5, "y": -0.25, "w": 3.0, "h": 0.65, "delay_s": 0.72, "skin": "train_roof"},
        ],
        "wall_runs": [{"id": "ViaductWallRun", "x_start": 33.5, "x_end": 39.0, "base_y": 0.3, "height": 3.6}],
        "ledges": [{"id": "ViaductLedge", "x": 20.0, "y": 2.6, "width_m": 5.0}],
        "chains": [{"id": "ViaductChain", "x": 23.8, "top_y": 6.0, "length_m": 4.0, "linked_ledge_id": "ViaductLedge"}],
        "gates": [{"id": "ViaductGate", "x": 96.0, "y": 1.85, "w": 0.5, "h": 3.7, "style": "iron"}],
        "levers": [{"id": "l03_signal_lever", "x": 80.0, "y": 0.0, "unlocks_gate_id": "ViaductGate", "label": "OPEN SIGNAL GATE"}],
        "enemies": [
            {"id": "l03_smug_1", "archetype": "smuggler_melee", "x": 24.0, "y": 0.12, "hp": 85},
            {"id": "l03_shield_1", "archetype": "ironwing_shield", "x": 48.0, "y": 0.12, "hp": 110},
            {"id": "l03_sniper_1", "archetype": "ironwing_rifle", "x": 54.0, "y": 2.2, "z": -4.0},
            {"id": "l03_flank_1", "archetype": "knife_flanker", "x": 89.0, "y": 0.12, "hp": 75, "gate_unlock_id": "ViaductGate"},
        ],
        "beats": [
            {"id": "l03_b1", "x_trigger": 12.0, "speaker": "Nour (Radio)", "line": "Keep moving. Shield guards patrol the center span."},
            {"id": "l03_b2", "x_trigger": 100.0, "speaker": "Jashu", "line": "Manifest names Kareem's Nile barge."},
        ],
    },
    {
        "num": 4, "slug": "the_auction_ship", "title": "THE AUCTION SHIP",
        "location": "Nile River", "biome": "ship",
        "bg": "res://assets/textures/backgrounds/bg_l4_auction_ship.png",
        "floor_tex": "res://assets/textures/auction_ship/tex_ship_steel_deck.png",
        "wall_tex": "res://assets/textures/auction_ship/tex_ship_hull_panel.png",
        "music_e": "res://assets/audio/music/l4_auction_explore.ogg",
        "music_c": "res://assets/audio/music/l4_auction_combat.ogg",
        "objective": "FIND SHARD 1 ON THE SHIP",
        "q": "Why does Kareem fear this old stone?",
        "summary": "Provisional playable route. Heart Scarab Shard 1 recovered with Nesu-Nakht tag.",
        "open_lines": [
            ("NARRATOR", "The viaduct manifest led straight to a black-market auction ship."),
            ("JASHU", "Kareem is selling something taken from King Nesu-Nakht's past."),
            ("NOUR", "Get the shard before the ship clears the river bend."),
        ],
        "end_lines": [
            ("JASHU", "Kareem dropped the stone and ran. He looked terrified of it."),
            ("NARRATOR", "Why does Kareem fear this old stone?"),
        ],
        "cp_skin": "WINCH_STATION",
        "shard": {"shard_num": 1, "x": 102.0, "y": 1.15, "label": "TAKE SHARD 1/4"},
        "require_shard": True,
        "floors": [
            {"id": "ShipStern", "x_start": -3.0, "x_end": 44.0, "top_y": 0.0, "thickness": 1.2, "style": "steel"},
            {"id": "ShipMid", "x_start": 48.0, "x_end": 82.0, "top_y": 0.0, "thickness": 1.2, "style": "steel"},
            {"id": "ShipVault", "x_start": 86.0, "x_end": 122.0, "top_y": 0.0, "thickness": 1.2, "style": "floor"},
        ],
        "unstable": [
            {"id": "WetPlank_1", "x": 45.8, "y": -0.25, "w": 3.0, "h": 0.65, "delay_s": 0.85, "skin": "wood"},
            {"id": "WetPlank_2", "x": 83.8, "y": -0.25, "w": 3.0, "h": 0.65, "delay_s": 0.85, "skin": "wood"},
        ],
        "ledges": [{"id": "ShipRigLedge", "x": 28.0, "y": 2.6, "width_m": 4.8}],
        "chains": [{"id": "ShipRigChain", "x": 31.6, "top_y": 6.0, "length_m": 4.0, "linked_ledge_id": "ShipRigLedge"}],
        "gates": [{"id": "AuctionVaultGate", "x": 92.0, "y": 1.85, "w": 0.5, "h": 3.7, "style": "iron"}],
        "puzzles": [{"id": "l04_cargo_lock", "x": 88.5, "y": 0.0, "sequence": ["seal", "crown"], "unlocks_gate_id": "AuctionVaultGate", "hint_text": "SEAL -> CROWN", "label": "UNLOCK VAULT"}],
        "npcs": [{"name": "Kareem", "x": 108.0, "y": 0.0}],
        "enemies": [
            {"id": "l04_breacher_1", "archetype": "breacher_shotgun", "x": 30.0, "y": 0.12, "hp": 95},
            {"id": "l04_flank_1", "archetype": "knife_flanker", "x": 58.0, "y": 0.12, "hp": 75},
            {"id": "l04_shield_1", "archetype": "ironwing_shield", "x": 70.0, "y": 0.12, "hp": 115},
        ],
        "beats": [
            {"id": "l04_b1", "x_trigger": 98.0, "speaker": "Kareem", "line": "Leave that shard alone! You don't know what it wakes!"},
        ],
    },
    {
        "num": 5, "slug": "the_bent_passage", "title": "THE BENT PASSAGE",
        "location": "Bent Pyramid, Dahshur", "biome": "desert",
        "bg": "res://assets/textures/backgrounds/bg_l5_bent_pyramid.png",
        "floor_tex": "res://assets/textures/bent_pyramid/tex_pyramid_limestone.png",
        "wall_tex": "res://assets/textures/bent_pyramid/tex_corbelled_stone.png",
        "music_e": "res://assets/audio/music/l5_pyramid_explore.ogg",
        "music_c": "res://assets/audio/music/l1_harbor_combat.ogg",
        "objective": "USE WEIGHT SHIFT TO CROSS",
        "q": "What is hidden behind the stone wall?",
        "summary": "Provisional playable route. Weight Shift learned and hidden chamber seal opened.",
        "open_lines": [
            ("NARRATOR", "Kareem's abandoned map pointed south to the Bent Pyramid at Dahshur."),
            ("JASHU", "These walls are angled steep. Normal running won't hold."),
            ("NOUR", "Try Weight Shift to lock your boots onto the stone."),
        ],
        "end_lines": [
            ("JASHU", "A sealed doorway lies behind the corbelled wall."),
            ("NARRATOR", "What is hidden behind the stone wall?"),
        ],
        "cp_skin": "ANCIENT_STATUE",
        "floors": [
            {"id": "BentEntry", "x_start": -3.0, "x_end": 36.0, "top_y": 0.0, "thickness": 1.2, "style": "floor"},
            {"id": "BentMid", "x_start": 46.0, "x_end": 78.0, "top_y": 0.0, "thickness": 1.2, "style": "floor"},
            {"id": "BentSealDeck", "x_start": 88.0, "x_end": 122.0, "top_y": 0.0, "thickness": 1.2, "style": "floor"},
        ],
        "wall_runs": [
            {"id": "BentSteepWall", "x_start": 35.5, "x_end": 46.5, "base_y": 0.3, "height": 3.8, "weight_shift_required": True},
        ],
        "unstable": [
            {"id": "BentSlab_1", "x": 80.0, "y": -0.25, "w": 3.0, "h": 0.65, "delay_s": 0.78, "skin": "stone"},
            {"id": "BentSlab_2", "x": 83.2, "y": -0.25, "w": 3.0, "h": 0.65, "delay_s": 0.78, "skin": "stone"},
            {"id": "BentSlab_3", "x": 86.2, "y": -0.25, "w": 3.0, "h": 0.65, "delay_s": 0.78, "skin": "stone"},
        ],
        "chains": [{"id": "BentChain", "x": 62.0, "top_y": 6.0, "length_m": 4.2, "variant": "swing"}],
        "gates": [{"id": "BentSealGate", "x": 108.0, "y": 1.9, "w": 0.6, "h": 3.8, "style": "tomb"}],
        "levers": [{"id": "l05_seal_lever", "x": 98.0, "y": 0.0, "unlocks_gate_id": "BentSealGate", "label": "OPEN CHAMBER SEAL"}],
        "enemies": [
            {"id": "l05_scarab_1", "archetype": "scarab_swarm", "x": 22.0, "y": 0.12},
            {"id": "l05_gren_1", "archetype": "saboteur_grenadier", "x": 58.0, "y": 0.12},
            {"id": "l05_smug_1", "archetype": "smuggler_melee", "x": 94.0, "y": 0.12},
        ],
        "beats": [
            {"id": "l05_b1", "x_trigger": 10.0, "speaker": "Nour (Radio)", "line": "Weight Shift is ready. Press [Q] to stick to steep walls.", "unlocks_power": "weight_shift"},
        ],
    },
    {
        "num": 6, "slug": "the_sand_warden", "title": "THE SAND WARDEN",
        "location": "Bent Pyramid — Boss Arena", "biome": "tomb",
        "bg": "res://assets/textures/backgrounds/bg_l6_two_doors.png",
        "floor_tex": "res://assets/textures/two_doors/tex_crypt_floor.png",
        "wall_tex": "res://assets/textures/bent_pyramid/tex_corbelled_stone.png",
        "music_e": "res://assets/audio/music/l6_crypt_explore.ogg",
        "music_c": "res://assets/audio/music/boss_sand_warden.ogg",
        "objective": "DEFEAT THE SAND WARDEN",
        "q": "What is hiding deeper inside the tomb?",
        "summary": "Provisional Boss 1 arena. Deep claw marks carved inside sealed stone (hint #1, zero mummies).",
        "open_lines": [
            ("NARRATOR", "Behind the bent seal waited an ancient guardian carved from limestone."),
            ("JASHU", "Parry the thrust, then shoot during the red sand slam!"),
        ],
        "end_lines": [
            ("JASHU", "Deep claw marks run along the inside of the sealed rock."),
            ("NARRATOR", "What is hiding deeper inside the tomb?"),
        ],
        "cp_skin": "ANCIENT_STATUE",
        "require_boss": True,
        "boss_msg": "The Sand Warden fell. Deep claw marks show along the sealed rock.",
        "floors": [
            {"id": "WardenEntry", "x_start": -3.0, "x_end": 26.0, "top_y": 0.0, "thickness": 1.2, "style": "floor"},
            {"id": "WardenArena", "x_start": 26.0, "x_end": 78.0, "top_y": 0.0, "thickness": 1.4, "style": "floor"},
            {"id": "WardenClueHall", "x_start": 78.0, "x_end": 106.0, "top_y": 0.0, "thickness": 1.2, "style": "floor"},
        ],
        "gates": [{"id": "WardenExitGate", "x": 80.0, "y": 1.9, "w": 0.6, "h": 3.8, "style": "tomb"}],
        "enemies": [
            {"id": "BossSandWarden", "archetype": "boss_sand_warden", "x": 54.0, "y": 0.12, "arena_min_x": 30.0, "arena_max_x": 74.0, "is_boss": True, "boss_title": "THE SAND WARDEN", "gate_unlock_id": "WardenExitGate"},
        ],
        "beats": [
            {"id": "l06_engage", "x_trigger": 30.0, "speaker": "Jashu", "line": "Watch that stone maul! It's waking up!", "triggers_boss": True},
            {"id": "l06_claw", "x_trigger": 88.0, "speaker": "Jashu", "line": "Wait. Claw marks on the inside of a sealed wall. Not a pickaxe."},
        ],
    },
    {
        "num": 7, "slug": "the_red_dust_workbench", "title": "THE RED DUST WORKBENCH",
        "location": "Red Pyramid Camp", "biome": "desert",
        "bg": "res://assets/textures/backgrounds/bg_l8_red_dust_workbench.png",
        "floor_tex": "res://assets/textures/red_pyramid/tex_red_pyramid_stone.png",
        "wall_tex": "res://assets/textures/bent_pyramid/tex_pyramid_limestone.png",
        "music_e": "res://assets/audio/music/l7_bent_interior.ogg",
        "music_c": "res://assets/audio/music/l7_bent_interior.ogg",
        "objective": "LEARN COLD-WELD AT CAMP",
        "q": "Why is Khaled so afraid of the old iron?",
        "summary": "Provisional camp chapter. Cold-Weld unlocked. Old Khaled refuses bare Dahshur iron.",
        "open_lines": [
            ("NARRATOR", "Nour brought rubbings of the claw marks back to the Red Pyramid camp."),
            ("NOUR", "Those grooves don't match iron tools or stone wear."),
            ("OLD KHALED", "Do not touch Dahshur iron with bare hands, Jashu."),
        ],
        "end_lines": [
            ("JASHU", "Khaled stepped back the second the old iron touched the bench."),
            ("NARRATOR", "Why is Khaled so afraid of the old iron?"),
        ],
        "cp_skin": "CAMP_BRAZIER",
        "floors": [
            {"id": "CampFloor", "x_start": -3.0, "x_end": 96.0, "top_y": 0.0, "thickness": 1.2, "style": "floor"},
        ],
        "gates": [{"id": "CampPathGate", "x": 76.0, "y": 1.85, "w": 0.5, "h": 3.7, "style": "iron"}],
        "puzzles": [{"id": "l07_cold_weld_bench", "x": 42.0, "y": 0.0, "sequence": ["iron", "weld", "bind"], "unlocks_gate_id": "CampPathGate", "hint_text": "COLD-WELD BENCH", "label": "CALIBRATE COLD-WELD"}],
        "npcs": [
            {"name": "Nour", "x": 22.0, "y": 0.0},
            {"name": "Khaled", "x": 58.0, "y": 0.0},
        ],
        "enemies": [
            {"id": "l07_scarab_1", "archetype": "scarab_swarm", "x": 66.0, "y": 0.12},
            {"id": "l07_flank_1", "archetype": "knife_flanker", "x": 84.0, "y": 0.12},
        ],
        "beats": [
            {"id": "l07_b1", "x_trigger": 18.0, "speaker": "Nour", "line": "Use the bench ahead to learn Cold-Weld.", "unlocks_power": "cold_weld"},
            {"id": "l07_b2", "x_trigger": 54.0, "speaker": "Old Khaled", "line": "Wrap your hands first. That iron remembers bad nights."},
        ],
    },
    {
        "num": 8, "slug": "forty_three_degrees", "title": "FORTY-THREE DEGREES",
        "location": "Red Pyramid", "biome": "tomb",
        "bg": "res://assets/textures/backgrounds/bg_l9_red_pyramid.png",
        "floor_tex": "res://assets/textures/red_pyramid/tex_red_pyramid_stone.png",
        "wall_tex": "res://assets/textures/two_doors/tex_crypt_floor.png",
        "music_e": "res://assets/audio/music/l9_red_kiln.ogg",
        "music_c": "res://assets/audio/music/l1_harbor_combat.ogg",
        "objective": "RECOVER HEART SCARAB SHARD 2",
        "q": "Why was this warning carved backwards?",
        "summary": "Provisional trap chamber. Wrapped mural (hint #2, zero mummies), Shard 2, backwards Spell 30B.",
        "open_lines": [
            ("NARRATOR", "Nour traced the old iron straight into the Red Pyramid ahead."),
            ("JASHU", "Old Khaled said nothing when she named the room."),
        ],
        "end_lines": [
            ("JASHU", "Spell 30B is carved backwards on the back of Shard 2."),
            ("NARRATOR", "Why was this warning carved backwards?"),
        ],
        "cp_skin": "ANCIENT_STATUE",
        "shard": {"shard_num": 2, "x": 106.0, "y": 1.15, "label": "TAKE SHARD 2/4"},
        "require_shard": True,
        "floors": [
            {"id": "RedEntry", "x_start": -3.0, "x_end": 52.0, "top_y": 0.0, "thickness": 1.2, "style": "floor"},
            {"id": "RedBridge", "x_start": 56.0, "x_end": 92.0, "top_y": 0.0, "thickness": 1.2, "style": "floor"},
            {"id": "RedShrine", "x_start": 92.0, "x_end": 124.0, "top_y": 0.0, "thickness": 1.2, "style": "floor"},
        ],
        "unstable": [
            {"id": "RedSlab_1", "x": 54.0, "y": -0.25, "w": 3.0, "h": 0.65, "delay_s": 0.72, "skin": "stone"},
        ],
        "traps": [
            {"id": "RedSpikes_1", "type": "spikes", "x": 20.0, "y": 0.0, "width_m": 2.8, "damage": 20},
            {"id": "RedBlade_1", "type": "pendulum", "x": 36.0, "y": 0.0, "damage": 24},
            {"id": "RedBoulder_1", "type": "boulder", "x": 78.0, "y": 0.0, "run_distance_m": 20.0, "damage": 26},
        ],
        "enemies": [
            {"id": "l08_brute_1", "archetype": "cultist_brute", "x": 45.0, "y": 0.12},
            {"id": "l08_gren_1", "archetype": "saboteur_grenadier", "x": 85.0, "y": 0.12},
            {"id": "l08_sniper_1", "archetype": "ironwing_rifle", "x": 96.0, "y": 2.2, "z": -4.0},
        ],
        "beats": [
            {"id": "l08_mural", "x_trigger": 66.0, "speaker": "Jashu", "line": "A painted mural of wrapped figures in chains. Still just paint."},
            {"id": "l08_spell", "x_trigger": 108.0, "speaker": "Jashu", "line": "Spell 30B is carved backwards. Someone flipped the warning."},
        ],
    },
    {
        "num": 9, "slug": "the_unfinished_obelisk", "title": "THE UNFINISHED OBELISK",
        "location": "Aswan Granite Quarry", "biome": "desert",
        "bg": "res://assets/textures/backgrounds/bg_l10_aswan_quarry.png",
        "floor_tex": "res://assets/textures/aswan_quarry/tex_aswan_granite.png",
        "wall_tex": "res://assets/textures/aswan_quarry/tex_aswan_granite.png",
        "music_e": "res://assets/audio/music/l10_aswan_quarry.ogg",
        "music_c": "res://assets/audio/music/l1_harbor_combat.ogg",
        "objective": "DISABLE QUARRY TURRETS",
        "q": "What are they building with this stone?",
        "summary": "Provisional quarry route. Reuses controlled turret obstacles per D06.",
        "open_lines": [
            ("NARRATOR", "Stone shipments south match the flipped inscription from the Red Pyramid."),
            ("NOUR", "Disable the automated turrets with the operator lever first."),
        ],
        "end_lines": [
            ("JASHU", "Fresh granite cut for a massive sealed doorway."),
            ("NARRATOR", "What are they building with this stone?"),
        ],
        "cp_skin": "PORT_RELAY",
        "floors": [
            {"id": "QuarryStart", "x_start": -3.0, "x_end": 54.0, "top_y": 0.0, "thickness": 1.2, "style": "floor"},
            {"id": "QuarryDeck", "x_start": 58.0, "x_end": 122.0, "top_y": 0.0, "thickness": 1.2, "style": "steel"},
        ],
        "unstable": [
            {"id": "TrolleyDeck_1", "x": 56.0, "y": -0.25, "w": 3.0, "h": 0.65, "delay_s": 0.72, "skin": "steel"},
        ],
        "traps": [
            {"id": "QuarryTurret_1", "type": "turret", "x": 42.0, "y": 0.0, "range_m": 10.0, "phase_offset": 0.0},
            {"id": "QuarryTurret_2", "type": "turret", "x": 86.0, "y": 0.0, "range_m": 10.0, "phase_offset": 1.4},
        ],
        "gates": [{"id": "QuarryGate", "x": 104.0, "y": 1.85, "w": 0.5, "h": 3.7, "style": "iron"}],
        "levers": [{"id": "l09_turret_ctrl", "x": 28.0, "y": 0.0, "unlocks_gate_id": "QuarryGate", "disables_turrets": True, "label": "DISABLE TURRETS"}],
        "enemies": [
            {"id": "l09_breach_1", "archetype": "breacher_shotgun", "x": 68.0, "y": 0.12},
            {"id": "l09_shield_1", "archetype": "ironwing_shield", "x": 92.0, "y": 0.12},
            {"id": "l09_sniper_1", "archetype": "ironwing_rifle", "x": 98.0, "y": 2.2, "z": -4.0},
        ],
        "beats": [
            {"id": "l09_b1", "x_trigger": 16.0, "speaker": "Jashu", "line": "Turret grid ahead. Hit that control lever to shut it down."},
        ],
    },
    {
        "num": 10, "slug": "iron_wing_down", "title": "IRON WING DOWN",
        "location": "Aswan Quarry — Gunship Pit", "biome": "desert",
        "bg": "res://assets/textures/backgrounds/bg_l10_aswan_quarry.png",
        "floor_tex": "res://assets/textures/aswan_quarry/tex_aswan_granite.png",
        "wall_tex": "res://assets/textures/aswan_quarry/tex_aswan_granite.png",
        "music_e": "res://assets/audio/music/l10_aswan_quarry.ogg",
        "music_c": "res://assets/audio/music/l10_aswan_quarry.ogg",
        "objective": "BRING DOWN THE GUNSHIP RIG",
        "q": "Who sent this machine to guard the quarry?",
        "summary": "Provisional Boss 2 aerial battle. Radio tag shows Cairo funding (subtle D09 clue).",
        "open_lines": [
            ("NARRATOR", "Captured radio tags mark the quarry blocks for a secret sealed door."),
            ("JASHU", "Watch the searchlight and shoot the rotor during red missile lock!"),
        ],
        "end_lines": [
            ("JASHU", "The shipment invoice carries a Cairo foundation stamp. No Kareem logo."),
            ("NARRATOR", "Who sent this machine to guard the quarry?"),
        ],
        "cp_skin": "PORT_RELAY",
        "require_boss": True,
        "boss_msg": "Gunship Rig disabled. A Cairo funding seal lies in the wreck.",
        "floors": [
            {"id": "GunshipEntry", "x_start": -3.0, "x_end": 22.0, "top_y": 0.0, "thickness": 1.2, "style": "floor"},
            {"id": "GunshipArena", "x_start": 22.0, "x_end": 82.0, "top_y": 0.0, "thickness": 1.4, "style": "steel"},
            {"id": "GunshipExit", "x_start": 82.0, "x_end": 106.0, "top_y": 0.0, "thickness": 1.2, "style": "floor"},
        ],
        "gates": [{"id": "GunshipExitGate", "x": 84.0, "y": 1.85, "w": 0.5, "h": 3.7, "style": "iron"}],
        "enemies": [
            {"id": "BossGunshipRig", "archetype": "boss_gunship_rig", "x": 52.0, "y": 4.2, "z": -4.0, "arena_min_x": 28.0, "arena_max_x": 78.0, "is_boss": True, "boss_title": "IRON WING GUNSHIP RIG", "gate_unlock_id": "GunshipExitGate"},
        ],
        "beats": [
            {"id": "l10_engage", "x_trigger": 26.0, "speaker": "Jashu", "line": "Gunship overhead! Stay out of the spotlight!", "triggers_boss": True},
        ],
    },
    {
        "num": 11, "slug": "pink_stone_echo", "title": "PINK STONE ECHO",
        "location": "Pink Granite Nile Barge", "biome": "ship",
        "bg": "res://assets/textures/backgrounds/bg_l11_pink_stone_echo.png",
        "floor_tex": "res://assets/textures/aswan_quarry/tex_aswan_granite.png",
        "wall_tex": "res://assets/textures/auction_ship/tex_ship_hull_panel.png",
        "music_e": "res://assets/audio/music/l12_nile_barge.ogg",
        "music_c": "res://assets/audio/music/l4_auction_combat.ogg",
        "objective": "SURVIVE THE BARGE ROCKFALL",
        "q": "Why did Kareem save the man he was chasing?",
        "summary": "Provisional barge route. Falling rock save by Kareem and full false-memory reveal (D05).",
        "open_lines": [
            ("NARRATOR", "The radio order originated in Cairo, far above Kareem's river crew."),
            ("JASHU", "Wet granite blocks Stone Recall. I need the dry blocks ahead."),
        ],
        "end_lines": [
            ("JASHU", "Kareem shoved me clear of the slab. And the memory on the stone was altered."),
            ("NARRATOR", "Why did Kareem save the man he was chasing?"),
        ],
        "cp_skin": "WINCH_STATION",
        "floors": [
            {"id": "PinkDeckA", "x_start": -3.0, "x_end": 54.0, "top_y": 0.0, "thickness": 1.2, "style": "floor"},
            {"id": "PinkDeckB", "x_start": 58.0, "x_end": 114.0, "top_y": 0.0, "thickness": 1.2, "style": "floor"},
        ],
        "unstable": [
            {"id": "BargeLoad_1", "x": 56.0, "y": -0.25, "w": 3.0, "h": 0.65, "delay_s": 0.72, "skin": "wood"},
        ],
        "traps": [
            {"id": "FallingBlock_1", "type": "falling_stone", "x": 38.0, "y": 0.0, "damage": 22},
            {"id": "FallingBlock_2", "type": "falling_stone", "x": 76.0, "y": 0.0, "damage": 22},
        ],
        "npcs": [{"name": "Kareem", "x": 86.0, "y": 0.0}],
        "enemies": [
            {"id": "l11_flank_1", "archetype": "knife_flanker", "x": 28.0, "y": 0.12},
            {"id": "l11_breach_1", "archetype": "breacher_shotgun", "x": 68.0, "y": 0.12},
            {"id": "l11_smug_1", "archetype": "smuggler_melee", "x": 96.0, "y": 0.12},
        ],
        "beats": [
            {"id": "l11_reveal", "x_trigger": 84.0, "speaker": "Kareem", "line": "Get down! That rock's loose! The memory they showed you was fake!"},
        ],
    },
    {
        "num": 12, "slug": "the_captains_decree", "title": "THE CAPTAIN'S DECREE",
        "location": "Granite Prison", "biome": "tomb",
        "bg": "res://assets/textures/backgrounds/bg_l14_granite_cage.png",
        "floor_tex": "res://assets/textures/aswan_quarry/tex_aswan_granite.png",
        "wall_tex": "res://assets/textures/two_doors/tex_crypt_floor.png",
        "music_e": "res://assets/audio/music/l15_sinai_cliff.ogg",
        "music_c": "res://assets/audio/music/boss_duel_finale.ogg",
        "objective": "FREE WORKERS & DISARM RASHID",
        "q": "How long has Tariq been lying to Jashu?",
        "summary": "Provisional Boss 3 duel. Rashid SURVIVES, disarmed & captured by workers (D04). Confirms Tariq funded gunship (D09).",
        "open_lines": [
            ("NARRATOR", "Jailed quarry workers know who gave the real kill orders."),
            ("JASHU", "Flip the cell gate lever to free the workers first."),
        ],
        "end_lines": [
            ("CAPTAIN RASHID", "Tariq paid for the gunship and signed the order. Not me."),
            ("NARRATOR", "How long has Tariq been lying to Jashu?"),
        ],
        "cp_skin": "ANCIENT_STATUE",
        "require_boss": True,
        "boss_msg": "Rashid is disarmed and captured alive by the freed workers. He warns Jashu about Dr. Tariq.",
        "floors": [
            {"id": "PrisonCells", "x_start": -3.0, "x_end": 36.0, "top_y": 0.0, "thickness": 1.2, "style": "floor"},
            {"id": "PrisonYard", "x_start": 36.0, "x_end": 92.0, "top_y": 0.0, "thickness": 1.4, "style": "floor"},
            {"id": "PrisonExit", "x_start": 92.0, "x_end": 114.0, "top_y": 0.0, "thickness": 1.2, "style": "floor"},
        ],
        "gates": [
            {"id": "CellGate", "x": 34.0, "y": 1.85, "w": 0.5, "h": 3.7, "style": "iron"},
            {"id": "YardExitGate", "x": 92.0, "y": 1.85, "w": 0.5, "h": 3.7, "style": "iron"},
        ],
        "levers": [{"id": "l12_cell_lever", "x": 22.0, "y": 0.0, "unlocks_gate_id": "CellGate", "frees_workers": True, "label": "FREE QUARRY WORKERS"}],
        "npcs": [
            {"name": "Quarry Worker 1", "x": 26.0, "y": 0.0, "role": "prison_worker", "sprite_sheet": "hold_worker"},
            {"name": "Quarry Worker 2", "x": 29.0, "y": 0.0, "role": "prison_worker", "sprite_sheet": "hold_worker"},
            {"name": "Quarry Worker 3", "x": 31.5, "y": 0.0, "role": "prison_worker", "sprite_sheet": "hold_worker"},
        ],
        "enemies": [
            {"id": "BossRashid", "archetype": "boss_rashid", "x": 64.0, "y": 0.12, "arena_min_x": 39.0, "arena_max_x": 88.0, "is_boss": True, "non_lethal_defeat": True, "boss_title": "CAPTAIN RASHID", "gate_unlock_id": "YardExitGate"},
        ],
        "beats": [
            {"id": "l12_engage", "x_trigger": 40.0, "speaker": "Captain Rashid", "line": "You should have stopped asking questions, scout.", "triggers_boss": True},
        ],
    },
    {
        "num": 13, "slug": "the_bitter_cup", "title": "THE BITTER CUP",
        "location": "Sinai Forest of Stones", "biome": "desert",
        "bg": "res://assets/textures/backgrounds/bg_l16_forest_of_stones.png",
        "floor_tex": "res://assets/textures/sinai_cliff/tex_sinai_cliff.png",
        "wall_tex": "res://assets/textures/sinai_cliff/tex_sinai_cliff.png",
        "music_e": "res://assets/audio/music/l15_sinai_cliff.ogg",
        "music_c": "res://assets/audio/music/l1_harbor_combat.ogg",
        "objective": "CROSS THE STONES TO THE MINE",
        "q": "Why did Jashu see the golden cup?",
        "summary": "Provisional Sinai route. Khaled bitter tea vision with golden banquet cup & wrapped shadows (hint #3, zero mummies).",
        "open_lines": [
            ("NARRATOR", "Rashid's warning echoed across the desert ride into Sinai."),
            ("OLD KHALED", "Drink the bitter tea before the cold air catches you."),
        ],
        "end_lines": [
            ("JASHU", "A golden banquet cup flashed behind wrapped shadows. Just a vision."),
            ("NARRATOR", "Why did Jashu see the golden cup?"),
        ],
        "cp_skin": "CAMP_BRAZIER",
        "floors": [
            {"id": "SinaiCamp", "x_start": -3.0, "x_end": 46.0, "top_y": 0.0, "thickness": 1.2, "style": "floor"},
            {"id": "SinaiRidge", "x_start": 52.0, "x_end": 114.0, "top_y": 0.0, "thickness": 1.2, "style": "floor"},
        ],
        "unstable": [
            {"id": "SandShelf_1", "x": 49.0, "y": -0.25, "w": 3.0, "h": 0.65, "delay_s": 0.80, "skin": "stone"},
        ],
        "npcs": [{"name": "Khaled", "x": 14.0, "y": 0.0}],
        "enemies": [
            {"id": "l13_sniper_1", "archetype": "ironwing_rifle", "x": 38.0, "y": 2.2, "z": -4.0},
            {"id": "l13_scarab_1", "archetype": "scarab_swarm", "x": 66.0, "y": 0.12},
            {"id": "l13_gren_1", "archetype": "saboteur_grenadier", "x": 86.0, "y": 0.12},
        ],
        "beats": [
            {"id": "l13_vision", "x_trigger": 94.0, "speaker": "Jashu", "line": "A golden banquet cup... and wrapped shadows moving behind it."},
        ],
    },
    {
        "num": 14, "slug": "the_first_alphabet", "title": "THE FIRST ALPHABET",
        "location": "Turquoise Mines", "biome": "tomb",
        "bg": "res://assets/textures/backgrounds/bg_l17_first_alphabet.png",
        "floor_tex": "res://assets/textures/turquoise_mine/tex_turquoise_mine.png",
        "wall_tex": "res://assets/textures/turquoise_mine/tex_turquoise_mine.png",
        "music_e": "res://assets/audio/music/l17_turquoise_tombs.ogg",
        "music_c": "res://assets/audio/music/l17_turquoise_tombs.ogg",
        "objective": "TAKE SHARD 3 & ESCAPE",
        "q": "What else has woken up beneath the mine?",
        "summary": "Provisional mine route. Shard 3 snaps ward -> FIRST PHYSICAL LINEN HUSK debut.",
        "open_lines": [
            ("NARRATOR", "Head spinning from the vision, Jashu entered the freezing turquoise mine."),
            ("JASHU", "Ancient letters cover every wall. Shard 3 sits straight ahead."),
        ],
        "end_lines": [
            ("JASHU", "When Shard 3 broke the ward, the linen stood up and moved."),
            ("NARRATOR", "What else has woken up beneath the mine?"),
        ],
        "cp_skin": "ANCIENT_STATUE",
        "shard": {"shard_num": 3, "x": 74.0, "y": 1.15, "label": "TAKE SHARD 3/4"},
        "require_shard": True,
        "floors": [
            {"id": "MineStart", "x_start": -3.0, "x_end": 46.0, "top_y": 0.0, "thickness": 1.2, "style": "floor"},
            {"id": "MineWard", "x_start": 50.0, "x_end": 94.0, "top_y": 0.0, "thickness": 1.2, "style": "floor"},
            {"id": "MineEscape", "x_start": 98.0, "x_end": 124.0, "top_y": 0.0, "thickness": 1.2, "style": "floor"},
        ],
        "unstable": [
            {"id": "MineBridge_1", "x": 48.0, "y": -0.25, "w": 3.0, "h": 0.65, "delay_s": 0.72, "skin": "wood"},
            {"id": "MineBridge_2", "x": 96.0, "y": -0.25, "w": 3.0, "h": 0.65, "delay_s": 0.72, "skin": "wood"},
        ],
        "gates": [{"id": "AlphabetGate", "x": 40.0, "y": 1.9, "w": 0.6, "h": 3.8, "style": "tomb"}],
        "puzzles": [{"id": "l14_alphabet", "x": 34.0, "y": 0.0, "sequence": ["bird", "crown", "seal"], "unlocks_gate_id": "AlphabetGate", "hint_text": "BIRD -> CROWN -> SEAL", "label": "ALIGN LETTERS"}],
        "enemies": [
            {"id": "l14_husk_first", "archetype": "linen_husk", "x": 86.0, "y": 0.12, "hp": 110},
            {"id": "l14_husk_2", "archetype": "linen_husk", "x": 108.0, "y": 0.12, "hp": 100},
        ],
        "beats": [
            {"id": "l14_debut", "x_trigger": 78.0, "speaker": "Jashu", "line": "No... that isn't stone. It's breathing under those wrappings!"},
        ],
    },
    {
        "num": 15, "slug": "the_broken_seal", "title": "THE BROKEN SEAL",
        "location": "Inner Turquoise Shrine", "biome": "tomb",
        "bg": "res://assets/textures/backgrounds/bg_l19_broken_seal.png",
        "floor_tex": "res://assets/textures/turquoise_mine/tex_turquoise_mine.png",
        "wall_tex": "res://assets/textures/turquoise_mine/tex_turquoise_mine.png",
        "music_e": "res://assets/audio/music/l17_turquoise_tombs.ogg",
        "music_c": "res://assets/audio/music/l17_turquoise_tombs.ogg",
        "objective": "TAKE SHARD 4 & ALLY WITH KAREEM",
        "q": "What will the Oath Stone show us?",
        "summary": "Provisional shrine route. Crawlers & Khopesh Guardians, Shard 4, Tariq keycards, Kareem allies.",
        "open_lines": [
            ("NARRATOR", "Sounds echoed deeper beneath the mine. The shrine seal had cracked."),
            ("KAREEM", "Hold together! Crawlers and guardians are pouring out!"),
        ],
        "end_lines": [
            ("JASHU", "These dead cultists carry Dr. Tariq's museum keycards."),
            ("NARRATOR", "What will the Oath Stone show us?"),
        ],
        "cp_skin": "ANCIENT_STATUE",
        "shard": {"shard_num": 4, "x": 104.0, "y": 1.15, "label": "TAKE SHARD 4/4"},
        "require_shard": True,
        "floors": [
            {"id": "ShrineEntry", "x_start": -3.0, "x_end": 54.0, "top_y": 0.0, "thickness": 1.2, "style": "floor"},
            {"id": "ShrineInner", "x_start": 58.0, "x_end": 124.0, "top_y": 0.0, "thickness": 1.2, "style": "floor"},
        ],
        "unstable": [
            {"id": "ShrineTile_1", "x": 56.0, "y": -0.25, "w": 3.0, "h": 0.65, "delay_s": 0.72, "skin": "stone"},
        ],
        "traps": [
            {"id": "ShrineFumes_1", "type": "fumes", "x": 30.0, "y": 0.0, "phase_offset": 0.0},
            {"id": "ShrineFumes_2", "type": "fumes", "x": 76.0, "y": 0.0, "phase_offset": 1.8},
        ],
        "npcs": [
            {"name": "Kareem", "x": 14.0, "y": 0.0, "role": "fighting_ally", "sprite_sheet": "kareem_ally", "damage": 18, "posture": 14, "move_speed": 4.8},
        ],
        "enemies": [
            {"id": "l15_crawler_1", "archetype": "tomb_crawler", "x": 42.0, "y": 0.12},
            {"id": "l15_khopesh_1", "archetype": "khopesh_guardian", "x": 86.0, "y": 0.12},
            {"id": "l15_crawler_2", "archetype": "tomb_crawler", "x": 96.0, "y": 0.12},
        ],
        "beats": [
            {"id": "l15_keycards", "x_trigger": 100.0, "speaker": "Jashu", "line": "Dr. Tariq's museum keycards... right here beside Shard 4."},
        ],
    },
    {
        "num": 16, "slug": "the_oath_stone", "title": "THE OATH STONE",
        "location": "Oath Stone Summit", "biome": "desert",
        "bg": "res://assets/textures/backgrounds/bg_l20_oath_stone.png",
        "floor_tex": "res://assets/textures/sinai_cliff/tex_sinai_cliff.png",
        "wall_tex": "res://assets/textures/turquoise_mine/tex_turquoise_mine.png",
        "music_e": "res://assets/audio/music/boss_duel_finale.ogg",
        "music_c": "res://assets/audio/music/boss_duel_finale.ogg",
        "objective": "REACH THE OATH STONE",
        "q": "Can Nour and Kareem save Jashu before the mountain closes?",
        "summary": "Provisional Season 1 Finale. Exact 3-knock echo (D02) and locked D07 ending card.",
        "is_finale": True,
        "open_lines": [
            ("NARRATOR", "All four shards locked into place beneath the storming summit."),
            ("KAREEM", "One last test, Jashu. Prove you can handle the truth."),
        ],
        "end_lines": [
            ("NARRATOR", "Three slow knocks echoed from the Oath Stone. Tariq sealed the cave."),
            ("NARRATOR", "Can Nour and Kareem save Jashu before the mountain closes?"),
        ],
        "cp_skin": "ANCIENT_STATUE",
        "require_boss": True,
        "boss_msg": "Kareem lowers his blade. The Oath Stone stands open ahead.",
        "oath_stone": {"x": 106.0, "y": 0.0},
        "floors": [
            {"id": "SummitStart", "x_start": -3.0, "x_end": 30.0, "top_y": 0.0, "thickness": 1.2, "style": "floor"},
            {"id": "SummitArena", "x_start": 38.0, "x_end": 92.0, "top_y": 0.0, "thickness": 1.4, "style": "floor"},
            {"id": "SummitOath", "x_start": 92.0, "x_end": 124.0, "top_y": 0.0, "thickness": 1.4, "style": "floor"},
        ],
        "unstable": [
            {"id": "SummitRun_1", "x": 32.0, "y": -0.25, "w": 3.0, "h": 0.65, "delay_s": 0.68, "skin": "stone"},
            {"id": "SummitRun_2", "x": 35.5, "y": -0.25, "w": 3.0, "h": 0.65, "delay_s": 0.68, "skin": "stone"},
        ],
        "gates": [{"id": "OathGate", "x": 92.0, "y": 1.9, "w": 0.6, "h": 3.8, "style": "tomb"}],
        "npcs": [{"name": "Nour", "x": 114.0, "y": 0.0, "sprite_sheet": "nour"}],
        "enemies": [
            {"id": "BossKareem", "archetype": "boss_kareem", "x": 64.0, "y": 0.12, "arena_min_x": 40.0, "arena_max_x": 88.0, "is_boss": True, "non_lethal_defeat": True, "boss_title": "KAREEM", "gate_unlock_id": "OathGate"},
            {"id": "l16_husk_1", "archetype": "linen_husk", "x": 98.0, "y": 0.12},
            {"id": "l16_khopesh_1", "archetype": "khopesh_guardian", "x": 110.0, "y": 0.12},
        ],
        "beats": [
            {"id": "l16_engage", "x_trigger": 44.0, "speaker": "Kareem", "line": "Show me you're ready for what Tariq buried.", "triggers_boss": True},
        ],
    },
]

TSCN_TEMPLATE = """[gd_scene load_steps=6 format=3]

[ext_resource type="Script" path="res://scenes/levels/s1_reboot/s1r_level_base.gd" id="1_lvl"]
[ext_resource type="PackedScene" path="res://scenes/player/Jashu.tscn" id="2_jashu"]
[ext_resource type="PackedScene" path="res://ui/hud_main.tscn" id="3_hud"]
[ext_resource type="PackedScene" path="res://ui/dialogue_overlay.tscn" id="4_dlg"]

[sub_resource type="Environment" id="Env_reboot"]
background_mode = 1
background_color = Color(0.06, 0.07, 0.09, 1)
ambient_light_source = 2
ambient_light_color = Color(0.32, 0.30, 0.26, 1)
ambient_light_energy = 0.72
tonemap_mode = 2
glow_enabled = false

[sub_resource type="StyleBoxFlat" id="Style_toast_pill"]
bg_color = Color(0.04, 0.045, 0.065, 0.90)
border_width_left = 1
border_width_top = 1
border_width_right = 1
border_width_bottom = 1
border_color = Color(0.86, 0.68, 0.34, 0.92)
corner_radius_top_left = 4
corner_radius_top_right = 4
corner_radius_bottom_right = 4
corner_radius_bottom_left = 4
content_margin_left = 16.0
content_margin_top = 6.0
content_margin_right = 16.0
content_margin_bottom = 6.0

[node name="{node_name}" type="Node3D"]
script = ExtResource("1_lvl")
level_data_path = "{json_res_path}"

[node name="WorldEnvironment" type="WorldEnvironment" parent="."]
environment = SubResource("Env_reboot")

[node name="SunLight" type="DirectionalLight3D" parent="."]
transform = Transform3D(0.92, -0.28, 0.27, 0.0, 0.69, 0.72, -0.39, -0.66, 0.64, 0, 14, 12)
light_color = Color(0.92, 0.84, 0.72, 1)
light_energy = 0.76
shadow_enabled = true

[node name="Geometry" type="Node3D" parent="."]

[node name="Interactables" type="Node3D" parent="."]

[node name="Enemies" type="Node3D" parent="."]

[node name="NPCs" type="Node3D" parent="."]

[node name="Jashu" parent="." instance=ExtResource("2_jashu")]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 3, 0.5, 0)

[node name="HudMain" parent="." instance=ExtResource("3_hud")]

[node name="DialogueOverlay" parent="." instance=ExtResource("4_dlg")]

[node name="LevelUI" type="CanvasLayer" parent="."]
layer = 18

[node name="StatusPill" type="PanelContainer" parent="LevelUI"]
visible = false
anchors_preset = 5
anchor_left = 0.5
anchor_right = 0.5
offset_left = -190.0
offset_top = 92.0
offset_right = 190.0
offset_bottom = 128.0
grow_horizontal = 2
mouse_filter = 2
theme_override_styles/panel = SubResource("Style_toast_pill")

[node name="StatusLabel" type="Label" parent="LevelUI/StatusPill"]
layout_mode = 2
mouse_filter = 2
text = "OBJECTIVE"
horizontal_alignment = 1

[node name="InteractBtn" type="Button" parent="LevelUI"]
visible = false
anchors_preset = 7
anchor_left = 0.5
anchor_top = 1.0
anchor_right = 0.5
anchor_bottom = 1.0
offset_left = -170.0
offset_top = -176.0
offset_right = 170.0
offset_bottom = -126.0
grow_horizontal = 2
grow_vertical = 0
text = "[E] INTERACT"

[node name="FadeRect" type="ColorRect" parent="LevelUI"]
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
mouse_filter = 2
color = Color(0.015, 0.02, 0.03, 0)
"""


def main():
    by_num = {s["num"]: s for s in LEVEL_SPECS}
    for s in LEVEL_SPECS:
        num = s["num"]
        slug = s["slug"]
        scene_name = f"s1r_l{num:02d}_{slug}.tscn"
        scene_res = f"res://scenes/levels/s1_reboot/{scene_name}"
        next_res = ""
        if num < 16:
            nxt = by_num[num + 1]
            next_res = f"res://scenes/levels/s1_reboot/s1r_l{num+1:02d}_{nxt['slug']}.tscn"

        # Enforce Mummy Lock (<14 zero physical mummies).
        for en in s.get("enemies", []):
            if num < 14 and en["archetype"] in MUMMY_TYPES:
                raise ValueError(f"Mummy Lock violated in L{num:02d}: {en['archetype']}")

        # Opening & ending provisional comic JSONs.
        open_json_path = COMICS_DIR / f"s1_l{num:02d}_opening.json"
        end_json_path = COMICS_DIR / f"s1_l{num:02d}_ending.json"
        open_payload = {
            "level": num,
            "sequence_type": "opening",
            "title": s["title"],
            "music": s["music_e"],
            "art_status": "provisional_reused_backdrop",
            "provisional_story": True,
            "scenes": [
                {
                    "scene": i + 1,
                    "speaker": spk,
                    "title": s["title"],
                    "time_tag": s["location"].upper(),
                    "image": s["bg"],
                    "vo_path": "",
                    "subtitle": txt,
                    "sfx": "comic_panel_hit" if i == 0 else "comic_page_turn",
                    "duration_sec": 4.8,
                }
                for i, (spk, txt) in enumerate(s["open_lines"])
            ],
        }
        end_payload = {
            "level": num,
            "sequence_type": "ending",
            "title": s["title"],
            "music": s["music_e"],
            "art_status": "provisional_reused_backdrop",
            "provisional_story": True,
            "scenes": [
                {
                    "scene": i + 1,
                    "speaker": spk,
                    "title": s["title"],
                    "time_tag": s["location"].upper(),
                    "image": s["bg"],
                    "vo_path": "",
                    "subtitle": txt,
                    "sfx": "comic_panel_hit",
                    "duration_sec": 5.0,
                }
                for i, (spk, txt) in enumerate(s["end_lines"])
            ],
        }
        open_json_path.write_text(json.dumps(open_payload, indent=2), encoding="utf-8")
        end_json_path.write_text(json.dumps(end_payload, indent=2), encoding="utf-8")

        # Coin trail + cache (unique persistent IDs).
        coins = [
            {"id": f"s1r_l{num:02d}_coin_{i+1:02d}", "x": float(10 + i * 8), "y": 1.0, "value": 15}
            for i in range(6)
        ]
        chests = [{"id": f"s1r_l{num:02d}_cache_01", "x": 16.0, "y": 0.45, "coins": 40, "ammo": 12, "heal": 35}]
        shards = [s["shard"]] if "shard" in s else []

        # Default exit_x derived cleanly from rightmost floor.
        max_floor_end = max(f["x_end"] for f in s["floors"])
        exit_x = max_floor_end - 6.0

        level_payload = {
            "meta": {
                "level_num": num,
                "season_num": 1,
                "slug": slug,
                "title": s["title"],
                "location": s["location"],
                "objective_start": s["objective"],
                "ending_question": s["q"],
                "ending_summary": s["summary"],
                "biome_mode": s["biome"],
                "backdrop_path": s["bg"],
                "floor_texture": s["floor_tex"],
                "wall_texture": s["wall_tex"],
                "music_explore": s["music_e"],
                "music_combat": s["music_c"],
                "spawn_point": [3.0, 0.5, 0.0],
                "exit_x": exit_x,
                "kill_y": -7.0,
                "scene_path": scene_res,
                "next_level_scene": next_res,
                "is_finale": bool(s.get("is_finale", False)),
                "require_boss_for_exit": bool(s.get("require_boss", False)),
                "require_shard_for_exit": bool(s.get("require_shard", False)),
                "boss_defeated_message": s.get("boss_msg", "Encounter cleared."),
                "provisional_story": True,
                "canon_locks": {
                    "crate_09_sealed": True,
                    "crate_09_knock_count_this_level": 3 if num == 16 else 0,
                    "mummies_allowed": num >= 14,
                    "mummies_present": any(e["archetype"] in MUMMY_TYPES for e in s.get("enemies", [])),
                },
            },
            "floors": s.get("floors", []),
            "walls": s.get("walls", []),
            "wall_runs": s.get("wall_runs", []),
            "ledges": s.get("ledges", []),
            "chains": s.get("chains", []),
            "unstable_floors": s.get("unstable", []),
            "gates": s.get("gates", []),
            "levers": s.get("levers", []),
            "puzzles": s.get("puzzles", []),
            "traps": s.get("traps", []),
            "checkpoints": [{"id": f"s1r_l{num:02d}_cp_1", "x": 18.0, "y": 0.0, "skin": s["cp_skin"], "hud_label": "CHECKPOINT ACTIVATED"}],
            "pickups": {"coins": coins, "chests": chests, "shards": shards},
            "npcs": s.get("npcs", []),
            "enemies": s.get("enemies", []),
            "story_beats": s.get("beats", []),
            "comics": {
                "opening": f"res://data/season_1_reboot/comics/s1_l{num:02d}_opening.json",
                "ending": f"res://data/season_1_reboot/comics/s1_l{num:02d}_ending.json",
            },
        }
        if "oath_stone" in s:
            level_payload["oath_stone"] = s["oath_stone"]

        json_path = LEVELS_DIR / f"s1r_l{num:02d}.json"
        json_path.write_text(json.dumps(level_payload, indent=2), encoding="utf-8")

        node_name = "S1RebootL%02d%s" % (num, "".join(w.capitalize() for w in slug.split("_")))
        tscn_path = SCENES_DIR / scene_name
        tscn_path.write_text(
            TSCN_TEMPLATE.format(node_name=node_name, json_res_path=f"res://data/season_1_reboot/levels/s1r_l{num:02d}.json"),
            encoding="utf-8",
        )
        # Validate referenced assets exist on disk.
        for key in ("bg", "floor_tex", "wall_tex", "music_e", "music_c"):
            rel = s[key].replace("res://", "")
            if not (ROOT / rel).exists():
                raise FileNotFoundError(f"Missing asset for L{num:02d} ({key}): {rel}")
        print(f"OK L{num:02d} -> {scene_name} | exit_x={exit_x} | enemies={len(s.get('enemies', []))} | traps={len(s.get('traps', []))}")


if __name__ == "__main__":
    main()
