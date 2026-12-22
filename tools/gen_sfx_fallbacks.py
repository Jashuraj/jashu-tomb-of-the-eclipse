#!/usr/bin/env python3
"""Synthesize the 3 missing Season 1 foley SFX as mono 44.1 kHz OGG Vorbis.

Skips any sound if a real recording already exists inside raw_art/.
Outputs:
  - assets/audio/sfx/sfx_mummy_groan.ogg (~2.0 s)
  - assets/audio/sfx/sfx_crawler_hiss.ogg (~1.0 s)
  - assets/audio/sfx/sfx_turret_jam.ogg (~1.6 s)
"""

from __future__ import annotations

import pathlib
import shutil
import subprocess
import wave

import numpy as np

ROOT = pathlib.Path(__file__).resolve().parent.parent
RAW_ROOT = ROOT / "raw_art"
OUT_DIR = ROOT / "assets" / "audio" / "sfx"
SR = 44100


def _real_exists(stem: str) -> bool:
    if not RAW_ROOT.exists():
        return False
    for p in RAW_ROOT.rglob("*"):
        if p.is_file() and p.stem.lower() == stem and p.suffix.lower() in {".wav", ".mp3", ".ogg", ".m4a", ".flac"}:
            return True
    return False


def _finalize_and_save(sig: np.ndarray, out_ogg: pathlib.Path) -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    # Trim leading quiet sample head (<15 ms), peak normalize to -2 dBFS (~0.794), 100 ms tail fade.
    s = sig.astype(np.float64)
    abs_s = np.abs(s)
    peak = float(abs_s.max()) if abs_s.size else 1.0
    if peak > 1e-6:
        s = s / peak
    first_idx = int(np.argmax(np.abs(s) > 0.02))
    s = s[max(0, first_idx - int(0.005 * SR)):]
    fade_n = min(len(s) // 2, int(0.10 * SR))
    if fade_n > 0:
        s[-fade_n:] *= np.linspace(1.0, 0.0, fade_n)
    target_peak = 10.0 ** (-2.0 / 20.0)
    mx = float(np.max(np.abs(s))) if s.size else 1.0
    s = np.clip(s * (target_peak / max(mx, 1e-6)), -1.0, 1.0)
    pcm = (s * 32767.0).astype(np.int16)

    tmp_wav = out_ogg.with_suffix(".tmp.wav")
    with wave.open(str(tmp_wav), "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(SR)
        wf.writeframes(pcm.tobytes())
    ffmpeg = shutil.which("ffmpeg")
    if ffmpeg:
        subprocess.run(
            [ffmpeg, "-y", "-loglevel", "error", "-i", str(tmp_wav), "-c:a", "libvorbis", "-q:a", "5", "-ar", str(SR), "-ac", "1", str(out_ogg)],
            check=True,
        )
        tmp_wav.unlink(missing_ok=True)
    else:
        tmp_wav.replace(out_ogg.with_suffix(".wav"))
    print(f"[OK] SFX: {out_ogg.relative_to(ROOT)} ({len(s)/SR:.2f}s, peak=-2 dBFS)")


def _synth_mummy_groan() -> np.ndarray:
    rng = np.random.default_rng(17)
    dur = 2.0
    t = np.linspace(0.0, dur, int(SR * dur), endpoint=False)
    # Pitch-dropping guttural formant sweep (128 Hz -> 56 Hz) + harmonic rasp
    f0 = 128.0 * np.exp(-0.55 * t) + 12.0 * np.sin(2.0 * np.pi * 4.5 * t)
    phase = 2.0 * np.pi * np.cumsum(f0) / SR
    voice = (
        0.55 * np.sin(phase)
        + 0.30 * np.sin(2.0 * phase + 0.3)
        + 0.18 * np.sin(3.0 * phase)
        + 0.12 * np.sin(5.0 * phase)
    )
    # Formant filter modulation via slow breathy envelope + dry parchment crackle bursts
    env = np.minimum(t / 0.18, 1.0) * np.exp(-1.15 * np.maximum(0.0, t - 0.18))
    noise = rng.normal(0.0, 1.0, len(t))
    crackle_gate = (rng.random(len(t)) > 0.9965).astype(np.float64)
    crackle = np.convolve(crackle_gate * rng.uniform(0.4, 1.0, len(t)), np.exp(-np.arange(160) / 28.0), mode="same")
    breath = np.convolve(noise, np.ones(18) / 18.0, mode="same") * 0.25
    return (voice * (0.75 + 0.25 * np.sin(2.0 * np.pi * 6.0 * t)) + breath) * env + crackle * 0.55 * env


def _synth_crawler_hiss() -> np.ndarray:
    rng = np.random.default_rng(18)
    dur = 1.0
    t = np.linspace(0.0, dur, int(SR * dur), endpoint=False)
    # High-mid filtered noise burst (2.5-6 kHz) via FFT bandpass
    noise = rng.normal(0.0, 1.0, len(t))
    spec = np.fft.rfft(noise)
    freqs = np.fft.rfftfreq(len(t), 1.0 / SR)
    bp = ((freqs >= 2400.0) & (freqs <= 6200.0)).astype(np.float64)
    bp_smooth = np.convolve(bp, np.hanning(31) / np.hanning(31).sum(), mode="same")
    hiss = np.fft.irfft(spec * bp_smooth, n=len(t))
    rattle = 0.55 + 0.45 * np.sign(np.sin(2.0 * np.pi * 36.0 * t)) * np.sin(2.0 * np.pi * 36.0 * t)
    env = np.minimum(t / 0.04, 1.0) * np.exp(-2.6 * np.maximum(0.0, t - 0.04))
    out = hiss * rattle * env * 1.4
    # Two crisp bone-click attack impulses
    for clk_t in (0.06, 0.24):
        idx = int(clk_t * SR)
        clen = int(0.025 * SR)
        ct = np.linspace(0.0, 0.025, clen, endpoint=False)
        clk = (np.sin(2.0 * np.pi * 1650.0 * ct) + 0.5 * np.sin(2.0 * np.pi * 3100.0 * ct)) * np.exp(-ct * 220.0)
        out[idx:idx + clen] += clk * 0.85
    return out


def _synth_turret_jam() -> np.ndarray:
    rng = np.random.default_rng(13)
    dur = 1.6
    t = np.linspace(0.0, dur, int(SR * dur), endpoint=False)
    out = np.zeros_like(t)
    # 1. FM metallic bolt clunk (0.00 - 0.25 s)
    m_clunk = t < 0.28
    tc = t[m_clunk]
    clunk = np.sin(2.0 * np.pi * (290.0 * tc + 1.8 * np.sin(2.0 * np.pi * 410.0 * tc) * np.exp(-tc * 18.0))) * np.exp(-tc * 14.0)
    out[m_clunk] += clunk * 1.15
    # 2. Descending electric servo whine (0.12 - 1.15 s)
    m_srv = (t >= 0.12) & (t < 1.15)
    ts = t[m_srv] - 0.12
    f_srv = 920.0 * np.exp(-2.1 * ts) + 95.0
    ph_srv = 2.0 * np.pi * np.cumsum(f_srv) / SR
    out[m_srv] += (0.55 * np.sin(ph_srv) + 0.22 * np.sin(2.0 * ph_srv)) * np.exp(-ts * 1.5)
    # 3. Short crackling sparks (0.35 - 1.05 s)
    m_sp = (t >= 0.35) & (t < 1.05)
    sp_gate = (rng.random(int(m_sp.sum())) > 0.992).astype(np.float64)
    sparks = np.convolve(sp_gate * rng.uniform(-1.0, 1.0, int(m_sp.sum())), np.exp(-np.arange(90) / 14.0), mode="same")
    out[m_sp] += sparks * 0.95
    # 4. Damped steel relay click (1.18 s)
    idx = int(1.18 * SR)
    rlen = int(0.08 * SR)
    tr = np.linspace(0.0, 0.08, rlen, endpoint=False)
    out[idx:idx + rlen] += np.sin(2.0 * np.pi * 640.0 * tr) * np.exp(-tr * 65.0) * 0.85
    return out


def main() -> None:
    specs = [
        ("sfx_mummy_groan", _synth_mummy_groan),
        ("sfx_crawler_hiss", _synth_crawler_hiss),
        ("sfx_turret_jam", _synth_turret_jam),
    ]
    for stem, fn in specs:
        if _real_exists(stem):
            print(f"[SKIP] Real recording present for {stem}")
            continue
        _finalize_and_save(fn(), OUT_DIR / f"{stem}.ogg")


if __name__ == "__main__":
    main()
