#!/usr/bin/env python3
"""Synthesize all 32 Season 1 combat, player, enemy, undead, swarm, and boss SFX.

Outputs dry, punchy, mono 44.1 kHz OGG Vorbis (<15 ms head trim, peak -2.0 dBFS,
90 ms tail fade) into assets/audio/sfx/. Never overwrites real recordings in raw_art/.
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


def _bandpass(noise: np.ndarray, lo: float, hi: float) -> np.ndarray:
    spec = np.fft.rfft(noise)
    freqs = np.fft.rfftfreq(len(noise), 1.0 / SR)
    mask = ((freqs >= lo) & (freqs <= hi)).astype(np.float64)
    win = np.hanning(31)
    mask = np.convolve(mask, win / win.sum(), mode="same")
    return np.fft.irfft(spec * mask, n=len(noise))


def _t(dur: float) -> np.ndarray:
    return np.linspace(0.0, dur, int(SR * dur), endpoint=False)


def _sweep(f0: float, f1: float, dur: float) -> np.ndarray:
    t = _t(dur)
    freqs = np.linspace(f0, f1, len(t))
    return 2.0 * np.pi * np.cumsum(freqs) / SR


def _finalize_and_save(sig: np.ndarray, out_ogg: pathlib.Path) -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    s = sig.astype(np.float64)
    peak = float(np.max(np.abs(s))) if s.size else 1.0
    if peak > 1e-6:
        s = s / peak
    # Trim quiet head (<15 ms lead)
    first_idx = int(np.argmax(np.abs(s) > 0.025))
    s = s[max(0, first_idx - int(0.004 * SR)):]
    fade_n = min(len(s) // 2, int(0.095 * SR))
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


# --- Global Combat / Player ---
def _sword_swing() -> np.ndarray:
    rng = np.random.default_rng(101)
    t = _t(0.28)
    env = np.sin(np.pi * t / 0.28) ** 1.4
    return _bandpass(rng.normal(0, 1, len(t)), 900, 3800) * env + 0.15 * np.sin(_sweep(420, 160, 0.28)) * env


def _hit_flesh() -> np.ndarray:
    rng = np.random.default_rng(102)
    t = _t(0.22)
    thud = np.sin(_sweep(165, 52, 0.22)) * np.exp(-t * 22.0)
    slap = _bandpass(rng.normal(0, 1, len(t)), 350, 2200) * np.exp(-t * 32.0) * 0.55
    return thud + slap


def _hit_armor_clang() -> np.ndarray:
    t = _t(0.45)
    sig = sum(a * np.sin(2 * np.pi * f * t) * np.exp(-t * d) for f, a, d in [(620, 0.5, 9), (1180, 0.4, 12), (2410, 0.35, 16), (3680, 0.25, 22)])
    return sig


def _parry_perfect() -> np.ndarray:
    t = _t(0.65)
    ring = sum(a * np.sin(2 * np.pi * f * t) * np.exp(-t * d) for f, a, d in [(980, 0.55, 5.5), (1965, 0.45, 7.0), (2940, 0.35, 9.5), (4120, 0.25, 13.0)])
    return ring


def _gun_parry_flash() -> np.ndarray:
    t = _t(0.46)
    brass = np.sin(_sweep(220, 155, 0.46)) + 0.55 * np.sin(_sweep(440, 310, 0.46)) + 0.35 * np.sin(_sweep(660, 465, 0.46))
    env = np.minimum(t / 0.03, 1.0) * np.exp(-t * 3.8)
    return brass * env


def _finisher_impact() -> np.ndarray:
    rng = np.random.default_rng(106)
    t = _t(0.55)
    boom = np.sin(_sweep(130, 38, 0.55)) * np.exp(-t * 5.2)
    crunch = _bandpass(rng.normal(0, 1, len(t)), 400, 4200) * np.exp(-t * 14.0) * 0.7
    return boom + crunch


def _player_hurt() -> np.ndarray:
    rng = np.random.default_rng(107)
    t = _t(0.26)
    return np.sin(_sweep(210, 75, 0.26)) * np.exp(-t * 16.0) + _bandpass(rng.normal(0, 1, len(t)), 300, 1800) * np.exp(-t * 25.0) * 0.45


# --- Human Enemies ---
def _enemy_aggro_male() -> np.ndarray:
    rng = np.random.default_rng(201)
    t = _t(0.42)
    f0 = 155 + 45 * np.sin(np.pi * t / 0.42)
    ph = 2 * np.pi * np.cumsum(f0) / SR
    voice = (0.6 * np.sin(ph) + 0.3 * np.sin(2 * ph) + 0.2 * np.sin(3 * ph)) * np.sin(np.pi * t / 0.42)
    return voice + _bandpass(rng.normal(0, 1, len(t)), 500, 2200) * np.exp(-t * 8.0) * 0.25


def _knife_slash() -> np.ndarray:
    rng = np.random.default_rng(202)
    t = _t(0.20)
    env = np.sin(np.pi * t / 0.20) ** 1.3
    return _bandpass(rng.normal(0, 1, len(t)), 1800, 6200) * env + 0.25 * np.sin(_sweep(1400, 650, 0.20)) * env


def _shield_bash() -> np.ndarray:
    rng = np.random.default_rng(203)
    t = _t(0.38)
    return np.sin(_sweep(180, 58, 0.38)) * np.exp(-t * 9.5) + 0.45 * np.sin(2 * np.pi * 410 * t) * np.exp(-t * 14.0) + _bandpass(rng.normal(0, 1, len(t)), 250, 1600) * np.exp(-t * 16.0) * 0.4


def _enemy_rifle_lock() -> np.ndarray:
    t = _t(0.22)
    return (np.sin(2 * np.pi * 1760 * t) + 0.4 * np.sin(2 * np.pi * 2640 * t)) * np.exp(-t * 16.0)


def _enemy_rifle_shot() -> np.ndarray:
    rng = np.random.default_rng(205)
    t = _t(0.36)
    crack = _bandpass(rng.normal(0, 1, len(t)), 700, 6800) * np.exp(-t * 22.0)
    punch = np.sin(_sweep(260, 54, 0.36)) * np.exp(-t * 14.0)
    return crack * 0.9 + punch * 0.8


def _shotgun_blast() -> np.ndarray:
    rng = np.random.default_rng(206)
    t = _t(0.52)
    boom = np.sin(_sweep(170, 36, 0.52)) * np.exp(-t * 7.5)
    roar = _bandpass(rng.normal(0, 1, len(t)), 280, 5200) * np.exp(-t * 11.0)
    return boom * 0.9 + roar


def _shotgun_pump() -> np.ndarray:
    rng = np.random.default_rng(207)
    t = _t(0.42)
    out = np.zeros_like(t)
    for start, freq in [(0.02, 780), (0.20, 960)]:
        idx = int(start * SR)
        ln = int(0.08 * SR)
        ct = _t(0.08)
        out[idx:idx + ln] += (np.sin(2 * np.pi * freq * ct) * 0.5 + _bandpass(rng.normal(0, 1, ln), 1200, 4800) * 0.6) * np.exp(-ct * 35.0)
    return out


def _grenade_throw() -> np.ndarray:
    rng = np.random.default_rng(208)
    t = _t(0.28)
    env = np.sin(np.pi * t / 0.28)
    return _bandpass(rng.normal(0, 1, len(t)), 600, 2600) * env + 0.15 * np.sin(_sweep(520, 190, 0.28)) * env


def _grenade_boom() -> np.ndarray:
    rng = np.random.default_rng(209)
    t = _t(0.95)
    sub = np.sin(_sweep(115, 28, 0.95)) * np.exp(-t * 3.4)
    blast = _bandpass(rng.normal(0, 1, len(t)), 90, 3400) * np.exp(-t * 4.5)
    return sub * 1.1 + blast * 0.95


def _brute_slam() -> np.ndarray:
    rng = np.random.default_rng(210)
    t = _t(0.65)
    sub = np.sin(_sweep(95, 30, 0.65)) * np.exp(-t * 5.0)
    stone = _bandpass(rng.normal(0, 1, len(t)), 140, 1800) * np.exp(-t * 7.8)
    return sub * 1.2 + stone * 0.75


def _enemy_hurt() -> np.ndarray:
    t = _t(0.24)
    return (np.sin(_sweep(240, 110, 0.24)) + 0.35 * np.sin(_sweep(480, 220, 0.24))) * np.exp(-t * 14.0)


def _enemy_death_thud() -> np.ndarray:
    rng = np.random.default_rng(212)
    t = _t(0.45)
    return np.sin(_sweep(120, 36, 0.45)) * np.exp(-t * 8.0) + _bandpass(rng.normal(0, 1, len(t)), 120, 1200) * np.exp(-t * 14.0) * 0.45


# --- Undead & Swarms ---
def _synth_mummy_groan() -> np.ndarray:
    rng = np.random.default_rng(17)
    t = _t(2.0)
    f0 = 128.0 * np.exp(-0.55 * t) + 12.0 * np.sin(2.0 * np.pi * 4.5 * t)
    ph = 2.0 * np.pi * np.cumsum(f0) / SR
    voice = 0.55 * np.sin(ph) + 0.30 * np.sin(2 * ph + 0.3) + 0.18 * np.sin(3 * ph)
    env = np.minimum(t / 0.18, 1.0) * np.exp(-1.15 * np.maximum(0.0, t - 0.18))
    return voice * env + _bandpass(rng.normal(0, 1, len(t)), 250, 1400) * env * 0.22


def _synth_crawler_hiss() -> np.ndarray:
    rng = np.random.default_rng(18)
    t = _t(1.0)
    hiss = _bandpass(rng.normal(0, 1, len(t)), 2400, 6200)
    env = np.minimum(t / 0.04, 1.0) * np.exp(-2.6 * np.maximum(0.0, t - 0.04))
    return hiss * env * 1.3


def _synth_turret_jam() -> np.ndarray:
    rng = np.random.default_rng(13)
    t = _t(1.6)
    out = np.zeros_like(t)
    m = t < 0.28
    out[m] += np.sin(_sweep(310, 140, int(m.sum()) / SR)) * np.exp(-t[m] * 14.0)
    m2 = (t >= 0.12) & (t < 1.15)
    ts = t[m2] - 0.12
    f = 920.0 * np.exp(-2.1 * ts) + 95.0
    out[m2] += 0.55 * np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-ts * 1.5)
    m3 = (t >= 0.35) & (t < 1.05)
    out[m3] += _bandpass(rng.normal(0, 1, int(m3.sum())), 1800, 6500) * 0.35
    return out


def _mummy_lunge() -> np.ndarray:
    rng = np.random.default_rng(301)
    t = _t(0.45)
    env = np.sin(np.pi * t / 0.45)
    return _bandpass(rng.normal(0, 1, len(t)), 400, 2600) * env + 0.35 * np.sin(_sweep(200, 90, 0.45)) * env


def _mummy_death_crumble() -> np.ndarray:
    rng = np.random.default_rng(302)
    t = _t(0.85)
    dust = _bandpass(rng.normal(0, 1, len(t)), 300, 3200) * np.exp(-t * 3.8)
    clatter = (rng.random(len(t)) > 0.996).astype(np.float64) * rng.uniform(-1, 1, len(t))
    return dust + np.convolve(clatter, np.exp(-np.arange(180) / 30.0), mode="same") * 0.8


def _khopesh_cleave() -> np.ndarray:
    rng = np.random.default_rng(303)
    t = _t(0.38)
    return np.sin(_sweep(480, 110, 0.38)) * np.exp(-t * 9.0) + _bandpass(rng.normal(0, 1, len(t)), 1400, 5200) * np.sin(np.pi * t / 0.38) * 0.7


def _scarab_scurry() -> np.ndarray:
    rng = np.random.default_rng(304)
    t = _t(0.45)
    ticks = (rng.random(len(t)) > 0.992).astype(np.float64) * rng.uniform(0.3, 1.0, len(t))
    return np.convolve(ticks, np.sin(2 * np.pi * 3400 * np.arange(90) / SR) * np.exp(-np.arange(90) / 14.0), mode="same")


def _scarab_crush() -> np.ndarray:
    rng = np.random.default_rng(305)
    t = _t(0.28)
    return _bandpass(rng.normal(0, 1, len(t)), 800, 4600) * np.exp(-t * 20.0) + 0.35 * np.sin(_sweep(160, 55, 0.28)) * np.exp(-t * 16.0)


# --- Bosses ---
def _boss_roar_stone() -> np.ndarray:
    rng = np.random.default_rng(401)
    t = _t(1.45)
    f0 = 92.0 * np.exp(-0.35 * t) + 10.0 * np.sin(2 * np.pi * 5.0 * t)
    ph = 2 * np.pi * np.cumsum(f0) / SR
    roar = (0.65 * np.sin(ph) + 0.35 * np.sin(2 * ph) + 0.2 * np.sin(3 * ph))
    env = np.minimum(t / 0.14, 1.0) * np.exp(-1.1 * np.maximum(0.0, t - 0.14))
    return roar * env + _bandpass(rng.normal(0, 1, len(t)), 90, 900) * env * 0.45


def _gunship_burst() -> np.ndarray:
    rng = np.random.default_rng(402)
    t = _t(0.60)
    out = np.zeros_like(t)
    for k in range(5):
        idx = int(k * 0.105 * SR)
        ln = int(0.075 * SR)
        ct = _t(0.075)
        out[idx:idx + ln] += (_bandpass(rng.normal(0, 1, ln), 400, 4400) * 0.8 + np.sin(_sweep(220, 62, 0.075)) * 0.7) * np.exp(-ct * 28.0)
    return out


def _gunship_missile_warn() -> np.ndarray:
    t = _t(0.65)
    gate = (np.sin(2 * np.pi * 9.0 * t) > 0.0).astype(np.float64)
    return np.sin(2 * np.pi * 1320 * t) * gate * np.exp(-t * 1.0)


def _boss_stagger() -> np.ndarray:
    t = _t(0.85)
    return sum(a * np.sin(_sweep(f, f * 0.72, 0.85)) * np.exp(-t * d) for f, a, d in [(520, 0.6, 3.2), (1040, 0.4, 4.5), (1560, 0.25, 6.0)])


def _boss_defeat() -> np.ndarray:
    rng = np.random.default_rng(405)
    t = _t(1.85)
    boom = np.sin(_sweep(110, 26, 1.85)) * np.exp(-t * 1.9)
    crumble = _bandpass(rng.normal(0, 1, len(t)), 140, 2600) * np.exp(-t * 2.4)
    chord = (np.sin(2 * np.pi * 196 * t) + 0.6 * np.sin(2 * np.pi * 294 * t)) * np.exp(-t * 2.1) * 0.35
    return boom + crumble * 0.65 + chord


def main() -> None:
    specs = [
        # Existing 3
        ("sfx_mummy_groan", _synth_mummy_groan),
        ("sfx_crawler_hiss", _synth_crawler_hiss),
        ("sfx_turret_jam", _synth_turret_jam),
        # Global combat
        ("sfx_sword_swing", _sword_swing),
        ("sfx_hit_flesh", _hit_flesh),
        ("sfx_hit_armor_clang", _hit_armor_clang),
        ("sfx_parry_perfect", _parry_perfect),
        ("sfx_gun_parry_flash", _gun_parry_flash),
        ("sfx_finisher_impact", _finisher_impact),
        ("sfx_player_hurt", _player_hurt),
        # Human enemies
        ("sfx_enemy_aggro_male", _enemy_aggro_male),
        ("sfx_knife_slash", _knife_slash),
        ("sfx_shield_bash", _shield_bash),
        ("sfx_enemy_rifle_lock", _enemy_rifle_lock),
        ("sfx_enemy_rifle_shot", _enemy_rifle_shot),
        ("sfx_shotgun_blast", _shotgun_blast),
        ("sfx_shotgun_pump", _shotgun_pump),
        ("sfx_grenade_throw", _grenade_throw),
        ("sfx_grenade_boom", _grenade_boom),
        ("sfx_brute_slam", _brute_slam),
        ("sfx_enemy_hurt", _enemy_hurt),
        ("sfx_enemy_death_thud", _enemy_death_thud),
        # Undead & Swarms
        ("sfx_mummy_lunge", _mummy_lunge),
        ("sfx_mummy_death_crumble", _mummy_death_crumble),
        ("sfx_khopesh_cleave", _khopesh_cleave),
        ("sfx_scarab_scurry", _scarab_scurry),
        ("sfx_scarab_crush", _scarab_crush),
        # Bosses
        ("sfx_boss_roar_stone", _boss_roar_stone),
        ("sfx_gunship_burst", _gunship_burst),
        ("sfx_gunship_missile_warn", _gunship_missile_warn),
        ("sfx_boss_stagger", _boss_stagger),
        ("sfx_boss_defeat", _boss_defeat),
    ]
    built = 0
    skipped = 0
    for stem, fn in specs:
        if _real_exists(stem):
            print(f"[SKIP] Real recording present for {stem}")
            skipped += 1
            continue
        _finalize_and_save(fn(), OUT_DIR / f"{stem}.ogg")
        built += 1
    print(f"[OK] SFX summary: total={len(specs)} synthesized={built} skipped_real={skipped}")


if __name__ == "__main__":
    main()
