# Season 1 Reboot — Progress Tracker

- **Base Repo Commit:** `3fd30c5` (untouched; `data/levels/s1_l02.json` preserved per `D08`)
- **Live Web Deploy:** `f180318` (untouched)
- **Phase 0 & Phase 1:** **APPROVED & LOCKED** (confirmed 2026-12-25, decisions `D01`–`D10` preserved)
- **Roles:** User = Final Creative Director | ChatGPT = Lead Story Writer & Continuity Reviewer | Antigravity = Documentation Maintainer, Canon Tracker & Technical Agent
- **Current Active Task:** **Part A gameplay defects fixed and Season 1 Reboot Levels 03-16 provisional playable builds implemented via data-driven `S1RebootLevelBase` (`209/209` campaign checks, `68/68` L01, `66/66` L02, `41/41` L01->L02, `39/39` polish).** *(All 16 levels remain awaiting user playtest review; major visual redesign deferred until user supplies full level JSON package; `data/levels/s1_l02.json` untouched per `D08`.)*

| Chapter | Title | Story Map | Comic Script | Panel Art | Voice Audio | Level Code | Status |
| --- | --- | --- | --- | --- | --- | --- | --- |
| P00 | Prologue: The Fall of Nesu-Nakht | Done | 8-scene manuscript | 8/8 WebP (WM cleaned) | 8/8 temp OGG (`D10`) | Wired in `intro_sequence` | PLAYABLE — temp VO |
| L01 | Rain on Pier Nine (Pilot v2) | Done | 4-panel painted comic + 7-zone | 14 painted v2 props + worker | 17/17 temp OGG (`D10`) | `s1r_l01_pier_nine` + Crate tutorial + AABB cranes | PLAYABLE — awaiting user review |
| L02 | Hall of Erased Faces | Done (Novel Draft 2 + Design APPROVED) | APPROVED (`comic_scripts/level_02.md`, Draft 1) | NOT STARTED (reuses `bg_l2_cairo_museum.png`) | NOT STARTED | `s1r_l02_hall_of_erased_faces` + Next->L03 | PLAYABLE — awaiting user review (`s1_l02.json` untouched `D08`) |
| L03 | The Night Viaduct | Done | Provisional JSON | Provisional backdrop | NOT STARTED | `s1r_l03_the_night_viaduct` (JSON) | PLAYABLE PROVISIONAL — awaiting review |
| L04 | The Auction Ship | Done | Provisional JSON | Provisional backdrop | NOT STARTED | `s1r_l04_the_auction_ship` (JSON, Shard 1) | PLAYABLE PROVISIONAL — awaiting review |
| L05 | The Bent Passage | Done | Provisional JSON | Provisional backdrop | NOT STARTED | `s1r_l05_the_bent_passage` (JSON, Weight Shift) | PLAYABLE PROVISIONAL — awaiting review |
| L06 | The Sand Warden | Done | Provisional JSON | Provisional backdrop | NOT STARTED | `s1r_l06_the_sand_warden` (JSON, Boss 1) | PLAYABLE PROVISIONAL — awaiting review |
| L07 | The Red Dust Workbench | Done | Provisional JSON | Provisional backdrop | NOT STARTED | `s1r_l07_the_red_dust_workbench` (JSON, Cold-Weld) | PLAYABLE PROVISIONAL — awaiting review |
| L08 | Forty-Three Degrees | Done | Provisional JSON | Provisional backdrop | NOT STARTED | `s1r_l08_forty_three_degrees` (JSON, Shard 2) | PLAYABLE PROVISIONAL — awaiting review |
| L09 | The Unfinished Obelisk | Done | Provisional JSON | Provisional backdrop | NOT STARTED | `s1r_l09_the_unfinished_obelisk` (JSON, Turrets `D06`) | PLAYABLE PROVISIONAL — awaiting review |
| L10 | Iron Wing Down | Done | Provisional JSON | Provisional backdrop | NOT STARTED | `s1r_l10_iron_wing_down` (JSON, Boss 2) | PLAYABLE PROVISIONAL — awaiting review |
| L11 | Pink Stone Echo | Done | Provisional JSON | Provisional backdrop | NOT STARTED | `s1r_l11_pink_stone_echo` (JSON, False Memory `D05`) | PLAYABLE PROVISIONAL — awaiting review |
| L12 | The Captain's Decree | Done | Provisional JSON | Provisional backdrop | NOT STARTED | `s1r_l12_the_captains_decree` (JSON, Boss 3 `D04`) | PLAYABLE PROVISIONAL — awaiting review |
| L13 | The Bitter Cup | Done | Provisional JSON | Provisional backdrop | NOT STARTED | `s1r_l13_the_bitter_cup` (JSON, Vision only) | PLAYABLE PROVISIONAL — awaiting review |
| L14 | The First Alphabet | Done | Provisional JSON | Provisional backdrop | NOT STARTED | `s1r_l14_the_first_alphabet` (JSON, Shard 3 + Husk) | PLAYABLE PROVISIONAL — awaiting review |
| L15 | The Broken Seal | Done | Provisional JSON | Provisional backdrop | NOT STARTED | `s1r_l15_the_broken_seal` (JSON, Shard 4 + Crawlers) | PLAYABLE PROVISIONAL — awaiting review |
| L16 | The Oath Stone | Done | Provisional JSON | Provisional backdrop | NOT STARTED | `s1r_l16_the_oath_stone` (JSON, Boss 4 + `D02`/`D07`) | PLAYABLE PROVISIONAL — awaiting review |

## Level 02 Production Readiness Status (2026-12-25)

| Deliverable | Status |
| --- | --- |
| Level 02 novel | APPROVED |
| Level 02 gameplay design | APPROVED |
| Level 02 production screenplay | APPROVED |
| Level 02 comic artwork | NOT STARTED |
| Level 02 voice production | NOT STARTED |
| Level 02 Godot implementation | IMPLEMENTED (63/63 automated checks; user playtest pending; user override authorized start) |

*Mandatory canon locked:* Crate 09 sealed all season (`D01`); Nour exterior scan only; exactly 1 isolated knock in L02 (`D02`), zero knocks in L03–L15; Stone Recall incomplete without revealing Kareem (`D05`); zero mummies/supernatural enemies in L02; Nour has active agency; exact ending `?`: `"Who wanted this king to be forgotten?"`; `data/levels/s1_l02.json` protected untouched (`D08`).

*Notice: Legacy `scenes/levels/s1_l01..s1_l20` remain intact until Phase 6 implementation.*
