"""Expand Season 1 Reboot Levels 03-15 into multi-wing expeditions (T-030).

- Fixes the 6-minute campaign speedrun issue:
  1. Enables `require_enemies_cleared_for_exit: true` on action chapters (L03-L06, L08-L15)
     so players cannot sprint past every encounter straight to `exit_x`.
  2. Appends 2 authored expedition wings after each level's original `f_end` (extending
     L03-L15 from ~96-124 m to ~250-330 m, keeping L07 as a lighter camp breather and
     preserving L16's Oath Stone cave-seal finale intact).
  3. Adds real mixed combat squads (strictly Mummy-Locked: zero mummies before L14!),
     locked wing gates with levers, wall-runs, ledges, chains, crumbling slabs, traps,
     discovery chests, coin trails, checkpoints, and grounded biome-matched decorative props.
- Strictly preserves every existing X coordinate in L03-L16 so all canon/puzzle/boss/NPC
  anchors stay exact. Never touches L01, L02, or protected data/levels/s1_l02.json (D08).
"""

from __future__ import annotations

import copy
import json
from pathlib import Path
from typing import Dict, List

ROOT = Path(__file__).resolve().parent.parent
LEVELS_DIR = ROOT / "data" / "season_1_reboot" / "levels"

# Safe human/scarab enemy rosters per level (Mummy Lock: mummies ONLY on L14-L15).
ENEMY_ROSTERS: Dict[int, List[str]] = {
    3: ["smuggler_melee", "knife_flanker", "ironwing_shield", "ironwing_rifle"],
    4: ["smuggler_melee", "knife_flanker", "breacher_shotgun", "ironwing_shield"],
    5: ["smuggler_melee", "scarab_swarm", "ironwing_rifle", "cultist_brute"],
    6: ["scarab_swarm", "scarab_swarm", "cultist_brute", "ironwing_rifle"],
    7: ["smuggler_melee", "knife_flanker"],
    8: ["scarab_swarm", "ironwing_shield", "saboteur_grenadier", "cultist_brute"],
    9: ["ironwing_shield", "ironwing_rifle", "breacher_shotgun", "saboteur_grenadier"],
    10: ["ironwing_shield", "ironwing_rifle", "breacher_shotgun", "cultist_brute"],
    11: ["smuggler_melee", "knife_flanker", "breacher_shotgun", "ironwing_rifle"],
    12: ["ironwing_shield", "knife_flanker", "ironwing_rifle", "cultist_brute"],
    13: ["scarab_swarm", "saboteur_grenadier", "ironwing_rifle", "cultist_brute"],
    14: ["linen_husk", "tomb_crawler", "scarab_swarm", "khopesh_guardian"],
    15: ["linen_husk", "tomb_crawler", "khopesh_guardian", "ironwing_rifle"],
}

CHECKPOINT_SKINS: Dict[int, str] = {
    3: "METRO_RELAY",
    4: "PORT_RELAY",
    5: "ANCIENT_STATUE",
    6: "ANCIENT_STATUE",
    7: "CAMP_BRAZIER",
    8: "ANCIENT_STATUE",
    9: "WINCH_STATION",
    10: "WINCH_STATION",
    11: "PORT_RELAY",
    12: "ANCIENT_STATUE",
    13: "CAMP_BRAZIER",
    14: "ANCIENT_STATUE",
    15: "ANCIENT_STATUE",
}

GATE_STYLES: Dict[int, str] = {
    3: "iron", 4: "iron", 5: "tomb", 6: "tomb", 7: "iron",
    8: "tomb", 9: "iron", 10: "iron", 11: "iron", 12: "iron",
    13: "tomb", 14: "tomb", 15: "tomb",
}

WING_META: Dict[int, tuple[str, str]] = {
    3: ("SWITCHYARD", "OVERPASS"),
    4: ("MIDSHIP HOLD", "STERN DECK"),
    5: ("SUN GALLERY", "DESCENT SHAFT"),
    6: ("SCARAB VAULT", "ESCAPE RAMP"),
    7: ("OUTER RIDGE", "TRAILHEAD"),
    8: ("OBLIQUE HALL", "SEALED STAIR"),
    9: ("EAST BENCH", "CRANE BRIDGE"),
    10: ("GANTRY RUN", "EVAC RAMP"),
    11: ("CARGO BAYS", "AFT LOCK"),
    12: ("CELL BLOCK B", "QUARRY GATE"),
    13: ("CANYON PASS", "MINE MOUTH"),
    14: ("DEEP VEIN", "ROYAL CRYPT"),
    15: ("OUTER SANCTUM", "ASCENT GATE"),
}

ENEMY_STATS: Dict[str, tuple[int, int]] = {
    "smuggler_melee": (90, 0),
    "knife_flanker": (80, 0),
    "ironwing_shield": (125, 0),
    "ironwing_rifle": (85, 0),
    "breacher_shotgun": (115, 0),
    "cultist_brute": (165, 0),
    "saboteur_grenadier": (95, 0),
    "scarab_swarm": (70, 0),
    "linen_husk": (105, 0),
    "tomb_crawler": (95, 0),
    "khopesh_guardian": (140, 0),
}

SLAB_SKINS: Dict[int, str] = {
    3: "train_roof", 4: "wood", 5: "stone", 6: "stone", 7: "stone",
    8: "stone", 9: "steel", 10: "steel", 11: "wood", 12: "stone",
    13: "stone", 14: "stone", 15: "stone",
}


def clone_grounded_prop(templates: List[dict], idx: int, prop_id: str, x: float, z_override: float | None = None, flip: bool = False) -> dict:
    tpl = copy.deepcopy(templates[idx % len(templates)])
    tpl["id"] = prop_id
    pos = list(tpl["position"])
    pos[0] = round(x, 2)
    if z_override is not None:
        pos[2] = round(z_override, 2)
    tpl["position"] = pos
    tpl["flip_h"] = flip
    tpl["collision"] = False
    return tpl


def already_expanded(d: dict) -> bool:
    return any(str(f.get("id", "")).startswith("W2_") for f in d.get("floors", []))


def expand_level(lvl: int) -> None:
    lp = LEVELS_DIR / f"s1r_l{lvl:02d}.json"
    d = json.loads(lp.read_text(encoding="utf-8"))
    if already_expanded(d):
        print(f"L{lvl:02d}: already expanded (skip)")
        return

    meta = d["meta"]
    is_breather = (lvl == 7)
    meta["require_enemies_cleared_for_exit"] = not is_breather

    floors = d.setdefault("floors", [])
    walls = d.setdefault("walls", [])
    wall_runs = d.setdefault("wall_runs", [])
    ledges = d.setdefault("ledges", [])
    chains = d.setdefault("chains", [])
    unstable = d.setdefault("unstable_floors", [])
    gates = d.setdefault("gates", [])
    levers = d.setdefault("levers", [])
    traps = d.setdefault("traps", [])
    cps = d.setdefault("checkpoints", [])
    coins = d.setdefault("pickups", {}).setdefault("coins", [])
    chests = d.setdefault("pickups", {}).setdefault("chests", [])
    enemies = d.setdefault("enemies", [])
    props = d.setdefault("props", [])

    # Pick only safe midground/background grounded prop templates (skip exit arches so mid-level looks intentional).
    prop_tpls = [p for p in props if "exit" not in str(p.get("asset", "")).lower() and "mirror_plate" not in str(p.get("asset", "")).lower()]
    if not prop_tpls:
        prop_tpls = list(props)

    base_x = round(max(float(f["x_end"]) for f in floors), 1)
    skin_cp = CHECKPOINT_SKINS[lvl]
    g_style = GATE_STYLES[lvl]
    slab_skin = SLAB_SKINS[lvl]
    roster = ENEMY_ROSTERS[lvl]
    w2_name, w3_name = WING_META[lvl]

    # --- WING 2: ~92m multi-tier combat + traversal wing (starts directly from base_x, zero sky gap) ---
    w2_s = base_x
    w2_e = w2_s + (64.0 if is_breather else 92.0)
    floors.append({
        "id": f"W2_L{lvl:02d}_DeckA",
        "x_start": w2_s,
        "x_end": w2_e,
        "top_y": 0.0,
        "thickness": 1.2,
        "style": "steel" if lvl in (3, 4, 9, 10, 11) else "floor",
    })
    walls.append({
        "id": f"W2_L{lvl:02d}_WallA",
        "x": w2_s + 18.0, "y": 1.6, "z": -1.8, "w": 2.8, "h": 3.2, "d": 0.6, "layer": 0,
    })
    walls.append({
        "id": f"W2_L{lvl:02d}_WallB",
        "x": w2_s + 46.0, "y": 1.4, "z": -1.75, "w": 3.2, "h": 2.8, "d": 0.6, "layer": 0,
    })
    cps.append({
        "id": f"s1r_l{lvl:02d}_w2_cp",
        "x": w2_s + 6.0,
        "y": 0.0,
        "skin": skin_cp,
        "hud_label": f"CHECKPOINT — {w2_name}",
    })
    ledges.append({
        "id": f"W2_L{lvl:02d}_LedgeA",
        "x": w2_s + 26.0,
        "y": 2.65,
        "width_m": 5.4,
    })
    chains.append({
        "id": f"W2_L{lvl:02d}_ChainA",
        "x": w2_s + 30.8,
        "top_y": 6.2,
        "length_m": 4.0,
        "linked_ledge_id": f"W2_L{lvl:02d}_LedgeA",
    })
    chests.append({
        "id": f"s1r_l{lvl:02d}_w2_cache",
        "x": w2_s + 26.0,
        "y": 2.95,
        "coins": 35,
        "ammo": 14,
        "heal": 30,
    })
    if not is_breather:
        traps.append({
            "id": f"W2_L{lvl:02d}_SpikesA",
            "type": "spikes",
            "x": w2_s + 14.0,
            "y": 0.0,
            "width_m": 2.6,
            "damage": 18,
            "phase_offset": 0.2,
        })
        traps.append({
            "id": f"W2_L{lvl:02d}_PendulumA",
            "type": "pendulum",
            "x": w2_s + 39.0,
            "y": 0.0,
            "damage": 22,
            "phase_offset": 0.5,
        })
        # Wing 2 mixed combat squad (gated bulkhead at w2_e - 6.0).
        w2_gate_id = f"W2_L{lvl:02d}_Gate"
        gates.append({
            "id": w2_gate_id,
            "x": w2_e - 6.0,
            "y": 1.85,
            "w": 0.55,
            "h": 3.7,
            "style": g_style,
        })
        for ei, ex_off in enumerate((20.0, 34.0, 52.0, 62.0)):
            arch = roster[ei % len(roster)]
            hp_val, _ = ENEMY_STATS[arch]
            e_obj: dict = {
                "id": f"w2_l{lvl:02d}_e{ei + 1}",
                "archetype": arch,
                "x": w2_s + ex_off,
                "y": 0.12 if arch != "ironwing_rifle" else 2.2,
                "hp": hp_val,
                "gate_unlock_id": w2_gate_id,
            }
            if arch == "ironwing_rifle":
                e_obj["z"] = -3.6
            enemies.append(e_obj)
        traps.append({
            "id": f"W2_L{lvl:02d}_FallA",
            "type": "falling_stone",
            "x": w2_s + 72.0,
            "y": 0.0,
            "damage": 20,
        })
        levers.append({
            "id": f"w2_l{lvl:02d}_lever",
            "x": w2_e - 12.0,
            "y": 0.0,
            "unlocks_gate_id": w2_gate_id,
            "label": "OVERRIDE BULKHEAD",
        })
    else:
        # Lighter breather wing for L07.
        arch = roster[0]
        enemies.append({
            "id": f"w2_l{lvl:02d}_e1",
            "archetype": arch,
            "x": w2_s + 38.0,
            "y": 0.12,
            "hp": 80,
        })

    # Coins & grounded props along Wing 2.
    for ci in range(4):
        coins.append({
            "id": f"s1r_l{lvl:02d}_w2_c{ci + 1}",
            "x": w2_s + 10.0 + ci * 14.0,
            "y": 1.0 if ci % 2 == 0 else 2.3,
            "value": 15 if ci % 2 == 0 else 20,
        })
    for pi, px_off in enumerate((11.0, 29.0, 48.0, 68.0)):
        if w2_s + px_off < w2_e - 4.0:
            props.append(clone_grounded_prop(prop_tpls, pi, f"W2_L{lvl:02d}_Prop{pi + 1}", w2_s + px_off, flip=(pi % 2 == 1)))

    # --- GAP BRIDGE: crumbling slabs spanning 12 m into Wing 3 (zero impossible jumps!) ---
    if not is_breather:
        gap_s = w2_e
        for si in range(3):
            unstable.append({
                "id": f"W3_L{lvl:02d}_Slab_{si + 1}",
                "x": gap_s + 2.0 + si * 3.8,
                "y": -0.25,
                "w": 3.0,
                "h": 0.65,
                "delay_s": 0.72,
                "auto_reform": True,
                "skin": slab_skin,
            })
        w3_s = gap_s + 12.2
        w3_e = w3_s + 94.0
        floors.append({
            "id": f"W3_L{lvl:02d}_DeckB",
            "x_start": w3_s,
            "x_end": w3_e,
            "top_y": 0.0,
            "thickness": 1.2,
            "style": "floor",
        })
        wall_runs.append({
            "id": f"W3_L{lvl:02d}_WallRun",
            "x_start": w3_s + 16.0,
            "x_end": w3_s + 26.0,
            "base_y": 0.4,
            "height": 3.5,
        })
        ledges.append({
            "id": f"W3_L{lvl:02d}_LedgeB",
            "x": w3_s + 54.0,
            "y": 2.7,
            "width_m": 5.2,
        })
        walls.append({
            "id": f"W3_L{lvl:02d}_WallC",
            "x": w3_s + 38.0, "y": 1.6, "z": -1.8, "w": 2.8, "h": 3.2, "d": 0.6, "layer": 0,
        })
        walls.append({
            "id": f"W3_L{lvl:02d}_WallD",
            "x": w3_s + 68.0, "y": 1.5, "z": -1.75, "w": 3.4, "h": 3.0, "d": 0.6, "layer": 0,
        })
        cps.append({
            "id": f"s1r_l{lvl:02d}_w3_cp",
            "x": w3_s + 5.5,
            "y": 0.0,
            "skin": skin_cp,
            "hud_label": f"CHECKPOINT — {w3_name}",
        })
        chests.append({
            "id": f"s1r_l{lvl:02d}_w3_cache",
            "x": w3_s + 54.0,
            "y": 3.0,
            "coins": 40,
            "ammo": 16,
            "heal": 35,
        })
        traps.append({
            "id": f"W3_L{lvl:02d}_SpikesB",
            "type": "spikes",
            "x": w3_s + 30.0,
            "y": 0.0,
            "width_m": 2.8,
            "damage": 20,
            "phase_offset": 0.4,
        })
        traps.append({
            "id": f"W3_L{lvl:02d}_Boulder",
            "type": "boulder",
            "x": w3_s + 66.0,
            "y": 0.0,
            "run_distance_m": 20.0,
            "damage": 24,
        })
        w3_gate_id = f"W3_L{lvl:02d}_ExitGate"
        gates.append({
            "id": w3_gate_id,
            "x": w3_e - 12.0,
            "y": 1.85,
            "w": 0.55,
            "h": 3.7,
            "style": g_style,
        })
        for ei, ex_off in enumerate((19.0, 35.0, 48.0, 62.0, 74.0)):
            arch = roster[(ei + 1) % len(roster)]
            hp_val, _ = ENEMY_STATS[arch]
            e_obj = {
                "id": f"w3_l{lvl:02d}_e{ei + 1}",
                "archetype": arch,
                "x": w3_s + ex_off,
                "y": 0.12 if arch != "ironwing_rifle" else 2.2,
                "hp": hp_val,
                "gate_unlock_id": w3_gate_id,
            }
            if arch == "ironwing_rifle":
                e_obj["z"] = -3.6
            enemies.append(e_obj)
        for ci in range(5):
            coins.append({
                "id": f"s1r_l{lvl:02d}_w3_c{ci + 1}",
                "x": w3_s + 12.0 + ci * 14.0,
                "y": 1.0 if ci % 2 == 0 else 2.6,
                "value": 20,
            })
        for pi, px_off in enumerate((10.0, 27.0, 46.0, 64.0, 79.0)):
            props.append(clone_grounded_prop(prop_tpls, pi + 2, f"W3_L{lvl:02d}_Prop{pi + 1}", w3_s + px_off, flip=(pi % 2 == 0)))
        new_exit = round(w3_e - 5.0, 1)
    else:
        new_exit = round(w2_e - 5.0, 1)

    meta["exit_x"] = new_exit
    lp.write_text(json.dumps(d, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"L{lvl:02d}: expanded {base_x:.0f}m -> exit={new_exit:.0f}m (enemies={len(enemies)}, cps={len(cps)}, props={len(props)}, gate_exit={meta['require_enemies_cleared_for_exit']})")


def main() -> None:
    for lvl in range(3, 16):
        expand_level(lvl)


if __name__ == "__main__":
    main()
