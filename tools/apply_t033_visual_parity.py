"""Apply T-033 Phase B visual-parity reuse/retune settings to s1r_l03..s1r_l16.json.

Preserves all gameplay geometry, floors, enemies, checkpoints, puzzles, story beats,
and D08 (never touches data/levels/s1_l02.json).
"""
import json
from pathlib import Path
from PIL import Image
import numpy as np

ROOT = Path(r"d:\JAHU THE TRESURE HUNTING GAME PROJECT WITH ANTIGRAVITY")
LVL_DIR = ROOT / "data" / "season_1_reboot" / "levels"
PROPS_DIR = ROOT / "assets" / "sprites" / "props"


def prop_bottom_offset(filename: str, scale: float) -> float:
    """Distance from sprite center to lowest opaque pixel in meters."""
    p = PROPS_DIR / filename
    with Image.open(p) as im:
        arr = np.array(im.convert("RGBA"))
    h = arr.shape[0]
    ys = np.where(arr[:, :, 3].max(axis=1) > 20)[0]
    bottom_px = int(ys[-1]) if len(ys) else h - 1
    return (bottom_px - h * 0.5) * scale


def floor_top_under_x(data: dict, x: float) -> float:
    best = None
    for f in data.get("floors", []):
        xs = float(f.get("x_start", 0.0))
        xe = float(f.get("x_end", 0.0))
        if xs <= x <= xe:
            top = float(f.get("y_top", f.get("y", 0.0)))
            if best is None or top < best:
                best = top
    return 0.0 if best is None else best


VISUAL_PARITY = {
    3: {
        "bg_color": "#0A1420",
        "ambient_color": "#455D75",
        "ambient_energy": 0.78,
        "sun_color": "#9CC0E0",
        "sun_energy": 0.68,
        "omni_color": "#FFAE52",
        "omni_energy": 1.85,
        "floor_tint": "#8FA1B5",
        "wall_tint": "#6F8196",
        "backdrop_y_offset": 0.0,
        "backdrop_scale": 0.92,
        "backdrop_tint": "#E8F0FF",
        "exit_prop": "res://assets/sprites/props/prop_metro_train.png",
        "exit_height_m": 3.0,
        "exit_y_offset": 1.5,
    },
    4: {
        "bg_color": "#08121E",
        "ambient_color": "#3E556B",
        "ambient_energy": 0.74,
        "sun_color": "#8FB2D1",
        "sun_energy": 0.62,
        "omni_color": "#FFB459",
        "omni_energy": 2.1,
        "floor_tint": "#7D8B99",
        "wall_tint": "#68737E",
        "backdrop_y_offset": 2.8,
        "backdrop_scale": 0.92,
        "backdrop_tint": "#EBF2FF",
        "exit_prop": "res://assets/sprites/props/prop_exit_zodiac_boat.png",
        "exit_height_m": 1.9,
        "exit_y_offset": 0.95,
    },
    5: {
        "bg_color": "#1E140E",
        "ambient_color": "#6E5A49",
        "ambient_energy": 0.68,
        "sun_color": "#DEC3A0",
        "sun_energy": 0.72,
        "omni_color": "#FFB878",
        "omni_energy": 1.65,
        "floor_tint": "#9A8974",
        "wall_tint": "#8C7D6A",
        "backdrop_y_offset": -3.2,
        "backdrop_scale": 0.85,
        "backdrop_tint": "#FFEEDB",
        "exit_prop": "res://assets/sprites/props/prop_tomb_arch_exit.png",
        "exit_height_m": 4.2,
        "exit_y_offset": 2.1,
    },
    6: {
        "bg_color": "#19130D",
        "ambient_color": "#6B5640",
        "ambient_energy": 0.72,
        "sun_color": "#EED09B",
        "sun_energy": 0.78,
        "omni_color": "#FFA64D",
        "omni_energy": 2.0,
        "floor_tint": "#998870",
        "wall_tint": "#8A7A63",
        "backdrop_y_offset": 0.8,
        "backdrop_scale": 0.92,
        "backdrop_tint": "#FFF5E6",
        "exit_prop": "res://assets/sprites/props/prop_tomb_arch_exit.png",
        "exit_height_m": 4.2,
        "exit_y_offset": 2.1,
    },
    7: {
        "bg_color": "#201210",
        "ambient_color": "#6E564B",
        "ambient_energy": 0.70,
        "sun_color": "#DEB89D",
        "sun_energy": 0.70,
        "omni_color": "#FFBF82",
        "omni_energy": 1.75,
        "floor_tint": "#967F70",
        "wall_tint": "#857164",
        "backdrop_y_offset": -3.4,
        "backdrop_scale": 0.88,
        "backdrop_tint": "#FFEDE0",
        "exit_prop": "res://assets/sprites/props/prop_escape_van.png",
        "exit_height_m": 2.2,
        "exit_y_offset": 1.1,
    },
    8: {
        "bg_color": "#1A0F0D",
        "ambient_color": "#665047",
        "ambient_energy": 0.66,
        "sun_color": "#C4D6E6",
        "sun_energy": 0.70,
        "omni_color": "#FFB475",
        "omni_energy": 1.75,
        "floor_tint": "#8C6F60",
        "wall_tint": "#7A6256",
        "backdrop_y_offset": 1.0,
        "backdrop_scale": 0.92,
        "backdrop_tint": "#F5EBE4",
        "exit_prop": "res://assets/sprites/props/prop_tomb_arch_exit.png",
        "exit_height_m": 4.2,
        "exit_y_offset": 2.1,
    },
    9: {
        "bg_color": "#121A24",
        "ambient_color": "#5C6875",
        "ambient_energy": 0.76,
        "sun_color": "#D4C6B8",
        "sun_energy": 0.74,
        "omni_color": "#FFB878",
        "omni_energy": 1.8,
        "floor_tint": "#9E877E",
        "wall_tint": "#8C7870",
        "backdrop_y_offset": -2.8,
        "backdrop_scale": 0.86,
        "backdrop_tint": "#F4F6FA",
        "exit_prop": "res://assets/sprites/props/prop_blast_shutter_side.png",
        "exit_height_m": 3.8,
        "exit_y_offset": 1.9,
    },
    10: {
        "bg_color": "#261E18",
        "ambient_color": "#82705D",
        "ambient_energy": 0.78,
        "sun_color": "#FFE0B2",
        "sun_energy": 0.84,
        "omni_color": "#FFD194",
        "omni_energy": 1.85,
        "floor_tint": "#A8907C",
        "wall_tint": "#947E6B",
        "backdrop_y_offset": -3.0,
        "backdrop_scale": 0.86,
        "backdrop_tint": "#FFF8ED",
        "exit_prop": "res://assets/sprites/props/prop_blast_shutter_side.png",
        "exit_height_m": 3.8,
        "exit_y_offset": 1.9,
    },
    11: {
        "bg_color": "#0A1422",
        "ambient_color": "#4E637A",
        "ambient_energy": 0.78,
        "sun_color": "#C2D4E8",
        "sun_energy": 0.70,
        "omni_color": "#FFBC75",
        "omni_energy": 1.9,
        "floor_tint": "#9A8682",
        "wall_tint": "#7C7476",
        "backdrop_y_offset": 2.4,
        "backdrop_scale": 0.92,
        "backdrop_tint": "#EDF3FF",
        "exit_prop": "res://assets/sprites/props/prop_exit_zodiac_boat.png",
        "exit_height_m": 1.9,
        "exit_y_offset": 0.95,
    },
    12: {
        "bg_color": "#14161A",
        "ambient_color": "#5C636B",
        "ambient_energy": 0.72,
        "sun_color": "#CCD8E6",
        "sun_energy": 0.76,
        "omni_color": "#F0C990",
        "omni_energy": 1.8,
        "floor_tint": "#948C82",
        "wall_tint": "#7D7A74",
        "backdrop_y_offset": 1.2,
        "backdrop_scale": 0.92,
        "backdrop_tint": "#F2F5FA",
        "exit_prop": "res://assets/sprites/props/prop_iron_gate_side.png",
        "exit_height_m": 3.8,
        "exit_y_offset": 1.9,
    },
    13: {
        "bg_color": "#0C1520",
        "ambient_color": "#435970",
        "ambient_energy": 0.70,
        "sun_color": "#94B7DB",
        "sun_energy": 0.64,
        "omni_color": "#FF9B42",
        "omni_energy": 2.2,
        "floor_tint": "#7A7B80",
        "wall_tint": "#696D75",
        "backdrop_y_offset": -3.2,
        "backdrop_scale": 0.86,
        "backdrop_tint": "#DCE8FA",
        "exit_prop": "res://assets/sprites/props/prop_tomb_arch_exit.png",
        "exit_height_m": 4.2,
        "exit_y_offset": 2.1,
    },
    14: {
        "bg_color": "#09181C",
        "ambient_color": "#4B696E",
        "ambient_energy": 0.70,
        "sun_color": "#AEDEE3",
        "sun_energy": 0.68,
        "omni_color": "#A3E6EB",
        "omni_energy": 1.65,
        "floor_tint": "#8A9491",
        "wall_tint": "#768282",
        "backdrop_y_offset": 0.8,
        "backdrop_scale": 0.92,
        "backdrop_tint": "#EBFBFF",
        "exit_prop": "res://assets/sprites/props/prop_tomb_arch_exit.png",
        "exit_height_m": 4.2,
        "exit_y_offset": 2.1,
    },
    15: {
        "bg_color": "#08161A",
        "ambient_color": "#48666C",
        "ambient_energy": 0.72,
        "sun_color": "#A9DCE2",
        "sun_energy": 0.70,
        "omni_color": "#A0E3E8",
        "omni_energy": 1.65,
        "floor_tint": "#869190",
        "wall_tint": "#707E7F",
        "backdrop_y_offset": 0.6,
        "backdrop_scale": 0.90,
        "backdrop_tint": "#EAFAFF",
        "exit_prop": "res://assets/sprites/props/prop_tomb_arch_exit.png",
        "exit_height_m": 4.2,
        "exit_y_offset": 2.1,
    },
    16: {
        "bg_color": "#160D0D",
        "ambient_color": "#5C4742",
        "ambient_energy": 0.66,
        "sun_color": "#F0A87A",
        "sun_energy": 0.72,
        "omni_color": "#68E3F0",
        "omni_energy": 1.85,
        "floor_tint": "#6E6866",
        "wall_tint": "#5E5B5C",
        "backdrop_y_offset": -9.8,
        "backdrop_scale": 0.66,
        "backdrop_tint": "#FFEAE0",
        "exit_prop": "res://assets/sprites/props/prop_tomb_arch_exit.png",
        "exit_height_m": 4.2,
        "exit_y_offset": 2.1,
    },
}

BACKDROP_SWAPS = {
    9: "res://assets/textures/backgrounds/bg_l10_aswan_quarry.png",
    11: "res://assets/textures/backgrounds/bg_l12_barge_on_nile.png",
}

for lvl in range(3, 17):
    p = LVL_DIR / f"s1r_l{lvl:02d}.json"
    data = json.loads(p.read_text(encoding="utf-8"))
    meta = data.setdefault("meta", {})
    if lvl in BACKDROP_SWAPS:
        old = meta.get("backdrop_path")
        meta["backdrop_path"] = BACKDROP_SWAPS[lvl]
        print(f"L{lvl:02d} backdrop: {old} -> {BACKDROP_SWAPS[lvl]}")
    meta["visual_parity"] = VISUAL_PARITY[lvl]

    changed_props = 0
    for pr in data.get("props", []):
        asset = str(pr.get("asset", ""))
        pos = pr.get("position", [0.0, 0.0, -1.8])
        x = float(pos[0])
        ft = floor_top_under_x(data, x)

        # 1. Replace flat front-facing tomb doors (L05, L06) with angled side doors.
        if asset.endswith("prop_tomb_door.png"):
            new_asset = "res://assets/sprites/props/prop_tomb_door_side.png"
            new_scale = float(pr.get("scale", 0.0044)) * (768.0 / 560.0) * 0.90
            pr["asset"] = new_asset
            pr["scale"] = round(new_scale, 5)
            pos[1] = round(ft + prop_bottom_offset("prop_tomb_door_side.png", new_scale), 3)
            pr["position"] = pos
            changed_props += 1

        # 2. Modern Viaduct (L03): swap oversized wooden crates for rain-soaked industrial barrels.
        elif lvl == 3 and asset.endswith("prop_wood_support.png"):
            new_asset = "res://assets/sprites/props/prop_shipping_barrels.png"
            new_scale = 0.0028
            pr["asset"] = new_asset
            pr["scale"] = new_scale
            pos[1] = round(ft + prop_bottom_offset("prop_shipping_barrels.png", new_scale), 3)
            pr["position"] = pos
            changed_props += 1

        # 3. Downscale oversized prop_wood_support.png crates (L04/L07/L09/L10/L11/L14) to realistic waist height.
        elif asset.endswith("prop_wood_support.png"):
            new_scale = 0.0028
            pr["scale"] = new_scale
            pos[1] = round(ft + prop_bottom_offset("prop_wood_support.png", new_scale), 3)
            pr["position"] = pos
            changed_props += 1

    p.write_text(json.dumps(data, indent=2) + "\n", encoding="utf-8")
    print(f"L{lvl:02d} updated: visual_parity applied, props_adjusted={changed_props}")
