#!/usr/bin/env python3
"""Synthesizes 100% original copyright-free trap and horror SFX WAVs inspired
by classic Egyptian tomb games (zero samples copied from external games)."""

from __future__ import annotations

from pathlib import Path
import wave
import numpy as np

OUT = Path(__file__).resolve().parent.parent / "assets" / "audio" / "sfx"
SR = 22050


def _save_wav(name: str, sig: np.ndarray) -> None:
    sig = np.nan_to_num(sig, nan=0.0, posinf=0.0, neginf=0.0)
    peak = float(np.max(np.abs(sig)))
    if peak > 1e-4:
        sig = sig / peak * 0.88
    pcm = np.clip(sig * 32767.0, -32768, 32767).astype(np.int16)
    with wave.open(str(OUT / name), "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(SR)
        wf.writeframes(pcm.tobytes())
    print(f"[SFX] {name} ({len(pcm) / SR:.2f}s)")


def _env(n: int, attack: float = 0.01, decay: float = 0.9) -> np.ndarray:
    t = np.linspace(0.0, 1.0, n, dtype=np.float32)
    a = np.clip(t / max(attack, 1e-4), 0.0, 1.0)
    d = np.exp(-t * decay * 4.5)
    return a * d


def _lowpass(sig: np.ndarray, k: int) -> np.ndarray:
    if k <= 1:
        return sig
    ker = np.ones(k, dtype=np.float32) / float(k)
    return np.convolve(sig, ker, mode="same")


def main() -> int:
    OUT.mkdir(parents=True, exist_ok=True)
    rng = np.random.default_rng(4747)

    # 1. Spike grate warning rattle.
    n = int(SR * 0.36)
    t = np.arange(n, dtype=np.float32) / SR
    sig = np.zeros(n, dtype=np.float32)
    for start_s in (0.02, 0.11, 0.21):
        m = np.maximum(t - start_s, 0.0)
        act = (t >= start_s) & (t < start_s + 0.09)
        clink = (np.sin(2 * np.pi * 1650 * m) + 0.6 * np.sin(2 * np.pi * 2420 * m)) * np.exp(-m * 48.0)
        sig += np.where(act, clink, 0.0)
    _save_wav("sfx_trap_spike_warn.wav", sig)

    # 2. Sharp bronze spike snap-up.
    n = int(SR * 0.28)
    t = np.arange(n, dtype=np.float32) / SR
    noise = rng.standard_normal(n).astype(np.float32)
    sig = (noise * 0.6 + np.sin(2 * np.pi * (920.0 * np.exp(-t * 8.0) + 180.0) * t)) * _env(n, 0.015, 2.6)
    _save_wav("sfx_trap_spike_snap.wav", sig)

    # 3. Heavy swinging crescent blade swoosh.
    n = int(SR * 0.55)
    t = np.arange(n, dtype=np.float32) / SR
    noise = _lowpass(rng.standard_normal(n).astype(np.float32), 18)
    bell = np.sin(np.pi * t / 0.55) ** 1.6
    sig = noise * bell * (0.7 + 0.3 * np.sin(2 * np.pi * 6.0 * t))
    _save_wav("sfx_trap_blade_swoosh.wav", sig)

    # 4. Rolling tomb boulder deep rumble.
    n = int(SR * 1.10)
    t = np.arange(n, dtype=np.float32) / SR
    noise = _lowpass(rng.standard_normal(n).astype(np.float32), 42)
    sub = np.sin(2 * np.pi * 52.0 * t) * 0.5 + np.sin(2 * np.pi * 79.0 * t) * 0.3
    mod = 0.65 + 0.35 * np.sin(2 * np.pi * 5.2 * t)
    _save_wav("sfx_trap_boulder_rumble.wav", (noise * 1.4 + sub * 0.6) * mod * _env(n, 0.08, 0.42))

    # 5. Crumbling loose sandstone slab crack.
    n = int(SR * 0.50)
    t = np.arange(n, dtype=np.float32) / SR
    noise = rng.standard_normal(n).astype(np.float32)
    crack = _lowpass(noise, 6) * _env(n, 0.008, 2.8)
    gravel = _lowpass(noise, 24) * np.exp(-np.maximum(t - 0.14, 0.0) * 6.5) * (t > 0.12)
    _save_wav("sfx_trap_slab_crack.wav", crack * 0.9 + gravel * 0.7)

    # 6. Original Mummy hunting taunt roar (low guttural formant + raspy wind).
    n = int(SR * 0.92)
    t = np.arange(n, dtype=np.float32) / SR
    f0 = 112.0 - 34.0 * t + 14.0 * np.sin(2 * np.pi * 7.5 * t)
    phase = 2 * np.pi * np.cumsum(f0) / SR
    growl = np.tanh(2.4 * (np.sin(phase) + 0.5 * np.sin(phase * 2.01) + 0.35 * np.sin(phase * 3.04)))
    rasp = _lowpass(rng.standard_normal(n).astype(np.float32), 10) * 0.48
    shape = (np.sin(np.pi * np.clip(t / 0.92, 0.0, 1.0)) ** 0.75) * (0.78 + 0.22 * np.sin(2 * np.pi * 19.0 * t))
    _save_wav("sfx_mummy_taunt_orig.wav", (growl * 0.68 + rasp * 0.55) * shape)

    # 7. Original Crypt priest eerie hollow wail (descending harmonic breath).
    n = int(SR * 1.05)
    t = np.arange(n, dtype=np.float32) / SR
    f0 = 420.0 * np.exp(-t * 0.72) + 8.0 * np.sin(2 * np.pi * 5.4 * t)
    ph = 2 * np.pi * np.cumsum(f0) / SR
    tone = np.sin(ph) * 0.5 + np.sin(ph * 1.498) * 0.24 + np.sin(ph * 2.02) * 0.14
    air = _lowpass(rng.standard_normal(n).astype(np.float32), 16) * 0.28
    _save_wav("sfx_priest_wail_orig.wav", (tone + air) * _env(n, 0.12, 0.48))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
