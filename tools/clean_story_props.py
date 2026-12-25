"""Audit and remove story-mismatched props and inappropriate poison-gas traps
across Season 1 reboot levels L03-L16.

Never touches data/levels/s1_l02.json (D08).
"""

from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LEVELS_DIR = ROOT / "data" / "season_1_reboot" / "levels"

REMOVE_PROPS = {
    # Cairo metro viaduct: no mine cart, no ancient crate.
    "s1r_l03.json": {"Trench_Cart", "Manifest_CrateCase"},
    # Modern Nile steel auction ship: no sandstone tomb arch, no stone temple braziers, no naked museum statue.
    "s1r_l04.json": {"Vault_Arch", "Hold_Brazier", "Vault_Brazier", "Hold_StatueHint"},
    # Aswan quarry ("THE UNFINISHED OBELISK"): singular landmark obelisk, no ancient relic crates.
    "s1r_l09.json": {"L09_CratesFunding", "W3_L09_Prop3", "L09_ObeliskMid", "W2_L09_Prop1", "W3_L09_Prop4"},
    # Aswan gunship pit: no ancient crates, at most one distant obelisk silhouette.
    "s1r_l10.json": {"L10_CrateCairo", "W3_L10_Prop4", "W2_L10_Prop4", "W3_L10_Prop2"},
    # Granite barge: singular carved stela shipment rather than duplicates.
    "s1r_l11.json": {"W3_L11_Prop3"},
    # Modern granite prison: no ancient winged tomb arch, no ancient crates.
    "s1r_l12.json": {"L12_ArchExit", "L12_CrateCell", "W2_L12_Prop1"},
}

REMOVE_TRAPS = {
    # No green poison gas trap on a modern Cairo metro viaduct.
    "s1r_l03.json": {"Switchyard_Steam"},
}

TRAP_STYLE_UPDATES = {
    # Pressurized white/grey ship steam in ballast hold, not ancient green poison gas.
    "s1r_l04.json": {"Ballast_SteamVent": "steam"},
}


def main() -> None:
    total = 0
    for path in sorted(LEVELS_DIR.glob("s1r_l*.json")):
        fname = path.name
        data = json.loads(path.read_text(encoding="utf-8"))
        changed = False

        rm_p = REMOVE_PROPS.get(fname, set())
        if rm_p:
            before = len(data.get("props", []))
            data["props"] = [p for p in data.get("props", []) if p.get("id") not in rm_p]
            if len(data["props"]) != before:
                print(f"{fname}: removed {before - len(data['props'])} mismatched props -> {len(data['props'])} left")
                changed = True

        rm_t = REMOVE_TRAPS.get(fname, set())
        if rm_t:
            before_t = len(data.get("traps", []))
            data["traps"] = [t for t in data.get("traps", []) if t.get("id") not in rm_t]
            if len(data["traps"]) != before_t:
                print(f"{fname}: removed {before_t - len(data['traps'])} mismatched traps -> {len(data['traps'])} left")
                changed = True

        style_map = TRAP_STYLE_UPDATES.get(fname, {})
        if style_map:
            for tr in data.get("traps", []):
                if tr.get("id") in style_map and tr.get("style") != style_map[tr["id"]]:
                    tr["style"] = style_map[tr["id"]]
                    print(f"{fname}: set trap {tr['id']} style={tr['style']}")
                    changed = True

        total += len(data.get("props", []))
        if changed:
            path.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")

    print(f"DONE total_props_remaining={total}")


if __name__ == "__main__":
    main()
