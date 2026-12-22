#!/usr/bin/env python3
"""Generate temporary spoken English Voice-Over WAV clips via Windows SAPI + ffmpeg shaping.

Creates distinct character voices:
- Dr. Tariq: older warm baritone (David, pitched 0.86x)
- Jashu: youthful crisp lead (David, pitched 1.07x)
- Nour: crisp female engineer (Zira, natural pitch)
"""

from __future__ import annotations

import subprocess
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT_VO = ROOT / "assets" / "audio" / "vo"

# (clip_id, speaker_profile, text)
LINES: list[tuple[str, str, str]] = [
    (
        "l2_tariq_brief",
        "tariq",
        "Kareem's crew hit the archive vault an hour ago. Touch the cracked limestone floor and use Stone Recall to see what they took.",
    ),
    (
        "l2_nour_intro",
        "nour",
        "My signal scanner is spiking behind that sealed wall. Notice how every King Senet statue here has its face chiseled off?",
    ),
    (
        "l2_jashu_statues",
        "jashu",
        "Not stolen. Erased. Like someone wanted nobody to remember who he was.",
    ),
    (
        "l2_nour_scan",
        "nour",
        "Front lock has fresh crowbar paint, yet the hinges sit inside the wall. Something does not add up.",
    ),
    (
        "l2_jashu_recall",
        "jashu",
        "Time to look inside the stone. Let's see the real break-in.",
    ),
    (
        "l2_mind_reveal",
        "tariq",
        "Hidden hinges from the inside? That cannot be right. Hurry toward the east wing before security locks down.",
    ),
    (
        "l2_nour_exit",
        "nour",
        "Got the Scarab frequency. Meet me up on the Cairo metro viaduct before sunrise.",
    ),
    (
        "l3_nour_cuff_plant",
        "nour",
        "Keep those antique gold wrist cuffs in the bag. Metal bands on my wrists always make me feel tied up.",
    ),
    (
        "l3_jashu_cuff_reply",
        "jashu",
        "Fair enough. Stay behind the concrete arch when the express train rolls past.",
    ),
    (
        "l3_nour_train_warn",
        "nour",
        "Iron Wing snipers are riding the night train! Dodge-roll behind the shield guards and stay moving.",
    ),
    (
        "l3_shield_bark",
        "shield",
        "Hold the line! Shields forward!",
    ),
    (
        "l3_nour_exit",
        "nour",
        "There is the Nile freighter pier ahead. Kareem's auction ship is still docked!",
    ),
    (
        "l4_jashu_brief",
        "jashu",
        "Quiet deck. Heart Scarab Shard number one has to be inside that lower hold.",
    ),
    (
        "l4_nour_brief",
        "nour",
        "You can slip up to the upper catwalk or push straight through the steel cargo bay. Watch for shield guards.",
    ),
    (
        "l4_kareem_pa",
        "kareem",
        "Welcome aboard, little thief. That iron shard is sold to the highest bidder at midnight. Lock down the vault!",
    ),
    (
        "l4_jashu_shard",
        "jashu",
        "Got Shard number one. Wait... this clay fragment beside it is stamped with Nesu-Nakht.",
    ),
    (
        "l4_nour_exit",
        "nour",
        "Zodiac engine is hot at the stern! Next stop: Dahshur and the Bent Pyramid.",
    ),
    (
        "l5_jashu_brief",
        "jashu",
        "Fifty-four degrees of sheer casing stone. No wonder the ancients built it bent halfway up.",
    ),
    (
        "l5_nour_brief",
        "nour",
        "Thermal scan shows a sealed north chamber past that broken ramp. You will need Weight Shift to cross the slick limestone wall.",
    ),
    (
        "l5_nour_weight_hint",
        "nour",
        "Cycle to Weight Shift and trigger it mid-leap. It holds your boots on that steep fifty-four degree casing.",
    ),
    (
        "l5_warden_roar",
        "warden",
        "Trespasser of Dahshur! Kneel beneath the weight of sand!",
    ),
    (
        "l5_nour_exit",
        "nour",
        "The north shaft is open. Step down into the corbelled chamber, and watch for double doors.",
    ),
    (
        "l6_nour_brief",
        "nour",
        "Radio static is thick down there. Two sealed doors ahead: one carries fresh gold leaf, the other cracked dry clay.",
    ),
    (
        "l6_jashu_brief",
        "jashu",
        "Two doors, one grave. Let me read the dust with Stone Recall before I pick the wrong seal.",
    ),
    (
        "l6_jashu_lie_broken",
        "jashu",
        "That dust fell upward! The west door is a spike trap. The north seal opens clean.",
    ),
    (
        "l6_nour_exit",
        "nour",
        "You cleared the crypt. Keep descending; thermal echoes point straight to the third tomb.",
    ),
    (
        "l7_jashu_brief",
        "jashu",
        "The casing angle breaks right above this shaft. These cracked pillars are holding the entire upper seal.",
    ),
    (
        "l7_stone_whisper",
        "whisper",
        "Count to forty-seven.",
    ),
    (
        "l7_jashu_linen",
        "jashu",
        "Dry torn linen snagged behind a sealed door? Nobody opened this shaft for three thousand years.",
    ),
    (
        "l7_nour_exit",
        "nour",
        "I see daylight at the ridge! Meet me and Old Khaled at the Red Pyramid camp.",
    ),
    (
        "l8_nour_camp",
        "nour",
        "Quiet night finally. Test the Cold-Weld bench before we enter the Red Pyramid corbel halls.",
    ),
    (
        "l8_khaled_tea",
        "khaled",
        "Drink hot tea first, my boy. I am just the farmer who keeps the kettle warm.",
    ),
    (
        "l8_jashu_iron",
        "jashu",
        "Khaled, pass me that bare iron bayonet strip for the weld.",
    ),
    (
        "l8_khaled_refuse",
        "khaled",
        "No, keep raw iron away from my hands. Stiff fingers cannot touch old metal.",
    ),
    (
        "l8_nour_exit",
        "nour",
        "Red Pyramid entrance lies just east of the ridge. Time to find Shard number two.",
    ),
    (
        "l9_jashu_brief",
        "jashu",
        "Iron-red limestone soaring straight into the dark. Stay sharp for snipers in the upper corbel arches.",
    ),
    (
        "l9_jashu_mural",
        "jashu",
        "A mural of a hooded scribe leading a chained youth up temple steps... and the face is scraped clean off.",
    ),
    (
        "l9_jashu_shard2",
        "jashu",
        "Heart Scarab Shard number two! Two down, two left before the eclipse.",
    ),
    (
        "l9_nour_exit",
        "nour",
        "I have a chopper bearing south toward Aswan. Kareem is moving heavy rigs into the rose granite quarry!",
    ),
    (
        "l10_jashu_brief",
        "jashu",
        "The Unfinished Obelisk is cracked right down the granite seam. Quartz sparks should light our way across.",
    ),
    (
        "l10_nour_gunship",
        "nour",
        "Heads up! Iron Wing gunship rig on radar! Watch the red searchlight and shoot the rotor weak point!",
    ),
    (
        "l10_jashu_down",
        "jashu",
        "Gunship rig down! Time to push into the deep granite trench.",
    ),
    (
        "l10_nour_exit",
        "nour",
        "I am tracking Kareem inside the lower canyon ahead. Stay low and reload before moving in.",
    ),
    # --- Level 11: Pink Stone Echo (Aswan Deep Trench) ---
    (
        "l11_jashu_brief",
        "jashu",
        "Wet granite ramps straight down into the trench. Angled walls should bounce a round around cover.",
    ),
    (
        "l11_kareem_save",
        "kareem",
        "Stop reading Tariq's fairy tales! That block would have flattened you. Stay out of Dahshur!",
    ),
    (
        "l11_nour_exit",
        "nour",
        "Wait... why did Kareem shoot the falling stone instead of you? Get to the Nile convoy dock!",
    ),
    # --- Level 12: Barge on the Nile (Night River Convoy) ---
    (
        "l12_jashu_brief",
        "jashu",
        "Wet stone blocks Stone Recall completely. Need dry deck granite to read the ambush.",
    ),
    (
        "l12_jashu_lie",
        "jashu",
        "That jacket was painted over in my head... my own memory lied to me.",
    ),
    (
        "l12_nour_exit",
        "nour",
        "Signal locked onto an old smelter kiln upriver. Keep your balance between barges.",
    ),
    # --- Level 13: The Quarry Kiln (Old Smelter Ruins) ---
    (
        "l13_jashu_brief",
        "jashu",
        "Automated smelter turrets guarding the kiln. Cold-Weld should jam their barrels dead.",
    ),
    (
        "l13_nour_spell30b",
        "nour",
        "Look closely at the back of Shard number two. Spell thirty B is carved completely backward.",
    ),
    (
        "l13_nour_exit",
        "nour",
        "Rail core salvaged. Watch the underground granite shaft east of the kiln.",
    ),
    # --- Level 14: Granite Cage (Aswan Underground Shaft) ---
    (
        "l14_jashu_brief",
        "jashu",
        "Portcullis sealed tight. Masked cult hunters are stalking strictly by sound in here.",
    ),
    (
        "l14_jashu_claws",
        "jashu",
        "Fresh claw scratches gouged inside solid sealed stone. Whatever made these is waking up.",
    ),
    (
        "l14_nour_exit",
        "nour",
        "Air shaft cleared! Next bearing leads straight into the Sinai cliffs.",
    ),
    # --- Level 15: Climb to Mefkat (Sinai Cliffs & Boss 3 Captain Rashid) ---
    (
        "l15_jashu_brief",
        "jashu",
        "Eight hundred fifty meters up Serabit el-Khadim. Crosswinds are tearing right across the slabs.",
    ),
    (
        "l15_rashid_intro",
        "rashid",
        "Stand down, thief! Doctor Tariq warned me you would lie your way to the summit.",
    ),
    (
        "l15_rashid_fall",
        "rashid",
        "Wait... count how many days remain until the eclipse. Ask Tariq who wrote the decree.",
    ),
    (
        "l15_nour_exit",
        "nour",
        "Rashid was Tariq's own student! Push through the stelae field toward the turquoise mines.",
    ),
    # --- Level 16: Forest of Stones (Serabit el-Khadim Stelae Field) ---
    (
        "l16_jashu_brief",
        "jashu",
        "Stelae packed shoulder to shoulder. Background spotters are watching through the narrow gaps.",
    ),
    (
        "l16_khaled_tea",
        "khaled",
        "Bitter Sinai herb tea warms the chest before the mines, boy. Drink slowly.",
    ),
    (
        "l16_jashu_vision",
        "jashu",
        "Whoa... why did that tin mug just flash like a golden banquet cup?",
    ),
    # --- Level 17: The First Alphabet (Mummies Wake! Shard #3) ---
    (
        "l17_jashu_brief",
        "jashu",
        "Proto-Sinaitic carvings etched into the mine wall... for Ba'alat, Lady of Turquoise.",
    ),
    (
        "l17_jashu_ward_break",
        "jashu",
        "Shard number three! Wait... the alcove seals just cracked! Something wrapped in linen is moving!",
    ),
    (
        "l17_jashu_miner_lie",
        "jashu",
        "Miner's wall note: a king paid two lives for one eclipse. Run for the Hathor cave shrine!",
    ),
    # --- Level 18: Cave of the Turquoise Lady (Hathor Cave Shrine) ---
    (
        "l18_kareem_ally",
        "kareem",
        "Stop swinging at me! Back to back until these waking dead drop!",
    ),
    (
        "l18_jashu_electrum",
        "jashu",
        "Electrum strip welded clean. Even mimic chests are biting back down here.",
    ),
    (
        "l18_nour_exit",
        "nour",
        "Inner shrine vault ahead. Fumes are rising fast, keep climbing!",
    ),
    # --- Level 19: Broken Seal (Inner Shrine Vault & Shard #4) ---
    (
        "l19_jashu_brief",
        "jashu",
        "Armored Khopesh Guardians on both lanes! Hold Weight Shift across the collapsing bridge.",
    ),
    (
        "l19_jashu_keycard",
        "jashu",
        "Heart Scarab Shard number four! Wait... these dead cultists carry Doctor Tariq's Cairo museum keycards.",
    ),
    (
        "l19_nour_exit",
        "nour",
        "Jashu, get to the summit Oath Stone now. A red sandstorm is closing over the shrine.",
    ),
    # --- Level 20: The Oath Stone (Season 1 Finale) ---
    (
        "l20_kareem_intro",
        "kareem",
        "One last fight to the Oath Stone! Then test that rock before you swing again!",
    ),
    (
        "l20_oath_turn",
        "jashu",
        "The Oath Stone... Kareem fought to save me. Tariq drugged the wine and wrote the death decree!",
    ),
    (
        "l20_tariq_betray",
        "tariq",
        "Forgive me, Jashu. You were never meant to remember the real king. Sleep inside the mountain.",
    ),
    (
        "l20_nour_finale",
        "nour",
        "Jashu! Hold on! The cave mouth is sealed, but Kareem and I are digging through from the west ridge!",
    ),
]

PROFILES: dict[str, tuple[str, int, str]] = {
    # (SAPI voice name, rate, ffmpeg filter chain)
    "tariq": ("Microsoft David Desktop", -1, "asetrate=22050*0.86,atempo=1.14,aresample=22050,loudnorm=I=-16:TP=-1.5:LRA=11"),
    "jashu": ("Microsoft David Desktop", 1, "asetrate=22050*1.07,atempo=0.95,aresample=22050,loudnorm=I=-16:TP=-1.5:LRA=11"),
    "nour": ("Microsoft Zira Desktop", 1, "highpass=f=120,aresample=22050,loudnorm=I=-16:TP=-1.5:LRA=11"),
    "shield": ("Microsoft David Desktop", -2, "asetrate=22050*0.78,atempo=1.22,bandpass=f=1100:width_type=h:w=1400,aresample=22050,loudnorm=I=-16:TP=-1.5:LRA=11"),
    "kareem": ("Microsoft David Desktop", -1, "asetrate=22050*0.90,atempo=1.08,bandpass=f=1450:width_type=h:w=2200,aresample=22050,loudnorm=I=-16:TP=-1.5:LRA=11"),
    "warden": ("Microsoft David Desktop", -3, "asetrate=22050*0.64,atempo=1.32,lowpass=f=1600,aresample=22050,loudnorm=I=-16:TP=-1.5:LRA=11"),
    "whisper": ("Microsoft David Desktop", -3, "asetrate=22050*0.82,atempo=0.95,bandpass=f=900:width_type=h:w=1200,aresample=22050,loudnorm=I=-18:TP=-1.5:LRA=11"),
    "khaled": ("Microsoft David Desktop", -2, "asetrate=22050*0.81,atempo=1.18,aresample=22050,loudnorm=I=-16:TP=-1.5:LRA=11"),
    "rashid": ("Microsoft David Desktop", 0, "asetrate=22050*0.92,atempo=1.08,highpass=f=100,aresample=22050,loudnorm=I=-16:TP=-1.5:LRA=11"),
}


def synthesize_line(clip_id: str, profile: str, text: str, tmp_dir: Path) -> None:
    voice, rate, af = PROFILES[profile]
    raw_wav = tmp_dir / f"{clip_id}_raw.wav"
    out_wav = OUT_VO / f"{clip_id}.wav"
    if out_wav.exists():
        print(f"skip existing {out_wav.name}")
        return
    safe_text = text.replace("'", "''")
    ps = (
        "Add-Type -AssemblyName System.Speech; "
        "$s = New-Object System.Speech.Synthesis.SpeechSynthesizer; "
        f"$s.SelectVoice('{voice}'); "
        f"$s.Rate = {rate}; "
        f"$s.SetOutputToWaveFile('{str(raw_wav)}'); "
        f"$s.Speak('{safe_text}'); "
        "$s.Dispose()"
    )
    subprocess.run(["powershell", "-NoProfile", "-Command", ps], check=True)
    subprocess.run(
        [
            "ffmpeg",
            "-y",
            "-hide_banner",
            "-loglevel",
            "error",
            "-i",
            str(raw_wav),
            "-af",
            af,
            "-ac",
            "1",
            "-ar",
            "22050",
            str(out_wav),
        ],
        check=True,
    )
    print(f"wrote {out_wav.name} ({profile})")


def main() -> None:
    OUT_VO.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory() as td:
        tmp_dir = Path(td)
        for clip_id, profile, text in LINES:
            synthesize_line(clip_id, profile, text, tmp_dir)


if __name__ == "__main__":
    main()
