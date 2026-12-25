# Season 1 Campaign Master Plan — The Second Crown

## Target Deliverables
- Complete Prologue (`ui/intro_sequence.tscn`) + Levels 01–16.
- Working player movement, wall-run, ledge grip, chains, and lane hops.
- Combat, Arkham Medium AI (`CombatDirector`), target lock/switch, and parry finishers.
- Puzzles, levers, traps, unstable floors, and quarry turrets (`D06`).
- Checkpoints (`CheckpointManager`), save persistence (`SaveManager` v2), coins, and upgrades.
- Comic sequences (`ComicSequencePlayer`) and dialogue integration.
- Continuous level transitions (`L01 -> L02 -> ... -> L16`) + Season 1 Finale End Card (`D07`).
- PC and Android controls + testable PC and Android builds.

## Production Phases
1. **Playable-First Build (Current):** All 16 levels playable with existing/provisional art and JSON-driven layouts.
2. **User Playtest & ChatGPT Review:** Collect gameplay/balance/placement findings in `CHATGPT_REVIEW.md` and `KNOWN_BUGS.md`.
3. **Coordinated Visual Redesign (Deferred):** Apply full layout JSON package, final prop placement, scale tuning, camera framing, and UI polish across L01–L16.
4. **Final Art & VO Pass:** Custom comic panels (`L02–L16`) and approved voice recordings (`D10`).
5. **PC & Android Release Verification:** Export and test final PC and Android builds under `gl_compatibility`.

## Level-to-Scene Map
| Lvl | Title | Scene Path | Exact Ending Question |
| --- | --- | --- | --- |
| P00 | The Fall of Nesu-Nakht | `ui/intro_sequence.tscn` | (Leads into L01 contract) |
| 01 | Rain on Pier Nine | `scenes/levels/s1_reboot/s1r_l01_pier_nine.tscn` | Why is something knocking inside the box? |
| 02 | Hall of Erased Faces | `scenes/levels/s1_reboot/s1r_l02_hall_of_erased_faces.tscn` | Who wanted this king to be forgotten? |
| 03 | The Night Viaduct | `scenes/levels/s1_reboot/s1r_l03_the_night_viaduct.tscn` | Who is selling the king's secret tonight? |
| 04 | The Auction Ship | `scenes/levels/s1_reboot/s1r_l04_the_auction_ship.tscn` | Why does Kareem fear this old stone? |
| 05 | The Bent Passage | `scenes/levels/s1_reboot/s1r_l05_the_bent_passage.tscn` | What is hidden behind the stone wall? |
| 06 | The Sand Warden | `scenes/levels/s1_reboot/s1r_l06_the_sand_warden.tscn` | What is hiding deeper inside the tomb? |
| 07 | The Red Dust Workbench | `scenes/levels/s1_reboot/s1r_l07_the_red_dust_workbench.tscn` | Why is Khaled so afraid of the old iron? |
| 08 | Forty-Three Degrees | `scenes/levels/s1_reboot/s1r_l08_forty_three_degrees.tscn` | Why was this warning carved backwards? |
| 09 | The Unfinished Obelisk | `scenes/levels/s1_reboot/s1r_l09_the_unfinished_obelisk.tscn` | What are they building with this stone? |
| 10 | Iron Wing Down | `scenes/levels/s1_reboot/s1r_l10_iron_wing_down.tscn` | Who sent this machine to guard the quarry? |
| 11 | Pink Stone Echo | `scenes/levels/s1_reboot/s1r_l11_pink_stone_echo.tscn` | Why did Kareem save the man he was chasing? |
| 12 | The Captain's Decree | `scenes/levels/s1_reboot/s1r_l12_the_captains_decree.tscn` | How long has Tariq been lying to Jashu? |
| 13 | The Bitter Cup | `scenes/levels/s1_reboot/s1r_l13_the_bitter_cup.tscn` | Why did Jashu see the golden cup? |
| 14 | The First Alphabet | `scenes/levels/s1_reboot/s1r_l14_the_first_alphabet.tscn` | What else has woken up beneath the mine? |
| 15 | The Broken Seal | `scenes/levels/s1_reboot/s1r_l15_the_broken_seal.tscn` | What will the Oath Stone show us? |
| 16 | The Oath Stone | `scenes/levels/s1_reboot/s1r_l16_the_oath_stone.tscn` | Can Nour and Kareem save Jashu before the mountain closes? |

Source authority: `docs/season_1_reboot/02_16_LEVEL_CAMPAIGN_MAP.md`.
