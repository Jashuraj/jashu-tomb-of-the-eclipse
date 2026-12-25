# 06 — Language & Dialogue Rules (Easy English Standard)

## The Second-Standard Reading Rule
A child in the **2nd standard** must read and understand every single line without a dictionary.
The story stays **dark, scary, serious, and cinematic**.
Only the **English words** stay simple.

## Hard Writing Rules
1. Use common everyday words only.
2. Keep sentences short.
3. Aim for **4–10 words** per spoken line.
4. Use simple past and simple present tense.
5. Swap hard words for easy words whenever possible.
6. Avoid heavy metaphors and poetic speeches.
7. Never write big blocks of text inside a speech bubble.
8. Make each speaker sound like a real person.
9. Use silence instead of stating what the picture already shows.
10. Never put a period after a question mark (`?`).

## Allowed Names & Game Terms (Explain Simply Once)
- **Jashu Raj** — main explorer.
- **Nesu-Nakht** — the forgotten king.
- **Dr. Tariq** — Jashu's teacher and boss.
- **Nour** — the smart engineer who helps Jashu.
- **Old Khaled** — the old guide and camp cook.
- **Kareem** — leader of Iron Wing.
- **Captain Rashid** — Iron Wing boss under Tariq.
- **Heart Scarab** — four stone pieces that open the tomb.
- **Stone Recall** — "Stone Recall lets you see what happened here."
- **Weight Shift** — "Weight Shift lets you run on smooth walls."
- **Cold-Weld** — "Cold-Weld locks old metal and stops machines."
- **Second Crown** — the hidden name tied to the king.
- **Oath Stone** — the giant stone at the top of the mountain.
- **Crate 09** — the sealed iron box from Dahshur.

## Bad vs Good Examples

| Type | BAD (Too Hard) | GOOD (Clear & Punchy) |
| --- | --- | --- |
| Discovery | "The archaeological expedition uncovered a relic." | "We found an old box under the sand." |
| Clue | "Inscriptions indicate deliberate erasure from history." | "Someone tried to erase this king." |
| Betrayal | "Our investigation indicates the guards obeyed another." | "These men took orders from someone else." |
| Action | "The pyramid structure is experiencing catastrophic collapse." | "Jashu! Move!" |
| Objective | "Investigate the subterranean archaeological chamber." | "Find the hidden door." |
| Tutorial | "Engage wall adhesion ability to traverse the incline." | "Hold Weight Shift to run on walls." |

## Where This Rule Applies
- Comic narrator captions
- Character speech bubbles
- Gameplay mid-level lines
- Mission objectives & HUD prompts
- Tutorial hints
- Loading lines & Story Recap cards
- Post-level debriefs & ending questions
- Enemy barks

## Master Dialogue JSON Format (Single Source of Truth)
Target file when Phase 5 begins: `res://data/season_1_reboot/dialogue_master_s1.json`

```json
{
  "line_id": "s1_l01_narrator_001",
  "level": 1,
  "page": 1,
  "panel": 1,
  "speaker": "NARRATOR",
  "text": "Alexandria Harbor. Midnight.",
  "emotion": "serious",
  "delivery": "slow, calm, low voice",
  "sfx": "rain_harbor_loop",
  "audio": "res://assets/audio/voice/s1/l01/S1_L01_NARRATOR_001.wav",
  "audio_status": "script_only",
  "subtitle": "Alexandria Harbor. Midnight.",
  "sequence": 1
}
```
*Fields `audio_status` must strictly report `"script_only"`, `"tts_placeholder"`, or `"final_recorded"` — never fake finished acting!*

## Narrator vs Character Separation
- **NARRATOR** tells time, place, mood, and past events. Short calm bursts only.
- **CHARACTERS** speak their own lines and reactions.
- Never let the narrator read a character's line.
- Never let a character explain things the comic panel already clearly shows.
