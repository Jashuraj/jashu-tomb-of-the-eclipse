#!/usr/bin/env python3
"""Prince of Persia style redesign of Season 1 Reboot levels L03-L16.

Inserts authored trap chambers into each level (everything after an insertion point is
shifted, so gate / puzzle / story order is preserved), escalates trap timing with level
number, and replaces generic decoration with grounded, biome-specific 2.5D prop kits.
Deterministic. Refuses to run twice on the same file. Needs Pillow.
"""
import json, random, sys
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
LEVELS = ROOT / "data/season_1_reboot/levels"
PROPS = "res://assets/sprites/props/prop_%s.png"

# Chambers per level, listed in the order the player meets them.
PLAN = {
    3: ["leap", "spikes"],
    4: ["crumble", "blades", "timed"],
    5: ["spikes", "terrace", "crumble", "timed"],
    6: ["leap", "blades", "duel"],
    7: ["leap"],
    8: ["spikes", "crumble", "blades", "timed"],
    9: ["rockfall", "terrace", "leap", "duel"],
    10: ["leap", "crumble", "rockfall"],
    11: ["terrace", "timed", "blades", "duel"],
    12: ["spikes", "blades", "duel"],
    13: ["crumble", "rockfall", "spikes", "timed"],
    14: ["spikes", "blades", "crumble", "timed", "duel"],
    15: ["leap", "blades", "timed", "crumble", "rockfall"],
    16: ["crumble", "blades", "timed"],
}
LENGTH = {"leap": 16.0, "crumble": 20.0, "spikes": 20.0, "blades": 20.0,
          "rockfall": 20.0, "terrace": 22.0, "timed": 22.0, "duel": 22.0}

# name -> (target world height in metres, mount)
SIZE = {
    "stone_pillar": 4.6, "obelisk": 4.4, "stela": 2.1, "brazier": 1.35, "sarcophagus": 1.3,
    "wall_relief": 2.1, "wall_sconce": 0.95, "mooring_bollard": 0.75, "ancient_crate": 1.05,
    "shipping_barrels": 1.45, "hanging_lantern": 1.5, "dock_lamp_wall": 1.7, "mine_timber_post": 3.6,
    "mine_cart": 1.25, "boulder": 1.15, "wood_support": 2.6, "signal_relay": 1.7,
    "maintenance_frame": 2.2,
}
GENERIC = set(SIZE) - {"obelisk", "sarcophagus"}
WALL_MOUNT = {"wall_relief": 1.55, "wall_sconce": 2.3, "hanging_lantern": 3.3, "dock_lamp_wall": 2.7}
# kit: tall background anchors, wall pieces, floor clusters
KITS = {
    "ship": (["mine_timber_post", "maintenance_frame"], ["hanging_lantern"],
             ["mooring_bollard", "shipping_barrels", "ancient_crate"]),
    "viaduct": (["maintenance_frame", "signal_relay"], ["dock_lamp_wall"],
                ["shipping_barrels", "ancient_crate"]),
    "tomb": (["stone_pillar"], ["wall_relief", "wall_sconce"], ["brazier", "sarcophagus", "stela"]),
    "ruin": (["stone_pillar", "obelisk"], ["wall_sconce"], ["brazier", "stela", "boulder"]),
    "quarry": (["mine_timber_post", "obelisk"], [], ["boulder", "mine_cart"]),
    "mine": (["mine_timber_post"], ["wall_sconce"], ["mine_cart", "wood_support", "boulder"]),
    "camp": (["mine_timber_post"], [], ["ancient_crate", "shipping_barrels", "brazier"]),
    "barge": (["mine_timber_post"], ["hanging_lantern"],
              ["mooring_bollard", "ancient_crate", "shipping_barrels"]),
}
LEVEL_KIT = {3: "viaduct", 4: "ship", 5: "ruin", 6: "tomb", 7: "camp", 8: "ruin", 9: "quarry",
             10: "quarry", 11: "barge", 12: "viaduct", 13: "ruin", 14: "mine", 15: "tomb", 16: "ruin"}
GUARDS = {3: ["smuggler_melee"], 6: ["cultist_brute"], 9: ["ironwing_shield"], 11: ["knife_flanker", "smuggler_melee"],
          12: ["knife_flanker", "ironwing_shield"], 14: ["linen_husk", "linen_husk"]}
GUARD_HP = {"smuggler_melee": 90, "knife_flanker": 75, "ironwing_shield": 115, "cultist_brute": 160, "linen_husk": 90}

SHIFT_KEYS = {"x", "x_start", "x_end", "x_min", "x_max", "seal_x", "slab_x", "bridge_x",
              "flee_target_x", "x_trigger", "exit_x", "arena_min_x", "arena_max_x"}


def shift(node, at, by, key=""):
    """Shift every world X coordinate greater than `at` by `by`."""
    if isinstance(node, dict):
        for k, v in node.items():
            if k in SHIFT_KEYS and isinstance(v, (int, float)):
                if v > at:
                    node[k] = round(v + by, 3)
            elif k in ("position", "world_pos") and isinstance(v, list) and v:
                if v[0] > at:
                    v[0] = round(v[0] + by, 3)
            elif k == "falling_x" and isinstance(v, list):
                node[k] = [round(n + by, 3) if n > at else n for n in v]
            elif k != "spawn_point":
                shift(v, at, by, k)
    elif isinstance(node, list):
        for v in node:
            shift(v, at, by, key)


def blocked_spans(d):
    s = []
    add = lambda a, b: s.append((a, b))
    for k in ("gates", "levers", "puzzles", "checkpoints", "npcs"):
        for o in d.get(k, []):
            add(o["x"] - 3.0, o["x"] + 3.0)
    for k in ("chests", "shards", "key_items"):
        for o in d.get("pickups", {}).get(k, []):
            add(o["x"] - 2.0, o["x"] + 2.0)
    for o in d.get("puzzles", []):
        cw = o.get("counterweight")
        if cw:
            add(cw["slab_x"] - 4, cw["bridge_x"] + 6)
    for o in d.get("enemies", []):
        add(o["x"] - 1.5, o["x"] + 1.5)
        if "arena_min_x" in o:
            add(o["arena_min_x"] - 2, o["arena_max_x"] + 2)
    for o in d.get("ledges", []):
        add(o["x"] - o.get("width_m", 4) / 2 - 3, o["x"] + o.get("width_m", 4) / 2 + 3)
    for o in d.get("chains", []):
        add(o["x"] - 4, o["x"] + 4)
    for o in d.get("wall_runs", []):
        add(o["x_start"] - 3, o["x_end"] + 3)
    for o in d.get("traps", []):
        reach = o.get("run_distance_m", o.get("range_m", o.get("width_m", 2.0))) + 2
        add(o["x"] - reach, o["x"] + (reach if o["type"] == "boulder" else 3.5))
    for o in d.get("unstable_floors", []):
        add(o["x"] - o.get("w", 3) / 2 - 1.5, o["x"] + o.get("w", 3) / 2 + 1.5)
    for o in d.get("pylons", []):
        add(o["x"] - 8, o["x"] + 8)
    for o in d.get("mind_rooms", []):
        x = o.get("x", (o.get("world_pos") or [None])[0])
        if x is not None:
            add(x - 2.5, x + 2.5)
    return s


def insertion_points(d, n):
    """Pick n floor positions, spread evenly, that do not cut through authored set pieces."""
    meta = d["meta"]
    lo, hi = meta["spawn_point"][0] + 12.0, meta["exit_x"] - 14.0
    arenas = [(o["arena_min_x"] - 2, o["arena_max_x"] + 2) for o in d["enemies"] if "arena_min_x" in o]
    if arenas:
        hi = min(hi, min(a for a, _ in arenas))
    blocked = blocked_spans(d)

    def cost(x):
        return sum(1 for a, b in blocked if a < x < b)

    cands = []
    x = lo
    while x <= hi:
        fl = [f for f in d["floors"] if f["x_start"] + 1.0 <= x <= f["x_end"] - 1.0]
        if fl:
            cands.append(x)
        x += 0.5
    picks = []
    for i in range(n):
        want = lo + (hi - lo) * (i + 0.6) / (n + 0.2)
        pool = [c for c in cands if all(abs(c - p) >= 9.0 for p in picks)]
        if not pool:
            break
        picks.append(min(pool, key=lambda c: (cost(c), abs(c - want))))
    return sorted(picks)


def floor_at(d, x):
    for f in d["floors"]:
        if f["x_start"] <= x <= f["x_end"]:
            return f
    return None


def build_chamber(d, kind, x0, host, lvl, idx, t):
    """Fill [x0, x0 + LENGTH] with a self-contained Prince of Persia room."""
    L = LENGTH[kind]
    top, style = host["top_y"], host.get("style", "floor")
    tag = "PoP%02d_%d_%s" % (lvl, idx, kind)

    def floor(a, b, y=top, suffix=""):
        d["floors"].append({"id": "%s_Floor%s" % (tag, suffix), "x_start": round(x0 + a, 3),
                            "x_end": round(x0 + b, 3), "top_y": round(y, 3), "thickness": 1.2,
                            "style": style, "pop_chamber": kind})

    def trap(kind_, a, **kw):
        row = {"id": "%s_Trap%d" % (tag, len(d["traps"])), "type": kind_, "x": round(x0 + a, 3), "y": top}
        row.update(kw)
        d["traps"].append(row)

    def coin(a, y, v=15):
        d["pickups"].setdefault("coins", []).append(
            {"id": "%s_Coin%d" % (tag, len(d["pickups"]["coins"])), "x": round(x0 + a, 3), "y": round(y, 3), "value": v})

    spike_t = dict(retracted_sec=round(1.9 - 0.8 * t, 2), warning_sec=round(0.65 - 0.2 * t, 2),
                   extended_sec=round(0.9 + 0.35 * t, 2))
    dmg = int(round(16 + 16 * t))

    if kind == "leap":
        gap = round(3.2 + 1.1 * t, 2)
        a = (L - gap) / 2
        floor(0, a, suffix="A")
        floor(a + gap, L, suffix="B")
        for i in range(3):
            coin(a + gap * (i + 0.5) / 3, top + 1.5 + (0.5 if i == 1 else 0.0), 10)
    elif kind == "crumble":
        floor(0, 4.5, suffix="A")
        floor(L - 4.5, L, suffix="B")
        span, n = L - 9.0, 4 if t < 0.5 else 3
        gap = 0.25 if n == 4 else 0.9 + 0.5 * t
        w = (span - gap * (n + 1)) / n
        for i in range(n):
            cx = 4.5 + gap * (i + 1) + w * (i + 0.5)
            d["unstable_floors"].append({"id": "%s_Slab%d" % (tag, i), "x": round(x0 + cx, 3), "y": round(top - 0.33, 3),
                                         "w": round(w, 3), "h": 0.65, "delay_s": round(0.9 - 0.4 * t, 2),
                                         "auto_reform": True, "skin": "steel" if style == "steel" else "stone"})
            coin(cx, top + 1.3, 10)
    elif kind == "spikes":
        floor(0, L)
        spots = [6.0, 13.0] if t < 0.55 else [5.0, 10.0, 15.0]
        for i, s in enumerate(spots):
            trap("spikes", s, width_m=round(2.0 + 0.5 * t, 2), damage=dmg, phase_offset=round(i * 0.75, 2), **spike_t)
        coin((spots[0] + spots[1]) / 2, top + 1.0, 20)
    elif kind == "blades":
        floor(0, L)
        spots = [6.0, 13.5] if t < 0.45 else [5.0, 10.0, 15.0]
        for i, s in enumerate(spots):
            trap("pendulum", s, damage=dmg + 4, phase_offset=round(i * 1.25, 2),
                 swing_period_sec=round(3.0 - 0.8 * t, 2))
        coin((spots[0] + spots[1]) / 2, top + 1.0, 20)
    elif kind == "rockfall":
        floor(0, L)
        for i, s in enumerate([5.0, 10.0, 15.0]):
            if i < 2 or t > 0.35:
                trap("falling_stone", s, damage=dmg + 2, warn_sec=round(0.8 - 0.3 * t, 2))
        coin(10.0, top + 1.0, 25)
    elif kind == "terrace":
        # Climb up, drop into a spike trench, climb again, descend.
        floor(0, 6, suffix="A")
        floor(6, 10.5, top + 1.2, "Up")
        floor(10.5, 13.5, top, "Trench")
        floor(13.5, 18, top + 1.2, "Up2")
        floor(18, L, suffix="B")
        d["traps"].append({"id": tag + "_TrenchSpikes", "type": "spikes", "x": x0 + 12.0, "y": top,
                           "width_m": 2.0, "damage": dmg, "phase_offset": 0.3, **spike_t})
        coin(12.0, top + 2.6, 30)
        coin(15.5, top + 2.3, 15)
    elif kind == "timed":
        floor(0, L)
        gid = tag + "_Gate"
        d["gates"].append({"id": gid, "x": x0 + 17.0, "y": top + 1.85, "w": 0.55, "h": 3.7,
                           "style": "iron" if style == "steel" else "tomb"})
        # Sprint time plate->gate is about 2.0 s; the margin shrinks as levels advance.
        dur = round(5.2 - 2.0 * t, 2)
        for name, px in (("A", 3.0), ("B", 20.0)):
            d.setdefault("pressure_plates", []).append(
                {"id": "%s_Plate%s" % (tag, name), "x": x0 + px, "y": top, "unlocks_gate_id": gid, "duration_s": dur})
        trap("spikes", 10.0, width_m=2.2, damage=dmg, phase_offset=0.2, **spike_t)
        coin(10.0, top + 2.0, 20)
    elif kind == "duel":
        # A pit behind the guards: knockback and ledge play decide the fight.
        floor(0, 14.5, suffix="A")
        floor(17.5, L, suffix="B")
        for i, arch in enumerate(GUARDS.get(lvl, ["smuggler_melee"])):
            d["enemies"].append({"id": "%s_Guard%d" % (tag, i), "archetype": arch, "x": x0 + 9.0 + i * 3.2,
                                 "y": round(top + 0.12, 3), "hp": int(GUARD_HP[arch] * (1.0 + 0.3 * t))})
        coin(16.0, top + 1.8, 25)


def stretch_level(d, lvl):
    plan = PLAN.get(lvl, [])
    t = max(0.0, min(1.0, (lvl - 3) / 13.0))
    d.setdefault("unstable_floors", [])
    d.setdefault("traps", [])
    d.setdefault("pickups", {}).setdefault("coins", [])
    points = insertion_points(d, len(plan))
    offset, made = 0.0, []
    for i, (p, kind) in enumerate(zip(points, plan)):
        at, L = p + offset, LENGTH[kind]
        host = floor_at(d, at)
        old_end = host["x_end"]
        shift(d, at, L)
        # Split the floor we cut through.
        tail = dict(host)
        tail["id"] = "%s_Cont%d" % (host["id"], i)
        tail["x_start"], tail["x_end"] = round(at + L, 3), round(old_end + L, 3)
        host["x_end"] = round(at, 3)
        d["floors"].append(tail)
        build_chamber(d, kind, at, host, lvl, i, t)
        made.append((at, kind))
        # [original x, inserted length]: lets tools and tests map old coordinates to new ones.
        d["meta"].setdefault("pop_inserts", []).append([p, L])
        offset += L
    for n, (at, kind) in enumerate(made):
        host_top = floor_at(d, at - 0.2)["top_y"]
        if kind in ("blades", "crumble", "timed", "duel") or n == 0:
            d["checkpoints"].append({"id": "PoP%02d_cp%d" % (lvl, n), "x": round(at + 0.9, 3), "y": host_top,
                                     "skin": "ANCIENT_STATUE" if lvl in (5, 6, 8, 13, 14, 15, 16) else "CAMP_BRAZIER",
                                     "hud_label": "CHECKPOINT \u2014 TRIAL %d" % (n + 1)})
    d["floors"] = d["floors"][:1] + sorted(d["floors"][1:], key=lambda f: f["x_start"])
    return t


def retune_authored_traps(d, t):
    for o in d.get("traps", []):
        if o["id"].startswith("PoP"):
            continue
        if "damage" in o:
            o["damage"] = int(round(o["damage"] * (0.9 + 0.45 * t)))
        if o["type"] == "spikes":
            o.setdefault("retracted_sec", round(1.85 - 0.7 * t, 2))
        if o["type"] == "pendulum":
            o.setdefault("swing_period_sec", round(2.9 - 0.7 * t, 2))
    for o in d.get("unstable_floors", []):
        if not o["id"].startswith("PoP"):
            o["delay_s"] = round(min(o.get("delay_s", 0.8), 0.9 - 0.3 * t), 2)


_BOX = {}


def sprite_box(name):
    if name not in _BOX:
        im = Image.open(ROOT / ("assets/sprites/props/prop_%s.png" % name)).convert("RGBA")
        _BOX[name] = (im.size, im.split()[3].point(lambda a: 255 if a > 127 else 0).getbbox())
    return _BOX[name]


def make_prop(pid, name, x, floor_y, height, z, flip=False, tint=None, layer="midground"):
    (_, H), box = sprite_box(name)
    scale = height / float(box[3] - box[1])
    if name in WALL_MOUNT:
        y = floor_y + WALL_MOUNT[name]
    else:
        y = floor_y + (box[3] - H / 2.0) * scale - 0.03
    row = {"id": pid, "asset": PROPS % name, "position": [round(x, 3), round(y, 3), z], "scale": round(scale, 6),
           "rotation_degrees": [0.0, 0.0, 0.0], "depth_layer": layer, "flip_h": flip, "collision": False}
    if tint:
        row["tint_hex"] = tint
    return row


def redress(d, lvl):
    """Swap scattered generic decoration for a rhythmic, depth-layered biome kit."""
    rng = random.Random(9100 + lvl)
    kept = []
    for p in d.get("props", []):
        name = p["asset"].split("/prop_")[-1][:-4]
        if name in GENERIC and "Summit" not in p["id"] and lvl != 7:
            continue
        kept.append(p)
    busy = []
    for k, r in (("checkpoints", 2.2), ("levers", 2.2), ("puzzles", 2.6), ("gates", 1.8), ("npcs", 2.0)):
        busy += [(o["x"], r) for o in d.get(k, [])]
    for k in ("chests", "shards", "key_items"):
        busy += [(o["x"], 1.8) for o in d.get("pickups", {}).get(k, [])]
    busy += [(o["x"], 2.0) for o in d.get("pressure_plates", [])]
    busy += [(o["x"], o.get("width_m", 2.0) / 2 + 1.0) for o in d.get("traps", [])]
    busy += [(p["position"][0], 2.4) for p in kept]

    def clear(x, half):
        return all(abs(x - bx) > r + half for bx, r in busy)

    def solid(x, half):
        a, b = floor_at(d, x - half), floor_at(d, x + half)
        return a if a is not None and b is not None and a["top_y"] == b["top_y"] else None

    zones = d["meta"].get("backdrop_zones", [])

    def kit_at(x):
        for z in zones:
            if z["x_min"] <= x < z["x_max"] and z.get("biome_mode") == "tomb" and lvl == 4:
                return KITS["tomb"]
        return KITS[LEVEL_KIT[lvl]]

    n, x, bay = 0, 7.0, 0
    end = d["meta"]["exit_x"] - 6.0
    while x < end:
        anchors, walls, floors = kit_at(x)
        f = solid(x, 0.6)
        if f and clear(x, 0.3):
            a = anchors[bay % len(anchors)]
            h = SIZE[a] * rng.uniform(0.92, 1.06)
            kept.append(make_prop("Kit%02d_A%d" % (lvl, n), a, x, f["top_y"], h, -1.75, rng.random() < 0.5,
                                  "#B9B4AC", "background"))
            n += 1
        mx = x + 5.5
        f = solid(mx, 1.2)
        if walls and f and clear(mx, 0.6):
            w = walls[bay % len(walls)]
            kept.append(make_prop("Kit%02d_W%d" % (lvl, n), w, mx, f["top_y"], SIZE[w], -1.9, False, "#D8D2C8", "background"))
            n += 1
        cx = x + rng.choice([2.6, 3.0, 8.2])
        f = solid(cx, 1.3)
        if floors and f and clear(cx, 1.0):
            first = rng.choice(floors)
            kept.append(make_prop("Kit%02d_C%d" % (lvl, n), first, cx, f["top_y"], SIZE[first], -1.45, rng.random() < 0.5))
            n += 1
            if bay % 3 == 1 and solid(cx + 1.3, 0.5) and clear(cx + 1.3, 0.5):
                second = rng.choice(floors)
                kept.append(make_prop("Kit%02d_C%d" % (lvl, n), second, cx + 1.3, f["top_y"], SIZE[second] * 0.72,
                                      -1.15, rng.random() < 0.5))
                n += 1
        bay += 1
        x += 11.0
    d["props"] = kept


def main():
    for path in sorted(LEVELS.glob("s1r_l*.json")):
        d = json.loads(path.read_text(encoding="utf-8"))
        meta = d["meta"]
        lvl = int(meta["level_num"])
        if meta.get("pop_redesign"):
            print("skip (already redesigned)", path.name)
            continue
        old = meta["exit_x"]
        t = stretch_level(d, lvl)
        retune_authored_traps(d, t)
        redress(d, lvl)
        meta["pop_redesign"] = 1
        path.write_text(json.dumps(d, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(path.name, "length %.0f -> %.0f" % (old, meta["exit_x"]), "chambers:", ",".join(PLAN.get(lvl, [])))


if __name__ == "__main__":
    sys.exit(main())
