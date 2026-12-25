"""Complete Season 1 Audio Repair (T-029 / B-005 + Full-Length Score Mapping).

- Scans ALL reboot comic JSONs (L01-L16 opening/ending), ALL level JSON story beats,
  mind room reveals, collapsing escape lines, Oath Stone 5 betrayal beats, AND inline
  GDScript show_line() calls.
- Generates CLEAN, NATURAL, undistorted local Windows SAPI TEMP_VO OGGs (ZERO chipmunk
  asetrate warping!), normalized to -16 LUFS, 22050 Hz mono OGG Vorbis q5.
- Writes ONE authoritative data/season_1_reboot/dialogue/voice_manifest.json.
- Replaces the 11 tiny 15.8s procedural synth loops with the FULL 2-4 minute studio
  orchestral tracks already inside assets/audio/music/ (documented in score_manifest.json).
- Strictly preserves canon wording and NEVER touches data/levels/s1_l02.json (D08).
"""

from __future__ import annotations

import hashlib
import json
import re
import subprocess
import tempfile
from pathlib import Path
from typing import Dict, List

ROOT = Path(r"d:\JAHU THE TRESURE HUNTING GAME PROJECT WITH ANTIGRAVITY")
COMICS_DIR = ROOT / "data" / "season_1_reboot" / "comics"
LEVELS_DIR = ROOT / "data" / "season_1_reboot" / "levels"
VO_DIR = ROOT / "assets" / "audio" / "voice" / "s1" / "unified"
MANIFEST_OUT = ROOT / "data" / "season_1_reboot" / "dialogue" / "voice_manifest.json"
SCORE_MANIFEST_OUT = ROOT / "data" / "season_1_reboot" / "score_manifest.json"

# Clean natural Windows SAPI profiles (NO asetrate distortion!).
def pick_voice(speaker: str) -> tuple[str, int]:
    s = speaker.lower().strip()
    if "nour" in s:
        return ("Microsoft Zira Desktop", 0)
    if "khaled" in s:
        return ("Microsoft David Desktop", -2)
    if "rashid" in s:
        return ("Microsoft David Desktop", -1)
    if "tariq" in s:
        return ("Microsoft David Desktop", -1)
    if "narrator" in s or "oath" in s:
        return ("Microsoft David Desktop", -1)
    if "worker" in s:
        return ("Microsoft David Desktop", 1)
    return ("Microsoft David Desktop", 0)


def norm_key(speaker: str, text: str) -> str:
    sp = re.sub(r"\s+", " ", speaker.strip().lower())
    tx = re.sub(r"\s+", " ", text.strip().lower())
    return f"{sp}|{tx}"


# Full-length real orchestral tracks (114s - 237s each, zero 15.8s harsh synth loops!).
FULL_SCORE_MAP: Dict[int, tuple[str, str]] = {
    3: ("res://assets/audio/music/l1_harbor_explore.ogg", "res://assets/audio/music/l3_viaduct_chase.ogg"),
    4: ("res://assets/audio/music/l4_auction_explore.ogg", "res://assets/audio/music/l2_museum_combat.ogg"),
    5: ("res://assets/audio/music/l5_pyramid_explore.ogg", "res://assets/audio/music/l2_museum_combat.ogg"),
    6: ("res://assets/audio/music/l6_crypt_explore.ogg", "res://assets/audio/music/boss_sand_warden.ogg"),
    7: ("res://assets/audio/music/l7_bent_interior.ogg", "res://assets/audio/music/l6_crypt_explore.ogg"),
    8: ("res://assets/audio/music/l9_red_kiln.ogg", "res://assets/audio/music/l2_museum_combat.ogg"),
    9: ("res://assets/audio/music/l10_aswan_quarry.ogg", "res://assets/audio/music/l3_viaduct_chase.ogg"),
    10: ("res://assets/audio/music/l10_aswan_quarry.ogg", "res://assets/audio/music/boss_sand_warden.ogg"),
    11: ("res://assets/audio/music/l12_nile_barge.ogg", "res://assets/audio/music/l4_auction_combat.ogg"),
    12: ("res://assets/audio/music/l6_crypt_explore.ogg", "res://assets/audio/music/boss_duel_finale.ogg"),
    13: ("res://assets/audio/music/l15_sinai_cliff.ogg", "res://assets/audio/music/l7_bent_interior.ogg"),
    14: ("res://assets/audio/music/l17_turquoise_tombs.ogg", "res://assets/audio/music/l2_museum_combat.ogg"),
    15: ("res://assets/audio/music/l17_turquoise_tombs.ogg", "res://assets/audio/music/boss_sand_warden.ogg"),
    16: ("res://assets/audio/music/theme_mind_room.ogg", "res://assets/audio/music/boss_duel_finale.ogg"),
}

# Exact inline spoken lines in s1r_l01, s1r_l02, and s1r_level_base.gd.
INLINE_SCRIPT_LINES = [
    ("inline_l01_carry", 1, "Jashu", "I can't fight with this in my hands. I need to put it down."),
    ("inline_l01_extract_clear", 1, "Dr. Tariq", "Stern deck is clear! Grab Crate 09 and get to the van!"),
    ("inline_l01_extract_strapped", 1, "Dr. Tariq", "Crate 09 is strapped! Sprint to the van before the dock locks!"),
    ("inline_l02_statue", 2, "Jashu", "That's not weather damage. Someone did this deliberately."),
    ("inline_l02_lift", 2, "Jashu", "Someone shut this down in a hurry."),
    ("inline_l12_workers_free", 12, "Quarry Worker", "Gate's open! We'll help hold Rashid once you disarm him!"),
    ("inline_l12_rashid_warn", 12, "Captain Rashid", "I surrender! Dr. Tariq paid for the gunship and signed the order."),
    ("inline_l15_kareem_ally", 15, "Kareem", "Stay sharp! I'll fight beside you through this shrine."),
    ("inline_l16_kareem_standdown", 16, "Kareem", "Enough. You're ready. Touch the Oath Stone — hear what Tariq buried."),
    ("inline_l16_oath_knocks", 16, "Narrator", "Three slow knocks echoed straight out of the Oath Stone. The exact rhythm from Pier Nine."),
    ("inline_l02_lift_01", 2, "Nour (Radio)", "Can you get it running?"),
    ("inline_l02_lift_02", 2, "Jashu", "I'm working on it. Power's back — lift is moving."),
    ("inline_l02_sprint_01", 2, "Jashu", "That's not going to hold!"),
    ("inline_l02_sprint_02", 2, "Nour (Radio)", "Your movement sensors are spiking. What are you standing on?"),
    ("inline_l02_sprint_03", 2, "Jashu", "Something that used to be a floor!"),
    ("inline_l02_int_01", 2, "Intruder", "Stop! You're not supposed to be down here!"),
    ("inline_l02_int_02", 2, "Jashu", "Funny. I was about to say the same thing."),
    ("inline_l02_post_01", 2, "Jashu", "They weren't looking for museum records."),
    ("inline_l02_post_02", 2, "Nour", "Then what were they looking for?"),
    ("inline_l02_post_03", 2, "Jashu", "I don't know. But they knew someone was coming."),
    ("inline_l02_name_01", 2, "Jashu", "They didn't just remove a face. They removed the name."),
    ("inline_l02_name_02", 2, "Nour (Radio)", "Can you read anything?"),
    ("inline_l02_name_03", 2, "Jashu", "Not yet. But somebody wanted this person forgotten."),
    ("inline_l02_puz_01", 2, "Jashu", "Crown… chisel… then nothing."),
    ("inline_l02_puz_02", 2, "Nour", "An empty face?"),
    ("inline_l02_puz_03", 2, "Jashu", "Maybe that was the point."),
    ("inline_l02_scan_01", 2, "Nour", "I've finished the exterior scan. Readings match no known material."),
    ("inline_l02_scan_02", 2, "Jashu", "Can you identify what's inside?"),
    ("inline_l02_scan_03", 2, "Nour", "No. And I'm not opening it. Did you hear that?"),
    ("inline_l02_scan_04", 2, "Jashu", "Yes. Finish the scan. Then we secure it."),
    ("inline_l02_sr_01", 2, "Nour (Radio)", "Jashu? Your signal dropped. What happened?"),
    ("inline_l02_sr_02", 2, "Jashu", "I touched the carving. Something came back."),
    ("inline_l02_sr_03", 2, "Nour (Radio)", "What did you see?"),
    ("inline_l02_sr_04", 2, "Jashu", "I'm not sure. That's the problem."),
]


# A panel may contain narration plus several quoted character turns.
# These are converted into ordered per-speaker VO clips instead of one voice
# reading the entire composite subtitle.
SPEAKER_TAG_RE = re.compile(
    r'(?P<speaker>Stone Whisper|Whisper|Nour \(Radio\)|Nour|Jashu|Dr\. Tariq|'
    r'Old Khaled|Khaled|Captain Rashid|Rashid|Kareem|Narrator|'
    r'Quarry Worker(?: \d+)?|Intruder)\s*:\s*"(?P<line>[^"]+)"',
    re.IGNORECASE,
)


def split_composite_subtitle(subtitle: str) -> List[tuple[str, str]]:
    """Return ordered narration/dialogue turns when a caption embeds speaker quotes."""
    matches = list(SPEAKER_TAG_RE.finditer(subtitle))
    if not matches:
        return []
    turns: List[tuple[str, str]] = []
    cursor = 0
    for match in matches:
        narration = subtitle[cursor:match.start()].strip()
        if narration:
            turns.append(("NARRATOR", narration))
        speaker = str(match.group("speaker")).strip()
        line = str(match.group("line")).strip()
        if speaker and line:
            turns.append((speaker, line))
        cursor = match.end()
    trailing_narration = subtitle[cursor:].strip()
    if trailing_narration:
        turns.append(("NARRATOR", trailing_narration))
    return turns if len(turns) > 1 else []


def batch_synth_sapi(jobs: List[tuple[str, str, str, Path]]) -> None:
    """Synthesize all wav files in one fast PowerShell SpeechSynthesizer session."""
    with tempfile.NamedTemporaryFile("w", suffix=".json", delete=False, encoding="utf-8") as jf:
        payload = [{"voice": v, "rate": r, "text": t.replace("—", ", ").replace("…", ", "), "wav": str(w)} for (v, r, t, w) in jobs]
        json.dump(payload, jf, ensure_ascii=False)
        jpath = Path(jf.name)
    ps = f"""
Add-Type -AssemblyName System.Speech
$jobs = Get-Content -Raw -Encoding UTF8 '{jpath}' | ConvertFrom-Json
$s = New-Object System.Speech.Synthesis.SpeechSynthesizer
foreach ($j in $jobs) {{
    $s.SelectVoice($j.voice)
    $s.Rate = [int]$j.rate
    $s.SetOutputToWaveFile($j.wav)
    $s.Speak([string]$j.text)
}}
$s.Dispose()
"""
    try:
        subprocess.run(["powershell", "-NoProfile", "-Command", ps], check=True)
    finally:
        jpath.unlink(missing_ok=True)


def wav_to_clean_ogg(wav_p: Path, ogg_p: Path) -> float:
    ogg_p.parent.mkdir(parents=True, exist_ok=True)
    # Clean broadcast warmth without pitch-shifting artifacts.
    af = "highpass=f=85,lowpass=f=7500,silenceremove=start_periods=1:start_threshold=-45dB,loudnorm=I=-16:TP=-1.5:LRA=7"
    subprocess.run(
        ["ffmpeg", "-y", "-loglevel", "error", "-i", str(wav_p), "-af", af, "-ac", "1", "-ar", "22050", "-c:a", "libvorbis", "-q:a", "5", str(ogg_p)],
        check=True,
    )
    out = subprocess.check_output(
        ["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "default=noprint_wrappers=1:nokey=1", str(ogg_p)],
        text=True,
    ).strip()
    return round(float(out), 2)


def main() -> None:
    VO_DIR.mkdir(parents=True, exist_ok=True)
    entries_by_key: Dict[str, dict] = {}
    pending_jobs: List[tuple[str, dict, str, int, Path, Path]] = []

    def register(stable_id: str, lvl: int, speaker: str, text: str, existing_vo: str = "") -> str:
        t_clean = text.strip()
        if not t_clean:
            return ""
        nk = norm_key(speaker, t_clean)
        if nk in entries_by_key:
            return entries_by_key[nk]["vo_path"]
        # Preserve existing L01 human/good clips if file already exists and is non-empty!
        if existing_vo.startswith("res://"):
            disk = ROOT / existing_vo.removeprefix("res://")
            if disk.exists() and disk.stat().st_size > 1000 and "/unified/" not in existing_vo and "/l0" not in existing_vo:
                dur = 0.0
                try:
                    dur = round(float(subprocess.check_output(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "default=noprint_wrappers=1:nokey=1", str(disk)], text=True).strip()), 2)
                except Exception:
                    dur = 2.0
                rec = {
                    "id": stable_id, "level": lvl, "speaker": speaker, "subtitle": t_clean,
                    "vo_path": existing_vo, "duration_sec": dur, "voice_profile": speaker.lower().strip(), "status": "EXISTING_TEMP_VO",
                }
                entries_by_key[nk] = rec
                return existing_vo
        # Also preserve existing L01 opening/ending clips specifically (already synced & audited!).
        if lvl == 1 and existing_vo.startswith("res://assets/audio/voice/s1/l01/"):
            disk = ROOT / existing_vo.removeprefix("res://")
            if disk.exists():
                dur = round(float(subprocess.check_output(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "default=noprint_wrappers=1:nokey=1", str(disk)], text=True).strip()), 2)
                rec = {
                    "id": stable_id, "level": lvl, "speaker": speaker, "subtitle": t_clean,
                    "vo_path": existing_vo, "duration_sec": dur, "voice_profile": speaker.lower().strip(), "status": "EXISTING_TEMP_VO",
                }
                entries_by_key[nk] = rec
                return existing_vo

        h8 = hashlib.md5(nk.encode("utf-8")).hexdigest()[:8]
        fname = f"{stable_id}_{h8}.ogg"
        ogg_p = VO_DIR / fname
        res_p = f"res://assets/audio/voice/s1/unified/{fname}"
        voice, rate = pick_voice(speaker)
        if ogg_p.exists() and ogg_p.stat().st_size > 1000:
            dur = round(float(subprocess.check_output(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "default=noprint_wrappers=1:nokey=1", str(ogg_p)], text=True).strip()), 2)
            rec = {
                "id": stable_id, "level": lvl, "speaker": speaker, "subtitle": t_clean,
                "vo_path": res_p, "duration_sec": dur, "voice_profile": f"{voice}|rate={rate}", "status": "TEMP_VO",
            }
            entries_by_key[nk] = rec
            return res_p
        rec = {
            "id": stable_id, "level": lvl, "speaker": speaker, "subtitle": t_clean,
            "vo_path": res_p, "duration_sec": 0.0, "voice_profile": f"{voice}|rate={rate}", "status": "TEMP_VO",
        }
        entries_by_key[nk] = rec
        pending_jobs.append((stable_id, rec, voice, rate, Path(tempfile.gettempdir()) / f"jvo_{stable_id}_{h8}.wav", ogg_p))
        return res_p

    # 1. All comic JSONs (L01-L16 opening & ending + prologue).
    comic_updates: List[tuple[Path, dict]] = []
    for cp in sorted(COMICS_DIR.glob("*.json")):
        d = json.load(cp.open(encoding="utf-8"))
        m = re.search(r"l(\d{2})", cp.stem)
        lvl = int(m.group(1)) if m else 0
        kind = "end" if "ending" in cp.stem else ("open" if "opening" in cp.stem else "seq")
        for idx, sc in enumerate(d.get("scenes", []), start=1):
            spk = str(sc.get("speaker", "Narrator"))
            sub = str(sc.get("subtitle", "")).strip()
            if not sub:
                continue
            sid = f"comic_l{lvl:02d}_{kind}_{idx:02d}"
            composite_turns = split_composite_subtitle(sub)
            if composite_turns:
                vo_lines: List[dict] = []
                for turn_index, (turn_speaker, turn_line) in enumerate(composite_turns, start=1):
                    turn_id = f"{sid}_turn_{turn_index:02d}"
                    turn_path = register(turn_id, lvl, turn_speaker, turn_line)
                    turn_record = entries_by_key[norm_key(turn_speaker, turn_line)]
                    vo_lines.append({
                        "id": turn_id,
                        "speaker": turn_speaker,
                        "line": turn_line,
                        "vo_path": turn_path,
                        "duration_sec": float(turn_record.get("duration_sec", 0.0)),
                    })
                sc["vo_lines"] = vo_lines
                sc["vo_path"] = ""
            else:
                sc.pop("vo_lines", None)
                sc["vo_path"] = register(sid, lvl, spk, sub, str(sc.get("vo_path", "")))
        comic_updates.append((cp, d))

    # 2. All reboot level JSONs (story_beats + mind_rooms + collapsing_escape + oath_stone + boss_defeated_message)
    #    AND upgrade music_explore / music_combat to FULL-LENGTH orchestral tracks!
    level_updates: List[tuple[Path, dict]] = []
    for lp in sorted(LEVELS_DIR.glob("s1r_l*.json")):
        d = json.load(lp.open(encoding="utf-8"))
        ln = int(d["meta"]["level_num"])
        if ln in FULL_SCORE_MAP:
            d["meta"]["music_explore"], d["meta"]["music_combat"] = FULL_SCORE_MAP[ln]
        for bi, sb in enumerate(d.get("story_beats", []), start=1):
            bid = str(sb.get("id", f"l{ln:02d}_b{bi:02d}"))
            sb["vo_path"] = register(bid, ln, str(sb.get("speaker", "Narrator")), str(sb.get("line", "")))
        for mi, mr in enumerate(d.get("mind_rooms", []), start=1):
            if mr.get("reveal_line"):
                mr["reveal_vo_path"] = register(f"l{ln:02d}_mr_{mi:02d}", ln, str(mr.get("reveal_speaker", "Jashu")), str(mr["reveal_line"]))
        esc = d.get("collapsing_escape")
        if isinstance(esc, dict) and esc.get("line"):
            esc["vo_path"] = register(f"l{ln:02d}_esc", ln, str(esc.get("speaker", "Jashu")), str(esc["line"]))
        os_cfg = d.get("oath_stone")
        if isinstance(os_cfg, dict):
            for bi, b in enumerate(os_cfg.get("betrayal_beats", []), start=1):
                if b.get("line"):
                    b["vo_path"] = register(f"l{ln:02d}_oath_{bi:02d}", ln, str(b.get("speaker", "Narrator")), str(b["line"]))
        if d["meta"].get("require_boss_for_exit") and d["meta"].get("boss_defeated_message"):
            d["meta"]["boss_defeated_vo_path"] = register(f"l{ln:02d}_boss_done", ln, "Narrator", str(d["meta"]["boss_defeated_message"]))
        level_updates.append((lp, d))

    # 3. Inline GDScript lines.
    for (sid, lvl, spk, txt) in INLINE_SCRIPT_LINES:
        register(sid, lvl, spk, txt)

    # Generate all pending WAVs in ONE fast SpeechSynthesizer call!
    print(f"Synthesizing {len(pending_jobs)} clean natural TEMP_VO clips...")
    if pending_jobs:
        batch_synth_sapi([(v, r, rec["subtitle"], wav_p) for (_, rec, v, r, wav_p, _) in pending_jobs])
        for (sid, rec, _v, _r, wav_p, ogg_p) in pending_jobs:
            try:
                rec["duration_sec"] = wav_to_clean_ogg(wav_p, ogg_p)
            finally:
                wav_p.unlink(missing_ok=True)

    # Write back updated comic & level JSONs (sync duration_sec on comics where VO is longer!).
    for cp, d in comic_updates:
        for sc in d.get("scenes", []):
            vo_lines = sc.get("vo_lines", [])
            if vo_lines:
                total_turn_duration = 0.0
                for turn in vo_lines:
                    nk = norm_key(str(turn.get("speaker", "")), str(turn.get("line", "")))
                    turn_duration = float(entries_by_key.get(nk, {}).get("duration_sec", 0.0))
                    turn["duration_sec"] = turn_duration
                    total_turn_duration += turn_duration
                if total_turn_duration > 0.2:
                    sc["duration_sec"] = max(
                        float(sc.get("duration_sec", 4.5)),
                        round(total_turn_duration + VO_TAIL_SEC if "VO_TAIL_SEC" in globals() else total_turn_duration + 0.5, 1),
                    )
            else:
                spk = str(sc.get("speaker", "Narrator"))
                sub = str(sc.get("subtitle", "")).strip()
                nk = norm_key(spk, sub)
                if nk in entries_by_key:
                    vo_dur = float(entries_by_key[nk]["duration_sec"])
                    if vo_dur > 0.2:
                        sc["duration_sec"] = max(float(sc.get("duration_sec", 4.5)), round(vo_dur + 0.5, 1))
        cp.write_text(json.dumps(d, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")

    for lp, d in level_updates:
        lp.write_text(json.dumps(d, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")

    # Write unified authoritative voice_manifest.json + updated score_manifest.json.
    entries_list = list(entries_by_key.values())
    MANIFEST_OUT.parent.mkdir(parents=True, exist_ok=True)
    MANIFEST_OUT.write_text(json.dumps({
        "version": 2,
        "policy": "D10 free/local natural Windows SAPI TEMP_VO (zero asetrate pitch distortion)",
        "count": len(entries_list),
        "entries": entries_list,
    }, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")

    SCORE_MANIFEST_OUT.write_text(json.dumps({
        "version": 2,
        "policy": "Full-length 2-4 minute studio orchestral tracks mapped per level; 15.8s procedural synth loops retired from active playback.",
        "level_map": {str(k): {"explore": v[0], "combat": v[1]} for k, v in FULL_SCORE_MAP.items()},
    }, indent=2) + "\n", encoding="utf-8")
    print(f"DONE: unified voice_manifest.json count={len(entries_list)}, generated={len(pending_jobs)}, updated_comics={len(comic_updates)}, updated_levels={len(level_updates)}")


if __name__ == "__main__":
    main()
