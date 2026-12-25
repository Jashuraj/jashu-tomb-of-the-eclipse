"""Deterministic pacing, structure, safety, and canon telemetry audit for Reboot L03-L16."""

from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LEVELS_DIR = ROOT / "data" / "season_1_reboot" / "levels"

# Blueprint difficulty targets (internal design metric 1.0-5.0, never player-facing).
DIFF_TARGETS = {
    3: 1.7, 4: 2.0, 5: 2.4, 6: 2.9, 7: 1.9, 8: 3.0, 9: 3.3,
    10: 3.8, 11: 3.5, 12: 3.7, 13: 2.8, 14: 4.0, 15: 4.4, 16: 4.8,
}


def main() -> None:
    print(f"{'LVL':<4} {'DIFF':<5} {'LEN':<6} {'TRV':<4} {'TRP':<4} {'PZL':<4} {'ENM':<4} {'CP':<3} {'PRP':<4} {'COINS':<6} {'CHEST':<5} {'STATUS'}")
    print("-" * 76)
    warnings = 0
    for lvl in range(3, 17):
        d = json.load((LEVELS_DIR / f"s1r_l{lvl:02d}.json").open(encoding="utf-8"))
        m = d["meta"]
        floors = d.get("floors", [])
        length_m = max((float(f["x_end"]) for f in floors), default=0.0)
        trav = len(d.get("wall_runs", [])) + len(d.get("ledges", [])) + len(d.get("chains", [])) + len(d.get("unstable_floors", []))
        traps = len(d.get("traps", []))
        puzzles = len(d.get("puzzles", [])) + len(d.get("mind_rooms", []))
        enemies = len(d.get("enemies", []))
        cps = len(d.get("checkpoints", []))
        props = len(d.get("props", []))
        coins = sum(int(c.get("value", 0)) for c in d["pickups"].get("coins", []))
        chests = len(d["pickups"].get("chests", []))
        # Checkpoint safety: verify no checkpoint overlaps an active trap horizontally (< 2.0m).
        cp_bad = False
        for cp in d.get("checkpoints", []):
            cx = float(cp["x"])
            for tr in d.get("traps", []):
                if abs(cx - float(tr.get("x", -999))) < 2.0:
                    cp_bad = True
        issues = []
        if cp_bad:
            issues.append("CP_NEAR_TRAP")
        if props < 6:
            issues.append("LOW_PROPS")
        if chests < 2:
            issues.append("NO_OPT_CACHE")
        if lvl in (5, 8, 15) and puzzles < 1:
            issues.append("MISSING_PUZZLE")
        status = "OK" if not issues else ",".join(issues)
        if issues:
            warnings += 1
        print(f"L{lvl:02d}  {DIFF_TARGETS[lvl]:<5.1f} {length_m:<6.0f} {trav:<4} {traps:<4} {puzzles:<4} {enemies:<4} {cps:<3} {props:<4} {coins:<6} {chests:<5} {status}")
    print("-" * 76)
    print(f"WARNINGS: {warnings}")


if __name__ == "__main__":
    main()
