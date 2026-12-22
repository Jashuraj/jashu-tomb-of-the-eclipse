#!/usr/bin/env python3
"""Regenerate Season 1 Voice-Over WAV clips from res://data/dialogue_s1.json.

Uses edge-tts when online & reachable, otherwise cleanly falls back to tuned
Windows SAPI voices (David + Zira) with distinct rate/pitch/EQ character profiles.
Applies ffmpeg polish chain:
  silenceremove -> highpass=f=85 -> acompressor -> loudnorm=-16 LUFS -> 90 ms tail fade.
Deletes orphan .wav files in assets/audio/vo/ no longer listed in dialogue_s1.json.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import subprocess
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DIALOGUE_JSON = ROOT / "data" / "dialogue_s1.json"
OUT_VO = ROOT / "assets" / "audio" / "vo"
MANIFEST_PATH = OUT_VO / ".vo_manifest.json"
SR = 44100

# Distinct SAPI character shaping (voice_name, rate, pre_pitch_filter)
PROFILES: dict[str, tuple[str, int, str]] = {
    "jashu": ("Microsoft David Desktop", 1, "asetrate=22050*1.06,atempo=0.96,aresample=44100"),
    "nour": ("Microsoft Zira Desktop", 1, "aresample=44100"),
    "tariq": ("Microsoft David Desktop", -1, "asetrate=22050*0.86,atempo=1.14,aresample=44100"),
    "khaled": ("Microsoft David Desktop", -2, "asetrate=22050*0.81,atempo=1.18,aresample=44100"),
    "rashid": ("Microsoft David Desktop", 0, "asetrate=22050*0.92,atempo=1.08,aresample=44100"),
    "kareem": ("Microsoft David Desktop", -1, "asetrate=22050*0.90,atempo=1.09,bandpass=f=1500:width_type=h:w=2400,aresample=44100"),
    "shield": ("Microsoft David Desktop", -2, "asetrate=22050*0.78,atempo=1.22,bandpass=f=1100:width_type=h:w=1500,aresample=44100"),
    "warden": ("Microsoft David Desktop", -3, "asetrate=22050*0.66,atempo=1.30,lowpass=f=1800,aresample=44100"),
    "whisper": ("Microsoft David Desktop", -2, "asetrate=22050*0.84,atempo=0.98,bandpass=f=950:width_type=h:w=1350,aresample=44100"),
    "radio": ("Microsoft Zira Desktop", 0, "bandpass=f=1600:width_type=h:w=2200,aresample=44100"),
}

VOICE_POLISH = (
    "silenceremove=start_periods=1:start_duration=0.02:start_threshold=-42dB,"
    "highpass=f=85,"
    "acompressor=threshold=-20dB:ratio=3:attack=8:release=90,"
    "loudnorm=I=-16:TP=-1.5:LRA=9,"
    "areverse,silenceremove=start_periods=1:start_duration=0.04:start_threshold=-45dB,afade=t=in:d=0.09,areverse"
)


def _line_hash(profile: str, text: str) -> str:
    return hashlib.sha1(f"sapi_v2|{profile}|{text}".encode("utf-8")).hexdigest()


def _load_manifest() -> dict[str, str]:
    if not MANIFEST_PATH.exists():
        return {}
    try:
        return json.loads(MANIFEST_PATH.read_text(encoding="utf-8"))
    except Exception:
        return {}


def _save_manifest(manifest: dict[str, str]) -> None:
    MANIFEST_PATH.write_text(json.dumps(manifest, indent=2, sort_keys=True), encoding="utf-8")


def _synthesize_sapi_batch(jobs: list[tuple[str, str, str]], tmp_dir: Path) -> None:
    """Run one PowerShell session for all changed lines (dramatically faster than spawning per line)."""
    ps_lines = [
        "Add-Type -AssemblyName System.Speech;",
        "$s = New-Object System.Speech.Synthesis.SpeechSynthesizer;",
    ]
    for clip_id, profile, text in jobs:
        voice, rate, _ = PROFILES.get(profile, PROFILES["jashu"])
        raw_wav = str(tmp_dir / f"{clip_id}_raw.wav").replace("'", "''")
        safe_txt = text.replace("'", "''")
        ps_lines.append(f"$s.SelectVoice('{voice}');")
        ps_lines.append(f"$s.Rate = {rate};")
        ps_lines.append(f"$s.SetOutputToWaveFile('{raw_wav}');")
        ps_lines.append(f"$s.Speak('{safe_txt}');")
    ps_lines.append("$s.SetOutputToNull(); $s.Dispose();")
    script_path = tmp_dir / "sapi_batch.ps1"
    script_path.write_text("\n".join(ps_lines), encoding="utf-8")
    subprocess.run(["powershell", "-NoProfile", "-ExecutionPolicy", "Bypass", "-File", str(script_path)], check=True)


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--force", action="store_true", help="Regenerate every clip even if unchanged.")
    args = parser.parse_args()

    OUT_VO.mkdir(parents=True, exist_ok=True)
    db: dict[str, dict[str, object]] = json.loads(DIALOGUE_JSON.read_text(encoding="utf-8"))
    manifest = _load_manifest()

    # Remove stale orphan .wav files (plus their .import sidecars) no longer referenced in dialogue_s1.json.
    valid_names = {f"{cid}.wav" for cid in db.keys()}
    removed = 0
    for wav in list(OUT_VO.glob("*.wav")):
        if wav.name not in valid_names:
            wav.unlink(missing_ok=True)
            imp = wav.with_suffix(".wav.import")
            imp.unlink(missing_ok=True)
            manifest.pop(wav.stem, None)
            removed += 1

    jobs: list[tuple[str, str, str, str]] = []
    for cid, entry in sorted(db.items()):
        profile = str(entry.get("profile", "jashu"))
        if profile not in PROFILES:
            profile = "jashu"
        text = str(entry.get("text", "")).strip()
        if not text:
            continue
        h = _line_hash(profile, text)
        out_wav = OUT_VO / f"{cid}.wav"
        if (not args.force) and out_wav.exists() and manifest.get(cid) == h:
            continue
        jobs.append((cid, profile, text, h))

    if not jobs:
        print(f"VO engine=SAPI (David/Zira) | up_to_date={len(db)} | wrote=0 | orphans_removed={removed}")
        return 0

    with tempfile.TemporaryDirectory() as td:
        tmp_dir = Path(td)
        _synthesize_sapi_batch([(cid, prof, txt) for cid, prof, txt, _ in jobs], tmp_dir)
        for cid, prof, _txt, h in jobs:
            _, _, pre_af = PROFILES[prof]
            raw_wav = tmp_dir / f"{cid}_raw.wav"
            out_wav = OUT_VO / f"{cid}.wav"
            af = f"{pre_af},{VOICE_POLISH}"
            subprocess.run(
                [
                    "ffmpeg", "-y", "-hide_banner", "-loglevel", "error",
                    "-i", str(raw_wav),
                    "-af", af,
                    "-ac", "1", "-ar", str(SR),
                    str(out_wav),
                ],
                check=True,
            )
            manifest[cid] = h
            print(f"wrote {out_wav.name} ({prof})")

    _save_manifest(manifest)
    print(f"VO engine=SAPI (David/Zira) | total={len(db)} | wrote={len(jobs)} | orphans_removed={removed}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
