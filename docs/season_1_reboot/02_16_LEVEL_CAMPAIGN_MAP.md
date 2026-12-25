# 02 — Final 16-Level Campaign Map & Migration Plan

## Mandatory Chapter Flow (Every Single Level)
1. **A. Opening Comic:** Where Jashu is, why he is here, and what answers the last level's question.
2. **B. Character Conversation:** Short natural dialogue with faces and reactions.
3. **C. Gameplay:** Playable 2.5D combat, traversal, puzzles, and traps.
4. **D. Mid-Level Story Events:** Clues, surprises, calls, or short panel flashes.
5. **E. Ending Comic:** After-action scene showing what changed.
6. **F. Final Question:** One clear easy-English question ending with `?`.

---

## ACT I — THE CONTRACT

| Lvl | Title | Location | Main Event & Unlock | Ending Question | Answered Early In Next Level |
| --- | --- | --- | --- | --- | --- |
| **01** | Rain on Pier Nine | Alexandria Harbor | Tariq's job. Meet Khaled. Knocking Crate 09. Fight Iron Wing. Recover **Crate 09**. | "Why is something knocking inside the box?" | L02: Nour scans the box. Cold metal echoes live movement inside, yet no lid opens. |
| **02** | Hall of Erased Faces | Cairo Museum | Meet Nour. Exterior Crate 09 scan (**1 isolated knock**, `D02`). Erased statues. Inside hinges. First **Stone Recall** + subtle hint memories can be changed (`D05`). | "Who wanted this king to be forgotten?" | L03: Hidden shipping records point to sellers erasing king data tonight. |
| **03** | The Night Viaduct | Cairo Metro Viaduct | Chase stolen manifest on night train. Shield guards. | "Who is selling the king's secret tonight?" | L04: Manifest names Kareem's black-market barge on the Nile. |
| **04** | The Auction Ship | Nile River | Raid Kareem's ship. Kareem flees. **Shard 1** found (`Nesu-Nakht` tag). | "Why does Kareem fear this old stone?" | L05: Kareem left Dahshur map warnings showing the shard guards something old. |

## ACT II — THE BURIED CROWN

| Lvl | Title | Location | Main Event & Unlock | Ending Question | Answered Early In Next Level |
| --- | --- | --- | --- | --- | --- |
| **05** | The Bent Passage | Bent Pyramid, Dahshur | Steep smooth walls. Learn **Weight Shift**. Find hidden chamber seal. | "What is hidden behind the stone wall?" | L06: The secret chamber opens to the waking Sand Warden. |
| **06** | The Sand Warden | Bent Pyramid | **Boss 1: Sand Warden.** Secret passage reveals deep claw marks inside sealed rock. *(Mummy hint #1 — no mummy seen.)* | "What is hiding deeper inside the tomb?" | L07: Nour tests rubbings of the marks back at camp; marks do not match stone. |
| **07** | The Red Dust Workbench | Red Pyramid Camp | Warm camp night. Learn **Cold-Weld**. Khaled refuses bare Dahshur iron. | "Why is Khaled so afraid of the old iron?" | L08: Nour says old iron came from the Red Pyramid room ahead. Khaled says nothing. |
| **08** | Forty-Three Degrees | Red Pyramid | Chained, wrapped mural *(Mummy hint #2)*. **Shard 2** found. Backwards **Spell 30B**. | "Why was this warning carved backwards?" | L09: Nour traces stone shipments going south to Aswan to match the flipped spell. |

## ACT III — THE FALSE STORY

| Lvl | Title | Location | Main Event & Unlock | Ending Question | Answered Early In Next Level |
| --- | --- | --- | --- | --- | --- |
| **09** | The Unfinished Obelisk | Aswan Granite Quarry | Hidden mining rig moving huge stones. Controlled **turret obstacles** reused from old L13 (`D06`). | "What are they building with this stone?" | L10: Captured radio tags mark the blocks for a secret sealed door. |
| **10** | Iron Wing Down | Aswan Quarry | **Boss 2: Iron Wing Gunship Rig** (secretly funded by Tariq, subtle clues only per `D09`). Capture river shipment radio. | "Who sent this machine to guard the quarry?" | L11: Radio order came from Cairo, not just Kareem's river crew. |
| **11** | Pink Stone Echo | Pink Granite Barge | Falling rock. **Kareem saves Jashu.** Full **Stone Recall** false-memory reveal (`D05`). | "Why did Kareem save the man he was chasing?" | L12: Workers in granite prison say another boss gives the kill orders. |
| **12** | The Captain's Decree | Granite Prison | Freed quarry workers. **Boss 3: Captain Rashid** (disarmed, **survives & captured**, `D04`). Confirms Tariq funded gunship & wrote order (`D09`). | "How long has Tariq been lying to Jashu?" | L13: Jashu recalls old clues from L01–L08 and doubts every job Tariq gave. |

## ACT IV — THE WAKING TOMB

| Lvl | Title | Location | Main Event & Unlock | Ending Question | Answered Early In Next Level |
| --- | --- | --- | --- | --- | --- |
| **13** | The Bitter Cup | Sinai Forest of Stones | Khaled's bitter tea. Vision: **golden banquet cup** + wrapped shadows *(Mummy hint #3 — no physical mummy)*. | "Why did Jashu see the golden cup?" | L14: Jashu pushes into the turquoise mine before his head clears; cold air wakes old symbols. |
| **14** | The First Alphabet | Turquoise Mines | Ancient letters. **Shard 3** pulled -> ward snaps -> **FIRST PHYSICAL LINEN HUSK** *(major cinematic reveal)*. | "What else has woken up beneath the mine?" | L15: Sounds echo deeper inside — crawlers and armed guards rush out of the shrine. |
| **15** | The Broken Seal | Inner Turquoise Shrine | Tomb Crawlers & Khopesh Guardians. **Shard 4** found. Dead cultists hold **Tariq's keycards**. Kareem allies. | "What will the Oath Stone show us?" | L16: The four shards unlock the summit storm path straight to the Oath Stone. |
| **16** | The Oath Stone | Oath Stone Summit | **Boss 4: Kareem** (non-lethal test). Touch Oath Stone -> **exact 3-knock echo** (`D02`) + full betrayal truth. Tariq seals cave. Mummies surround Jashu. Nour & Kareem dig. | "Can Nour and Kareem save Jashu before the mountain closes?" | Season 2: *Forty-Seven Days.* |

---

## Season 1 Finale End Card (`D07` Locked Single Main Question)
```text
JASHU: TOMB OF THE ECLIPSE

THE SECOND CROWN

THE TRUTH WAS BURIED.

BUT THE CURSE IS NOT OVER...

CAN NOUR AND KAREEM SAVE JASHU
BEFORE THE MOUNTAIN CLOSES?

SEASON II — FORTY-SEVEN DAYS.
```
*Note: The Second Crown mystery remains deliberately unresolved entering Season 2.*

---

## Old 20-Level to New 16-Level Migration Map (Zero Deletion Plan)

| New Lvl | New Title | Old Scene(s) Reused | Old Assets Reused | Changes Required |
| --- | --- | --- | --- | --- |
| **01** | Rain on Pier Nine | `s1_l01_pier_nine` | `bg_l1_pier_nine`, `pier_nine/*`, `l1_harbor_*`, Van, Dock props | Add Crate 09 recovery beat + L01 opening/ending comics + simple objectives. |
| **02** | Hall of Erased Faces | `s1_l02_cairo_museum` | `bg_l2_cairo_museum`, `cairo_museum/*`, `l2_museum_*`, Nour | Add Crate 09 scan scene + opening/ending comics. Preserve local `s1_l02.json` review. |
| **03** | The Night Viaduct | `s1_l03_viaduct_chase` | `bg_l3_viaduct_chase`, `viaduct/*`, `prop_metro_train`, `l3_viaduct_chase` | Reframe chase around stolen manifest pointing to Nile auction ship. |
| **04** | The Auction Ship | `s1_l04_auction_ship` | `bg_l4_auction_ship`, `auction_ship/*`, `l4_auction_*`, Zodiac | Shard 1 + Nesu-Nakht tag + Kareem escape beat. |
| **05** | The Bent Passage | `s1_l05_bent_pyramid` (traversal) + `s1_l06_two_doors` (optional twin seal) | `bg_l5_bent_pyramid`, `bg_l6_two_doors`, `bent_pyramid/*`, `two_doors/*` | Move Weight Shift & hidden wall into standalone L05 (no boss yet). |
| **06** | The Sand Warden | `s1_l05_bent_pyramid` (boss arena) + `s1_l07_the_angle_breaks` (claw clue) | `boss_sand_warden_sheet`, `boss_sand_warden.ogg`, `l7_bent_interior.ogg` | Dedicated Boss 1 chapter + **claw marks** ending reveal. |
| **07** | The Red Dust Workbench | `s1_l08_red_dust_workbench` | `bg_l8_red_dust_workbench`, `prop_workbench`, Cold-Weld UI | Focus on camp bonding, Cold-Weld lesson, Khaled iron refusal. |
| **08** | Forty-Three Degrees | `s1_l09_red_pyramid` | `bg_l9_red_pyramid`, `red_pyramid/*`, `l9_red_kiln.ogg`, PoP traps | Add chained/wrapped mural + **Shard 2** + **backwards Spell 30B**. |
| **09** | The Unfinished Obelisk | `s1_l10_aswan_quarry` (setup) + optional `s1_l13_quarry_kiln` turrets | `bg_l10_aswan_quarry`, `bg_l13_quarry_kiln`, `aswan_quarry/*`, `prop_turret` | Quarry investigation & heavy stone blocks (+ proposed turret Cold-Weld beat). |
| **10** | Iron Wing Down | `s1_l10_aswan_quarry` (boss arena) | `boss_gunship_rig.png`, `l10_aswan_quarry.ogg` | Dedicated Boss 2 gunship rig + radio intercept clue. |
| **11** | Pink Stone Echo | `s1_l11_pink_stone_echo` + `s1_l12_barge_on_nile` | `bg_l11_pink_stone_echo`, `bg_l12_barge_on_nile`, `l12_nile_barge.ogg` | Combine pink granite barge, falling rock save by Kareem, Mind Lie clear. |
| **12** | The Captain's Decree | `s1_l14_granite_cage` + `s1_l15_climb_to_mefkat` | `bg_l14_granite_cage`, `bg_l15_climb_to_mefkat`, `boss_rashid_sheet`, `l15_sinai_cliff` | Quarry prison rescue + Boss 3 Rashid + warning about Tariq. |
| **13** | The Bitter Cup | `s1_l16_forest_of_stones` | `bg_l16_forest_of_stones`, `sinai_cliff/*`, `prop_stela` | Standing stones + Khaled bitter tea + golden cup & wrapped shadow vision (ZERO physical mummy). |
| **14** | The First Alphabet | `s1_l17_first_alphabet` | `bg_l17_first_alphabet`, `turquoise_mine/*`, `linen_husk_sheet`, `l17_turquoise_tombs` | Shard 3 + cinematic **first physical Linen Husk** reveal. |
| **15** | The Broken Seal | `s1_l18_turquoise_cave` + `s1_l19_broken_seal` | `bg_l18_turquoise_cave`, `bg_l19_broken_seal`, `tomb_crawler_sheet`, `khopesh_guardian_sheet` | Crawlers + Khopesh + Shard 4 + Tariq keycards + Kareem alliance. |
| **16** | The Oath Stone | `s1_l20_oath_stone` | `bg_l20_oath_stone`, `boss_kareem_sheet`, `prop_oath_stone`, `boss_duel_finale.ogg` | Boss 4 non-lethal duel + full Stone Recall truth + Tariq seal-in + Season 2 cliffhanger. |

*Note: Old scenes `s1_l01..s1_l20` stay untouched until new scenes are built in Phase 6 on a dedicated branch.*
