"""Regenerate the complete Season 1 voice pack (162 manifest entries) using
Microsoft Azure Neural studio voices via edge-tts (100% free, unlimited,
consistent locked voice per character, story-aware emotional prosody).

Outputs clean 48 kHz mono OGG Vorbis q5 directly to each entry's vo_path,
updates exact duration_sec, voice_profile, emotion_style, and status in
data/season_1_reboot/dialogue/voice_manifest.json.
"""

from __future__ import annotations

import asyncio
import json
import pathlib
import re
import shutil
import subprocess
import sys
from typing import Dict, Tuple

import edge_tts

ROOT = pathlib.Path(__file__).resolve().parent.parent
MANIFEST_PATH = ROOT / "data" / "season_1_reboot" / "dialogue" / "voice_manifest.json"
CACHE_DIR = ROOT / "raw_art" / "_vo_neural_cache"

# Permanent 1-to-1 locked studio neural voice cast.
# Every line spoken by the same character uses the exact same voice actor.
VOICE_CAST: Dict[str, Tuple[str, int, int, str]] = {
    # normalized speaker -> (edge_voice, base_rate_pct, base_pitch_hz, post_fx_preset)
    "jashu": ("en-US-BrianMultilingualNeural", 2, -2, "clean"),
    "narrator": ("en-US-ChristopherNeural", -6, -5, "narrator"),
    "nour": ("en-US-AvaMultilingualNeural", 0, 0, "clean"),
    "nour (radio)": ("en-US-AvaMultilingualNeural", 2, 0, "radio"),
    "kareem": ("en-US-AndrewMultilingualNeural", -2, -2, "clean"),
    "dr. tariq": ("en-US-RogerNeural", -6, -3, "clean"),
    "old khaled": ("en-US-EricNeural", -14, -10, "clean"),
    "captain rashid": ("en-US-GuyNeural", 4, -4, "command"),
    "oath stone": ("en-US-SteffanNeural", -18, -16, "oath"),
    "whisper": ("en-US-AriaNeural", -16, -2, "whisper"),
    "quarry worker": ("en-ZA-LukeNeural", -4, -3, "clean"),
    "quarry worker 1": ("en-ZA-LukeNeural", -4, -3, "clean"),
    "intruder": ("en-IE-ConnorNeural", 8, 2, "clean"),
}

POST_FX: Dict[str, str] = {
    "clean": "highpass=f=70,alimiter=limit=0.84:level=disabled",
    "narrator": "highpass=f=55,equalizer=f=125:width_type=o:width=1.2:g=2.4,alimiter=limit=0.84:level=disabled",
    "command": "highpass=f=75,equalizer=f=220:width_type=o:width=1.0:g=1.6,alimiter=limit=0.85:level=disabled",
    # Clean radio bandpass EQ with ZERO static hiss or noise.
    "radio": "highpass=f=320,lowpass=f=3300,alimiter=limit=0.82:level=disabled",
    # Clean subterranean resonance for Oath Stone.
    "oath": "highpass=f=60,aecho=0.8:0.62:95|190:0.26|0.12,alimiter=limit=0.80:level=disabled",
    # Clean soft airy echo for Whisper.
    "whisper": "highpass=f=100,aecho=0.8:0.55:75:0.20,alimiter=limit=0.76:level=disabled",
}


def normalize_speaker(spk: str) -> str:
    return re.sub(r"\s+", " ", spk.strip().lower())


def derive_prosody(speaker_norm: str, level: int, line: str) -> Tuple[int, int, str]:
    """Return (rate_delta_pct, pitch_delta_hz, emotion_label) from story context."""
    low = line.lower()

    if speaker_norm == "narrator":
        if any(w in low for w in ("knock", "never", "shadow", "dark", "blood", "murder", "sealed", "erased", "disappear", "mountain closes", "trap", "curse")):
            return (-4, -3, "ominous_tense")
        if any(w in low for w in ("?", "who ", "why ", "what ")):
            return (-5, -1, "suspense_question")
        if level >= 14:
            return (-6, -3, "grave_finale")
        return (0, 0, "cinematic_calm")

    if speaker_norm == "oath stone":
        return (-2, -2, "ancient_echo")

    if speaker_norm == "whisper":
        return (-4, -2, "eerie_whisper")

    if speaker_norm == "captain rashid":
        if any(w in low for w in ("paid", "warn", "tariq", "gunship")):
            return (-2, -1, "bitter_warning")
        return (6, 2, "commanding_bark")

    if speaker_norm == "dr. tariq":
        if any(w in low for w in ("do not open", "never", "keep the iron seal")):
            return (-4, -2, "stern_warning")
        if any(w in low for w in ("people who may try", "before dawn", "hurry")):
            return (6, 2, "urgent_composed")
        return (0, 0, "smooth_menacing")

    if speaker_norm == "old khaled":
        if any(w in low for w in ("afraid", "iron", "blood", "warn")):
            return (-4, -2, "haunted_warning")
        return (0, 0, "weary_warm")

    if speaker_norm == "kareem":
        if any(w in low for w in ("sorry", "save", "false", "memory", "lied", "trust", "stop")):
            return (-6, -3, "conflicted_remorse")
        if any(w in low for w in ("run", "move", "watch out", "gun")):
            return (8, 3, "urgent_sharp")
        return (0, 0, "guarded_cynical")

    if speaker_norm in ("quarry worker", "quarry worker 1"):
        return (4, 1, "exhausted_urgent")

    if speaker_norm == "intruder":
        return (6, 2, "hostile_aggressive")

    if speaker_norm == "nour (radio)":
        if any(w in low for w in ("dropped", "what happened", "hurt", "careful", "run", "leave")):
            return (6, 2, "radio_urgent")
        return (2, 1, "radio_alert")

    if speaker_norm == "nour":
        if any(w in low for w in ("did you hear", "knock", "terrified", "backwards", "erased")):
            return (-6, -2, "stunned_uneasy")
        if any(w in low for w in ("!", "move", "now", "wait", "careful")):
            return (6, 2, "urgent_determined")
        if "?" in line:
            return (0, 2, "analytical_curious")
        return (0, 0, "composed_focused")

    # Jashu emotional beats
    if any(w in low for w in ("did you hear", "knock", "something came back", "not sure", "empty face", "cold air")):
        return (-6, -3, "uneasy_stunned")
    if any(w in low for w in ("!", "run", "locked", "hit ", "move", "take it", "got the", "shard", "keycards")):
        return (8, 3, "urgent_adrenaline")
    if any(w in low for w in ("lying", "betray", "lied", "tariq", "afraid")):
        return (-2, -2, "grim_resolute")
    if "?" in line:
        return (2, 2, "suspicious_alert")
    return (0, 0, "determined_alert")


def clean_speech_text(line: str) -> str:
    txt = line.strip()
    txt = txt.replace("\u2019", "'").replace("\u2018", "'").replace("\u201c", '"').replace("\u201d", '"')
    txt = txt.replace(" — ", ", ")
    txt = re.sub(r"\[[^\]]*\]", "", txt)
    txt = re.sub(r"\s+", " ", txt).strip()
    return txt


def fmt_rate(pct: int) -> str:
    return f"{pct:+d}%"


def fmt_pitch(hz: int) -> str:
    return f"{hz:+d}Hz"


def get_duration(path: pathlib.Path) -> float:
    r = subprocess.run(
        ["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "default=noprint_wrappers=1:nokey=1", str(path)],
        capture_output=True,
        text=True,
    )
    try:
        return round(float(r.stdout.strip()), 2)
    except Exception:
        return 0.0


async def synth_one(sem: asyncio.Semaphore, entry: dict) -> Tuple[str, float, str, str, bool, str]:
    eid = str(entry["id"])
    spk_norm = normalize_speaker(str(entry.get("speaker", "Narrator")))
    voice, base_r, base_p, fx_key = VOICE_CAST.get(spk_norm, ("en-US-ChristopherNeural", -4, -3, "clean"))
    level = int(entry.get("level", 1) or 1)
    subtitle = str(entry.get("subtitle", "")).strip()
    dr, dp, emotion = derive_prosody(spk_norm, level, subtitle)
    rate_str = fmt_rate(max(-35, min(35, base_r + dr)))
    pitch_str = fmt_pitch(max(-25, min(25, base_p + dp)))
    text = clean_speech_text(subtitle)

    out_ogg = ROOT / str(entry["vo_path"]).removeprefix("res://")
    out_ogg.parent.mkdir(parents=True, exist_ok=True)
    mp3_cache = CACHE_DIR / f"{eid}_{voice}.mp3"

    async with sem:
        if not mp3_cache.exists() or mp3_cache.stat().st_size < 1024:
            last_err = ""
            for attempt in range(5):
                try:
                    comm = edge_tts.Communicate(text, voice, rate=rate_str, pitch=pitch_str)
                    await comm.save(str(mp3_cache))
                    if mp3_cache.exists() and mp3_cache.stat().st_size >= 1024:
                        break
                except Exception as exc:
                    last_err = str(exc)[:200]
                    if mp3_cache.exists():
                        try:
                            mp3_cache.unlink()
                        except OSError:
                            pass
                    await asyncio.sleep(1.5 * (attempt + 1))
            else:
                return (eid, 0.0, voice, emotion, False, last_err)

    tmp_ogg = out_ogg.with_suffix(".tmp.ogg")
    ff = subprocess.run(
        [
            "ffmpeg",
            "-y",
            "-v",
            "error",
            "-i",
            str(mp3_cache),
            "-af",
            POST_FX[fx_key],
            "-ac",
            "1",
            "-ar",
            "48000",
            "-c:a",
            "libvorbis",
            "-q:a",
            "5",
            str(tmp_ogg),
        ],
        capture_output=True,
        text=True,
    )
    if ff.returncode != 0 or not tmp_ogg.exists() or tmp_ogg.stat().st_size < 512:
        if tmp_ogg.exists():
            tmp_ogg.unlink()
        return (eid, 0.0, voice, emotion, False, f"ffmpeg failed: {ff.stderr[:180]}")

    tmp_ogg.replace(out_ogg)
    dur = get_duration(out_ogg)
    return (eid, dur, voice, emotion, True, "")


async def run_all() -> None:
    # Remove partial Gemini free-tier cache so 100% of Season 1 stays consistent.
    old_gem = ROOT / "raw_art" / "_vo_gemini_cache"
    if old_gem.exists():
        shutil.rmtree(old_gem, ignore_errors=True)
    CACHE_DIR.mkdir(parents=True, exist_ok=True)

    manifest = json.loads(MANIFEST_PATH.read_text(encoding="utf-8"))
    entries = manifest.get("entries", [])
    total = len(entries)
    print(f"Generating ALL {total} Season 1 VO lines via locked Azure Neural voices (edge-tts)...", flush=True)

    sem = asyncio.Semaphore(5)
    by_id = {e["id"]: e for e in entries}
    ok_n = 0
    failed = []
    tasks = [asyncio.create_task(synth_one(sem, e)) for e in entries]
    done_n = 0
    for coro in asyncio.as_completed(tasks):
        done_n += 1
        eid, dur, voice, emotion, ok, err = await coro
        if ok:
            ok_n += 1
            rec = by_id[eid]
            rec["duration_sec"] = dur
            rec["voice_profile"] = voice
            rec["emotion_style"] = emotion
            rec["status"] = "NEURAL_STUDIO_LOCKED_VO"
            if done_n <= 6 or done_n % 15 == 0 or done_n == total:
                print(f"[{done_n}/{total}] OK {eid} | {voice} | {dur:.2f}s | {emotion}", flush=True)
        else:
            failed.append((eid, err))
            print(f"[{done_n}/{total}] FAIL {eid}: {err}", flush=True)

    manifest["tts_model"] = "edge-tts (Azure Neural Studio Voices)"
    manifest["voice_cast"] = {k: v[0] for k, v in VOICE_CAST.items()}
    tmp_m = MANIFEST_PATH.with_suffix(".tmp.json")
    tmp_m.write_text(json.dumps(manifest, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    tmp_m.replace(MANIFEST_PATH)

    print(f"\nSUMMARY: ok={ok_n}/{total}, failed={len(failed)}", flush=True)
    if failed:
        sys.exit(1)


if __name__ == "__main__":
    asyncio.run(run_all())
