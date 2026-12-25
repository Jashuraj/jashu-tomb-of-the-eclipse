#!/usr/bin/env python3
"""Create the free local Crate 09 hero prop sprite (zero text, sealed iron box)
and Reboot Level 01 temporary SAPI voice placeholders (separate folder, D10)."""

from __future__ import annotations

import json
import math
import pathlib
import random
import subprocess
import tempfile
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ROOT = pathlib.Path(__file__).resolve().parent.parent
OUT_PROP = ROOT / "assets" / "sprites" / "props" / "prop_crate_09.png"
OUT_VO = ROOT / "assets" / "audio" / "voice" / "s1" / "l01"
OUT_JSON = ROOT / "data" / "season_1_reboot" / "level_01_pilot_dialogue.json"

L01_LINES: list[dict[str, str]] = [
    {"id": "S1_L01_TARIQ_CALL1", "speaker": "Dr. Tariq", "profile": "tariq", "text": "Kareem's barge leaves Pier Nine soon. Find Crate 09. Bring it sealed to the Cairo truck. Good pay waits."},
    {"id": "S1_L01_JASHU_CALL1", "speaker": "Jashu", "profile": "jashu", "text": "Sealed and untouched, before it sails. Moving now."},
    {"id": "S1_L01_WORKER_GATE", "speaker": "Dock Worker", "profile": "khaled", "text": "Pass checks out. Crew leaves before dawn. Watch your step on the wet deck."},
    {"id": "S1_L01_WORKER_DECK", "speaker": "Barge Worker", "profile": "kareem", "text": "Keep your hands off that old iron box in the hold. Nobody goes near it."},
    {"id": "S1_L01_WORKER_HOLD", "speaker": "Hold Worker", "profile": "shield", "text": "I heard something from inside. Three slow knocks. Stay back."},
    {"id": "S1_L01_ALARM_CHASE", "speaker": "Jashu", "profile": "jashu", "text": "Alarm is loud! Guards are closing in. Reach the cargo hold!"},
    {"id": "S1_L01_JASHU_KNOCK", "speaker": "Jashu", "profile": "jashu", "text": "Wait. Three knocks. From inside the sealed box."},
    {"id": "S1_L01_JASHU_SEAL", "speaker": "Jashu", "profile": "jashu", "text": "No lid hinge. No crack. I am not opening this."},
    {"id": "S1_L01_TARIQ_CALL2", "speaker": "Dr. Tariq", "profile": "tariq", "text": "Do not break the seal, no matter what you hear. Move it to the Cairo truck."},
    {"id": "S1_L01_CHIEF_BLOCK", "speaker": "Security Chief", "profile": "shield", "text": "Nobody leaves this barge with that box! Hold him!"},
    {"id": "S1_L01_EXTRACT_GO", "speaker": "Dr. Tariq", "profile": "tariq", "text": "Crate 09 is strapped! Sprint to the van before the dock locks!"},
    {"id": "S1_L01_JASHU_LIFT", "speaker": "Jashu", "profile": "jashu", "text": "Straps locked. Heading to the recovery van!"},
    {"id": "S1_L01_NARRATOR_END", "speaker": "Narrator", "profile": "narrator", "text": "Crate 09 left Pier Nine still sealed. By morning, it would reach Cairo Museum. Why is something knocking inside the box?"},
]

PROFILES = {
    "jashu": ("Microsoft David Desktop", 1, "asetrate=22050*1.06,atempo=0.96,aresample=44100"),
    "tariq": ("Microsoft David Desktop", -1, "asetrate=22050*0.86,atempo=1.14,aresample=44100"),
    "khaled": ("Microsoft David Desktop", -2, "asetrate=22050*0.81,atempo=1.18,aresample=44100"),
    "kareem": ("Microsoft David Desktop", -1, "asetrate=22050*0.90,atempo=1.09,bandpass=f=1500:width_type=h:w=2400,aresample=44100"),
    "shield": ("Microsoft David Desktop", -2, "asetrate=22050*0.84,atempo=1.12,aresample=44100"),
    "narrator": ("Microsoft David Desktop", -2, "asetrate=22050*0.88,atempo=1.08,aresample=44100"),
}

VOICE_POLISH = (
    "silenceremove=start_periods=1:start_duration=0.02:start_threshold=-42dB,"
    "highpass=f=75,"
    "acompressor=threshold=-20dB:ratio=3:attack=8:release=100,"
    "loudnorm=I=-16:TP=-1.5:LRA=9,"
    "areverse,silenceremove=start_periods=1:start_duration=0.04:start_threshold=-45dB,afade=t=in:d=0.10,areverse"
)


def make_crate_09_sprite(out_path: pathlib.Path) -> None:
    """Painterly dark aged sealed iron chest (512x512 RGBA, ZERO baked text)."""
    w, h = 512, 512
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)

    # Box bounds grounded near bottom y=488 so Sprite3D sits flush on floor.
    x0, y0, x1, y1 = 44, 152, 468, 488
    # Top beveled iron lid perspective strip
    lid_pts = [(x0 + 28, y0 - 44), (x1 - 28, y0 - 44), (x1, y0), (x0, y0)]
    d.polygon(lid_pts, fill=(44, 48, 56, 255), outline=(18, 20, 24, 255))
    d.line([(x0 + 28, y0 - 44), (x1 - 28, y0 - 44)], fill=(120, 128, 140, 210), width=3)

    # Subtle weathered grain texture across front iron face
    rng = np.random.default_rng(909)
    noise = rng.normal(0.0, 9.0, (y1 - y0, x1 - x0))
    base = np.zeros((y1 - y0, x1 - x0, 4), dtype=np.uint8)
    for ry in range(y1 - y0):
        grad = 1.0 - 0.34 * (ry / float(y1 - y0))
        for rx in range(x1 - x0):
            n = noise[ry, rx]
            r = max(14, min(92, int((38 + n) * grad)))
            g = max(16, min(96, int((41 + n) * grad)))
            b = max(20, min(108, int((49 + n) * grad)))
            # Faint ancient rust streaks near lower half
            if ry > (y1 - y0) * 0.55 and (rx % 37 < 4):
                r = min(105, r + 18)
                g = min(78, g + 6)
            base[ry, rx] = (r, g, b, 255)
    face_img = Image.fromarray(base, "RGBA").filter(ImageFilter.GaussianBlur(radius=0.5))
    img.paste(face_img, (x0, y0))

    # Heavy sealed iron outer frame & corner brackets (NO hinge, NO keyhole!)
    frame_col = (24, 27, 33, 255)
    rim_hi = (108, 114, 126, 220)
    bronze = (128, 98, 56, 255)
    bronze_hi = (186, 148, 86, 255)

    # Outer border bands
    bw = 26
    d.rectangle([x0, y0, x1, y0 + bw], fill=frame_col, outline=(12, 14, 18, 255))
    d.rectangle([x0, y1 - bw, x1, y1], fill=frame_col, outline=(12, 14, 18, 255))
    d.rectangle([x0, y0, x0 + bw, y1], fill=frame_col, outline=(12, 14, 18, 255))
    d.rectangle([x1 - bw, y0, x1, y1], fill=frame_col, outline=(12, 14, 18, 255))

    # Cross reinforcing vertical iron straps
    for sx in (152, 334):
        d.rectangle([sx, y0, sx + 26, y1], fill=(28, 31, 38, 255), outline=(12, 14, 18, 255))
        d.line([(sx + 2, y0 + 2), (sx + 2, y1 - 2)], fill=rim_hi, width=2)

    # Subtle ancient carved band motif (horizontal geometric zig-zag, NO readable words)
    band_y = 262
    d.rectangle([x0 + bw, band_y, x1 - bw, band_y + 40], fill=(32, 34, 39, 255), outline=(88, 72, 46, 180))
    for px in range(x0 + bw + 8, x1 - bw - 14, 24):
        d.polygon([(px, band_y + 32), (px + 10, band_y + 8), (px + 20, band_y + 32)], outline=(140, 114, 68, 170))

    # Four heavy bronze corner seal plates (hermetically sealed look)
    for cx, cy in ((x0, y0), (x1 - 54, y0), (x0, y1 - 54), (x1 - 54, y1 - 54)):
        d.rectangle([cx, cy, cx + 54, cy + 54], fill=bronze, outline=(48, 34, 18, 255), width=2)
        d.line([(cx + 3, cy + 3), (cx + 51, cy + 3)], fill=bronze_hi, width=2)
        for rx, ry in ((cx + 12, cy + 12), (cx + 42, cy + 12), (cx + 12, cy + 42), (cx + 42, cy + 42)):
            d.ellipse([rx - 4, ry - 4, rx + 4, ry + 4], fill=(214, 176, 108, 255), outline=(36, 26, 14, 255))

    # Modern bolted blank steel cargo plate in upper center (Godot renders "CRATE 09" text on top!)
    d.rectangle([192, 198, 320, 248], fill=(66, 72, 82, 255), outline=(148, 154, 166, 255), width=2)
    for rx, ry in ((200, 206), (312, 206), (200, 240), (312, 240)):
        d.ellipse([rx - 3, ry - 3, rx + 3, ry + 3], fill=(196, 202, 214, 255))

    # Heavy top highlight edge for wet harbor rain sheen
    d.line([(x0 + 4, y0 + 2), (x1 - 4, y0 + 2)], fill=(154, 170, 192, 220), width=3)
    d.line([(x0 + 2, y0 + 4), (x0 + 2, y1 - 4)], fill=(116, 128, 146, 180), width=2)

    # Thick crisp dark outer ink stroke matching graphic-novel world aesthetic
    d.rectangle([x0, y0, x1, y1], outline=(10, 12, 16, 255), width=4)

    # Soft bottom contact strip inside transparent canvas
    out_path.parent.mkdir(parents=True, exist_ok=True)
    img.save(out_path, "PNG")
    print(f"WROTE {out_path} ({out_path.stat().st_size // 1024} KB)")


def synth_l01_vo() -> None:
    OUT_VO.mkdir(parents=True, exist_ok=True)
    OUT_JSON.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory() as td:
        tmp = pathlib.Path(td)
        ps_lines = [
            "Add-Type -AssemblyName System.Speech;",
            "$s = New-Object System.Speech.Synthesis.SpeechSynthesizer;",
        ]
        for row in L01_LINES:
            voice, rate, _ = PROFILES.get(row["profile"], PROFILES["jashu"])
            raw = str(tmp / f"{row['id']}_raw.wav").replace("'", "''")
            txt = row["text"].replace("'", "''")
            ps_lines.append(f"$s.SelectVoice('{voice}');")
            ps_lines.append(f"$s.Rate = {rate};")
            ps_lines.append(f"$s.SetOutputToWaveFile('{raw}');")
            ps_lines.append(f"$s.Speak('{txt}');")
        ps_lines.append("$s.SetOutputToNull(); $s.Dispose();")
        ps1 = tmp / "l01_sapi.ps1"
        ps1.write_text("\n".join(ps_lines), encoding="utf-8")
        subprocess.run(["powershell", "-NoProfile", "-ExecutionPolicy", "Bypass", "-File", str(ps1)], check=True)

        entries: dict[str, dict[str, str]] = {}
        for row in L01_LINES:
            raw = tmp / f"{row['id']}_raw.wav"
            out_ogg = OUT_VO / f"{row['id']}.ogg"
            _, _, pre = PROFILES.get(row["profile"], PROFILES["jashu"])
            subprocess.run(
                [
                    "ffmpeg", "-y", "-loglevel", "error", "-i", str(raw),
                    "-af", f"{pre},{VOICE_POLISH}",
                    "-ac", "1", "-ar", "44100",
                    "-c:a", "libvorbis", "-q:a", "4",
                    str(out_ogg),
                ],
                check=True,
            )
            entries[row["id"]] = {
                "speaker": row["speaker"],
                "text": row["text"],
                "vo_path": f"res://assets/audio/voice/s1/l01/{row['id']}.ogg",
                "audio_status": "tts_placeholder",
            }
        OUT_JSON.write_text(json.dumps(entries, indent=2), encoding="utf-8")
    total_kb = sum(f.stat().st_size for f in OUT_VO.glob("*.ogg")) // 1024
    print(f"WROTE {len(L01_LINES)} L01 pilot VO OGGs ({total_kb} KB) + {OUT_JSON}")


if __name__ == "__main__":
    make_crate_09_sprite(OUT_PROP)
    synth_l01_vo()
