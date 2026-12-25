# Level 01 Gameplay Design — RAIN ON PIER NINE

*Blueprint doc only. Zero gameplay code modified in Phase 1.*

1. **Level Purpose:** Introduce Jashu, Tariq, Khaled, Crate 09, Iron Wing, and core combat/traversal controls in one tense rainy night.
2. **Story Summary:** Dr. Tariq hires Jashu to grab Crate 09 from Kareem's smuggler barge at Pier Nine. Workers warn something is knocking inside. Jashu breaks through guards, grabs Crate 09, escapes to Tariq's van, and hears one final knock inside the sealed box.
3. **Location:** Alexandria Harbor, Pier Nine (wet concrete pier, containers, catwalk, barge, warehouse gate).
4. **Opening Comic:** `comic_scripts/level_01.md` Panels 1–6 (2 pages).
5. **Characters:** Jashu Raj (playable), Dr. Tariq (opening van + radio + exit van), Old Khaled (Zone 1 dock tea awning), Kareem (comic cameo only — leaves barge early), Iron Wing Smugglers & Riflemen.
6. **Main Objective:** `"Get Crate 09 and reach the van."`
7. **Secondary Objectives:** Grab hidden roof locker (`+150 Gold`), inspect dock manifest note.
8. **Gameplay Mechanics:** Run, jump, wall-run + wall-kick, 3-hit slash, parry, dodge roll, pistol shoot, Gun Parry, breakable lock, timed escape (`45 s`), direct-action touch buttons on Android.
9. **Enemy Types:** `smuggler_melee` (Layer 1), `ironwing_rifle` (Layer 2 sniper with red laser sightline). *Zero mummies. Zero Shield Enforcers yet (saved for L03).*
10. **Enemy Placement:**
    - Zone 1 (`0–35 m`): Safe intro & padlock gate (no enemies).
    - Zone 2 (`35–85 m`): `1` Smuggler patrol guarding container wall-run.
    - Zone 3 (`85–135 m`): `2` Smugglers + `1` Layer 2 Rifleman ambush (`CombatDirector` max 2 active).
    - Zone 4 (`135–175 m`): `1` Smuggler guarding barge ramp + **Crate 09**.
    - Zone 5 (`175–220 m`): `1` Rifleman covering escape dash + swinging cargo beam.
11. **Combat Encounters:** First Smuggler teaches slash/parry/dodge; red unblockable swing triggers `1.0 s` slow-mo Gun Parry hint; Layer 2 Rifleman teaches pulsing reticle auto-fire / aim.
12. **Puzzles:** Shoot/slash padlock on `DockGate` (`Zone 1`); wall-run shortcut to hidden roof locker (`Zone 2`).
13. **Traps:** Swinging cargo beam on escape pier (`Zone 5`) — no tomb traps yet.
14. **Boss Encounter:** None (keeps L01 punchy and beginner-friendly).
15. **Mid-Level Dialogue:** Short `pill` radio callouts (`S1_L01_JASHU_003..005`, `S1_L01_TARIQ_003..004`), never blocking movement.
16. **Environmental Storytelling:** Rainy puddles, mooring bollards, amber dock lamps, dark animated harbor water (`harbor_water.gdshader`), warning chalk marks on runnable containers, barge manifest, **sealed Crate 09 visibly rattling once** on interaction!
17. **Ending Sequence:** Reach Tariq's van -> triggers `comic_scripts/level_01.md` Panels 7–10.
18. **Final Question:** `"Why is something knocking inside the box?"`
19. **Next-Level Connection:** Van carries sealed Crate 09 to **Level 02: Hall of Erased Faces** (Cairo Museum), where Nour scans the box early in the opening comic.
20. **Required Art & Audio Assets:**
    - **Reuse:** `bg_l1_pier_nine.png`, `assets/textures/pier_nine/*`, `harbor_water.gdshader`, `jashu_sheet.png`, `smuggler_sheet.png`, `ironwing_rifle_sheet.png`, `tariq_khaled_sheet.png`, `prop_escape_van.png`, `prop_dock_lamp_wall.png`, `prop_padlock.png`, `prop_mooring_bollard.png`, `prop_shipping_barrels.png`, `prop_ancient_crate.png` (dark iron tint for Crate 09), `l1_harbor_explore.ogg`, `l1_harbor_combat.ogg`, `rain_ambience_loop.wav`, `harbor_alarm_loop.wav`.
    - **Create Later (Phase 3/4):** `10` text-free comic panels (`assets/comics/season_1/level_01/panel_01..10.webp`), `crate_knock_three.wav` + `crate_knock_single.wav` (free local Python synth), final VO recordings for `S1_L01_*`.
