#!/usr/bin/env python3
"""Generate AAA Pass 1.7 interactive horror menu SFX (stdlib wave + math only)."""

from __future__ import annotations

import math
import random
import struct
import wave
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT_SFX = ROOT / "assets" / "audio" / "sfx"
SR = 22050


def write_wav(name: str, samples: list[float]) -> None:
    out_path = OUT_SFX / name
    peak = max((abs(s) for s in samples), default=1.0)
    scale = 0.90 / peak if peak > 0.90 else 1.0
    frames = bytearray()
    for s in samples:
        v = max(-1.0, min(1.0, s * scale))
        frames.extend(struct.pack("<h", int(v * 32767.0)))
    with wave.open(str(out_path), "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(SR)
        wf.writeframes(bytes(frames))
    print(f"wrote {name} ({len(samples)} samples)")


def make_menu_gunshot(rng: random.Random) -> list[float]:
    """Punchy revolver crack + low chest thump + desert ruin courtyard echo."""
    n = int(SR * 1.15)
    out = [0.0] * n
    lp = 0.0
    phase = 0.0
    for i in range(n):
        t = i / SR
        crack = rng.uniform(-1.0, 1.0) * math.exp(-t * 32.0) * 1.15
        snap_f = 220.0 * math.exp(-t * 14.0) + 46.0
        phase += 2.0 * math.pi * snap_f / SR
        thump = math.sin(phase) * math.exp(-t * 10.5) * 0.95
        noise_body = rng.uniform(-1.0, 1.0)
        lp = lp * 0.80 + noise_body * 0.20
        tail = lp * math.exp(-t * 4.4) * 0.55
        out[i] = crack + thump + tail
    # Courtyard reflections (discrete decaying echoes).
    delays = [(0.19, 0.26), (0.37, 0.16), (0.61, 0.09)]
    wet = list(out)
    for d_sec, gain in delays:
        d_idx = int(SR * d_sec)
        for i in range(d_idx, n):
            wet[i] += out[i - d_idx] * gain
    return wet


def make_menu_mummy_rise(rng: random.Random) -> list[float]:
    """Grinding stone rubble + low eerie rising tomb groan."""
    n = int(SR * 1.35)
    out: list[float] = []
    lp1 = 0.0
    lp2 = 0.0
    phase = 0.0
    for i in range(n):
        t = i / SR
        env = min(1.0, t / 0.16) * math.exp(-max(0.0, t - 0.72) * 3.1)
        # Grinding stone rumble
        n_raw = rng.uniform(-1.0, 1.0)
        lp1 = lp1 * 0.88 + n_raw * 0.12
        lp2 = lp2 * 0.65 + n_raw * 0.35
        grind = (lp1 * 0.9 + lp2 * 0.32 * (0.6 + 0.4 * math.sin(2.0 * math.pi * 11.0 * t)))
        # Rising hollow groan
        groan_f = 58.0 + 36.0 * (t / 1.35) + math.sin(2.0 * math.pi * 5.2 * t) * 3.0
        phase += 2.0 * math.pi * groan_f / SR
        groan = (
            math.sin(phase) * 0.45
            + math.sin(phase * 1.498) * 0.22
            + math.sin(phase * 2.01) * 0.14
        )
        out.append((grind * 0.72 + groan * 0.65) * env)
    return out


def make_menu_mummy_scream(rng: random.Random) -> list[float]:
    """Terrifying layered horror screech + sub roar + breathy rasp."""
    n = int(SR * 1.45)
    out: list[float] = []
    p1 = 0.0
    p2 = 0.0
    p3 = 0.0
    lp = 0.0
    for i in range(n):
        t = i / SR
        attack = min(1.0, t / 0.025)
        decay = math.exp(-max(0.0, t - 0.25) * 2.15)
        env = attack * decay
        vibrato = math.sin(2.0 * math.pi * 24.0 * t) * 42.0
        f_hi = 880.0 * math.exp(-t * 0.62) + 210.0 + vibrato
        f_mid = 435.0 * math.exp(-t * 0.50) + 125.0 + vibrato * 0.6
        f_sub = 132.0 * math.exp(-t * 0.95) + 42.0
        p1 += 2.0 * math.pi * f_hi / SR
        p2 += 2.0 * math.pi * f_mid / SR
        p3 += 2.0 * math.pi * f_sub / SR
        # Clipped saw-like distortion via tanh shaping
        screech = math.tanh((math.sin(p1) * 0.75 + math.sin(p1 * 1.47) * 0.55) * 2.4)
        roar = math.tanh((math.sin(p2) * 0.8 + math.sin(p3) * 1.0) * 2.2)
        rasp_raw = rng.uniform(-1.0, 1.0)
        lp = lp * 0.58 + rasp_raw * 0.42
        rasp = lp * (0.65 + 0.35 * math.sin(2.0 * math.pi * 38.0 * t)) * 0.68
        out.append((screech * 0.50 + roar * 0.58 + rasp * 0.52) * env)
    return out


def main() -> None:
    OUT_SFX.mkdir(parents=True, exist_ok=True)
    rng = random.Random(1707)
    write_wav("menu_gunshot.wav", make_menu_gunshot(rng))
    write_wav("menu_mummy_rise.wav", make_menu_mummy_rise(rng))
    write_wav("menu_mummy_scream.wav", make_menu_mummy_scream(rng))


if __name__ == "__main__":
    main()
