#!/usr/bin/env python3
"""Generate the 8-scene Prologue narrator OGG clips + original 3-knock iron crate SFX.

Zero paid APIs or AI credits: uses local Windows SAPI (Microsoft David Desktop)
shaped through ffmpeg into a warm, calm, deep storyteller voice, plus pure-math
synthesized metallic crate knocking for Scene 8 and Level 1 Crate 09.
"""

from __future__ import annotations

import json
import math
import pathlib
import random
import struct
import subprocess
import tempfile
import wave

ROOT = pathlib.Path(__file__).resolve().parent.parent
OUT_VO = ROOT / "assets" / "audio" / "voice" / "s1" / "prologue"
OUT_SFX = ROOT / "assets" / "audio" / "sfx"
META_PATH = ROOT / "data" / "season_1_reboot" / "prologue_sequence.json"

PROLOGUE_SCENES: list[dict[str, object]] = [
    {
        "scene": 1,
        "title": "THE BLACK SUN",
        "time_tag": "Forty-seventh day after the coronation.",
        "image": "res://assets/comics/season_1/prologue/panel_01.webp",
        "vo_id": "S1_P00_NARRATOR_001",
        "vo_path": "res://assets/audio/voice/s1/prologue/S1_P00_NARRATOR_001.ogg",
        "narrator": "Three thousand years ago, Egypt stood beneath a great sun. Then a dark circle covered the sky. A total eclipse. The king's fate had changed in forty-seven days. To understand that day, we go back forty-seven days earlier.",
        "subtitle": "Three thousand years ago, a dark circle covered the sun over Egypt. To understand that day, we return forty-seven days earlier.",
    },
    {
        "scene": 2,
        "title": "THE NEW KING",
        "time_tag": "Forty-seven days before the eclipse.",
        "image": "res://assets/comics/season_1/prologue/panel_02.webp",
        "vo_id": "S1_P00_NARRATOR_002",
        "vo_path": "res://assets/audio/voice/s1/prologue/S1_P00_NARRATOR_002.ogg",
        "narrator": "The great temple filled with cheering people. A young man stepped toward the throne. His name was Nesu-Nakht. The priest placed the golden crown on his head. The people rejoiced. But behind smiling faces, the royal court was not happy.",
        "subtitle": "A young king named Nesu-Nakht took the golden crown. The people cheered, but the royal court was not happy.",
    },
    {
        "scene": 3,
        "title": "HIS PROMISE",
        "time_tag": "Later that day, the palace balcony.",
        "image": "res://assets/comics/season_1/prologue/panel_03.webp",
        "vo_id": "S1_P00_NARRATOR_003",
        "vo_path": "res://assets/audio/voice/s1/prologue/S1_P00_NARRATOR_003.ogg",
        "narrator": "Nesu-Nakht stepped onto the balcony and promised to listen to his people. No child should go hungry. The strong must help the weak. The crowd loved him. The royal court grew afraid of losing control.",
        "subtitle": "Nesu-Nakht promised to protect the poor. The people loved him, and powerful men grew afraid.",
    },
    {
        "scene": 4,
        "title": "THE HEART SCARAB",
        "time_tag": "That night, beneath the palace.",
        "image": "res://assets/comics/season_1/prologue/panel_04.webp",
        "vo_id": "S1_P00_NARRATOR_004",
        "vo_path": "res://assets/audio/voice/s1/prologue/S1_P00_NARRATOR_004.ogg",
        "narrator": "That night, the king met four loyal keepers in a hidden room. On the stone table glowed the Heart Scarab. It was made so the truth could survive. Keep it safe, the king whispered. Whatever happens, do not let the truth die.",
        "subtitle": "With four loyal keepers, the king guarded the Heart Scarab. Whatever happens, do not let the truth die.",
    },
    {
        "scene": 5,
        "title": "THE FORTY-SEVENTH DAY",
        "time_tag": "The day of the eclipse.",
        "image": "res://assets/comics/season_1/prologue/panel_05.webp",
        "vo_id": "S1_P00_NARRATOR_005",
        "vo_path": "res://assets/audio/voice/s1/prologue/S1_P00_NARRATOR_005.ogg",
        "narrator": "The eclipse swallowed the last light of the sun. Red shadows crossed the palace floor. Soldiers followed the court leader inside. You can take my crown, the king said, but you cannot make the truth yours. That day, his own court murdered him.",
        "subtitle": "When the sun vanished, the royal court marched in. That day, Nesu-Nakht was murdered by his own court.",
    },
    {
        "scene": 6,
        "title": "THE ERASED KING",
        "time_tag": "The days after the murder.",
        "image": "res://assets/comics/season_1/prologue/panel_06.webp",
        "vo_id": "S1_P00_NARRATOR_006",
        "vo_path": "res://assets/audio/voice/s1/prologue/S1_P00_NARRATOR_006.ogg",
        "narrator": "Orders spread across Egypt. Leave no trace. Workers smashed his statues and broke off his face. Scribes burned his records and scraped away his name. Only one thing still carried his truth. The Heart Scarab.",
        "subtitle": "Workers smashed his statues and burned his name. Leave no trace. Only the Heart Scarab remained.",
    },
    {
        "scene": 7,
        "title": "FOUR PIECES",
        "time_tag": "The hidden chamber beneath the palace.",
        "image": "res://assets/comics/season_1/prologue/panel_07.webp",
        "vo_id": "S1_P00_NARRATOR_007",
        "vo_path": "res://assets/audio/voice/s1/prologue/S1_P00_NARRATOR_007.ogg",
        "narrator": "Soldiers forced the four keepers back. The court leader shattered the Heart Scarab into four pieces. Take one each, he ordered. Hide them far apart. Never let them meet. Still, as long as the four shards survived, the truth lived on.",
        "subtitle": "The court broke the Heart Scarab into four shards and hid them far apart. Never let them meet.",
    },
    {
        "scene": 8,
        "title": "THE LAST SECRET",
        "time_tag": "Deep beneath Dahshur.",
        "image": "res://assets/comics/season_1/prologue/panel_08.webp",
        "vo_id": "S1_P00_NARRATOR_008",
        "vo_path": "res://assets/audio/voice/s1/prologue/S1_P00_NARRATOR_008.ogg",
        "narrator": "Far beneath Dahshur, the court buried a strange dark iron box. No name was carved on it. No one opened it. Heavy stones sealed the passage shut. Then came three slow knocks. Three thousand years later, that box left Dahshur under a new name. Crate zero-nine. What was still waiting inside the sealed iron box?",
        "subtitle": "Deep below Dahshur, they sealed an unmarked iron box. Three thousand years later, it moved as CRATE 09.\nWhat was still waiting inside the sealed iron box?",
        "knock_sfx": True,
        "knock_delay_sec": 13.8,
        "final_question": "What was still waiting inside the sealed iron box?",
    },
]

# Warm, calm, mature storyteller shaping for Windows SAPI David.
VOICE_FILTER = (
    "asetrate=22050*0.88,atempo=1.08,aresample=44100,"
    "silenceremove=start_periods=1:start_duration=0.02:start_threshold=-42dB,"
    "highpass=f=70,"
    "equalizer=f=125:width_type=h:width=90:g=3.0,"
    "equalizer=f=2800:width_type=h:width=900:g=1.2,"
    "acompressor=threshold=-20dB:ratio=3:attack=8:release=110,"
    "aecho=0.85:0.70:32:0.06,"
    "loudnorm=I=-16:TP=-1.5:LRA=9,"
    "areverse,silenceremove=start_periods=1:start_duration=0.05:start_threshold=-45dB,afade=t=in:d=0.14,areverse"
)


def synth_crate_knock_three(out_path: pathlib.Path) -> None:
    sr = 44100
    dur = 3.0
    n_samples = int(sr * dur)
    rng = random.Random(901)
    buf = [0.0] * n_samples
    for hit_t in (0.08, 0.96, 1.84):
        start = int(hit_t * sr)
        hit_len = int(0.45 * sr)
        for i in range(hit_len):
            idx = start + i
            if idx >= n_samples:
                break
            t = i / sr
            # Hollow iron box: low body thump + metallic panel ring + tiny click transient
            thump = math.sin(2.0 * math.pi * (92.0 * math.exp(-t * 14.0) + 46.0) * t) * math.exp(-t * 12.0) * 0.72
            ring1 = math.sin(2.0 * math.pi * 218.0 * t) * math.exp(-t * 18.0) * 0.24
            ring2 = math.sin(2.0 * math.pi * 347.0 * t) * math.exp(-t * 25.0) * 0.14
            click = (rng.random() * 2.0 - 1.0) * math.exp(-t * 110.0) * 0.42
            buf[idx] += thump + ring1 + ring2 + click
    peak = max(1e-5, max(abs(x) for x in buf))
    scale = 0.88 / peak
    with wave.open(str(out_path), "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(sr)
        frames = b"".join(struct.pack("<h", int(max(-1.0, min(1.0, x * scale)) * 32767)) for x in buf)
        wf.writeframes(frames)


def synth_crate_knock_single(out_path: pathlib.Path) -> None:
    sr = 44100
    dur = 0.7
    n_samples = int(sr * dur)
    rng = random.Random(902)
    buf = [0.0] * n_samples
    for i in range(int(0.50 * sr)):
        t = i / sr
        thump = math.sin(2.0 * math.pi * (95.0 * math.exp(-t * 14.0) + 48.0) * t) * math.exp(-t * 11.5) * 0.76
        ring1 = math.sin(2.0 * math.pi * 224.0 * t) * math.exp(-t * 17.0) * 0.22
        click = (rng.random() * 2.0 - 1.0) * math.exp(-t * 115.0) * 0.38
        buf[int(0.05 * sr) + i] = thump + ring1 + click
    peak = max(1e-5, max(abs(x) for x in buf))
    scale = 0.86 / peak
    with wave.open(str(out_path), "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(sr)
        wf.writeframes(b"".join(struct.pack("<h", int(max(-1.0, min(1.0, x * scale)) * 32767)) for x in buf))


def main() -> int:
    OUT_VO.mkdir(parents=True, exist_ok=True)
    OUT_SFX.mkdir(parents=True, exist_ok=True)
    META_PATH.parent.mkdir(parents=True, exist_ok=True)

    synth_crate_knock_three(OUT_SFX / "crate_knock_three.wav")
    synth_crate_knock_single(OUT_SFX / "crate_knock_single.wav")
    print("SFX synthesized: crate_knock_three.wav, crate_knock_single.wav")

    with tempfile.TemporaryDirectory() as td:
        tmp = pathlib.Path(td)
        ps_lines = [
            "Add-Type -AssemblyName System.Speech;",
            "$s = New-Object System.Speech.Synthesis.SpeechSynthesizer;",
            "$s.SelectVoice('Microsoft David Desktop');",
            "$s.Rate = -2;",
        ]
        for sc in PROLOGUE_SCENES:
            vid = str(sc["vo_id"])
            raw = str(tmp / f"{vid}_raw.wav").replace("'", "''")
            txt = str(sc["narrator"]).replace("'", "''")
            ps_lines.append(f"$s.SetOutputToWaveFile('{raw}');")
            ps_lines.append(f"$s.Speak('{txt}');")
        ps_lines.append("$s.SetOutputToNull(); $s.Dispose();")
        ps1 = tmp / "prologue_sapi.ps1"
        ps1.write_text("\n".join(ps_lines), encoding="utf-8")
        subprocess.run(["powershell", "-NoProfile", "-ExecutionPolicy", "Bypass", "-File", str(ps1)], check=True)

        for sc in PROLOGUE_SCENES:
            vid = str(sc["vo_id"])
            raw = tmp / f"{vid}_raw.wav"
            out_ogg = OUT_VO / f"{vid}.ogg"
            subprocess.run(
                [
                    "ffmpeg", "-y", "-loglevel", "error", "-i", str(raw),
                    "-af", VOICE_FILTER,
                    "-ac", "1", "-ar", "44100",
                    "-c:a", "libvorbis", "-q:a", "4",
                    str(out_ogg),
                ],
                check=True,
            )
            dur_str = subprocess.check_output(
                ["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "default=noprint_wrappers=1:nokey=1", str(out_ogg)],
                text=True,
            ).strip()
            sc["duration_sec"] = round(float(dur_str), 2)
            print(f"{out_ogg.name}: {sc['duration_sec']} s, {out_ogg.stat().st_size // 1024} KB")

    META_PATH.write_text(json.dumps({"scenes": PROLOGUE_SCENES}, indent=2), encoding="utf-8")
    total_kb = sum(f.stat().st_size for f in OUT_VO.glob("*.ogg")) // 1024
    print(f"WROTE {META_PATH} (total VO = {total_kb} KB)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
