#!/usr/bin/env python3
"""Compiles STORY_AND_DIALOGUE_COMPLETE.md verbatim from live project sources."""

from __future__ import annotations

import json
import pathlib
import re
import subprocess

ROOT = pathlib.Path(__file__).resolve().parent.parent
OUT = ROOT / "STORY_AND_DIALOGUE_COMPLETE.md"

LEVEL_TITLES = {
    1: "Rain on Pier Nine",
    2: "Hall of Erased Faces",
    3: "Viaduct Chase",
    4: "The Auction Ship",
    5: "Fifty-Four Degrees",
    6: "Two Doors, One Grave",
    7: "The Angle Breaks",
    8: "Red Dust Workbench",
    9: "Forty-Three Degrees",
    10: "Aswan Quarry",
    11: "Pink Stone Echo",
    12: "Barge on the Nile",
    13: "Quarry Kiln",
    14: "Granite Cage",
    15: "Climb to Mefkat",
    16: "Forest of Stones",
    17: "The First Alphabet",
    18: "Turquoise Cave",
    19: "The Broken Seal",
    20: "The Oath Stone",
}


def extract_intro_slides() -> list[tuple[int, float, str]]:
    txt = (ROOT / "ui" / "intro_sequence.gd").read_text(encoding="utf-8", errors="ignore")
    out: list[tuple[int, float, str]] = []
    # Match each SLIDES dictionary entry.
    for idx, m in enumerate(re.finditer(r'\{[^{}]*"duration":\s*([\d.]+)[^{}]*"subtitle":\s*"([^"]*)"[^{}]*\}', txt), 1):
        out.append((idx, float(m.group(1)), m.group(2)))
    return out


def extract_inline_level_lines() -> dict[int, list[tuple[str, str, str]]]:
    pat = re.compile(r'"speaker"\s*:\s*"([^"]+)"[\s\S]{0,260}?"line"\s*:\s*"([^"]+)"(?:[\s\S]{0,180}?"vo"\s*:\s*(?:VO_DIR\s*\+\s*)?"([^"]+)")?')
    result: dict[int, list[tuple[str, str, str]]] = {}
    for p in sorted((ROOT / "scenes" / "levels").glob("s1_l*.gd")):
        m_num = re.search(r"s1_l(\d+)", p.name)
        if not m_num:
            continue
        lvl = int(m_num.group(1))
        txt = p.read_text(encoding="utf-8", errors="ignore")
        hits = [(sp, ln, vo or "") for sp, ln, vo in pat.findall(txt)]
        if hits:
            result[lvl] = hits
    return result


def main() -> int:
    dlg = json.loads((ROOT / "data" / "dialogue_s1.json").read_text(encoding="utf-8"))
    debriefs = json.loads((ROOT / "data" / "story_debriefs_s1.json").read_text(encoding="utf-8"))
    intro_slides = extract_intro_slides()
    inline = extract_inline_level_lines()

    head = subprocess.check_output(["git", "rev-parse", "--short", "HEAD"], cwd=ROOT, text=True).strip()

    by_level: dict[int, list[tuple[str, dict]]] = {}
    for key, obj in dlg.items():
        lvl = int(obj.get("level", 0))
        by_level.setdefault(lvl, []).append((key, obj))

    last_key = "l20_nour_finale"
    last_json = dlg.get(last_key, {})
    last_inline = inline.get(20, [])[-1] if inline.get(20) else ("", "", "")

    lines: list[str] = []
    lines.append("# JASHU: TOMB OF THE ECLIPSE — Complete Story, Dialogue & Roadmap Bible")
    lines.append("")
    lines.append(f"- **Compiled from project HEAD:** `{head}` (2026-12-24)")
    lines.append("- **Engine:** Godot `4.7.2` (`gl_compatibility` renderer)")
    lines.append("- **Public Game Title:** `JASHU: TOMB OF THE ECLIPSE`")
    lines.append("- **Public Season Titles (Spoiler-Free):**")
    lines.append("  - **Season 1 (Levels 1–20):** *The Second Crown*")
    lines.append("  - **Season 2 (Levels 21–40):** *Forty-Seven Days* *(private twist note stays out of public menus)*")
    lines.append("  - **Season 3 (Levels 41–60):** *Twelve Hours of Silence*")
    lines.append("- **Tagline:** *\"Forty-seven days to break the curse.\"*")
    lines.append("")
    lines.append("---")
    lines.append("")
    lines.append("## 1. Full Story Summary (Season 1: *The Second Crown*)")
    lines.append("")
    lines.append("Three thousand years ago, a total solar eclipse darkened Egypt. Forty-seven days after King **Nesu-Nakht** was crowned, his own royal court murdered him, erased his statues, and sealed his iron relic away so his name would vanish forever.")
    lines.append("")
    lines.append("In the present day, **Alexandria Harbor**, midnight, the same sealed iron box (Crate 09 from Dahshur) resurfaces on a smuggler barge controlled by **Kareem** and his armed **Iron Wing** crew. Dock workers heard faint knocking from inside the metal crate. **Dr. Tariq**, Jashu's trusted mentor, hires independent ruin scout **Jashu** to recover Crate 09 before the next eclipse hits in forty-seven days. **Old Khaled**, the camp guide and cook, warns Jashu away from touching bare Dahshur iron.")
    lines.append("")
    lines.append("Across twenty chapters spanning Alexandria, Cairo Museum, the Nile, Dahshur's Bent and Red Pyramids, Aswan's granite quarries, and the turquoise mines of Sinai, Jashu gathers the four **Heart Scarab Shards** and unlocks **Stone Recall** (reading hidden memories trapped inside ancient stone and shattering \"Mind Lies\") plus **Weight Shift** (wall-running across steep smooth casing stones).")
    lines.append("")
    lines.append("As the clues pile up, cracks appear in Dr. Tariq's story:")
    lines.append("- **Nour**, the field engineer who joins at Cairo Museum, discovers erased statue faces, inside-facing lock hinges, and a backwards **Spell 30B** carved onto Shard 2.")
    lines.append("- **Old Khaled** refuses to touch raw iron and serves bitter Sinai tea that triggers a fleeting hallucination of a golden banquet cup.")
    lines.append("- **Kareem**, framed as the villain, actually shoots loose rock to save Jashu in Aswan (Level 11) and fights back-to-back with him against the waking mummies in the turquoise cave (Level 18).")
    lines.append("- **Captain Rashid** (Level 15 boss) reveals before falling that he worked for **Dr. Tariq**, not Kareem.")
    lines.append("- **Shard 3** (Level 17) breaks an ancient tomb ward, waking the **Linen Husks**, **Tomb Crawlers**, and **Khopesh Guardians**, and exposing a miner's note: *two lives paid for one eclipse.*")
    lines.append("- **Shard 4** (Level 19) is guarded by dead cultists carrying **Dr. Tariq's museum keycards**.")
    lines.append("")
    lines.append("At the **Oath Stone** summit (Level 20), Jashu battles **Kareem** in a final test before touching the stone. Stone Recall shatters the ultimate lie: **Dr. Tariq drugged Jashu's cup, wrote the death decree, wired explosives along the cave mouth, and framed Kareem.** Tariq seals Jashu inside the mountain with the waking mummies, leaving Season 1 on a cliffhanger as **Nour and Kareem** dig from the west ridge to rescue him.")
    lines.append("")
    lines.append("### Core Characters")
    lines.append("- **Jashu:** Independent ruin scout hired to recover Crate 09. Gains Stone Recall and Weight Shift.")
    lines.append("- **Dr. Tariq:** Mentor and archaeologist who funds the mission; revealed in Level 20 as the betrayer.")
    lines.append("- **Nour:** Field engineer and scanner specialist joining at Level 2. Guides Jashu across L2–L20.")
    lines.append("- **Old Khaled:** Local guide and camp cook. Warns against bare Dahshur iron and pours Sinai tea.")
    lines.append("- **Kareem:** Rival broker running Iron Wing's barge. Framed as the villain; turns out to be trying to stop Tariq.")
    lines.append("- **Captain Rashid:** Iron Wing commander and Level 15 boss working directly for Dr. Tariq.")
    lines.append("- **Sand Warden:** Ancient sandstone guardian and Level 5 boss defending the Bent Pyramid.")
    lines.append("- **Iron Wing Gunship Rig:** Armored quarry boss at Level 10.")
    lines.append("")
    lines.append("---")
    lines.append("")
    lines.append("## 2. Exact Last Dialogue In The Game")
    lines.append("")
    lines.append("The final spoken dialogue occurs in **Level 20: The Oath Stone**, right after Jashu touches the Oath Stone and triggers `trigger_oath_turn()`.")
    lines.append("")
    lines.append(f"- **Voice/JSON master (`data/dialogue_s1.json` -> `{last_key}`):**")
    lines.append(f"  > **{last_json.get('speaker', 'Nour')}:** \"{last_json.get('text', '')}\"")
    lines.append(f"- **Live in-game inline text (`scenes/levels/s1_l20_oath_stone.gd` -> `l20_nour_finale.wav`):**")
    lines.append(f"  > **{last_inline[0]}:** \"{last_inline[1]}\"")
    lines.append("- **Post-Level 20 Story Debrief Card (`data/story_debriefs_s1.json`):**")
    d20 = debriefs.get("20", {})
    lines.append(f"  - **Beat:** {d20.get('beat', '')}")
    lines.append(f"  - **What Happened:** {d20.get('happened', '')}")
    lines.append(f"  - **Final Line Shown:** {d20.get('next', '')}")
    lines.append("")
    lines.append("> **Important Sync Note Found During Audit:** Several level scripts (`s1_l*.gd`) contain slightly older inline subtitle strings compared to `data/dialogue_s1.json` (which `tools/gen_temp_vo.py` uses for WAV synthesis). Both are listed below so you can unify them in one free polish pass whenever you want.")
    lines.append("")
    lines.append("---")
    lines.append("")
    lines.append("## 3. Opening Intro Sequence (Active Live Script — 75.0 s Total)")
    lines.append("")
    lines.append("Source: `ui/intro_sequence.gd`")
    lines.append("")
    for idx, dur, sub in intro_slides:
        if sub:
            lines.append(f"- **Slide {idx} ({dur:.0f}s) — Narrator:** \"{sub}\"")
        else:
            lines.append(f"- **Slide {idx} ({dur:.0f}s) — Field Dossier Cast Panel:** Shows Jashu, Dr. Tariq, Nour, Old Khaled, Kareem, and The Contract (Crate 09, 47-day eclipse countdown).")
    intro_json = by_level.get(0, [])
    if intro_json:
        lines.append("")
        lines.append("**Voice/JSON Master Intro Lines (`data/dialogue_s1.json`, used by `tools/gen_temp_vo.py`):**")
        for key, obj in intro_json:
            lines.append(f"- `{key}` [{obj.get('beat', '')}] **{obj.get('speaker', '')}:** \"{obj.get('text', '')}\"")
    lines.append("")
    speaker_counts: dict[str, int] = {}
    for _k, obj in dlg.items():
        sp = str(obj.get("speaker", "Unknown"))
        speaker_counts[sp] = speaker_counts.get(sp, 0) + 1
    lines.append("### Line Counts by Speaker (`data/dialogue_s1.json` — 98 Total)")
    lines.append("")
    lines.append("| Speaker | Lines |")
    lines.append("| --- | ---: |")
    for sp, cnt in sorted(speaker_counts.items(), key=lambda x: (-x[1], x[0])):
        lines.append(f"| {sp} | {cnt} |")
    lines.append("")
    lines.append("---")
    lines.append("")
    lines.append("## 4. Complete Level-by-Level Script (Levels 1–20)")
    lines.append("")
    lines.append("Every spoken line from `data/dialogue_s1.json`, every post-level story debrief from `data/story_debriefs_s1.json`, and any differing inline text inside `scenes/levels/s1_l*.gd`.")
    lines.append("")
    for lvl in range(1, 21):
        lines.append(f"### Level {lvl:02d} — {LEVEL_TITLES[lvl]}")
        lines.append("")
        lines.append("**Canonical Spoken Lines (`data/dialogue_s1.json`):**")
        for key, obj in by_level.get(lvl, []):
            lines.append(f"- `{key}` [{obj.get('beat', '')}] **{obj.get('speaker', '')}:** \"{obj.get('text', '')}\"")
        in_lines = list(inline.get(lvl, []))
        if lvl == 5:
            boss_txt = (ROOT / "scenes" / "enemies" / "boss_sand_warden.gd").read_text(encoding="utf-8", errors="ignore")
            bm = re.search(r'DialogueManager\.show_line\("([^"]+)",\s*"([^"]+)"', boss_txt)
            if bm:
                in_lines.append((bm.group(1), bm.group(2), "boss_sand_warden.gd ROAR_VO_PATH"))
        if in_lines:
            lines.append("")
            lines.append("**Live Inline Script Lines (`scenes/levels/`):**")
            for sp, ln, vo in in_lines:
                tag = f" (`{vo}`)" if vo else ""
                lines.append(f"- **{sp}:** \"{ln}\"{tag}")
        deb = debriefs.get(str(lvl), {})
        if deb:
            lines.append("")
            lines.append(f"**Post-Level Story Debrief — {deb.get('beat', '')}:**")
            lines.append(f"- **What Happened:** {deb.get('happened', '')}")
            lines.append(f"- **Next Lead:** {deb.get('next', '')}")
        lines.append("")

    lines.append("---")
    lines.append("")
    lines.append("## 5. What We Have Developed So Far (Current Project State)")
    lines.append("")
    lines.append("### Playable Content")
    lines.append("- **Full Season 1 Campaign:** Levels 1–20 built, linked, and verified (`s1_l01_pier_nine.tscn` through `s1_l20_oath_stone.tscn`).")
    lines.append("- **Core Player & Mechanics:** 2.5D dual-lane combat (`Z=0` / `Z=-4`), smooth 6–8 frame Jashu sprite atlas (`jashu_sheet.png`, `2048x2048`), wall-running (`wall_run` 6f), dodge-roll with afterimages, melee combo, pistol shooting & Gun Parry, Stone Recall + 3-step Mind Room Lie Breaker, and Weight Shift wall-run power.")
    lines.append("- **Enemies (11 regular archetypes + 4 bosses):** Smuggler Melee, Iron Wing Rifleman, Iron Wing Shield Enforcer, Knife Flanker, Breacher Shotgun, Cultist Brute, Saboteur Grenadier, Scarab Swarm, Linen Husk, Tomb Crawler, Khopesh Guardian, plus Boss 1 Sand Warden (L5), Boss 2 Iron Wing Gunship Rig (L10), Boss 3 Captain Rashid (L15), and Boss 4 Kareem (L20).")
    lines.append("- **Prince of Persia-Style Traps (5 reusable scenes + real art):** `FloorSpikeTrap`, `PendulumBladeTrap`, `CrumblingSlab`, `RollingBoulderTrap`, and `TimedPressurePlate` wired into L5, L6, L9, and L17 with 7 original copyright-free synthesized SFX WAVs.")
    lines.append("- **Menus & Storytelling UI:** Sculpted 6-layer Eclipse Parallax Main Menu (hover-only molten gold arrow bar, 5 carved gold icons, mouse-tracking Mummy eyes, quit pop-out lunge scare), matching obsidian-gold Settings screen, 5-stage Intro + Field Dossier, and L1–L20 typed Chapter Story Debrief cards inside Level Complete.")
    lines.append("- **Controls & Platforms:** PC keyboard/mouse plus direct-action Android touch controls (`LEFT/RIGHT`, `CYCLE`, single-tap `SHOOT`, zero virtual stick), F4 touch toggle, `gl_compatibility` renderer, max 4 active lights.")
    lines.append("- **Builds Created Earlier:** Signed Android APK (`exports/android/jashu-tomb-of-the-eclipse.apk`, `116.39 MB`) and Web build deployed earlier to `jashuraj.github.io` alongside `the-game/` picker.")
    lines.append("- **Note on 3D Model:** `assets/models/jashu_15k.glb` (`7.14 MB`, 15k tris, clean PBR textures) imports cleanly in Godot 4.7.2, **but has 0 bones and 0 animations**, so 2.5D animated Jashu (`jashu_sheet.png`) remains the live character.")
    lines.append("- **Note on Pending Working File:** `data/levels/s1_l02.json` has an uncommitted local modification outside our recent commits; left untouched.")
    lines.append("")
    lines.append("---")
    lines.append("")
    lines.append("## 6. Future Plans (Low-Cost / Zero-Credit Roadmap)")
    lines.append("")
    lines.append("### Phase A — Polish Season 1 To 10/10 (0 AI Credits)")
    lines.append("1. **Unify Subtitle Text:** Load every `s1_l*.gd` spoken line directly from `data/dialogue_s1.json` so spoken text and VO match 100%.")
    lines.append("2. **Real Voice Acting (Free):** Record Jashu, Tariq, Nour, Khaled, and Kareem lines on a phone mic in a quiet room to replace temporary TTS.")
    lines.append("3. **Playtest Levels 1–5 End-to-End:** Log real bugs, pacing gaps, unfair jumps, and trap timings on paper; fix only real issues in code.")
    lines.append("4. **Test Existing Android APK & Web Export:** Run on a real phone to check frame rate, touch button sizing, and text readability before publishing an updated build.")
    lines.append("5. **Share With 5 Playtesters:** Watch where players get confused or smile; refine those exact beats.")
    lines.append("6. **Camera Drama (Free):** Add quick pan/zoom cues for level openings, boss reveals, and the Level 20 Oath Stone turn.")
    lines.append("")
    lines.append("### Phase B — Season 2: *Forty-Seven Days* (Levels 21–40 — Planned, Not Started)")
    lines.append("- Public title remains strictly *Forty-Seven Days* (keep private twist concept strictly inside dev notes, never in menus).")
    lines.append("- Picks up immediately after the Level 20 cliffhanger: Jashu trapped beneath the mountain while Nour and Kareem rescue him from the west ridge.")
    lines.append("- Explores the mystery of the forty-seven day eclipse countdown, Dr. Tariq's true plan, and Old Khaled's connection to the iron relic.")
    lines.append("- *Only start after Season 1 plays cleanly and feels finished.*")
    lines.append("")
    lines.append("### Phase C — Season 3: *Twelve Hours of Silence* (Levels 41–60 — Planned, Not Started)")
    lines.append("- Final eclipse climax wrapping the curse, Nesu-Nakht's legacy, and every character's arc.")
    lines.append("- Optional future upgrade: swap 2.5D sprites for rigged 3D `.glb` characters only if time, budget, and animations justify the cost.")
    lines.append("")

    OUT.write_text("\n".join(lines), encoding="utf-8")
    print(f"WROTE {OUT} ({OUT.stat().st_size} bytes, {len(lines)} lines)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
