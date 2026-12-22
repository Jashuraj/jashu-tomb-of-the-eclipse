#!/usr/bin/env python3
"""Zero-dependency procedural temporary SFX generator using stdlib wave + math."""

from __future__ import annotations

import math
import random
import struct
import wave
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT_SFX = ROOT / "assets" / "audio" / "sfx"
SR = 22050


def write_wav(name: str, samples: list[float], overwrite: bool = False) -> bool:
    """Write normalized 16-bit mono PCM WAV if missing or overwrite is True."""
    out_path = OUT_SFX / name
    if out_path.exists() and not overwrite:
        print(f"skip existing {name}")
        return False
    peak = max((abs(s) for s in samples), default=1.0)
    scale = 0.88 / peak if peak > 0.88 else 1.0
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
    return True


def make_pistol_shot(rng: random.Random) -> list[float]:
    n = int(SR * 0.28)
    out: list[float] = []
    phase = 0.0
    lp = 0.0
    for i in range(n):
        t = i / SR
        freq = 240.0 * math.exp(-t * 28.0) + 52.0
        phase += 2.0 * math.pi * freq / SR
        noise = rng.uniform(-1.0, 1.0)
        lp = lp * 0.45 + noise * 0.55
        crack = lp * math.exp(-t * 26.0) * 1.15
        body = math.sin(phase) * math.exp(-t * 18.0) * 0.85
        tail = noise * math.exp(-t * 10.0) * 0.16
        out.append(crack + body + tail)
    return out


def make_pistol_reload(rng: random.Random) -> list[float]:
    n = int(SR * 0.46)
    out = [0.0] * n
    events = [(0.04, 880.0, 0.03), (0.19, 420.0, 0.06), (0.31, 660.0, 0.05), (0.36, 1180.0, 0.03)]
    for start, f0, dur in events:
        s0 = int(start * SR)
        sn = int(dur * SR)
        for j in range(sn):
            if s0 + j >= n:
                break
            t = j / SR
            env = math.exp(-t * 65.0)
            click = math.sin(2.0 * math.pi * f0 * t) * 0.55 + rng.uniform(-0.35, 0.35)
            out[s0 + j] += click * env * 0.8
    return out


def make_dagger_slash(rng: random.Random) -> list[float]:
    n = int(SR * 0.20)
    out: list[float] = []
    lp = 0.0
    prev = 0.0
    for i in range(n):
        t = i / SR
        env = math.sin(min(1.0, t / 0.20) * math.pi) ** 1.4
        noise = rng.uniform(-1.0, 1.0)
        lp = lp * 0.72 + noise * 0.28
        hp = noise - prev
        prev = noise
        zing = math.sin(2.0 * math.pi * (1600.0 - 700.0 * t / 0.20) * t) * 0.16
        out.append((lp * 0.5 + hp * 0.25 + zing) * env * 0.85)
    return out


def make_sword_parry_clang(rng: random.Random) -> list[float]:
    n = int(SR * 0.48)
    freqs = [1040.0, 1580.0, 2310.0, 3190.0]
    out: list[float] = []
    for i in range(n):
        t = i / SR
        ring = sum(math.sin(2.0 * math.pi * f * t) * math.exp(-t * (6.5 + idx * 2.2)) * (0.36 / (idx * 0.45 + 1.0)) for idx, f in enumerate(freqs))
        transient = rng.uniform(-1.0, 1.0) * math.exp(-t * 85.0) * 0.65
        out.append(ring + transient)
    return out


def make_gun_parry_boom(rng: random.Random) -> list[float]:
    n = int(SR * 0.65)
    out: list[float] = []
    phase = 0.0
    lp = 0.0
    for i in range(n):
        t = i / SR
        freq = 145.0 * math.exp(-t * 6.5) + 34.0
        phase += 2.0 * math.pi * freq / SR
        sub = math.sin(phase) * math.exp(-t * 4.2) * 0.95
        noise = rng.uniform(-1.0, 1.0)
        lp = lp * 0.68 + noise * 0.32
        blast = lp * math.exp(-t * 14.0) * 0.72
        clang = math.sin(2.0 * math.pi * 890.0 * t) * math.exp(-t * 12.0) * 0.28
        out.append(sub + blast + clang)
    return out


def make_footstep_wet(rng: random.Random) -> list[float]:
    n = int(SR * 0.14)
    out: list[float] = []
    lp = 0.0
    for i in range(n):
        t = i / SR
        thud = math.sin(2.0 * math.pi * (95.0 - 30.0 * t / 0.14) * t) * math.exp(-t * 36.0) * 0.42
        noise = rng.uniform(-1.0, 1.0)
        lp = lp * 0.55 + noise * 0.45
        splash = lp * math.exp(-t * 24.0) * 0.35
        out.append(thud + splash)
    return out


def make_dodge_swoosh(rng: random.Random) -> list[float]:
    n = int(SR * 0.26)
    out: list[float] = []
    lp = 0.0
    for i in range(n):
        t = i / SR
        env = math.sin(min(1.0, t / 0.26) * math.pi) ** 1.7
        lp = lp * 0.84 + rng.uniform(-1.0, 1.0) * 0.16
        out.append(lp * env * 1.1)
    return out


def make_crowbar_swing(rng: random.Random) -> list[float]:
    n = int(SR * 0.25)
    out: list[float] = []
    lp = 0.0
    for i in range(n):
        t = i / SR
        env = math.sin(min(1.0, t / 0.25) * math.pi) ** 1.2
        lp = lp * 0.88 + rng.uniform(-1.0, 1.0) * 0.12
        hum = math.sin(2.0 * math.pi * (240.0 - 110.0 * t / 0.25) * t) * 0.18
        out.append((lp * 0.95 + hum) * env)
    return out


def make_hit_thud(rng: random.Random) -> list[float]:
    n = int(SR * 0.18)
    out: list[float] = []
    phase = 0.0
    for i in range(n):
        t = i / SR
        freq = 130.0 * math.exp(-t * 22.0) + 46.0
        phase += 2.0 * math.pi * freq / SR
        body = math.sin(phase) * math.exp(-t * 24.0) * 0.85
        snap = rng.uniform(-1.0, 1.0) * math.exp(-t * 58.0) * 0.35
        out.append(body + snap)
    return out


def make_laser_lock_beep() -> list[float]:
    n = int(SR * 0.22)
    out: list[float] = []
    for i in range(n):
        t = i / SR
        if t < 0.08:
            val = math.sin(2.0 * math.pi * 1120.0 * t) * math.sin(t / 0.08 * math.pi)
        elif 0.10 <= t < 0.20:
            tt = t - 0.10
            val = math.sin(2.0 * math.pi * 1480.0 * tt) * math.sin(tt / 0.10 * math.pi)
        else:
            val = 0.0
        out.append(val * 0.45)
    return out


def make_gold_pickup() -> list[float]:
    n = int(SR * 0.32)
    out: list[float] = []
    for i in range(n):
        t = i / SR
        c1 = math.sin(2.0 * math.pi * 1318.5 * t) * math.exp(-t * 11.0) * 0.45
        c2 = math.sin(2.0 * math.pi * 1975.5 * max(0.0, t - 0.06)) * math.exp(-max(0.0, t - 0.06) * 9.0) * (0.45 if t >= 0.06 else 0.0)
        out.append(c1 + c2)
    return out


def make_ui_click() -> list[float]:
    n = int(SR * 0.07)
    out: list[float] = []
    for i in range(n):
        t = i / SR
        env = math.exp(-t * 95.0)
        out.append((math.sin(2.0 * math.pi * 760.0 * t) * 0.45 + math.sin(2.0 * math.pi * 1520.0 * t) * 0.2) * env)
    return out


def make_rain_ambience_loop(rng: random.Random) -> list[float]:
    dur = 4.0
    n = int(SR * dur)
    raw: list[float] = []
    lp1 = 0.0
    lp2 = 0.0
    for i in range(n):
        noise = rng.uniform(-1.0, 1.0)
        lp1 = lp1 * 0.78 + noise * 0.22
        lp2 = lp2 * 0.94 + lp1 * 0.06
        hiss = (lp1 - lp2 * 0.7) * 0.42
        # Sparse subtle droplet pings
        if rng.random() < 0.0014:
            hiss += rng.uniform(0.18, 0.34)
        raw.append(hiss)
    # Crossfade last 0.25 s into first 0.25 s for seamless loop
    xf = int(SR * 0.25)
    out = raw[:]
    for k in range(xf):
        a = k / float(xf)
        out[k] = raw[k] * a + raw[n - xf + k] * (1.0 - a)
    return out[:n - xf]


def make_harbor_alarm_loop() -> list[float]:
    dur = 2.4
    n = int(SR * dur)
    out: list[float] = []
    for i in range(n):
        t = i / SR
        # Distant muted two-tone industrial foghorn klaxon
        phase_mod = math.fmod(t, 1.2)
        env = math.sin(min(1.0, phase_mod / 0.85) * math.pi) if phase_mod < 0.85 else 0.0
        freq = 390.0 if t < 1.2 else 330.0
        tone = math.sin(2.0 * math.pi * freq * t) * 0.45 + math.sin(2.0 * math.pi * freq * 2.0 * t) * 0.14
        out.append(tone * (env ** 0.8) * 0.38)
    return out


def main() -> None:
    OUT_SFX.mkdir(parents=True, exist_ok=True)
    rng = random.Random(42)
    specs = [
        ("pistol_shot.wav", make_pistol_shot(rng)),
        ("pistol_reload.wav", make_pistol_reload(rng)),
        ("dagger_slash.wav", make_dagger_slash(rng)),
        ("sword_parry_clang.wav", make_sword_parry_clang(rng)),
        ("gun_parry_boom.wav", make_gun_parry_boom(rng)),
        ("footstep_wet.wav", make_footstep_wet(rng)),
        ("dodge_swoosh.wav", make_dodge_swoosh(rng)),
        ("crowbar_swing.wav", make_crowbar_swing(rng)),
        ("hit_thud.wav", make_hit_thud(rng)),
        ("laser_lock_beep.wav", make_laser_lock_beep()),
        ("gold_pickup.wav", make_gold_pickup()),
        ("ui_click.wav", make_ui_click()),
        ("rain_ambience_loop.wav", make_rain_ambience_loop(rng)),
        ("harbor_alarm_loop.wav", make_harbor_alarm_loop()),
    ]
    for name, samples in specs:
        write_wav(name, samples, overwrite=False)


if __name__ == "__main__":
    main()
