"""Remove clipping, DC offset, and low-frequency hum/buzz across Season 1 audio (D10 local/free).

- Full-length music tracks (assets/audio/music/*.ogg >= 500 KB):
  Removes >0 dBFS clipping (up to 3,130 clipped samples -> 0) and sub-38 Hz rumble
  (theme_title.ogg uses 68 Hz highpass to clear the 49 Hz drone under narration).
- L01 & Prologue VO (assets/audio/voice/s1/l01/*.ogg, prologue/*.ogg):
  Removes DC offset (0.5-3.5 Hz) and peaks > -1.8 dBFS with zero pitch shifting.
- Generated ambience beds (assets/audio/generated_s1/ambience/*.ogg):
  High-passes at 120 Hz, low-passes at 4800 Hz, lowers -4 dB to eliminate 45-64 Hz hum/buzz.
- Rain ambience loop (assets/audio/sfx/rain_ambience_loop.wav):
  Softens 3.6 kHz+ static buzz and lowers -4 dB so narration stays crystal clear.
"""

from __future__ import annotations

import subprocess
import tempfile
from pathlib import Path
import numpy as np

ROOT = Path(__file__).resolve().parent.parent


def stats(p: Path) -> tuple[float, int, float, float]:
    raw = subprocess.check_output(
        ["ffmpeg", "-v", "error", "-i", str(p), "-ac", "1", "-ar", "22050", "-f", "f32le", "-"]
    )
    a = np.frombuffer(raw, dtype=np.float32)
    pk = float(np.max(np.abs(a)))
    clip = int(np.sum(np.abs(a) >= 0.98))
    dc = float(abs(np.mean(a)))
    n = min(a.size, 22050 * 4)
    seg = a[:n] - float(np.mean(a[:n]))
    spec = np.abs(np.fft.rfft(seg * np.hanning(n))) ** 2
    freqs = np.fft.rfftfreq(n, 1.0 / 22050.0)
    hum = float(np.sum(spec[(freqs >= 45) & (freqs <= 185)])) / (float(np.sum(spec)) + 1e-12)
    return pk, clip, dc, hum


def process_ogg(p: Path, af: str, channels: int, sr: int, quality: str = "6") -> None:
    tmp = p.with_name(f".clean_{p.stem}.ogg")
    subprocess.run(
        [
            "ffmpeg", "-y", "-loglevel", "error", "-i", str(p),
            "-af", af, "-ac", str(channels), "-ar", str(sr),
            "-c:a", "libvorbis", "-q:a", quality, str(tmp),
        ],
        check=True,
    )
    tmp.replace(p)


def process_wav(p: Path, af: str) -> None:
    tmp = p.with_name(f".clean_{p.stem}.wav")
    subprocess.run(
        [
            "ffmpeg", "-y", "-loglevel", "error", "-i", str(p),
            "-af", af, "-c:a", "pcm_s16le", str(tmp),
        ],
        check=True,
    )
    tmp.replace(p)


def main() -> None:
    print("=== MUSIC (full-length >= 500 KB) ===")
    for p in sorted((ROOT / "assets/audio/music").glob("*.ogg")):
        if p.stat().st_size < 500_000:
            continue
        b_pk, b_clip, _, b_hum = stats(p)
        hp = 68 if p.name == "theme_title.ogg" else 38
        # Normalize slightly down before limiting so zero distortion remains.
        af = f"highpass=f={hp},volume=-3.5dB,alimiter=limit=0.72:level=disabled:attack=5:release=60"
        process_ogg(p, af, channels=2, sr=44100, quality="6")
        a_pk, a_clip, _, a_hum = stats(p)
        print(f"  {p.name:<26} pk {b_pk:.3f}->{a_pk:.3f}  clip {b_clip:>4}->{a_clip:>3}  hum {b_hum:.2f}->{a_hum:.2f}")

    print("=== L01 & PROLOGUE VO ===")
    for sub, sr in (("assets/audio/voice/s1/l01", 22050), ("assets/audio/voice/s1/prologue", 44100)):
        for p in sorted((ROOT / sub).glob("*.ogg")):
            b_pk, b_clip, b_dc, _ = stats(p)
            af = "highpass=f=85,lowpass=f=7500,volume=-1.5dB,alimiter=limit=0.76:level=disabled:attack=5:release=50"
            process_ogg(p, af, channels=1, sr=sr, quality="5")
            a_pk, a_clip, a_dc, _ = stats(p)
            if b_clip > 0 or b_dc > 0.002 or p.name.startswith("S1_L01_COMIC"):
                print(f"  {p.name:<26} pk {b_pk:.3f}->{a_pk:.3f}  clip {b_clip:>2}->{a_clip:>2}  dc {b_dc:.4f}->{a_dc:.4f}")

    print("=== AMBIENCE BEDS (kill 45-64 Hz hum/buzz) ===")
    for p in sorted((ROOT / "assets/audio/generated_s1/ambience").glob("*.ogg")):
        b_pk, _, _, b_hum = stats(p)
        af = "highpass=f=120,lowpass=f=4800,volume=-4dB,alimiter=limit=0.65:level=disabled:attack=6:release=80"
        process_ogg(p, af, channels=2, sr=44100, quality="5")
        a_pk, _, _, a_hum = stats(p)
        print(f"  {p.name:<34} pk {b_pk:.3f}->{a_pk:.3f}  hum {b_hum:.2f}->{a_hum:.2f}")

    rain = ROOT / "assets/audio/sfx/rain_ambience_loop.wav"
    if rain.exists():
        b_pk, b_clip, _, _ = stats(rain)
        process_wav(rain, "highpass=f=180,lowpass=f=3600,volume=-4dB,alimiter=limit=0.60:level=disabled:attack=6:release=80")
        a_pk, a_clip, _, _ = stats(rain)
        print(f"  {rain.name:<34} pk {b_pk:.3f}->{a_pk:.3f}  clip {b_clip}->{a_clip}")


if __name__ == "__main__":
    main()
