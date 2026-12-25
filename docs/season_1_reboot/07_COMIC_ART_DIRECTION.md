# 07 — Comic Art Direction (Visual Bible)

## Art Style
- **Mature Cinematic Graphic Novel** — NOT cartoonish, NOT childish.
- Realistic human proportions, sharp ink linework, painterly dramatic light, film-like camera angles.
- Language stays simple (2nd-standard English). Art stays cinematic and serious.

## Color Palette by Act
| Act | Mood | Key Colors | Lighting |
| --- | --- | --- | --- |
| **Prologue** | Ancient mystery | Obsidian `#0B0E14`, Eclipse Gold `#E5A93B`, Ash Grey | Overhead corona light, deep silhouettes |
| **Act I (L01–L04)** | Wet noir thriller | Midnight Navy `#121C2A`, Rain Slate, Sodium Amber `#D9933B` | Wet reflections, harbor & train spotlights |
| **Act II (L05–L08)** | Buried gold horror | Limestone Sand `#B8986B`, Warm Ochre, Torch Ember, Shadow Brown | Narrow shafts of sun, flickering camp fire |
| **Act III (L09–L12)** | Cold industrial tension | Pink Granite `#9E706A`, Steel Grey, Warning Red `#C23535` | Searchlight beams, harsh quarry floodlights |
| **Act IV (L13–L16)** | Ancient dread & storm | Turquoise Glow `#2FA6A8`, Bone Linen, Blood Storm `#8C2525` | Pale mine glow turning into crimson eclipse storm |

## Mandatory Shot Variety (Never Make Flat Slides)
Every 1–2 page chapter mixes:
1. **Wide Establishing Panel** (time, place, mood).
2. **Medium Character Shot** (two people talking, body posture).
3. **Facial Close-Up** (fear, doubt, shock, resolve).
4. **Object Close-Up** (Crate 09 lock, erased statue face, backwards Spell 30B, claw marks, golden cup, keycard).
5. **Action Panel** (running, gun flash, falling stone, slash arc).
6. **Suspense Panel** (shadow behind doorway, silence, empty frame).
7. **Large Reveal Panel** (Sand Warden rising, Linen Husk waking, Tariq revealed).

## Text-Free Artwork Rule (Critical)
- **NEVER generate text, letters, numbers, captions, or speech bubbles inside AI art.**
- Export clean full-bleed art per panel.
- Godot adds ALL captions, bubbles, speaker tags, subtitles, and `?` ending cards on top using crisp vector fonts (`eclipse_aaa_theme`).
- Exception: natural ancient symbols/hieroglyphs with zero readable English words.

## Character Consistency Lock
Always supply the real project reference image when creating any panel:
- Jashu: `raw_art/JASHU EXACT.png` + `raw_art/Asset 04 — Jashu, the explorer.png`
- Nour: `raw_art/batch_5_refs/nour_ref_right.png`
- Dr. Tariq: `raw_art/batch_3_refs/tariq_ref_right.png`
- Old Khaled: `raw_art/batch_3_refs/khaled_ref_right.png`
- Kareem: `raw_art/batch_6_refs/kareem_ref_right.png`
- Captain Rashid: `raw_art/rashid_ref_right.png`
- Sand Warden: `raw_art/sand_warden_ref_right.png`

## Comic Page Layout Spec (Landscape 1280x720 + Android SafeArea)
- **Safe Margins:** `32 px` left/right, `24 px` top/bottom (plus `DisplayServer.get_display_safe_area()` inset on notched phones).
- **Panel Gutter:** `10 px` pure obsidian (`#07090D`) with `2 px` muted gold inner rule (`#9E8149` at 65%).
- **Page Templates (Responsive Grid):**
  - *Template A (4-Panel Wide Story):* Top wide establishing (100% × 44%) + Bottom 3-panel row (33/33/33% × 56%).
  - *Template B (3-Panel Tension/Reveal):* Left tall hero (48% × 100%) + Right 2 stacked (52% × 50% each).
  - *Template C (Single Splash Reveal):* 1 full-frame panel (100% × 100%) for Shard 3 Linen Husk, Tariq Betrayal, and Final Question cards.
- **Narrator Caption Box:** Dark obsidian rectangle (`#0B0E14` at 92%), thin antique-gold border, uppercase tracked `NARRATOR` tag hidden or subtle ivory serif body (`18–22 pt`). Placed at top-left or bottom-left away from faces.
- **Speech Bubble:** Warm parchment fill (`#F2ECE0` at 96%), dark charcoal text (`#15171C`, `17–20 pt`), rounded crisp tail pointing at speaker's mouth, max **2 short lines (~10 words)**.
- **Bottom Subtitle Bar:** Optional persistent mirror bar for VO readability on small phones.

## Asset Folder Structure
```text
assets/comics/season_1/
  character_refs/     # Copied/approved locked turnarounds
  prologue/           # panel_01.webp .. panel_06.webp
  level_01/           # panel_01.webp .. panel_10.webp (open + end)
  level_02/           # ...
  ...
  level_16/
```
Keep experimental/raw images strictly inside `raw_art/` (ignored by `.gdignore` and `.gitignore`).
