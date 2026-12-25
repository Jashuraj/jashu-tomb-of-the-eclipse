# 09 — Voice Acting Guide & Audio Continuity Bible

## Audio Separation Rules
- Use **four clean buses** (`default_bus_layout.tres` already has Master, Music, SFX, VO; add `UI` sub-bus or route cleanly to SFX during Phase 5):
  - `VO` (Narrator + Character speech)
  - `Music` (auto-ducks `-5.5 dB` when VO plays, already supported in `AudioManager.gd`)
  - `SFX` (rain, page turns, doors, stone rumble, combat, mummies)
  - `UI` (button clicks, bubble pops)
- **Never overlap two spoken lines** unless a chaotic scene explicitly calls for it.
- **Keep music lower than voices** at all times.
- **Never fake finished acting.** Track every line strictly as `script_only`, `tts_placeholder`, or `final_recorded`.

## Current Disk Status (Honest Audit)
- `assets/audio/vo/` currently holds **98 Windows SAPI TTS placeholder WAVs** (`.vo_manifest.json`). These are **NOT** final voice acting — they belong to the old 20-level draft.
- `assets/audio/music/` holds **19 looping OGG tracks** (reusable!).
- `assets/audio/sfx/` holds **27 WAV + 32 OGG SFX** (reusable, including 7 original trap/horror WAVs!).

## File Naming Convention (Reboot Standard)
`assets/audio/voice/s1/lXX/S1_LXX_SPEAKER_###.wav`
Examples:
- `assets/audio/voice/s1/prologue/S1_P00_NARRATOR_001.wav`
- `assets/audio/voice/s1/l01/S1_L01_NARRATOR_001.wav`
- `assets/audio/voice/s1/l01/S1_L01_TARIQ_001.wav`
- `assets/audio/voice/s1/l01/S1_L01_JASHU_001.wav`
- `assets/audio/voice/s1/l01/S1_L01_KHALED_001.wav`

*Format:* Mono `44.1 kHz` WAV (or OGG Vorbis `q5` for Web export to save space!). Target peak `-2 dBFS`, clean silence trim at start/end.

## Narrator & Character Voice Profiles

| Speaker | Age / Tone | Speaking Style | Emotional Range | Recording Direction |
| --- | --- | --- | --- | --- |
| **NARRATOR** | Mature, calm, deep | Slow, clear, steady pauses | Serious -> hushed fear -> wonder | Storyteller around a dark fire. Pause 0.5 s between beats. Never yell. |
| **JASHU RAJ** | Mid-20s, warm grit | Direct, natural, quick wit | Confident -> curious -> shocked -> hurt | Regular explorer talking to real people. Slight grin on jokes; breathless in fights. |
| **NOUR** | Mid-20s, clear, bright | Crisp, smart, fast when excited | Focused -> puzzled -> brave -> urgent | Field engineer who sees clues first. Warm with Jashu, steady under fire. |
| **DR. TARIQ** | Late 40s–50s, smooth baritone | Polite, calm, measured | Helpful -> concerned -> cold (L16 only!) | Kind professor voice all season. Zero evil laugh until L16 seal shuts. |
| **OLD KHALED** | Late 60s, raspy warm | Slow, careful, soft warnings | Friendly -> tense -> silent dread | Gentle elder who knows fear. Drops voice low when mentioning iron. |
| **KAREEM** | Late 30s, rough low | Short, blunt, tense | Stern -> urgent -> reluctant trust | Hard survivor, not a cartoon villain. Sound tired of trying to warn people. |
| **CAPTAIN RASHID** | 30s–40s, hard military | Clipped, loud, commanding | Angry -> confident -> shaken (L12 end) | Soldier sure he is right, shocked at the end. |
| **SAND WARDEN** | Ancient booming | Slow resonant rumble | Cold warning -> rage | Add gentle pitch-down + cave reverb locally in Audacity/ffmpeg. |
| **STONE WHISPER** | Unclear soft hush | Broken breathy whisper | Eerie, distant | Double-track quiet whisper with slight echo. |

## Pronunciation Guide
- **Jashu Raj:** *JAH-shoo RAHJ*
- **Nesu-Nakht:** *NEH-soo NAHKT*
- **Dahshur:** *dah-SHOOR*
- **Dr. Tariq:** *TAH-reek*
- **Nour:** *NOOR*
- **Khaled:** *KAH-led*
- **Kareem:** *kah-REEM*
- **Rashid:** *rah-SHEED*
- **Mefkat:** *MEF-kaht*
- **Scarab:** *SKAIR-ub*

## Approved Voice Production Plan (`D10` — 0 Paid Credits)
Existing TTS WAVs stay strictly **temporary development placeholders** only.
Once narrative and dialogue scripts are approved:
1. Run phone-microphone recording tests in a quiet room (clothes/closet absorb echo).
2. Test **one Narrator line** first.
3. Test **one Jashu line** next.
4. Review audio clarity, tone, and noise floor.
5. Plan final recordings for the full cast.
6. Use free tools and local workflows (`Audacity`, `ffmpeg` `-16 LUFS`, mono OGG for Web).
Do NOT spend paid credits without explicit user approval.
