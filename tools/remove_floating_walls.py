"""Remove all decorative non-colliding (layer == 0) rectangular BoxMesh walls
from Season 1 reboot level JSONs (L03-L16).

Preserves real solid geometry (layer != 0, e.g. L03 Switchyard_StepBack),
functional wall_runs (layer 32), and protected data/levels/s1_l02.json (D08).
"""

from __future__ import annotations

import json
from pathlib import Path

LEVELS_DIR = Path(__file__).resolve().parent.parent / "data" / "season_1_reboot" / "levels"


def main() -> None:
    removed_total = 0
    kept_total = 0
    for path in sorted(LEVELS_DIR.glob("s1r_l*.json")):
        data = json.loads(path.read_text(encoding="utf-8"))
        walls = data.get("walls", [])
        if not walls:
            continue
        kept = [w for w in walls if int(w.get("layer", 0)) != 0]
        removed = len(walls) - len(kept)
        if removed > 0:
            data["walls"] = kept
            path.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
            print(f"{path.name}: removed {removed} floating/blocking BoxMesh walls, kept {len(kept)}")
            removed_total += removed
            kept_total += len(kept)
    print(f"DONE removed_total={removed_total} kept_solid_total={kept_total}")


if __name__ == "__main__":
    main()
