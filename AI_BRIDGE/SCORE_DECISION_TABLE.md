# T-016 Score Mapping & Reconciliation Table (L03-L16)

Source: `data/season_1_reboot/score_manifest.json` (version 2)
Policy: Full-length studio orchestral tracks only. `assets/audio/generated_s1/` remains decommissioned (`T-034`).
Audition Status: **PENDING** PC & Android listening pass (do not mark signed off yet).

## Complete Level Mapping

| Level | Location | Explore Track | Combat Track | Reuse Notes |
|---|---|---|---|---|
| L03 | The Night Viaduct | `l1_harbor_explore.ogg` | `l3_viaduct_chase.ogg` | Explore reprises Act I modern-city motif; combat unique debut. |
| L04 | The Auction Ship | `l4_auction_explore.ogg` | `l2_museum_combat.ogg` | Combat reprises **human-raider motif** (`l2_museum_combat`). Flagged for optional unique ship cue. |
| L05 | The Bent Passage | `l5_pyramid_explore.ogg` | `l2_museum_combat.ogg` | Combat reprises `l2_museum_combat`. Candidate for tomb-percussion stem. |
| L06 | The Sand Warden | `l6_crypt_explore.ogg` | `boss_sand_warden.ogg` | Both debut cleanly in L06. |
| L07 | Red Dust Workbench | `l7_bent_interior.ogg` | `l6_crypt_explore.ogg` | Calm hub; combat rarely triggers. Reprise intentional for continuity. |
| L08 | Forty-Three Degrees | `l9_red_kiln.ogg` | `l2_museum_combat.ogg` | Explore unique; combat reprises `l2_museum_combat`. |
| L09 | Unfinished Obelisk | `l10_aswan_quarry.ogg` | `l3_viaduct_chase.ogg` | Explore debuts Aswan motif; combat reprises chase pulse (`l3_viaduct_chase`). |
| L10 | Iron Wing Down | `l10_aswan_quarry.ogg` | `boss_sand_warden.ogg` | Explore intentional quarry reprise; combat candidate for unique gunship boss stem. |
| L11 | Pink Stone Echo | `l12_nile_barge.ogg` | `l4_auction_combat.ogg` | Explore unique Nile barge; combat reprises river-smuggler motif. |
| L12 | Captain's Decree | `l6_crypt_explore.ogg` | `boss_duel_finale.ogg` | Explore reprises stone-prison motif; combat debuts human-duelist theme. |
| L13 | The Bitter Cup | `l15_sinai_cliff.ogg` | `l7_bent_interior.ogg` | Explore unique Sinai camp; combat reprises tense interior pulse. |
| L14 | First Alphabet | `l17_turquoise_tombs.ogg` | `l2_museum_combat.ogg` | Explore debuts turquoise cave; combat reprises `l2_museum_combat` (candidate for husk stem). |
| L15 | The Broken Seal | `l17_turquoise_tombs.ogg` | `boss_sand_warden.ogg` | Explore intentional inner-shrine reprise; combat reprises heavy guardian theme. |
| L16 | The Oath Stone | `theme_mind_room.ogg` | `boss_duel_finale.ogg` | Intentional Season 1 thematic bookend (Memory motif + Kareem duel finale). |

## Required Repeated-Assignment Reconciliation

1. **`l2_museum_combat.ogg` (L04, L05, L08, L14):** Intentional stopgap **action-skirmish motif** for human/early combat. Missing unique tomb-action/husk combat stems for L05/L08/L14 if creator wants higher variety.
2. **`l3_viaduct_chase.ogg` (L03, L09):** Intentional **industrial pursuit reprise** (metro viaduct -> quarry haul road).
3. **`boss_sand_warden.ogg` (L06, L10, L15):** Intentional **heavy-threat boss reprise**; L10 Gunship Rig is highest-priority candidate for a distinct mechanical boss track.
4. **`l6_crypt_explore.ogg` (L06, L07 combat, L12):** Intentional **enclosed-stone tension reprise**.
5. **`l7_bent_interior.ogg` (L07 explore, L13 combat):** Intentional **uneasy dusk motif**. L13 is vision-heavy with short skirmishes.
6. **`l10_aswan_quarry.ogg` (L09, L10):** Intentional **two-part Aswan Quarry arc continuity**.
7. **`l17_turquoise_tombs.ogg` (L14, L15):** Intentional **two-part Turquoise Mine / Inner Shrine arc continuity**.

## Gate Status

- Structural mapping verified against `data/season_1_reboot/score_manifest.json`: **PASS**.
- `T-034` protection (zero `generated_s1` ambience/SFX references): **PRESERVED**.
- PC & Android real-device listening audition: **PENDING** (remains OPEN).
- `T-016` overall status: **OPEN** until listening audition sign-off.
