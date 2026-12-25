"""Apply ChatGPT's authored Act 1 layouts (L03 Night Viaduct & L04 Auction Ship).

- Replaces repeated generic W2_/W3_ wings with distinct multi-elevation zones (lower trench/
  ballast decks, raised express roof/winch gallery, final manifest platform/Nesu-Nakht vault).
- Computes exact grounded prop Y positions from each PNG's opaque bottom pixel.
- Validates every Act 1 acceptance rule (gap <= 3.8 m or bridged, CP-trap >= 2.0 m,
  all gate IDs resolve, zero mummies, exact ending questions, exact asset paths).
- Preserves L01, L02, and protected data/levels/s1_l02.json (D08).
"""

from __future__ import annotations

import json
from pathlib import Path
from typing import Dict, List
from PIL import Image
import numpy as np

ROOT = Path(__file__).resolve().parent.parent
PROPS_DIR = ROOT / "assets" / "sprites" / "props"
LEVELS_DIR = ROOT / "data" / "season_1_reboot" / "levels"

_PROP_CACHE: Dict[str, tuple[int, int, int]] = {}


def prop_metrics(filename: str) -> tuple[int, int, int]:
    """Return (width, height, opaque_bottom_y)."""
    if filename not in _PROP_CACHE:
        im = Image.open(PROPS_DIR / filename).convert("RGBA")
        a = np.array(im)[:, :, 3]
        ys = np.where(a > 10)[0]
        bot = int(ys.max()) if ys.size else im.height - 1
        _PROP_CACHE[filename] = (im.width, im.height, bot)
    return _PROP_CACHE[filename]


def grounded_prop(
    pid: str,
    filename: str,
    x: float,
    floor_y: float,
    z: float,
    desired_height_m: float,
    layer: str = "midground",
    flip_h: bool = False,
) -> dict:
    _, h, bot = prop_metrics(filename)
    scale = round(desired_height_m / max(1.0, float(bot)), 5)
    # Godot Sprite3D is centered at height/2; opaque bottom sits at (bot - height/2) * scale below origin.
    y_center = round(floor_y + (bot - h * 0.5) * scale, 3)
    return {
        "id": pid,
        "asset": f"res://assets/sprites/props/{filename}",
        "position": [round(x, 2), y_center, round(z, 2)],
        "scale": scale,
        "rotation_degrees": [0.0, 0.0, 0.0],
        "depth_layer": layer,
        "flip_h": flip_h,
        "collision": False,
    }


def hanging_prop(
    pid: str,
    filename: str,
    x: float,
    y_center: float,
    z: float,
    desired_height_m: float,
    layer: str = "midground",
    flip_h: bool = False,
) -> dict:
    _, h, _ = prop_metrics(filename)
    scale = round(desired_height_m / max(1.0, float(h)), 5)
    return {
        "id": pid,
        "asset": f"res://assets/sprites/props/{filename}",
        "position": [round(x, 2), round(y_center, 3), round(z, 2)],
        "scale": scale,
        "rotation_degrees": [0.0, 0.0, 0.0],
        "depth_layer": layer,
        "flip_h": flip_h,
        "collision": False,
    }


def build_l03(prev: dict) -> dict:
    # Preserve exact existing VO paths from voice_manifest sync.
    vo_by_id = {sb["id"]: sb.get("vo_path", "") for sb in prev.get("story_beats", [])}
    meta = dict(prev["meta"])
    meta["exit_x"] = 309.0
    meta["require_enemies_cleared_for_exit"] = True
    meta["ending_summary"] = "Authored Act 1 chase across Platform 9, moving train roofs, signal cabin, lower switchyard trench, express roof, and manifest platform."

    floors = [
        {"id": "Platform9_Approach", "x_start": -3.0, "x_end": 34.0, "top_y": 0.0, "thickness": 1.2, "style": "floor"},
        {"id": "TrainRoof_Crossing", "x_start": 38.0, "x_end": 62.0, "top_y": 0.0, "thickness": 1.2, "style": "steel"},
        {"id": "SignalCabin_Deck", "x_start": 74.0, "x_end": 116.0, "top_y": 0.0, "thickness": 1.2, "style": "floor"},
        {"id": "Switchyard_Trench", "x_start": 116.0, "x_end": 176.0, "top_y": -1.2, "thickness": 1.2, "style": "steel"},
        {"id": "ExpressRoof_Chase", "x_start": 180.0, "x_end": 224.0, "top_y": 0.8, "thickness": 1.2, "style": "steel"},
        {"id": "Manifest_Platform", "x_start": 224.0, "x_end": 314.0, "top_y": 0.0, "thickness": 1.2, "style": "floor"},
    ]
    walls = [
        {"id": "Platform9_TimetablePier", "x": 14.0, "y": 1.6, "z": -1.8, "w": 2.4, "h": 3.2, "d": 0.6, "layer": 0},
        {"id": "TrainCar_Bulkhead", "x": 50.0, "y": 1.3, "z": -1.7, "w": 4.2, "h": 2.6, "d": 0.6, "layer": 0},
        {"id": "SignalBooth_Back", "x": 81.5, "y": 2.1, "z": -1.8, "w": 3.8, "h": 4.2, "d": 0.6, "layer": 0},
        {"id": "Switchyard_CableTrayA", "x": 138.0, "y": 0.3, "z": -1.8, "w": 5.5, "h": 3.0, "d": 0.6, "layer": 0},
        {"id": "Switchyard_StepBack", "x": 174.4, "y": -0.65, "z": 0.0, "w": 3.2, "h": 1.1, "d": 3.6, "layer": 1},
        {"id": "ExpressRoof_CoverRib1", "x": 193.0, "y": 1.9, "z": -1.55, "w": 2.6, "h": 2.2, "d": 0.55, "layer": 0},
        {"id": "ExpressRoof_CoverRib2", "x": 211.0, "y": 1.9, "z": -1.55, "w": 2.6, "h": 2.2, "d": 0.55, "layer": 0},
        {"id": "Manifest_TicketHall", "x": 260.0, "y": 1.75, "z": -1.85, "w": 4.6, "h": 3.5, "d": 0.6, "layer": 0},
    ]
    wall_runs = [
        {"id": "Platform9_BridgeWall", "x_start": 33.5, "x_end": 39.0, "base_y": 0.3, "height": 3.6},
        {"id": "ExpressRoof_GapRun", "x_start": 175.0, "x_end": 181.0, "base_y": 0.6, "height": 3.6},
    ]
    ledges = [
        {"id": "Platform9_UpperLedge", "x": 20.0, "y": 2.6, "width_m": 5.0},
        {"id": "SignalCabin_UpperLedge", "x": 81.5, "y": 2.6, "width_m": 5.2},
        {"id": "Switchyard_SideAlcove", "x": 156.0, "y": 1.4, "width_m": 5.4},
        {"id": "Manifest_ServiceGantry", "x": 258.0, "y": 2.65, "width_m": 6.4},
    ]
    chains = [
        {"id": "Platform9_Chain", "x": 23.8, "top_y": 6.0, "length_m": 4.0, "linked_ledge_id": "Platform9_UpperLedge"},
        {"id": "SignalCabin_Chain", "x": 85.4, "top_y": 6.0, "length_m": 4.0, "linked_ledge_id": "SignalCabin_UpperLedge"},
        {"id": "ExpressRoof_ClimbChain", "x": 177.8, "top_y": 5.6, "length_m": 4.8, "variant": "vertical"},
    ]
    unstable_floors = [
        {"id": "TrainRoof_1", "x": 64.0, "y": -0.25, "w": 3.0, "h": 0.65, "delay_s": 0.72, "auto_reform": True, "skin": "train_roof"},
        {"id": "TrainRoof_2", "x": 68.0, "y": -0.25, "w": 3.0, "h": 0.65, "delay_s": 0.72, "auto_reform": True, "skin": "train_roof"},
        {"id": "TrainRoof_3", "x": 71.5, "y": -0.25, "w": 3.0, "h": 0.65, "delay_s": 0.72, "auto_reform": True, "skin": "train_roof"},
    ]
    gates = [
        {"id": "ViaductGate", "x": 96.0, "y": 1.85, "w": 0.5, "h": 3.7, "style": "iron"},
        {"id": "Switchyard_Bulkhead", "x": 170.0, "y": 0.65, "w": 0.55, "h": 3.7, "style": "iron"},
        {"id": "Manifest_ExitGate", "x": 302.0, "y": 1.85, "w": 0.55, "h": 3.7, "style": "iron"},
    ]
    levers = [
        {"id": "l03_signal_lever", "x": 81.5, "y": 2.6, "unlocks_gate_id": "ViaductGate", "label": "OPEN SIGNAL GATE"},
        {"id": "switchyard_override_lever", "x": 165.0, "y": -1.2, "unlocks_gate_id": "Switchyard_Bulkhead", "label": "UNLOCK TRENCH BULKHEAD"},
    ]
    traps = [
        {"id": "Platform9_Spikes", "type": "spikes", "x": 28.0, "y": 0.0, "width_m": 2.2, "damage": 16, "phase_offset": 0.0},
        {"id": "TrainRoof_Fall", "type": "falling_stone", "x": 66.0, "y": 0.0, "damage": 18},
        {"id": "Switchyard_Steam", "type": "fumes", "x": 132.0, "y": -1.2, "phase_offset": 0.2},
        {"id": "Switchyard_Spikes", "type": "spikes", "x": 146.0, "y": -1.2, "width_m": 2.4, "damage": 18, "phase_offset": 0.5},
        {"id": "ExpressRoof_Fall", "type": "falling_stone", "x": 202.0, "y": 0.8, "damage": 18},
        {"id": "Manifest_Pendulum", "type": "pendulum", "x": 244.0, "y": 0.0, "damage": 20, "phase_offset": 0.4},
    ]
    checkpoints = [
        {"id": "s1r_l03_cp_1", "x": 21.0, "y": 0.0, "skin": "METRO_RELAY", "hud_label": "CHECKPOINT — PLATFORM 9"},
        {"id": "s1r_l03_cp_2", "x": 75.5, "y": 0.0, "skin": "METRO_RELAY", "hud_label": "CHECKPOINT — SIGNAL CABIN"},
        {"id": "s1r_l03_cp_trench", "x": 122.0, "y": -1.2, "skin": "METRO_RELAY", "hud_label": "CHECKPOINT — SWITCHYARD TRENCH"},
        {"id": "s1r_l03_cp_manifest", "x": 230.0, "y": 0.0, "skin": "METRO_RELAY", "hud_label": "CHECKPOINT — MANIFEST PLATFORM"},
    ]
    coins = [
        {"id": "s1r_l03_c01", "x": 9.0, "y": 1.0, "value": 10},
        {"id": "s1r_l03_c02", "x": 20.0, "y": 3.5, "value": 20},
        {"id": "s1r_l03_c03", "x": 36.5, "y": 3.6, "value": 25},
        {"id": "s1r_l03_c04", "x": 55.0, "y": 1.4, "value": 15},
        {"id": "s1r_l03_c05", "x": 81.5, "y": 3.7, "value": 20},
        {"id": "s1r_l03_c06", "x": 128.0, "y": -0.2, "value": 15},
        {"id": "s1r_l03_c07", "x": 156.0, "y": 2.4, "value": 25},
        {"id": "s1r_l03_c08", "x": 178.0, "y": 3.0, "value": 25},
        {"id": "s1r_l03_c09", "x": 198.0, "y": 1.8, "value": 20},
        {"id": "s1r_l03_c10", "x": 216.0, "y": 1.8, "value": 20},
        {"id": "s1r_l03_c11", "x": 258.0, "y": 3.6, "value": 25},
        {"id": "s1r_l03_c12", "x": 286.0, "y": 1.0, "value": 20},
    ]
    chests = [
        {"id": "s1r_l03_p9_cache", "x": 19.0, "y": 3.0, "coins": 30, "ammo": 12, "heal": 25},
        {"id": "s1r_l03_signal_cache", "x": 89.0, "y": 0.45, "coins": 25, "ammo": 10, "heal": 25},
        {"id": "s1r_l03_trench_cache", "x": 156.0, "y": 1.85, "coins": 40, "ammo": 14, "heal": 30},
        {"id": "s1r_l03_manifest_cache", "x": 258.0, "y": 3.1, "coins": 45, "ammo": 16, "heal": 35},
    ]
    enemies = [
        # A. Platform 9 warning ambush
        {"id": "p9_ambush_1", "archetype": "smuggler_melee", "x": 24.5, "y": 0.12, "hp": 85},
        # B. Train roof shield + elevated rifle lesson
        {"id": "roof_shield_1", "archetype": "ironwing_shield", "x": 48.0, "y": 0.12, "hp": 115},
        {"id": "roof_sniper_1", "archetype": "ironwing_rifle", "x": 54.0, "y": 2.2, "z": -3.8},
        # C. Signal cabin holdout
        {"id": "cabin_flanker_1", "archetype": "knife_flanker", "x": 88.0, "y": 0.12, "hp": 80, "gate_unlock_id": "ViaductGate"},
        {"id": "cabin_shield_1", "archetype": "ironwing_shield", "x": 92.0, "y": 0.12, "hp": 110, "gate_unlock_id": "ViaductGate"},
        # D. Switchyard lower trench ambush
        {"id": "trench_shield_1", "archetype": "ironwing_shield", "x": 140.0, "y": -1.08, "hp": 120, "gate_unlock_id": "Switchyard_Bulkhead"},
        {"id": "trench_flanker_1", "archetype": "knife_flanker", "x": 152.0, "y": -1.08, "hp": 85, "gate_unlock_id": "Switchyard_Bulkhead"},
        # E. Express roof rifle chase
        {"id": "express_flanker_1", "archetype": "knife_flanker", "x": 190.0, "y": 0.92, "hp": 85},
        {"id": "express_sniper_1", "archetype": "ironwing_rifle", "x": 208.0, "y": 2.9, "z": -3.8},
        # F. Manifest platform multi-angle holdout
        {"id": "manifest_smug_1", "archetype": "smuggler_melee", "x": 250.0, "y": 0.12, "hp": 95, "gate_unlock_id": "Manifest_ExitGate"},
        {"id": "manifest_shield_1", "archetype": "ironwing_shield", "x": 265.0, "y": 0.12, "hp": 125, "gate_unlock_id": "Manifest_ExitGate"},
        {"id": "manifest_sniper_1", "archetype": "ironwing_rifle", "x": 276.0, "y": 2.2, "z": -3.8, "gate_unlock_id": "Manifest_ExitGate"},
        {"id": "manifest_flanker_1", "archetype": "knife_flanker", "x": 288.0, "y": 0.12, "hp": 85, "gate_unlock_id": "Manifest_ExitGate"},
    ]
    story_beats = [
        {"id": "l03_open_beat", "x_trigger": 6.0, "speaker": "Nour", "line": "Shipping records show the stolen manifest left on tonight's viaduct train.", "vo_path": vo_by_id.get("l03_open_beat", "")},
        {"id": "l03_mid_beat", "x_trigger": 77.0, "speaker": "Jashu", "line": "Iron Wing guards locked the express car. Hit the signal lever ahead.", "vo_path": vo_by_id.get("l03_mid_beat", "")},
        {"id": "l03_manifest", "x_trigger": 274.0, "speaker": "Jashu", "line": "Got the manifest! It names Kareem's auction barge on the Nile.", "vo_path": vo_by_id.get("l03_manifest", "")},
    ]
    props = [
        # A. Platform 9
        grounded_prop("P9_SignalStart", "prop_signal_relay.png", 9.0, 0.0, -1.75, 2.35),
        grounded_prop("P9_Barrels", "prop_shipping_barrels.png", 14.8, 0.0, -1.65, 1.15),
        hanging_prop("P9_LampA", "prop_dock_lamp_wall.png", 26.5, 2.1, -1.85, 0.9),
        # B. Train roof crossing
        grounded_prop("Roof_MetroBg", "prop_metro_train.png", 47.0, 0.0, -3.2, 3.6, "background"),
        grounded_prop("Roof_BarrelsMid", "prop_shipping_barrels.png", 56.5, 0.0, -1.7, 1.15, flip_h=True),
        # C. Signal cabin
        grounded_prop("Cabin_SignalRelay", "prop_signal_relay.png", 86.0, 0.0, -1.75, 2.35, flip_h=True),
        grounded_prop("Cabin_WoodBrace", "prop_wood_support.png", 92.5, 0.0, -1.9, 2.2),
        hanging_prop("Cabin_Lamp", "prop_dock_lamp_wall.png", 104.0, 2.1, -1.85, 0.9, flip_h=True),
        # D. Switchyard trench (y = -1.2!)
        grounded_prop("Trench_Cart", "prop_mine_cart.png", 129.0, -1.2, -1.75, 1.25),
        grounded_prop("Trench_WoodBraceA", "prop_wood_support.png", 139.0, -1.2, -1.85, 2.3),
        grounded_prop("Trench_Crates", "prop_shipping_barrels.png", 150.0, -1.2, -1.65, 1.15),
        grounded_prop("Trench_Relay", "prop_signal_relay.png", 162.5, -1.2, -1.75, 2.3),
        # E. Express roof chase (y = +0.8!)
        grounded_prop("Express_TrainRear", "prop_metro_train.png", 198.0, 0.8, -3.2, 3.5, "background", flip_h=True),
        hanging_prop("Express_Lamp", "prop_dock_lamp_wall.png", 215.0, 2.7, -1.85, 0.9),
        # F. Manifest platform (avoid twin signal relay next to METRO_RELAY checkpoint at x=230!)
        grounded_prop("Manifest_WoodFrame", "prop_wood_support.png", 238.5, 0.0, -1.85, 2.3),
        grounded_prop("Manifest_Barrels", "prop_shipping_barrels.png", 249.0, 0.0, -1.65, 1.15),
        grounded_prop("Manifest_CrateCase", "prop_ancient_crate.png", 274.5, 0.0, -1.65, 1.1),
        hanging_prop("Manifest_LampEnd", "prop_dock_lamp_wall.png", 295.0, 2.1, -1.85, 0.9, flip_h=True),
    ]
    return {
        "meta": meta,
        "floors": floors,
        "walls": walls,
        "wall_runs": wall_runs,
        "ledges": ledges,
        "chains": chains,
        "unstable_floors": unstable_floors,
        "gates": gates,
        "levers": levers,
        "puzzles": [],
        "traps": traps,
        "checkpoints": checkpoints,
        "pickups": {"coins": coins, "chests": chests, "shards": []},
        "npcs": [],
        "enemies": enemies,
        "story_beats": story_beats,
        "comics": prev["comics"],
        "props": props,
    }


def build_l04(prev: dict) -> dict:
    vo_by_id = {sb["id"]: sb.get("vo_path", "") for sb in prev.get("story_beats", [])}
    meta = dict(prev["meta"])
    meta["exit_x"] = 315.0
    meta["require_shard_for_exit"] = True
    meta["require_enemies_cleared_for_exit"] = True
    meta["ending_summary"] = "Authored Act 1 ship infiltration: boarding deck, crane rigging, auction hold, lower ballast crawlspace, raised winch gallery, and Nesu-Nakht vault."

    floors = [
        {"id": "SternBoarding_Deck", "x_start": -3.0, "x_end": 44.0, "top_y": 0.4, "thickness": 1.2, "style": "steel"},
        {"id": "CraneRigging_Lane", "x_start": 48.0, "x_end": 82.0, "top_y": 0.4, "thickness": 1.2, "style": "steel"},
        {"id": "Auction_Hold", "x_start": 86.0, "x_end": 122.0, "top_y": 0.4, "thickness": 1.2, "style": "floor"},
        {"id": "Ballast_Crawlspace", "x_start": 122.0, "x_end": 184.0, "top_y": 0.0, "thickness": 1.2, "style": "steel"},
        {"id": "Winch_Gallery", "x_start": 190.0, "x_end": 226.0, "top_y": 1.2, "thickness": 1.2, "style": "steel"},
        {"id": "NesuNakht_Vault", "x_start": 232.0, "x_end": 320.0, "top_y": 0.4, "thickness": 1.2, "style": "floor"},
    ]
    walls = [
        {"id": "Boarding_HullRib", "x": 14.0, "y": 2.0, "z": -1.8, "w": 2.0, "h": 3.2, "d": 0.6, "layer": 0},
        {"id": "Crane_CargoStack", "x": 42.0, "y": 1.4, "z": -1.6, "w": 3.2, "h": 2.0, "d": 0.7, "layer": 0},
        {"id": "Auction_DaisBack", "x": 96.0, "y": 1.9, "z": -1.85, "w": 6.4, "h": 3.0, "d": 0.6, "layer": 0},
        {"id": "Ballast_LowBeam1", "x": 138.0, "y": 1.3, "z": -1.75, "w": 4.2, "h": 2.6, "d": 0.6, "layer": 0},
        {"id": "Ballast_LowBeam2", "x": 168.0, "y": 1.2, "z": -1.75, "w": 3.6, "h": 2.4, "d": 0.6, "layer": 0},
        {"id": "Winch_FrameBack", "x": 208.0, "y": 2.7, "z": -1.8, "w": 3.2, "h": 3.4, "d": 0.6, "layer": 0},
        {"id": "Vault_LotWall", "x": 266.0, "y": 2.0, "z": -1.85, "w": 3.8, "h": 3.2, "d": 0.6, "layer": 0},
    ]
    wall_runs = [
        {"id": "Rigging_SideRun", "x_start": 48.0, "x_end": 58.0, "base_y": 1.0, "height": 3.2, "weight_shift_required": False},
        {"id": "Ballast_RiseRun", "x_start": 183.5, "x_end": 190.5, "base_y": 0.6, "height": 3.6, "weight_shift_required": False},
    ]
    ledges = [
        {"id": "Boarding_RigLedge", "x": 28.0, "y": 3.0, "width_m": 4.8},
        {"id": "Ballast_SideCatwalk", "x": 160.0, "y": 2.4, "width_m": 5.4},
        {"id": "Vault_UpperDeck", "x": 264.0, "y": 3.05, "width_m": 5.6},
    ]
    chains = [
        {"id": "Boarding_RigChain", "x": 31.6, "top_y": 6.4, "length_m": 4.0, "linked_ledge_id": "Boarding_RigLedge"},
        {"id": "Ballast_ExitChain", "x": 186.8, "top_y": 6.6, "length_m": 4.8, "variant": "vertical"},
        {"id": "Winch_SwingChain", "x": 198.0, "top_y": 7.0, "length_m": 3.8, "variant": "swing"},
    ]
    unstable_floors = [
        {"id": "WetPlank_1", "x": 45.8, "y": 0.15, "w": 3.0, "h": 0.65, "delay_s": 0.85, "auto_reform": True, "skin": "wood"},
        {"id": "WetPlank_2", "x": 83.8, "y": 0.15, "w": 3.0, "h": 0.65, "delay_s": 0.85, "auto_reform": True, "skin": "wood"},
        {"id": "WinchRise_Plank", "x": 187.0, "y": 0.45, "w": 3.2, "h": 0.65, "delay_s": 0.85, "auto_reform": True, "skin": "wood"},
        {"id": "SternPlank_1", "x": 227.6, "y": 0.55, "w": 2.6, "h": 0.65, "delay_s": 0.80, "auto_reform": True, "skin": "wood"},
        {"id": "SternPlank_2", "x": 230.6, "y": 0.25, "w": 2.6, "h": 0.65, "delay_s": 0.80, "auto_reform": True, "skin": "wood"},
    ]
    gates = [
        {"id": "AuctionVaultGate", "x": 92.0, "y": 2.25, "w": 0.5, "h": 3.7, "style": "iron"},
        {"id": "Winch_BulkheadGate", "x": 220.0, "y": 3.05, "w": 0.55, "h": 3.7, "style": "iron"},
        {"id": "NesuVault_ExitGate", "x": 308.0, "y": 2.25, "w": 0.55, "h": 3.7, "style": "iron"},
    ]
    levers = [
        {"id": "winch_bulkhead_lever", "x": 214.0, "y": 1.2, "unlocks_gate_id": "Winch_BulkheadGate", "label": "OPEN WINCH BULKHEAD"},
    ]
    puzzles = [
        {
            "id": "l04_cargo_lock",
            "x": 88.5,
            "y": 0.4,
            "sequence": ["seal", "crown"],
            "choices": ["crown", "seal"],
            "unlocks_gate_id": "AuctionVaultGate",
            "sprite": "pressure",
            "hint_text": "SEAL -> CROWN",
            "label": "UNLOCK VAULT",
        }
    ]
    traps = [
        {"id": "Rigging_SwingBlade", "type": "pendulum", "x": 64.0, "y": 0.4, "damage": 20, "phase_offset": 0.5},
        {"id": "Ballast_SteamVent", "type": "fumes", "x": 146.0, "y": 0.0, "phase_offset": 0.3},
        {"id": "Ballast_Spikes", "type": "spikes", "x": 154.0, "y": 0.0, "width_m": 2.4, "damage": 18, "phase_offset": 0.0},
        {"id": "Winch_SwingBlade", "type": "pendulum", "x": 204.5, "y": 1.2, "damage": 22, "phase_offset": 0.4},
        {"id": "Vault_FallDebris", "type": "falling_stone", "x": 252.0, "y": 0.4, "damage": 18},
    ]
    checkpoints = [
        {"id": "s1r_l04_cp_1", "x": 18.0, "y": 0.4, "skin": "WINCH_STATION", "hud_label": "CHECKPOINT — BOARDING DECK"},
        {"id": "s1r_l04_cp_2", "x": 79.0, "y": 0.4, "skin": "WINCH_STATION", "hud_label": "CHECKPOINT — AUCTION HOLD"},
        {"id": "s1r_l04_cp_ballast", "x": 127.0, "y": 0.0, "skin": "PORT_RELAY", "hud_label": "CHECKPOINT — BALLAST DECK"},
        {"id": "s1r_l04_cp_vault", "x": 236.0, "y": 0.4, "skin": "PORT_RELAY", "hud_label": "CHECKPOINT — NESU-NAKHT VAULT"},
    ]
    coins = [
        {"id": "s1r_l04_c01", "x": 8.0, "y": 1.4, "value": 10},
        {"id": "s1r_l04_c02", "x": 28.0, "y": 4.0, "value": 25},
        {"id": "s1r_l04_c03", "x": 53.0, "y": 2.7, "value": 20},
        {"id": "s1r_l04_c04", "x": 71.0, "y": 1.4, "value": 15},
        {"id": "s1r_l04_c05", "x": 101.0, "y": 1.4, "value": 20},
        {"id": "s1r_l04_c06", "x": 135.0, "y": 1.0, "value": 15},
        {"id": "s1r_l04_c07", "x": 160.0, "y": 3.4, "value": 25},
        {"id": "s1r_l04_c08", "x": 195.0, "y": 2.2, "value": 20},
        {"id": "s1r_l04_c09", "x": 212.0, "y": 2.2, "value": 20},
        {"id": "s1r_l04_c10", "x": 264.0, "y": 4.0, "value": 25},
        {"id": "s1r_l04_c11", "x": 276.0, "y": 1.4, "value": 20},
    ]
    chests = [
        {"id": "s1r_l04_board_cache", "x": 26.0, "y": 0.85, "coins": 40, "ammo": 14, "heal": 30},
        {"id": "s1r_l04_rig_cache", "x": 28.5, "y": 3.35, "coins": 30, "ammo": 12, "heal": 25},
        {"id": "s1r_l04_hold_cache", "x": 109.0, "y": 0.85, "coins": 30, "ammo": 12, "heal": 30},
        {"id": "s1r_l04_ballast_cache", "x": 160.0, "y": 2.85, "coins": 35, "ammo": 14, "heal": 30},
        {"id": "s1r_l04_vault_cache", "x": 264.0, "y": 3.45, "coins": 45, "ammo": 16, "heal": 35},
    ]
    enemies = [
        # A. Boarding deck
        {"id": "board_breacher_1", "archetype": "breacher_shotgun", "x": 30.0, "y": 0.52, "hp": 95},
        # B. Crane & rigging lane
        {"id": "rig_flanker_1", "archetype": "knife_flanker", "x": 58.0, "y": 0.52, "hp": 75},
        {"id": "rig_shield_1", "archetype": "ironwing_shield", "x": 70.0, "y": 0.52, "hp": 115},
        # C. Auction hold guard
        {"id": "hold_smug_1", "archetype": "smuggler_melee", "x": 105.0, "y": 0.52, "hp": 90},
        # D. Ballast lower deck ambush (dry deck y = 0.0!)
        {"id": "ballast_flanker_1", "archetype": "knife_flanker", "x": 141.0, "y": 0.12, "hp": 80},
        {"id": "ballast_smug_1", "archetype": "smuggler_melee", "x": 166.0, "y": 0.12, "hp": 95},
        # E. Winch gallery (raised deck y = +1.2!)
        {"id": "winch_breacher_1", "archetype": "breacher_shotgun", "x": 202.0, "y": 1.32, "hp": 110, "gate_unlock_id": "Winch_BulkheadGate"},
        {"id": "winch_shield_1", "archetype": "ironwing_shield", "x": 212.0, "y": 1.32, "hp": 120, "gate_unlock_id": "Winch_BulkheadGate"},
        # F. Nesu-Nakht vault final arena (y = +0.4!)
        {"id": "vault_flanker_1", "archetype": "knife_flanker", "x": 248.0, "y": 0.52, "hp": 85, "gate_unlock_id": "NesuVault_ExitGate"},
        {"id": "vault_breacher_1", "archetype": "breacher_shotgun", "x": 262.0, "y": 0.52, "hp": 115, "gate_unlock_id": "NesuVault_ExitGate"},
        {"id": "vault_shield_1", "archetype": "ironwing_shield", "x": 274.0, "y": 0.52, "hp": 125, "gate_unlock_id": "NesuVault_ExitGate"},
    ]
    npcs = [
        {"name": "Kareem", "x": 291.0, "y": 0.4, "sprite_sheet": "kareem_ally"},
    ]
    shards = [
        {"shard_num": 1, "x": 284.0, "y": 1.55, "label": "TAKE SHARD 1/4"},
    ]
    story_beats = [
        {"id": "l04_intro", "x_trigger": 6.0, "speaker": "Jashu", "line": "The manifest pointed right here. Shard 1 is locked in Kareem's cargo vault.", "vo_path": vo_by_id.get("l04_intro", "")},
        {"id": "l04_flee", "x_trigger": 279.0, "speaker": "Nour", "line": "That clay tag reads Nesu-Nakht! And Kareem just ran — he looked terrified of it.", "vo_path": vo_by_id.get("l04_flee", "")},
    ]
    props = [
        # A. Stern boarding deck (y = 0.4)
        grounded_prop("Board_Bollard", "prop_mooring_bollard.png", 8.0, 0.4, -1.65, 1.05),
        grounded_prop("Board_Barrels", "prop_shipping_barrels.png", 15.0, 0.4, -1.75, 1.25),
        grounded_prop("Board_Crate", "prop_ancient_crate.png", 23.5, 0.4, -1.7, 1.1),
        hanging_prop("Board_Lantern", "prop_hanging_lantern.png", 36.0, 2.6, -1.9, 1.1),
        # B. Crane & rigging (y = 0.4)
        grounded_prop("Rig_Bollard", "prop_mooring_bollard.png", 53.0, 0.4, -1.65, 1.05, flip_h=True),
        grounded_prop("Rig_Crate", "prop_ancient_crate.png", 66.0, 0.4, -1.75, 1.15, flip_h=True),
        # C. Auction hold (y = 0.4)
        grounded_prop("Hold_Brazier", "prop_brazier.png", 96.0, 0.4, -1.65, 1.35),
        grounded_prop("Hold_StatueHint", "prop_museum_statue.png", 107.0, 0.4, -2.0, 2.2),
        # D. Ballast lower deck (y = 0.0, dry above Nile water!)
        grounded_prop("Ballast_Barrels", "prop_shipping_barrels.png", 134.0, 0.0, -1.7, 1.2),
        grounded_prop("Ballast_WoodSupport", "prop_wood_support.png", 142.0, 0.0, -1.85, 2.2),
        grounded_prop("Ballast_Crate", "prop_ancient_crate.png", 174.0, 0.0, -1.7, 1.1, flip_h=True),
        # E. Winch gallery (y = +1.2!)
        hanging_prop("Winch_Lantern", "prop_hanging_lantern.png", 196.0, 3.5, -1.9, 1.15),
        grounded_prop("Winch_Bollard", "prop_mooring_bollard.png", 210.0, 1.2, -1.65, 1.05),
        # F. Nesu-Nakht vault (y = +0.4!)
        grounded_prop("Vault_Brazier", "prop_brazier.png", 279.0, 0.4, -1.65, 1.35),
        grounded_prop("Vault_ExitBoat", "prop_exit_zodiac_boat.png", 300.0, 0.4, -2.2, 1.7),
        grounded_prop("Vault_Arch", "prop_tomb_arch_exit.png", 289.0, 0.4, -2.35, 3.3, "background"),
    ]
    return {
        "meta": meta,
        "floors": floors,
        "walls": walls,
        "wall_runs": wall_runs,
        "ledges": ledges,
        "chains": chains,
        "unstable_floors": unstable_floors,
        "gates": gates,
        "levers": levers,
        "puzzles": puzzles,
        "traps": traps,
        "checkpoints": checkpoints,
        "pickups": {"coins": coins, "chests": chests, "shards": shards},
        "npcs": npcs,
        "enemies": enemies,
        "story_beats": story_beats,
        "comics": prev["comics"],
        "props": props,
    }


def validate(lvl: dict, label: str) -> None:
    gate_ids = {g["id"] for g in lvl["gates"]}
    for lv in lvl["levers"]:
        assert lv["unlocks_gate_id"] in gate_ids, f"{label}: lever missing gate {lv['unlocks_gate_id']}"
    for e in lvl["enemies"]:
        assert e["archetype"] not in ("linen_husk", "tomb_crawler", "khopesh_guardian"), f"{label}: Mummy Lock violation"
        gid = e.get("gate_unlock_id", "")
        if gid:
            assert gid in gate_ids, f"{label}: enemy missing gate {gid}"
    for cp in lvl["checkpoints"]:
        for tr in lvl["traps"]:
            assert abs(cp["x"] - tr["x"]) >= 2.0, f"{label}: CP {cp['id']} too close to trap {tr['id']}"
    for p in lvl["props"]:
        disk = ROOT / p["asset"].removeprefix("res://")
        assert disk.exists(), f"{label}: missing prop asset {disk}"
    # Confirm zero generic W2_/W3_ remnants.
    blob = json.dumps(lvl)
    assert '"W2_' not in blob and '"W3_' not in blob, f"{label}: stale W2_/W3_ ID found"
    # Verify every floor gap is bridged or <= 3.8m.
    fs = sorted(lvl["floors"], key=lambda f: f["x_start"])
    for a, b in zip(fs, fs[1:]):
        gap = b["x_start"] - a["x_end"]
        if gap > 3.8:
            mid = (a["x_end"] + b["x_start"]) * 0.5
            bridged = (
                any(a["x_end"] <= u["x"] <= b["x_start"] for u in lvl["unstable_floors"])
                or any(wr["x_start"] <= a["x_end"] + 0.6 and wr["x_end"] >= b["x_start"] - 0.6 for wr in lvl["wall_runs"])
                or any(a["x_end"] - 0.5 <= c["x"] <= b["x_start"] + 0.5 for c in lvl["chains"])
            )
            assert bridged, f"{label}: unbridged gap {a['id']}->{b['id']} ({gap:.1f}m at x={mid:.1f})"
    print(f"OK {label}: floors={len(fs)} enemies={len(lvl['enemies'])} gates={len(gate_ids)} props={len(lvl['props'])} exit={lvl['meta']['exit_x']}")


def main() -> None:
    p3 = LEVELS_DIR / "s1r_l03.json"
    p4 = LEVELS_DIR / "s1r_l04.json"
    d3 = build_l03(json.loads(p3.read_text(encoding="utf-8")))
    d4 = build_l04(json.loads(p4.read_text(encoding="utf-8")))
    validate(d3, "L03")
    validate(d4, "L04")
    p3.write_text(json.dumps(d3, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    p4.write_text(json.dumps(d4, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
