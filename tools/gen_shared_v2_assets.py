"""Generate free local SFX WAVs, procedural shared v2 prop PNGs, and L01 opening comic temp composites.
Zero paid credits used. Never modifies raw_art/ originals.
"""
from __future__ import annotations

import json
import math
import os
import random
import struct
import subprocess
import wave
from pathlib import Path

from PIL import Image, ImageDraw, ImageEnhance, ImageFilter

ROOT = Path(__file__).resolve().parents[1]
SFX_DIR = ROOT / "assets" / "audio" / "sfx"
PROPS_DIR = ROOT / "assets" / "sprites" / "props"
COMIC_DIR = ROOT / "assets" / "comics" / "season_1" / "level_01"
VO_DIR = ROOT / "assets" / "audio" / "voice" / "s1" / "l01"
DATA_DIR = ROOT / "data" / "season_1_reboot" / "comics"


def write_wav(path: Path, samples: list[float], sr: int = 22050) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    peak = max((abs(s) for s in samples), default=1.0) or 1.0
    scale = min(1.0, 0.92 / peak)
    with wave.open(str(path), "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(sr)
        frames = bytearray()
        for s in samples:
            val = int(max(-1.0, min(1.0, s * scale)) * 32767)
            frames.extend(struct.pack("<h", val))
        wf.writeframes(bytes(frames))


def gen_sfx() -> None:
    sr = 22050
    rng = random.Random(42)

    # 1. coin_pickup.wav — crisp antique brass double chime
    s = []
    for i in range(int(sr * 0.34)):
        t = i / sr
        f1 = 1046.5 if t < 0.08 else 1567.98
        env = math.exp(-t * 10.5) if t < 0.08 else math.exp(-(t - 0.08) * 11.0)
        val = (math.sin(2 * math.pi * f1 * t) * 0.72 + math.sin(2 * math.pi * f1 * 2.0 * t) * 0.22) * env
        s.append(val)
    write_wav(SFX_DIR / "coin_pickup.wav", s, sr)

    # 2. statue_ignite.wav — resonant bronze whoosh + warm crackle
    s = []
    lp = 0.0
    for i in range(int(sr * 0.95)):
        t = i / sr
        noise = rng.uniform(-1.0, 1.0)
        lp = lp * 0.86 + noise * 0.14
        whoosh = math.sin(math.pi * min(1.0, t / 0.42)) * lp * 1.4
        ring = math.sin(2 * math.pi * 196.0 * t) * math.exp(-t * 3.8) * 0.45
        spark = (noise * 0.35 if rng.random() > 0.965 else 0.0) * math.exp(-t * 2.4)
        s.append(whoosh * math.exp(-t * 1.7) + ring + spark)
    write_wav(SFX_DIR / "statue_ignite.wav", s, sr)

    # 3. lever_pull.wav — heavy iron ratchet clank
    s = []
    for i in range(int(sr * 0.42)):
        t = i / sr
        hit = 0.0
        for ct, amp in ((0.0, 0.9), (0.14, 0.6), (0.28, 1.0)):
            if t >= ct:
                dt = t - ct
                hit += (math.sin(2 * math.pi * (145 - dt * 180) * dt) * 0.7 + rng.uniform(-0.35, 0.35)) * math.exp(-dt * 28.0) * amp
        s.append(hit)
    write_wav(SFX_DIR / "lever_pull.wav", s, sr)

    # 4. chain_grab.wav — crisp metallic link clink
    s = []
    for i in range(int(sr * 0.24)):
        t = i / sr
        v = 0.0
        for ct, freq in ((0.0, 2100.0), (0.045, 2750.0), (0.095, 1880.0)):
            if t >= ct:
                dt = t - ct
                v += math.sin(2 * math.pi * freq * dt) * math.exp(-dt * 38.0) * 0.5
        s.append(v)
    write_wav(SFX_DIR / "chain_grab.wav", s, sr)

    # 5. comic_page_turn.wav — soft crisp paper sweep
    s = []
    hp_prev = 0.0
    for i in range(int(sr * 0.30)):
        t = i / sr
        n = rng.uniform(-1.0, 1.0)
        hp = n - hp_prev * 0.72
        hp_prev = n
        env = math.sin(math.pi * (t / 0.30)) ** 1.4
        s.append(hp * env * 0.42)
    write_wav(SFX_DIR / "comic_page_turn.wav", s, sr)

    # 6. comic_panel_hit.wav — subtle dramatic bass pulse
    s = []
    for i in range(int(sr * 0.36)):
        t = i / sr
        f = 92.0 - t * 55.0
        s.append(math.sin(2 * math.pi * f * t) * math.exp(-t * 9.0) * 0.85)
    write_wav(SFX_DIR / "comic_panel_hit.wav", s, sr)

    # 7. crusher_slam.wav — heavy stone thud
    s = []
    for i in range(int(sr * 0.55)):
        t = i / sr
        f = 78.0 - min(42.0, t * 90.0)
        boom = math.sin(2 * math.pi * f * t) * math.exp(-t * 7.5)
        grit = rng.uniform(-0.5, 0.5) * math.exp(-t * 14.0)
        s.append(boom * 0.85 + grit * 0.45)
    write_wav(SFX_DIR / "crusher_slam.wav", s, sr)
    print("WROTE 7 free SFX WAVs to", SFX_DIR)


def gen_props() -> None:
    PROPS_DIR.mkdir(parents=True, exist_ok=True)

    # 1. prop_coin.png (128x128 antique Egyptian gold coin)
    im = Image.new("RGBA", (128, 128), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.ellipse((12, 12, 116, 116), fill=(116, 78, 20, 255), outline=(48, 30, 8, 255), width=4)
    d.ellipse((20, 20, 108, 108), fill=(218, 174, 62, 255), outline=(252, 224, 122, 255), width=4)
    d.ellipse((30, 30, 98, 98), fill=(192, 144, 42, 255), outline=(124, 86, 22, 255), width=3)
    # Minimal carved scarab-sun diamond motif
    d.polygon([(64, 38), (82, 64), (64, 90), (46, 64)], fill=(252, 226, 130, 255), outline=(104, 70, 18, 255))
    d.ellipse((55, 55, 73, 73), fill=(218, 172, 56, 255), outline=(92, 60, 14, 255), width=2)
    im.save(PROPS_DIR / "prop_coin.png")

    # 2. prop_keeper_flame_statue.png (512x512 twin-bowl ancient sandstone statue)
    im = Image.new("RGBA", (512, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    stone_dark = (62, 54, 44, 255)
    stone_mid = (118, 104, 84, 255)
    stone_hi = (158, 142, 114, 255)
    bronze = (128, 92, 42, 255)
    bronze_hi = (196, 152, 74, 255)
    # Stepped stone plinth
    d.rectangle((146, 444, 366, 496), fill=stone_dark, outline=(36, 30, 24, 255), width=4)
    d.rectangle((164, 412, 348, 448), fill=stone_mid, outline=stone_dark, width=3)
    # Robed torso & legs
    d.polygon([(188, 414), (204, 186), (308, 186), (324, 414)], fill=stone_mid, outline=stone_dark)
    d.line((256, 210, 256, 412), fill=stone_dark, width=4)
    d.rectangle((204, 186, 308, 214), fill=stone_hi, outline=stone_dark, width=3)
    # Head & Egyptian nemes headdress
    d.polygon([(206, 188), (192, 118), (222, 76), (290, 76), (320, 118), (306, 188)], fill=(64, 72, 92, 255), outline=(28, 24, 20, 255))
    for sy in (98, 120, 142, 164):
        d.line((204, sy, 308, sy), fill=bronze_hi, width=4)
    d.ellipse((230, 96, 282, 162), fill=stone_hi, outline=stone_dark, width=3)
    # Outstretched forearms holding twin bronze bowls
    d.polygon([(204, 206), (112, 232), (118, 260), (208, 242)], fill=stone_mid, outline=stone_dark)
    d.polygon([(308, 206), (400, 232), (394, 260), (304, 242)], fill=stone_mid, outline=stone_dark)
    # Left bowl & right bowl (unlit charcoal interiors; flames spawned dynamically!)
    for cx in (96, 416):
        d.polygon([(cx - 48, 204), (cx + 48, 204), (cx + 32, 244), (cx - 32, 244)], fill=bronze, outline=(48, 32, 14, 255))
        d.ellipse((cx - 48, 194, cx + 48, 216), fill=(36, 28, 22, 255), outline=bronze_hi, width=4)
    # Chest ignition scarab disc (subtle target cue for shooting)
    d.ellipse((226, 240, 286, 300), fill=(72, 54, 34, 255), outline=bronze_hi, width=4)
    d.ellipse((240, 254, 272, 286), fill=(186, 138, 56, 255), outline=(255, 222, 130, 255), width=2)
    im.save(PROPS_DIR / "prop_keeper_flame_statue.png")

    # 3. prop_signal_relay.png (256x384 modern port/metro safety relay checkpoint)
    im = Image.new("RGBA", (256, 384), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.rectangle((72, 342, 184, 376), fill=(38, 42, 50, 255), outline=(18, 20, 24, 255), width=4)
    d.rectangle((106, 98, 150, 346), fill=(68, 76, 88, 255), outline=(24, 28, 34, 255), width=4)
    # Relay control box
    d.rectangle((78, 168, 178, 276), fill=(48, 56, 66, 255), outline=(18, 22, 28, 255), width=4)
    d.rectangle((92, 184, 164, 232), fill=(26, 34, 42, 255), outline=(146, 122, 66, 255), width=3)
    # Twin side signal hoods (resembling industrial twin beacon!)
    for bx in (70, 186):
        d.rectangle((bx - 22, 108, bx + 22, 150), fill=(52, 58, 68, 255), outline=(20, 24, 28, 255), width=3)
        d.ellipse((bx - 12, 117, bx + 12, 141), fill=(42, 46, 52, 255), outline=(176, 148, 86, 255), width=2)
    d.rectangle((72, 124, 184, 134), fill=(58, 66, 78, 255))
    # Hazard stripes at base
    for i in range(4):
        x0 = 80 + i * 24
        d.polygon([(x0, 342), (x0 + 14, 342), (x0 + 24, 372), (x0 + 10, 372)], fill=(198, 144, 42, 255))
    d.ellipse((114, 242, 142, 270), fill=(192, 146, 56, 255), outline=(255, 220, 122, 255), width=2)
    im.save(PROPS_DIR / "prop_signal_relay.png")

    # 4. prop_climb_chain.png (128x256 tileable heavy forged iron chain)
    im = Image.new("RGBA", (128, 256), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    for y in range(0, 256, 64):
        # Vertical link
        d.rounded_rectangle((46, y + 4, 82, y + 52), radius=14, outline=(72, 74, 80, 255), width=10)
        d.rounded_rectangle((50, y + 8, 78, y + 48), radius=10, outline=(146, 132, 110, 255), width=3)
        # Edge-on connecting link
        d.rounded_rectangle((56, y + 40, 72, y + 76), radius=6, fill=(92, 94, 100, 255), outline=(36, 38, 42, 255), width=3)
    im.save(PROPS_DIR / "prop_climb_chain.png")

    # 5. prop_lever.png (256x256 riveted iron lever base; arm drawn/rotated in code too)
    im = Image.new("RGBA", (256, 256), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.polygon([(46, 228), (210, 228), (186, 166), (70, 166)], fill=(66, 62, 58, 255), outline=(28, 26, 24, 255))
    d.ellipse((104, 168, 152, 216), fill=(122, 96, 52, 255), outline=(42, 30, 16, 255), width=4)
    im.save(PROPS_DIR / "prop_lever.png")

    # 6. prop_crusher_gate.png (384x512 carved heavy stone crusher block)
    im = Image.new("RGBA", (384, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.rectangle((18, 12, 366, 444), fill=(92, 82, 68, 255), outline=(38, 32, 26, 255), width=8)
    d.rectangle((42, 38, 342, 412), fill=(116, 102, 84, 255), outline=(60, 50, 40, 255), width=5)
    for tx in range(44, 340, 58):
        d.polygon([(tx, 444), (tx + 28, 504), (tx + 56, 444)], fill=(148, 108, 48, 255), outline=(44, 32, 16, 255))
    d.line((192, 40, 192, 412), fill=(52, 44, 36, 255), width=6)
    im.save(PROPS_DIR / "prop_crusher_gate.png")

    # 7. prop_mirror_plate.png (256x384 bronze-framed mirror/reflector)
    im = Image.new("RGBA", (256, 384), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.rectangle((92, 328, 164, 374), fill=(76, 68, 56, 255), outline=(34, 28, 22, 255), width=4)
    d.rectangle((116, 220, 140, 330), fill=(128, 96, 46, 255), outline=(42, 30, 14, 255), width=3)
    d.ellipse((54, 48, 202, 244), fill=(184, 146, 72, 255), outline=(58, 42, 18, 255), width=6)
    d.ellipse((70, 66, 186, 226), fill=(168, 212, 226, 255), outline=(232, 246, 252, 255), width=4)
    d.line((88, 180, 162, 86), fill=(255, 255, 255, 220), width=10)
    im.save(PROPS_DIR / "prop_mirror_plate.png")
    print("WROTE 7 procedural fallback props to", PROPS_DIR)


def _fit_cover(img: Image.Image, tw: int, th: int) -> Image.Image:
    iw, ih = img.size
    scale = max(tw / iw, th / ih)
    nw, nh = int(round(iw * scale)), int(round(ih * scale))
    r = img.resize((nw, nh), Image.Resampling.LANCZOS)
    ox = (nw - tw) // 2
    oy = (nh - th) // 2
    return r.crop((ox, oy, ox + tw, oy + th))


def _grade_noir(img: Image.Image, tint: tuple[int, int, int], strength: float = 0.25) -> Image.Image:
    base = ImageEnhance.Contrast(img.convert("RGB")).enhance(1.16)
    base = ImageEnhance.Color(base).enhance(0.84)
    ov = Image.new("RGB", base.size, tint)
    out = Image.blend(base, ov, strength)
    # Soft vignette
    vg = Image.new("L", base.size, 0)
    dr = ImageDraw.Draw(vg)
    dr.ellipse((-120, -100, base.width + 120, base.height + 100), fill=255)
    vg = vg.filter(ImageFilter.GaussianBlur(110))
    dark = Image.new("RGB", base.size, (8, 12, 18))
    return Image.composite(out, dark, vg)


def gen_l01_opening_comic() -> None:
    COMIC_DIR.mkdir(parents=True, exist_ok=True)
    DATA_DIR.mkdir(parents=True, exist_ok=True)
    VO_DIR.mkdir(parents=True, exist_ok=True)

    bg_path = ROOT / "assets" / "textures" / "backgrounds" / "bg_l1_pier_nine.png"
    bg = Image.open(bg_path).convert("RGB") if bg_path.exists() else Image.new("RGB", (1920, 1080), (20, 30, 42))
    tariq_p = ROOT / "raw_art" / "batch_3_refs" / "tariq_ref_right.png"
    jashu_p = ROOT / "raw_art" / "JASHU EXACT.png"
    crate_p = PROPS_DIR / "prop_crate_09.png"

    # Panel 1: Wide stormy Alexandria Pier Nine & departing barge (crop left-mid ship)
    p1 = _grade_noir(_fit_cover(bg.crop((80, 140, 1680, 1040)), 1280, 720), (14, 24, 38), 0.24)
    p1.save(COMIC_DIR / "opening_01.webp", "WEBP", quality=78)

    # Panel 2: Dr. Tariq's urgent briefing silhouette on rain-washed harbor
    p2 = _grade_noir(_fit_cover(bg.crop((240, 80, 1840, 980)), 1280, 720), (22, 18, 16), 0.42).filter(ImageFilter.GaussianBlur(3))
    if tariq_p.exists():
        t_im = Image.open(tariq_p).convert("RGBA")
        # Remove light/gray backdrop softly if opaque
        tw, th = t_im.size
        t_crop = t_im.crop((int(tw * 0.14), int(th * 0.05), int(tw * 0.86), int(th * 0.72)))
        t_crop.thumbnail((600, 660), Image.Resampling.LANCZOS)
        # Soft fade frame card (no harsh raw white box)
        mask = Image.new("L", t_crop.size, 255)
        md = ImageDraw.Draw(mask)
        md.rounded_rectangle((4, 4, t_crop.width - 5, t_crop.height - 5), radius=24, fill=255)
        frame = Image.new("RGBA", t_crop.size, (18, 22, 28, 255))
        t_rgb = ImageEnhance.Contrast(t_crop.convert("RGB")).enhance(1.12)
        t_rgba = t_rgb.convert("RGBA")
        px = t_rgba.load()
        for y in range(t_rgba.height):
            for x in range(t_rgba.width):
                r, g, b, _ = px[x, y]
                if r > 215 and g > 215 and b > 215:
                    px[x, y] = (0, 0, 0, 0)
        p2_rgba = p2.convert("RGBA")
        p2_rgba.alpha_composite(t_rgba, (70, 56))
        p2 = p2_rgba.convert("RGB")
    p2.save(COMIC_DIR / "opening_02.webp", "WEBP", quality=78)

    # Panel 3: Sealed Crate 09 hero close-up in dark steel shadows
    p3 = _grade_noir(_fit_cover(bg.crop((320, 260, 1920, 1080)), 1280, 720), (16, 18, 26), 0.56).filter(ImageFilter.GaussianBlur(4))
    if crate_p.exists():
        c_im = Image.open(crate_p).convert("RGBA")
        c_im.thumbnail((560, 560), Image.Resampling.LANCZOS)
        p3_rgba = p3.convert("RGBA")
        p3_rgba.alpha_composite(c_im, ((1280 - c_im.width) // 2, 115))
        p3 = p3_rgba.convert("RGB")
    p3.save(COMIC_DIR / "opening_03.webp", "WEBP", quality=78)

    # Panel 4: Jashu ready on Pier Nine facing the barge
    p4 = _grade_noir(_fit_cover(bg.crop((0, 120, 1520, 980)), 1280, 720), (12, 20, 32), 0.30)
    if jashu_p.exists():
        j_im = Image.open(jashu_p).convert("RGBA")
        jw, jh = j_im.size
        j_crop = j_im.crop((int(jw * 0.12), int(jh * 0.04), int(jw * 0.88), int(jh * 0.84)))
        j_crop.thumbnail((520, 680), Image.Resampling.LANCZOS)
        # Key neutral light gray background from JASHU EXACT
        j_rgba = j_crop.convert("RGBA")
        px = j_rgba.load()
        for y in range(j_rgba.height):
            for x in range(j_rgba.width):
                r, g, b, a = px[x, y]
                if max(r, g, b) - min(r, g, b) < 18 and 150 < r < 238:
                    px[x, y] = (0, 0, 0, 0)
        p4_rgba = p4.convert("RGBA")
        p4_rgba.alpha_composite(j_rgba, (700, 48))
        p4 = p4_rgba.convert("RGB")
    p4.save(COMIC_DIR / "opening_04.webp", "WEBP", quality=78)

    # Generate 4 short SAPI temp VO clips (total ~24 s -> inside 15-35 s Blueprint target).
    lines = [
        ("S1_L01_COMIC_01", "Narrator", "Alexandria Harbor. Rain hammers Pier Nine as Kareem's barge prepares to sail before dawn.", "Microsoft David Desktop", -1),
        ("S1_L01_COMIC_02", "Dr. Tariq", "Jashu. There are people who may try to take it. Get aboard that barge and recover Crate 09 tonight.", "Microsoft George Desktop", 0),
        ("S1_L01_COMIC_03", "Dr. Tariq", "Do not open it. Keep the iron seal intact and bring it to my Cairo truck.", "Microsoft George Desktop", 0),
        ("S1_L01_COMIC_04", "Jashu", "Sealed box, fast extraction, full pay. The barge leaves soon. I'm going in.", "Microsoft Mark Desktop", 0),
    ]
    tmp_wav = ROOT / "raw_art" / "_tmp_sapi.wav"
    for clip_id, _spk, text, _voice, rate in lines:
        safe = text.replace("'", "''")
        ps = (
            "Add-Type -AssemblyName System.Speech; "
            "$s = New-Object System.Speech.Synthesis.SpeechSynthesizer; "
            f"$s.Rate = {rate}; "
            f"$s.SetOutputToWaveFile('{tmp_wav}'); "
            f"$s.Speak('{safe}'); "
            "$s.Dispose();"
        )
        subprocess.run(["powershell", "-NoProfile", "-Command", ps], check=True)
        out_ogg = VO_DIR / f"{clip_id}.ogg"
        subprocess.run(
            ["ffmpeg", "-y", "-i", str(tmp_wav), "-ac", "1", "-ar", "22050", "-c:a", "libvorbis", "-q:a", "3", str(out_ogg)],
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
            check=True,
        )
    if tmp_wav.exists():
        tmp_wav.unlink()

    comic_json = {
        "level": 1,
        "sequence_type": "opening",
        "title": "RAIN ON PIER NINE",
        "music": "res://assets/audio/music/l1_harbor_explore.ogg",
        "art_status": "temp_composite_zero_credits",
        "scenes": [
            {
                "scene": 1,
                "speaker": "NARRATOR",
                "title": "ALEXANDRIA HARBOR",
                "time_tag": "NIGHT  •  PIER NINE",
                "image": "res://assets/comics/season_1/level_01/opening_01.webp",
                "vo_path": "res://assets/audio/voice/s1/l01/S1_L01_COMIC_01.ogg",
                "subtitle": "Alexandria Harbor. Rain hammers Pier Nine as Kareem's barge prepares to sail before dawn.",
                "sfx": "comic_panel_hit",
                "duration_sec": 6.0,
            },
            {
                "scene": 2,
                "speaker": "DR. TARIQ",
                "title": "THE CONTRACT",
                "time_tag": "RADIO CALL",
                "image": "res://assets/comics/season_1/level_01/opening_02.webp",
                "vo_path": "res://assets/audio/voice/s1/l01/S1_L01_COMIC_02.ogg",
                "subtitle": "Jashu. There are people who may try to take it. Get aboard that barge and recover Crate 09 tonight.",
                "sfx": "comic_page_turn",
                "duration_sec": 6.0,
            },
            {
                "scene": 3,
                "speaker": "DR. TARIQ",
                "title": "CRATE 09",
                "time_tag": "SEALED ORDER",
                "image": "res://assets/comics/season_1/level_01/opening_03.webp",
                "vo_path": "res://assets/audio/voice/s1/l01/S1_L01_COMIC_03.ogg",
                "subtitle": "Do not open it. Keep the iron seal intact and bring it to my Cairo truck.",
                "sfx": "comic_panel_hit",
                "duration_sec": 5.5,
            },
            {
                "scene": 4,
                "speaker": "JASHU",
                "title": "GOING IN",
                "time_tag": "MISSION START",
                "image": "res://assets/comics/season_1/level_01/opening_04.webp",
                "vo_path": "res://assets/audio/voice/s1/l01/S1_L01_COMIC_04.ogg",
                "subtitle": "Sealed box, fast extraction, full pay. The barge leaves soon. I'm going in.",
                "sfx": "comic_page_turn",
                "duration_sec": 5.5,
            },
        ],
    }
    (DATA_DIR / "s1_l01_opening.json").write_text(json.dumps(comic_json, indent=2), encoding="utf-8")
    print("WROTE 4 L01 temp comic panels, 4 temp VO OGGs, and s1_l01_opening.json")


if __name__ == "__main__":
    gen_sfx()
    gen_props()
    gen_l01_opening_comic()
