#!/usr/bin/env python3
"""Generate Milestone 2 Step 1 temporary procedural SFX (stdlib wave + math only)."""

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


def make_stone_recall_chime() -> list[float]:
    n = int(SR * 0.90)
    freqs = [523.25, 783.99, 1046.5, 1567.98]
    out: list[float] = []
    for i in range(n):
        t = i / SR
        attack = min(1.0, t / 0.02)
        chime = sum(
            math.sin(2.0 * math.pi * (f + math.sin(t * 4.5) * 2.5) * t)
            * math.exp(-t * (2.6 + idx * 0.9))
            * (0.40 / (idx * 0.45 + 1.0))
            for idx, f in enumerate(freqs)
        )
        sub = math.sin(2.0 * math.pi * 110.0 * t) * math.exp(-t * 3.0) * 0.25
        out.append((chime + sub) * attack)
    return out


def make_mind_lie_shatter(rng: random.Random) -> list[float]:
    n = int(SR * 0.78)
    shards = [2450.0, 3180.0, 4120.0, 5290.0]
    out: list[float] = []
    phase = 0.0
    for i in range(n):
        t = i / SR
        freq = 160.0 * math.exp(-t * 5.2) + 32.0
        phase += 2.0 * math.pi * freq / SR
        sub = math.sin(phase) * math.exp(-t * 3.8) * 0.92
        glass = sum(
            math.sin(2.0 * math.pi * (f + rng.uniform(-12.0, 12.0)) * t)
            * math.exp(-t * (10.0 + idx * 4.0))
            * 0.16
            for idx, f in enumerate(shards)
        )
        burst = rng.uniform(-1.0, 1.0) * math.exp(-t * 20.0) * 0.62
        out.append(sub + glass + burst)
    return out


def make_mind_lie_wrong(rng: random.Random) -> list[float]:
    n = int(SR * 0.56)
    out: list[float] = []
    lp = 0.0
    for i in range(n):
        t = i / SR
        env = math.sin(min(1.0, t / 0.56) * math.pi) ** 0.7
        dissonant = (
            math.sin(2.0 * math.pi * 148.0 * t) * 0.35
            + math.sin(2.0 * math.pi * 156.5 * t) * 0.35
        )
        noise = rng.uniform(-1.0, 1.0)
        lp = lp * 0.72 + noise * 0.28
        flutter = 0.6 + 0.4 * math.sin(2.0 * math.pi * 22.0 * t)
        out.append((dissonant + lp * 0.38) * env * flutter * 0.78)
    return out


def main() -> None:
    OUT_SFX.mkdir(parents=True, exist_ok=True)
    rng = random.Random(101)
    write_wav("stone_recall_chime.wav", make_stone_recall_chime())
    write_wav("mind_lie_shatter.wav", make_mind_lie_shatter(rng))
    write_wav("mind_lie_wrong.wav", make_mind_lie_wrong(rng))


if __name__ == "__main__":
    main()
