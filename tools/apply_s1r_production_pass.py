"""Season 1 Reboot Production Pass (T-023 props, T-025 temp VO, T-026/T-016 score stems).

Strictly free/local (D10), deterministic, preserves all canon locks D01-D10,
and NEVER accesses data/levels/s1_l02.json (D08).
"""

from __future__ import annotations

import json
import math
import subprocess
import tempfile
from pathlib import Path
from typing import Dict, List, Tuple

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
LEVELS_DIR = ROOT / "data" / "season_1_reboot" / "levels"
PROPS_DIR = ROOT / "assets" / "sprites" / "props"
MUSIC_DIR = ROOT / "assets" / "audio" / "music"
VO_BASE = ROOT / "assets" / "audio" / "voice" / "s1"
MANIFEST_OUT = ROOT / "data" / "season_1_reboot" / "dialogue" / "voice_manifest.json"
SCORE_MANIFEST_OUT = ROOT / "data" / "season_1_reboot" / "score_manifest.json"

SR = 48000

# ---------- Helper: prop opaque baseline grounding ----------
_PROP_META_CACHE: Dict[str, Tuple[int, int, int]] = {}


def prop_dims(filename: str) -> Tuple[int, int, int]:
    """Return (width, height, bottom_opaque_y) for grounded Sprite3D positioning."""
    if filename not in _PROP_META_CACHE:
        p = PROPS_DIR / filename
        if not p.exists():
            raise FileNotFoundError(f"Missing prop sprite: {p}")
        im = Image.open(p).convert("RGBA")
        w, h = im.size
        alpha = np.array(im)[:, :, 3]
        ys = np.where(alpha > 20)[0]
        bot = int(ys.max()) + 1 if len(ys) > 0 else h
        _PROP_META_CACHE[filename] = (w, h, bot)
    return _PROP_META_CACHE[filename]


def make_prop(
    pid: str,
    filename: str,
    x: float,
    desired_height_m: float,
    z: float = -1.75,
    floor_y: float = 0.0,
    depth_layer: str = "midground",
    flip_h: bool = False,
    tint_hex: str = "",
) -> dict:
    w, h, bot = prop_dims(filename)
    im = Image.open(PROPS_DIR / filename).convert("RGBA")
    ys = np.where(np.array(im)[:, :, 3] > 20)[0]
    vis_h = max(1, (int(ys.max()) - int(ys.min()) + 1) if len(ys) > 0 else h)
    scale = round(desired_height_m / float(vis_h), 5)
    # In Godot Sprite3D centered=true, opaque bottom sits (bot - h*0.5)*scale below origin.
    y = round(floor_y + (bot - h * 0.5) * scale, 3)
    entry = {
        "id": pid,
        "asset": f"res://assets/sprites/props/{filename}",
        "position": [round(x, 2), y, round(z, 2)],
        "scale": scale,
        "rotation_degrees": [0.0, 0.0, 0.0],
        "depth_layer": depth_layer,
        "flip_h": flip_h,
        "collision": False,
    }
    if tint_hex:
        entry["tint_hex"] = tint_hex
    return entry


def floor_top_at(floors: list, x: float) -> float:
    for f in floors:
        if float(f["x_start"]) <= x <= float(f["x_end"]):
            return float(f.get("top_y", 0.0))
    return 0.0


def build_level_props(lvl: int, floors: list) -> List[dict]:
    """Curated, non-obstructing decorative prop dressing per CAMPAIGN_PRODUCTION_BLUEPRINT.md."""
    specs: Dict[int, List[Tuple[str, str, float, float, float, str, bool]]] = {
        # (id, file, x, height_m, z, depth_layer, flip_h)
        3: [
            ("L03_SignalStart", "prop_signal_relay.png", 9.0, 2.35, -1.75, "midground", False),
            ("L03_BarrelsEntry", "prop_shipping_barrels.png", 14.5, 1.15, -1.65, "midground", False),
            ("L03_LampA", "prop_dock_lamp_wall.png", 26.5, 1.65, -2.05, "midground", False),
            ("L03_TrainBg", "prop_metro_train.png", 44.0, 3.60, -3.20, "background", False),
            ("L03_BarrelsMid", "prop_shipping_barrels.png", 56.5, 1.15, -1.70, "midground", True),
            ("L03_SignalLever", "prop_signal_relay.png", 83.2, 2.40, -1.75, "midground", True),
            ("L03_WoodSup", "prop_wood_support.png", 92.0, 2.20, -1.90, "midground", False),
            ("L03_LampExit", "prop_dock_lamp_wall.png", 104.0, 1.65, -2.05, "midground", True),
        ],
        4: [
            ("L04_BollardA", "prop_mooring_bollard.png", 8.0, 1.05, -1.65, "midground", False),
            ("L04_BarrelsA", "prop_shipping_barrels.png", 15.0, 1.25, -1.75, "midground", False),
            ("L04_CrateA", "prop_ancient_crate.png", 23.5, 1.10, -1.70, "midground", False),
            ("L04_LanternA", "prop_hanging_lantern.png", 36.0, 1.20, -2.10, "midground", False),
            ("L04_BollardB", "prop_mooring_bollard.png", 53.0, 1.05, -1.65, "midground", True),
            ("L04_CrateB", "prop_ancient_crate.png", 66.0, 1.15, -1.75, "midground", True),
            ("L04_BrazierVault", "prop_brazier.png", 95.0, 1.35, -1.65, "midground", False),
            ("L04_ArchVault", "prop_tomb_arch_exit.png", 111.0, 3.30, -2.35, "background", False),
        ],
        5: [
            ("L05_PillarA", "prop_stone_pillar.png", 8.5, 3.40, -2.25, "background", False),
            ("L05_BrazierA", "prop_brazier.png", 16.0, 1.30, -1.65, "midground", False),
            ("L05_ReliefA", "prop_wall_relief.png", 26.0, 2.40, -2.20, "background", False),
            ("L05_PillarB", "prop_stone_pillar.png", 52.0, 3.40, -2.25, "background", True),
            ("L05_SconceA", "prop_wall_sconce.png", 64.0, 1.25, -2.10, "midground", False),
            ("L05_BrazierB", "prop_brazier.png", 92.0, 1.30, -1.65, "midground", True),
            ("L05_DoorSeal", "prop_tomb_door.png", 112.0, 3.20, -2.20, "background", False),
        ],
        6: [
            ("L06_TwinGateLeft", "prop_tomb_door.png", 9.0, 3.30, -2.40, "background", False),
            ("L06_PillarA", "prop_stone_pillar.png", 29.0, 3.55, -2.25, "background", False),
            ("L06_BrazierA", "prop_brazier.png", 34.0, 1.40, -1.65, "midground", False),
            ("L06_ReliefClaw", "prop_wall_relief.png", 54.0, 2.60, -2.60, "background", False),
            ("L06_BrazierB", "prop_brazier.png", 73.5, 1.40, -1.65, "midground", True),
            ("L06_PillarB", "prop_stone_pillar.png", 80.5, 3.55, -2.25, "background", True),
            ("L06_ArchExit", "prop_tomb_arch_exit.png", 97.5, 3.25, -2.25, "background", False),
        ],
        7: [
            ("L07_BrazierCamp", "prop_brazier.png", 11.5, 1.25, -1.65, "midground", False),
            ("L07_CratesCamp", "prop_ancient_crate.png", 16.5, 1.05, -1.75, "midground", False),
            ("L07_WorkbenchDecor", "prop_workbench.png", 38.0, 1.45, -1.75, "midground", False),
            ("L07_WoodRack", "prop_wood_support.png", 49.0, 2.25, -2.05, "midground", False),
            ("L07_BarrelsCamp", "prop_shipping_barrels.png", 54.0, 1.15, -1.75, "midground", True),
            ("L07_StelaCamp", "prop_stela.png", 74.0, 2.65, -2.35, "background", False),
            ("L07_BrazierExit", "prop_brazier.png", 88.0, 1.25, -1.65, "midground", True),
        ],
        8: [
            ("L08_PillarA", "prop_stone_pillar.png", 9.0, 3.45, -2.25, "background", False),
            ("L08_ReliefBackwards", "prop_wall_relief.png", 19.0, 2.60, -2.30, "background", True),
            ("L08_BrazierA", "prop_brazier.png", 38.0, 1.35, -1.65, "midground", False),
            ("L08_MirrorA", "prop_mirror_plate.png", 61.0, 1.80, -1.85, "midground", False),
            ("L08_StelaMid", "prop_stela.png", 76.0, 2.75, -2.35, "background", False),
            ("L08_BrazierB", "prop_brazier.png", 98.0, 1.35, -1.65, "midground", True),
            ("L08_ArchExit", "prop_tomb_arch_exit.png", 116.0, 3.25, -2.35, "background", False),
        ],
        9: [
            ("L09_ObeliskEntry", "prop_obelisk.png", 10.5, 4.10, -2.60, "background", False),
            ("L09_MineCartA", "prop_mine_cart.png", 16.5, 1.25, -1.70, "midground", False),
            ("L09_WoodScaffold", "prop_wood_support.png", 32.0, 2.45, -1.95, "midground", False),
            ("L09_BoulderDecor", "prop_boulder.png", 48.0, 1.45, -1.85, "midground", False),
            ("L09_CratesFunding", "prop_ancient_crate.png", 62.5, 1.15, -1.70, "midground", False),
            ("L09_ObeliskMid", "prop_obelisk.png", 80.0, 4.20, -2.65, "background", True),
            ("L09_SignalEnd", "prop_signal_relay.png", 106.0, 2.30, -1.80, "midground", True),
        ],
        10: [
            ("L10_SignalEntry", "prop_signal_relay.png", 11.0, 2.35, -1.75, "midground", False),
            ("L10_MineCart", "prop_mine_cart.png", 15.5, 1.25, -1.80, "midground", False),
            ("L10_BarrelsA", "prop_shipping_barrels.png", 28.0, 1.20, -1.75, "midground", False),
            ("L10_ObeliskBg", "prop_obelisk.png", 42.0, 4.10, -2.85, "background", False),
            ("L10_WoodTower", "prop_wood_support.png", 65.0, 2.45, -2.05, "midground", False),
            ("L10_CrateCairo", "prop_ancient_crate.png", 73.0, 1.15, -1.70, "midground", True),
            ("L10_LampExit", "prop_dock_lamp_wall.png", 111.0, 1.70, -2.05, "midground", True),
        ],
        11: [
            ("L11_BollardA", "prop_mooring_bollard.png", 7.5, 1.05, -1.65, "midground", False),
            ("L11_BarrelsA", "prop_shipping_barrels.png", 12.5, 1.20, -1.70, "midground", False),
            ("L11_WoodBrace", "prop_wood_support.png", 42.0, 2.30, -1.95, "midground", False),
            ("L11_CrateStone", "prop_ancient_crate.png", 60.0, 1.15, -1.70, "midground", False),
            ("L11_StelaEcho", "prop_stela.png", 86.0, 2.75, -2.25, "background", False),
            ("L11_BollardB", "prop_mooring_bollard.png", 108.0, 1.05, -1.65, "midground", True),
        ],
        12: [
            ("L12_CrateCell", "prop_ancient_crate.png", 9.0, 1.10, -1.75, "midground", False),
            ("L12_BarrelsEntry", "prop_shipping_barrels.png", 16.0, 1.20, -1.75, "midground", True),
            ("L12_SconceA", "prop_wall_sconce.png", 26.5, 1.30, -2.05, "midground", False),
            ("L12_PillarYard", "prop_stone_pillar.png", 47.0, 3.45, -2.35, "background", False),
            ("L12_BrazierYard", "prop_brazier.png", 55.0, 1.35, -1.65, "midground", False),
            ("L12_PillarYardR", "prop_stone_pillar.png", 77.0, 3.45, -2.35, "background", True),
            ("L12_WorkbenchTools", "prop_workbench.png", 86.0, 1.40, -1.75, "midground", True),
            ("L12_ArchExit", "prop_tomb_arch_exit.png", 104.0, 3.20, -2.25, "background", False),
        ],
        13: [
            ("L13_BrazierCamp", "prop_brazier.png", 10.5, 1.25, -1.65, "midground", False),
            ("L13_StelaA", "prop_stela.png", 22.0, 3.00, -2.30, "background", False),
            ("L13_BoulderA", "prop_boulder.png", 32.0, 1.35, -1.80, "midground", False),
            ("L13_StelaB", "prop_stela.png", 46.0, 3.10, -2.35, "background", True),
            ("L13_StelaC", "prop_stela.png", 74.0, 3.00, -2.30, "background", False),
            ("L13_BrazierEnd", "prop_brazier.png", 95.0, 1.25, -1.65, "midground", True),
        ],
        14: [
            ("L14_MineCartA", "prop_mine_cart.png", 9.5, 1.25, -1.70, "midground", False),
            ("L14_WoodBraceA", "prop_wood_support.png", 16.0, 2.35, -1.95, "midground", False),
            ("L14_ReliefAlpha", "prop_wall_relief.png", 28.0, 2.50, -2.25, "background", False),
            ("L14_SarcophagusHint", "prop_sarcophagus.png", 56.0, 1.55, -1.90, "midground", False),
            ("L14_BrazierReveal", "prop_brazier.png", 72.0, 1.35, -1.65, "midground", False),
            ("L14_WoodBraceB", "prop_wood_support.png", 88.0, 2.35, -1.95, "midground", True),
            ("L14_MineCartB", "prop_mine_cart.png", 104.0, 1.25, -1.75, "midground", True),
        ],
        15: [
            ("L15_PillarA", "prop_stone_pillar.png", 9.0, 3.45, -2.25, "background", False),
            ("L15_SarcophagusA", "prop_sarcophagus.png", 24.0, 1.55, -1.95, "midground", False),
            ("L15_BrazierA", "prop_brazier.png", 35.0, 1.35, -1.65, "midground", False),
            ("L15_ReliefMid", "prop_wall_relief.png", 50.0, 2.55, -2.35, "background", False),
            ("L15_PillarB", "prop_stone_pillar.png", 70.0, 3.45, -2.25, "background", True),
            ("L15_BrazierAltar", "prop_brazier.png", 99.0, 1.40, -1.65, "midground", False),
            ("L15_ArchExit", "prop_tomb_arch_exit.png", 114.0, 3.25, -2.35, "background", False),
        ],
        16: [
            ("L16_StelaSummit", "prop_stela.png", 11.5, 3.15, -2.30, "background", False),
            ("L16_BrazierA", "prop_brazier.png", 22.0, 1.35, -1.65, "midground", False),
            ("L16_PillarArenaL", "prop_stone_pillar.png", 44.0, 3.55, -2.35, "background", False),
            ("L16_BrazierArena", "prop_brazier.png", 58.0, 1.40, -1.70, "midground", False),
            ("L16_PillarArenaR", "prop_stone_pillar.png", 82.0, 3.55, -2.35, "background", True),
            ("L16_ObeliskSummit", "prop_obelisk.png", 107.0, 4.10, -2.75, "background", False),
            ("L16_BrazierOath", "prop_brazier.png", 116.0, 1.40, -1.65, "midground", True),
        ],
    }
    rows = specs.get(lvl, [])
    return [make_prop(pid, fn, x, hm, z, floor_top_at(floors, x), layer, fl) for (pid, fn, x, hm, z, layer, fl) in rows]


# ---------- Helper: procedural original stereo 48kHz looping score stems (T-016 / T-026) ----------
SCORE_STEMS = {
    "l5_pyramid_combat": {"bpm": 122, "root_hz": 146.83, "mode": "hijaz", "dur": 16.0, "intensity": 0.85, "role": "combat", "level": 5},
    "l8_red_pyramid_combat": {"bpm": 128, "root_hz": 130.81, "mode": "phrygian_dom", "dur": 16.0, "intensity": 0.90, "role": "combat", "level": 8},
    "l9_obelisk_combat": {"bpm": 126, "root_hz": 110.00, "mode": "hijaz", "dur": 16.0, "intensity": 0.88, "role": "combat", "level": 9},
    "boss_gunship_rig": {"bpm": 138, "root_hz": 82.41, "mode": "minor_tension", "dur": 16.0, "intensity": 1.00, "role": "boss", "level": 10},
    "l11_barge_combat": {"bpm": 118, "root_hz": 123.47, "mode": "phrygian_dom", "dur": 16.0, "intensity": 0.82, "role": "combat", "level": 11},
    "l12_prison_explore": {"bpm": 86, "root_hz": 98.00, "mode": "minor_tension", "dur": 18.0, "intensity": 0.45, "role": "explore", "level": 12},
    "boss_rashid": {"bpm": 134, "root_hz": 110.00, "mode": "hijaz", "dur": 16.0, "intensity": 0.96, "role": "boss", "level": 12},
    "l13_sinai_combat": {"bpm": 116, "root_hz": 138.59, "mode": "phrygian_dom", "dur": 16.0, "intensity": 0.72, "role": "combat", "level": 13},
    "l14_mine_combat": {"bpm": 124, "root_hz": 92.50, "mode": "double_harm", "dur": 16.0, "intensity": 0.92, "role": "combat", "level": 14},
    "l15_shrine_combat": {"bpm": 132, "root_hz": 103.83, "mode": "double_harm", "dur": 16.0, "intensity": 0.95, "role": "combat", "level": 15},
    "l16_summit_approach": {"bpm": 82, "root_hz": 110.00, "mode": "hijaz", "dur": 18.0, "intensity": 0.48, "role": "explore", "level": 16},
}

MODES = {
    "hijaz": [0, 1, 4, 5, 7, 8, 10, 12],
    "phrygian_dom": [0, 1, 4, 5, 7, 8, 10, 12],
    "double_harm": [0, 1, 4, 5, 7, 8, 11, 12],
    "minor_tension": [0, 2, 3, 5, 6, 8, 10, 12],
}


def synthesize_score_stem(stem: str, cfg: dict) -> Path:
    rng = np.random.default_rng(abs(hash(stem)) % (2**32))
    dur = float(cfg["dur"])
    n = int(SR * dur)
    t = np.arange(n, dtype=np.float32) / SR
    root = float(cfg["root_hz"])
    bpm = float(cfg["bpm"])
    beat_sec = 60.0 / bpm
    intensity = float(cfg["intensity"])
    scale = MODES[cfg["mode"]]
    left = np.zeros(n, dtype=np.float32)
    right = np.zeros(n, dtype=np.float32)

    # 1. Warm sub/fifth drone pad with slow stereo drift.
    lfo = 0.5 + 0.5 * np.sin(2.0 * math.pi * (t / dur) * 2.0)
    drone_l = (0.20 * np.sin(2 * math.pi * root * t) + 0.11 * np.sin(2 * math.pi * (root * 1.498) * t + 0.3)) * (0.82 + 0.18 * lfo)
    drone_r = (0.20 * np.sin(2 * math.pi * root * t + 0.12) + 0.11 * np.sin(2 * math.pi * (root * 1.498) * t + 0.9)) * (0.82 + 0.18 * (1.0 - lfo))
    left += drone_l
    right += drone_r

    # 2. Rhythmic dumbek / frame-drum & brass-pulse percussion scaled by intensity.
    num_steps = int(round(dur / (beat_sec * 0.5)))
    for st in range(num_steps):
        pos = int(st * beat_sec * 0.5 * SR)
        if pos >= n - 200:
            break
        # Downbeats + syncopated accents.
        is_doum = (st % 8 == 0) or (intensity > 0.78 and st % 8 == 3)
        is_tek = (intensity > 0.60 and st % 4 == 2) or (intensity > 0.90 and st % 2 == 1)
        if is_doum:
            hit_len = min(int(0.24 * SR), n - pos)
            ht = np.arange(hit_len, dtype=np.float32) / SR
            freq = 92.0 * np.exp(-ht * 14.0) + 42.0
            env = np.exp(-ht * 11.0) * (0.48 * intensity)
            sig = np.sin(2 * math.pi * np.cumsum(freq) / SR) * env
            left[pos : pos + hit_len] += sig * 0.95
            right[pos : pos + hit_len] += sig * 0.95
        if is_tek:
            hit_len = min(int(0.09 * SR), n - pos)
            ht = np.arange(hit_len, dtype=np.float32) / SR
            noise = rng.normal(0.0, 1.0, hit_len).astype(np.float32)
            env = np.exp(-ht * 42.0) * (0.14 * intensity)
            pan = 0.35 if (st % 4 == 2) else 0.65
            left[pos : pos + hit_len] += noise * env * (1.0 - pan * 0.5)
            right[pos : pos + hit_len] += noise * env * (0.5 + pan * 0.5)

    # 3. Plucked oud / metallic ostinato motif using Hijaz / Double Harmonic intervals.
    step_sec = beat_sec * (0.5 if intensity > 0.65 else 1.0)
    motif = [0, 1, 2, 1, 4, 2, 1, 0, 0, 3, 2, 4, 5, 4, 2, 1]
    n_notes = int(round(dur / step_sec))
    for i in range(n_notes):
        pos = int(i * step_sec * SR)
        if pos >= n - 400:
            break
        semi = scale[motif[i % len(motif)] % len(scale)]
        freq = root * (2.0 ** (semi / 12.0)) * (2.0 if intensity > 0.55 else 1.0)
        note_len = min(int(step_sec * 1.45 * SR), n - pos)
        nt = np.arange(note_len, dtype=np.float32) / SR
        env = (1.0 - np.exp(-nt * 120.0)) * np.exp(-nt * (5.2 if intensity > 0.7 else 2.8))
        wave = (np.sin(2 * math.pi * freq * nt) + 0.45 * np.sin(4 * math.pi * freq * nt) + 0.20 * np.sin(6 * math.pi * freq * nt)) * env * (0.16 + 0.08 * intensity)
        pan_l = 0.65 + 0.25 * math.sin(i * 0.8)
        pan_r = 1.0 - pan_l + 0.35
        left[pos : pos + note_len] += wave * pan_l
        right[pos : pos + note_len] += wave * pan_r

    # 4. Seamless 0.25s equal-power end-to-start wrap fade for click-free looping.
    fade_n = int(0.25 * SR)
    w_out = np.linspace(1.0, 0.0, fade_n, dtype=np.float32)
    w_in = 1.0 - w_out
    left[:fade_n] = left[:fade_n] * w_in + left[-fade_n:] * w_out
    right[:fade_n] = right[:fade_n] * w_in + right[-fade_n:] * w_out
    left = left[:-fade_n]
    right = right[:-fade_n]

    stereo = np.stack([left, right], axis=1)
    peak = float(np.max(np.abs(stereo))) + 1e-6
    stereo = (stereo / peak * 0.72).astype(np.float32)

    out_ogg = MUSIC_DIR / f"{stem}.ogg"
    with tempfile.NamedTemporaryFile(suffix=".wav", delete=False) as tf:
        tmp_wav = Path(tf.name)
    try:
        pcm = np.clip(stereo * 32767.0, -32768, 32767).astype(np.int16)
        import wave
        with wave.open(str(tmp_wav), "wb") as wf:
            wf.setnchannels(2)
            wf.setsampwidth(2)
            wf.setframerate(SR)
            wf.writeframes(pcm.tobytes())
        subprocess.run(
            ["ffmpeg", "-y", "-loglevel", "error", "-i", str(tmp_wav), "-af", "lowpass=f=4800,loudnorm=I=-15:TP=-1.5:LRA=9", "-c:a", "libvorbis", "-q:a", "5", "-ar", str(SR), str(out_ogg)],
            check=True,
        )
    finally:
        tmp_wav.unlink(missing_ok=True)
    return out_ogg


# ---------- Helper: temporary local TTS VO (D10 free/local Windows SAPI + FFmpeg) ----------
VOICE_PROFILES = {
    "jashu": {"voice": "Microsoft David Desktop", "rate": 0, "pitch": 1.03, "tempo": 0.98},
    "nour": {"voice": "Microsoft Zira Desktop", "rate": 0, "pitch": 1.00, "tempo": 1.02},
    "dr. tariq": {"voice": "Microsoft David Desktop", "rate": -1, "pitch": 0.97, "tempo": 0.96},
    "old khaled": {"voice": "Microsoft David Desktop", "rate": -2, "pitch": 0.86, "tempo": 1.12},
    "kareem": {"voice": "Microsoft David Desktop", "rate": -1, "pitch": 0.93, "tempo": 1.05},
    "captain rashid": {"voice": "Microsoft David Desktop", "rate": -1, "pitch": 0.82, "tempo": 1.16},
    "security chief": {"voice": "Microsoft David Desktop", "rate": 1, "pitch": 0.90, "tempo": 1.10},
    "quarry worker 1": {"voice": "Microsoft David Desktop", "rate": 1, "pitch": 1.09, "tempo": 0.94},
    "oath stone": {"voice": "Microsoft David Desktop", "rate": -3, "pitch": 0.76, "tempo": 1.18},
    "stone whisper": {"voice": "Microsoft David Desktop", "rate": -2, "pitch": 0.80, "tempo": 1.12},
    "whisper": {"voice": "Microsoft David Desktop", "rate": -2, "pitch": 0.80, "tempo": 1.12},
    "narrator": {"voice": "Microsoft David Desktop", "rate": -1, "pitch": 0.89, "tempo": 1.08},
}


def synth_temp_vo(speaker: str, text: str, out_ogg: Path) -> float:
    out_ogg.parent.mkdir(parents=True, exist_ok=True)
    prof = VOICE_PROFILES.get(speaker.lower().strip(), VOICE_PROFILES["narrator"])
    with tempfile.NamedTemporaryFile(suffix=".wav", delete=False) as tf:
        tmp_wav = Path(tf.name)
    try:
        safe_txt = text.replace("'", "''").replace("—", ", ")
        ps_cmd = (
            "Add-Type -AssemblyName System.Speech; "
            "$s = New-Object System.Speech.Synthesis.SpeechSynthesizer; "
            f"$s.SelectVoice('{prof['voice']}'); "
            f"$s.Rate = {prof['rate']}; "
            f"$s.SetOutputToWaveFile('{tmp_wav}'); "
            f"$s.Speak('{safe_txt}'); "
            "$s.Dispose()"
        )
        subprocess.run(["powershell", "-NoProfile", "-Command", ps_cmd], check=True)
        pr = float(prof["pitch"])
        tp = float(prof["tempo"])
        af = f"asetrate=22050*{pr:.3f},aresample=22050,atempo={tp:.3f},silenceremove=start_periods=1:start_threshold=-45dB,loudnorm=I=-16:TP=-1.5:LRA=7"
        subprocess.run(
            ["ffmpeg", "-y", "-loglevel", "error", "-i", str(tmp_wav), "-af", af, "-ac", "1", "-ar", "22050", "-c:a", "libvorbis", "-q:a", "4", str(out_ogg)],
            check=True,
        )
        res = subprocess.run(
            ["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "default=noprint_wrappers=1:nokey=1", str(out_ogg)],
            capture_output=True, text=True, check=True,
        )
        return round(float(res.stdout.strip()), 2)
    finally:
        tmp_wav.unlink(missing_ok=True)


# ---------- Level music map (resolves every T-016 / T-026 gap) ----------
LEVEL_MUSIC_MAP = {
    3: ("res://assets/audio/music/l1_harbor_explore.ogg", "res://assets/audio/music/l3_viaduct_chase.ogg"),
    4: ("res://assets/audio/music/l4_auction_explore.ogg", "res://assets/audio/music/l4_auction_combat.ogg"),
    5: ("res://assets/audio/music/l5_pyramid_explore.ogg", "res://assets/audio/music/l5_pyramid_combat.ogg"),
    6: ("res://assets/audio/music/l6_crypt_explore.ogg", "res://assets/audio/music/boss_sand_warden.ogg"),
    7: ("res://assets/audio/music/l7_bent_interior.ogg", "res://assets/audio/music/l6_crypt_explore.ogg"),
    8: ("res://assets/audio/music/l9_red_kiln.ogg", "res://assets/audio/music/l8_red_pyramid_combat.ogg"),
    9: ("res://assets/audio/music/l10_aswan_quarry.ogg", "res://assets/audio/music/l9_obelisk_combat.ogg"),
    10: ("res://assets/audio/music/l10_aswan_quarry.ogg", "res://assets/audio/music/boss_gunship_rig.ogg"),
    11: ("res://assets/audio/music/l12_nile_barge.ogg", "res://assets/audio/music/l11_barge_combat.ogg"),
    12: ("res://assets/audio/music/l12_prison_explore.ogg", "res://assets/audio/music/boss_rashid.ogg"),
    13: ("res://assets/audio/music/l15_sinai_cliff.ogg", "res://assets/audio/music/l13_sinai_combat.ogg"),
    14: ("res://assets/audio/music/l17_turquoise_tombs.ogg", "res://assets/audio/music/l14_mine_combat.ogg"),
    15: ("res://assets/audio/music/l17_turquoise_tombs.ogg", "res://assets/audio/music/l15_shrine_combat.ogg"),
    16: ("res://assets/audio/music/l16_summit_approach.ogg", "res://assets/audio/music/boss_duel_finale.ogg"),
}


def main() -> None:
    # 0. Clean up temporary watermark debug crops.
    audit_dir = ROOT / "raw_art" / "_audit_sheets"
    for pat in ("wm_*.png", "chk*.png"):
        for f in audit_dir.glob(pat):
            f.unlink(missing_ok=True)

    # 1. Generate all 11 missing original stereo 48kHz score stems.
    score_entries = []
    for stem, cfg in SCORE_STEMS.items():
        p = synthesize_score_stem(stem, cfg)
        score_entries.append({
            "stem": stem,
            "path": f"res://assets/audio/music/{stem}.ogg",
            "level": cfg["level"],
            "role": cfg["role"],
            "bpm": cfg["bpm"],
            "mode": cfg["mode"],
            "status": "TEMP_PROCEDURAL_SCORE",
        })
        print(f"SCORE {stem}.ogg ({p.stat().st_size // 1024} KB)")

    # 2. Update L03-L16 JSONs with grounded decorative props, unique backdrops (L09),
    #    distinct explore/combat score, and local temp VO per story beat.
    vo_entries = []
    total_props = 0
    for lvl in range(3, 17):
        jp = LEVELS_DIR / f"s1r_l{lvl:02d}.json"
        data = json.load(jp.open(encoding="utf-8"))
        meta = data["meta"]

        # Props (T-023)
        props = build_level_props(lvl, data.get("floors", []))
        data["props"] = props
        total_props += len(props)

        # Unique unused painted backdrop for L09 so L09 & L10 never share a panorama.
        if lvl == 9 and (ROOT / "assets/textures/backgrounds/bg_l13_quarry_kiln.png").exists():
            meta["backdrop_path"] = "res://assets/textures/backgrounds/bg_l13_quarry_kiln.png"

        # Score map (T-026)
        me, mc = LEVEL_MUSIC_MAP[lvl]
        meta["music_explore"] = me
        meta["music_combat"] = mc

        # Temp local TTS VO for every story beat (T-025)
        for bi, sb in enumerate(data.get("story_beats", []), start=1):
            spk = str(sb.get("speaker", "Narrator"))
            line = str(sb.get("line", "")).strip()
            if not line:
                continue
            bid = str(sb.get("id", f"l{lvl:02d}_beat_{bi:02d}"))
            rel = f"l{lvl:02d}/{bid.upper()}.ogg"
            out_ogg = VO_BASE / rel
            dur = synth_temp_vo(spk, line, out_ogg)
            res_p = f"res://assets/audio/voice/s1/{rel}"
            sb["vo_path"] = res_p
            vo_entries.append({
                "level": lvl,
                "beat_id": bid,
                "speaker": spk,
                "subtitle": line,
                "vo_path": res_p,
                "duration_sec": dur,
                "voice_profile": spk.lower().strip(),
                "status": "TEMP_VO",
            })
            print(f"VO L{lvl:02d} {bid} ({spk}, {dur:.2f}s)")

        jp.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")

    MANIFEST_OUT.parent.mkdir(parents=True, exist_ok=True)
    MANIFEST_OUT.write_text(json.dumps({"generator": "tools/apply_s1r_production_pass.py", "policy": "D10 free/local SAPI+FFmpeg TEMP_VO", "count": len(vo_entries), "entries": vo_entries}, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    SCORE_MANIFEST_OUT.write_text(json.dumps({"generator": "tools/apply_s1r_production_pass.py", "policy": "D10 free/local synthesized TEMP_PROCEDURAL_SCORE", "new_stems": score_entries, "level_map": {str(k): {"explore": v[0], "combat": v[1]} for k, v in LEVEL_MUSIC_MAP.items()}}, indent=2) + "\n", encoding="utf-8")
    print(f"COMPLETE: props={total_props}, new_scores={len(score_entries)}, temp_vo={len(vo_entries)}")


if __name__ == "__main__":
    main()
