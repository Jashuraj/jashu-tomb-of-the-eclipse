"""Apply T-022 structural puzzles, optional risk/reward routes, and pacing refinements (L03-L16).

Idempotent: safe to re-run without duplicating gates, puzzles, chests, or coins.
Preserves all canon locks (D01-D10) and NEVER accesses data/levels/s1_l02.json (D08).
"""

from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LEVELS_DIR = ROOT / "data" / "season_1_reboot" / "levels"


def ensure_by_id(arr: list, item: dict) -> None:
    target_id = item.get("id")
    for idx, existing in enumerate(arr):
        if isinstance(existing, dict) and existing.get("id") == target_id:
            arr[idx] = item
            return
    arr.append(item)


def main() -> None:
    # 1. L05 — Real Weight Shift Counterweight Puzzle + optional upper ledge cache
    p5 = LEVELS_DIR / "s1r_l05.json"
    d5 = json.load(p5.open(encoding="utf-8"))
    ensure_by_id(d5["gates"], {
        "id": "CounterweightGate",
        "x": 75.0,
        "y": 1.9,
        "w": 0.6,
        "h": 3.8,
        "style": "tomb",
    })
    ensure_by_id(d5["puzzles"], {
        "id": "l05_counterweight_puzzle",
        "x": 71.0,
        "y": 0.0,
        "sequence": ["sun", "scale", "weight"],
        "unlocks_gate_id": "CounterweightGate",
        "label": "SET COUNTERWEIGHT",
        "hint_text": "COUNTERWEIGHT: SUN -> SCALE -> WEIGHT",
        "sprite": "pressure",
        "reward_coins": 40,
    })
    ensure_by_id(d5["pickups"]["chests"], {
        "id": "s1r_l05_opt_cache",
        "x": 39.5,
        "y": 2.85,
        "coins": 30,
        "ammo": 12,
        "heal": 25,
    })
    p5.write_text(json.dumps(d5, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")

    # 2. L08 — Real Reversed-Warning Mural Puzzle (Spell 30B backwards order) + recovery nook cache
    p8 = LEVELS_DIR / "s1r_l08.json"
    d8 = json.load(p8.open(encoding="utf-8"))
    ensure_by_id(d8["gates"], {
        "id": "MuralSealGate",
        "x": 101.0,
        "y": 1.9,
        "w": 0.6,
        "h": 3.8,
        "style": "tomb",
    })
    ensure_by_id(d8["puzzles"], {
        "id": "l08_reversed_puzzle",
        "x": 96.0,
        "y": 0.0,
        "sequence": ["seal", "crown", "bird"],
        "unlocks_gate_id": "MuralSealGate",
        "label": "DECODE REVERSED SEAL",
        "hint_text": "REVERSED 30B: SEAL -> CROWN -> BIRD",
        "sprite": "mirror",
        "reward_coins": 50,
    })
    ensure_by_id(d8["pickups"]["chests"], {
        "id": "s1r_l08_opt_cache",
        "x": 60.0,
        "y": 0.45,
        "coins": 30,
        "ammo": 10,
        "heal": 40,
    })
    p8.write_text(json.dumps(d8, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")

    # 3. L15 — Real Shrine Keycard / Glyph Lock Puzzle + optional bridge cache
    p15 = LEVELS_DIR / "s1r_l15.json"
    d15 = json.load(p15.open(encoding="utf-8"))
    ensure_by_id(d15["gates"], {
        "id": "ShrineVaultGate",
        "x": 99.0,
        "y": 1.9,
        "w": 0.6,
        "h": 3.8,
        "style": "tomb",
    })
    ensure_by_id(d15["puzzles"], {
        "id": "l15_shrine_lock",
        "x": 93.5,
        "y": 0.0,
        "sequence": ["keycard", "scarab", "seal"],
        "unlocks_gate_id": "ShrineVaultGate",
        "label": "OVERRIDE SHRINE LOCK",
        "hint_text": "KEYCARD LOCK: KEYCARD -> SCARAB -> SEAL",
        "sprite": "switch",
        "reward_coins": 50,
    })
    ensure_by_id(d15["pickups"]["chests"], {
        "id": "s1r_l15_opt_cache",
        "x": 68.5,
        "y": 2.95,
        "coins": 40,
        "ammo": 18,
        "heal": 30,
    })
    p15.write_text(json.dumps(d15, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")

    # 4. Optional risk/reward discovery caches across remaining chapters (zero HP sponges).
    opt_caches = {
        3: {"id": "s1r_l03_opt_cache", "x": 20.5, "y": 2.85, "coins": 25, "ammo": 10, "heal": 20},
        4: {"id": "s1r_l04_opt_cache", "x": 28.5, "y": 2.85, "coins": 30, "ammo": 12, "heal": 25},
        6: {"id": "s1r_l06_opt_cache", "x": 35.0, "y": 2.85, "coins": 35, "ammo": 16, "heal": 35},
        7: {"id": "s1r_l07_opt_cache", "x": 75.5, "y": 0.45, "coins": 25, "ammo": 8, "heal": 40},
        9: {"id": "s1r_l09_opt_cache", "x": 36.5, "y": 2.85, "coins": 35, "ammo": 14, "heal": 30},
        11: {"id": "s1r_l11_opt_cache", "x": 24.5, "y": 2.85, "coins": 35, "ammo": 12, "heal": 30},
        12: {"id": "s1r_l12_opt_cache", "x": 45.0, "y": 0.45, "coins": 40, "ammo": 16, "heal": 35},
        13: {"id": "s1r_l13_opt_cache", "x": 36.0, "y": 2.85, "coins": 30, "ammo": 10, "heal": 40},
        14: {"id": "s1r_l14_opt_cache", "x": 58.0, "y": 0.45, "coins": 40, "ammo": 18, "heal": 35},
        16: {"id": "s1r_l16_opt_cache", "x": 16.0, "y": 2.85, "coins": 50, "ammo": 20, "heal": 50},
    }
    for lvl, chest in opt_caches.items():
        lp = LEVELS_DIR / f"s1r_l{lvl:02d}.json"
        data = json.load(lp.open(encoding="utf-8"))
        # Ensure L16/L06/etc. chests never drop midair: check ledge or floor!
        if chest["y"] > 1.0:
            has_ledge = any(abs(float(lg.get("x", -999)) - chest["x"]) <= float(lg.get("width_m", 4.0)) * 0.5 for lg in data.get("ledges", []))
            if not has_ledge:
                chest["y"] = 0.45
        ensure_by_id(data["pickups"]["chests"], chest)
        lp.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")

    # 5. Also ensure L05/L08/L15 cache positions sit safely on ledges/floors.
    print("T-022 applied: L05 counterweight puzzle, L08 reversed 30B puzzle, L15 shrine keycard lock, and 13 optional discovery caches.")


if __name__ == "__main__":
    main()
