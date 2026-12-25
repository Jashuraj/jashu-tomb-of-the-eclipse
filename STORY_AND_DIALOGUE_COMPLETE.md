# JASHU: TOMB OF THE ECLIPSE — Complete Story, Dialogue & Roadmap Bible

- **Compiled from project HEAD:** `3fd30c5` (2026-12-24)
- **Engine:** Godot `4.7.2` (`gl_compatibility` renderer)
- **Public Game Title:** `JASHU: TOMB OF THE ECLIPSE`
- **Public Season Titles (Spoiler-Free):**
  - **Season 1 (Levels 1–20):** *The Second Crown*
  - **Season 2 (Levels 21–40):** *Forty-Seven Days* *(private twist note stays out of public menus)*
  - **Season 3 (Levels 41–60):** *Twelve Hours of Silence*
- **Tagline:** *"Forty-seven days to break the curse."*

---

## 1. Full Story Summary (Season 1: *The Second Crown*)

Three thousand years ago, a total solar eclipse darkened Egypt. Forty-seven days after King **Nesu-Nakht** was crowned, his own royal court murdered him, erased his statues, and sealed his iron relic away so his name would vanish forever.

In the present day, **Alexandria Harbor**, midnight, the same sealed iron box (Crate 09 from Dahshur) resurfaces on a smuggler barge controlled by **Kareem** and his armed **Iron Wing** crew. Dock workers heard faint knocking from inside the metal crate. **Dr. Tariq**, Jashu's trusted mentor, hires independent ruin scout **Jashu** to recover Crate 09 before the next eclipse hits in forty-seven days. **Old Khaled**, the camp guide and cook, warns Jashu away from touching bare Dahshur iron.

Across twenty chapters spanning Alexandria, Cairo Museum, the Nile, Dahshur's Bent and Red Pyramids, Aswan's granite quarries, and the turquoise mines of Sinai, Jashu gathers the four **Heart Scarab Shards** and unlocks **Stone Recall** (reading hidden memories trapped inside ancient stone and shattering "Mind Lies") plus **Weight Shift** (wall-running across steep smooth casing stones).

As the clues pile up, cracks appear in Dr. Tariq's story:
- **Nour**, the field engineer who joins at Cairo Museum, discovers erased statue faces, inside-facing lock hinges, and a backwards **Spell 30B** carved onto Shard 2.
- **Old Khaled** refuses to touch raw iron and serves bitter Sinai tea that triggers a fleeting hallucination of a golden banquet cup.
- **Kareem**, framed as the villain, actually shoots loose rock to save Jashu in Aswan (Level 11) and fights back-to-back with him against the waking mummies in the turquoise cave (Level 18).
- **Captain Rashid** (Level 15 boss) reveals before falling that he worked for **Dr. Tariq**, not Kareem.
- **Shard 3** (Level 17) breaks an ancient tomb ward, waking the **Linen Husks**, **Tomb Crawlers**, and **Khopesh Guardians**, and exposing a miner's note: *two lives paid for one eclipse.*
- **Shard 4** (Level 19) is guarded by dead cultists carrying **Dr. Tariq's museum keycards**.

At the **Oath Stone** summit (Level 20), Jashu battles **Kareem** in a final test before touching the stone. Stone Recall shatters the ultimate lie: **Dr. Tariq drugged Jashu's cup, wrote the death decree, wired explosives along the cave mouth, and framed Kareem.** Tariq seals Jashu inside the mountain with the waking mummies, leaving Season 1 on a cliffhanger as **Nour and Kareem** dig from the west ridge to rescue him.

### Core Characters
- **Jashu:** Independent ruin scout hired to recover Crate 09. Gains Stone Recall and Weight Shift.
- **Dr. Tariq:** Mentor and archaeologist who funds the mission; revealed in Level 20 as the betrayer.
- **Nour:** Field engineer and scanner specialist joining at Level 2. Guides Jashu across L2–L20.
- **Old Khaled:** Local guide and camp cook. Warns against bare Dahshur iron and pours Sinai tea.
- **Kareem:** Rival broker running Iron Wing's barge. Framed as the villain; turns out to be trying to stop Tariq.
- **Captain Rashid:** Iron Wing commander and Level 15 boss working directly for Dr. Tariq.
- **Sand Warden:** Ancient sandstone guardian and Level 5 boss defending the Bent Pyramid.
- **Iron Wing Gunship Rig:** Armored quarry boss at Level 10.

---

## 2. Exact Last Dialogue In The Game

The final spoken dialogue occurs in **Level 20: The Oath Stone**, right after Jashu touches the Oath Stone and triggers `trigger_oath_turn()`.

- **Voice/JSON master (`data/dialogue_s1.json` -> `l20_nour_finale`):**
  > **Nour:** "Hold on, Jashu! Kareem and I are digging through the cave!"
- **Live in-game inline text (`scenes/levels/s1_l20_oath_stone.gd` -> `l20_nour_finale.wav`):**
  > **Nour:** "Jashu! Hold on! The cave mouth is sealed, but Kareem and I are digging through from the west ridge!"
- **Post-Level 20 Story Debrief Card (`data/story_debriefs_s1.json`):**
  - **Beat:** SEASON I FINALE
  - **What Happened:** Dr. Tariq showed his true hand beside the Oath Stone while storm clouds choked the eclipse sky. You survived the final duel, yet the cave seal cracked wide open beneath your feet.
  - **Final Line Shown:** Season II awaits: Forty-Seven Days.

> **Important Sync Note Found During Audit:** Several level scripts (`s1_l*.gd`) contain slightly older inline subtitle strings compared to `data/dialogue_s1.json` (which `tools/gen_temp_vo.py` uses for WAV synthesis). Both are listed below so you can unify them in one free polish pass whenever you want.

---

## 3. Opening Intro Sequence (Active Live Script — 75.0 s Total)

Source: `ui/intro_sequence.gd`

- **Slide 1 (13s) — Narrator:** "Three thousand years ago, a solar eclipse plunged Egypt into silence."
- **Slide 2 (13s) — Narrator:** "Forty-seven days after crowning Nesu-Nakht, his court murdered him and sealed his iron box."
- **Slide 3 (14s) — Narrator:** "Today, that sealed box surfaced on Kareem's smuggler barge at Alexandria's Pier Nine."
- **Slide 4 (15s) — Narrator:** "Midnight. Dr. Tariq hired you to steal Crate 09 back before the eclipse hits in forty-seven days."
- **Slide 5 (20s) — Field Dossier Cast Panel:** Shows Jashu, Dr. Tariq, Nour, Old Khaled, Kareem, and The Contract (Crate 09, 47-day eclipse countdown).

**Voice/JSON Master Intro Lines (`data/dialogue_s1.json`, used by `tools/gen_temp_vo.py`):**
- `intro_01` [intro] **Narrator:** "Three thousand years ago, the sky went black over Egypt."
- `intro_02` [intro] **Narrator:** "Forty-seven days after crowning Nesu-Nakht, his own court killed him."
- `intro_03` [intro] **Narrator:** "Some debts never stay buried in the sand."
- `intro_04` [intro] **Narrator:** "Alexandria Harbor. Midnight. Forty-seven days to the next eclipse."

### Line Counts by Speaker (`data/dialogue_s1.json` — 98 Total)

| Speaker | Lines |
| --- | ---: |
| Nour | 38 |
| Jashu | 37 |
| Dr. Tariq | 5 |
| Kareem | 4 |
| Narrator | 4 |
| Old Khaled | 4 |
| Captain Rashid | 2 |
| DOCK MANIFEST | 1 |
| Sand Warden | 1 |
| Shield Guard | 1 |
| Stone Whisper | 1 |

---

## 4. Complete Level-by-Level Script (Levels 1–20)

Every spoken line from `data/dialogue_s1.json`, every post-level story debrief from `data/story_debriefs_s1.json`, and any differing inline text inside `scenes/levels/s1_l*.gd`.

### Level 01 — Rain on Pier Nine

**Canonical Spoken Lines (`data/dialogue_s1.json`):**
- `l1_khaled_tea` [open] **Old Khaled:** "Drink your tea, Jashu. That Dahshur iron kills people. Stay away from it."
- `l1_tariq_lead` [open] **Dr. Tariq:** "Kareem unloaded a sealed box from Dahshur. Grab the relic inside the barge."
- `l1_jashu_start` [open] **Jashu:** "Easy job. Keep the van running."
- `l1_mid_crate` [mid] **DOCK MANIFEST:** "Crate 09, from Dahshur. Do not touch it bare-handed. Workers heard knocking inside."
- `l1_action_ambush` [action] **Jashu:** "Iron Wing guards are sweeping the dock. Shoot the laser sniper first."
- `l1_exit_van` [exit] **Dr. Tariq:** "Run for the van! We are checking the Cairo Museum next."

**Live Inline Script Lines (`scenes/levels/`):**
- **Old Khaled:** "Drink your tea, Jashu. That Dahshur iron kills people. Stay away from it." (`res://assets/audio/vo/l1_khaled_tea.wav`)
- **Dr. Tariq:** "Kareem unloaded a sealed box from Dahshur. Grab the relic inside the barge." (`res://assets/audio/vo/l1_tariq_lead.wav`)
- **Jashu:** "Easy job. Keep the van running." (`res://assets/audio/vo/l1_jashu_start.wav`)

**Post-Level Story Debrief — CARGO RECOVERED:**
- **What Happened:** You fought through Kareem's armed dock guards on Pier Nine and escaped with Crate 09 in the harbor rain. Workers heard faint knocking from inside the sealed iron box before the alarm sounded.
- **Next Lead:** Bring Crate 09 to Cairo Museum so Nour can scan the seal without opening it.

### Level 02 — Hall of Erased Faces

**Canonical Spoken Lines (`data/dialogue_s1.json`):**
- `l2_tariq_brief` [open] **Dr. Tariq:** "Kareem's crew hit this vault. Use Stone Recall on the cracked floor."
- `l2_nour_intro` [open] **Nour:** "My scanner spikes behind that wall. Every statue face is scraped off."
- `l2_jashu_statues` [open] **Jashu:** "Not stolen. Erased. Someone wanted him completely forgotten."
- `l2_nour_scan` [mid] **Nour:** "Fresh paint on the front lock, but the hinges sit inside."
- `l2_jashu_recall` [mid] **Jashu:** "Let me touch the stone and see the real break-in."
- `l2_mind_reveal` [action] **Dr. Tariq:** "Hinges on the inside? Hurry east before lockdown hits."
- `l2_nour_exit` [exit] **Nour:** "I have the Scarab signal. Meet me on the metro viaduct."

**Live Inline Script Lines (`scenes/levels/`):**
- **Dr. Tariq:** "Kareem's crew hit the archive vault an hour ago. Touch the cracked limestone floor and use Stone Recall to see what they took." (`l2_tariq_brief.wav`)
- **Nour:** "My signal scanner is spiking behind that sealed wall. Notice how every King Senet statue here has its face chiseled off?" (`l2_nour_intro.wav`)
- **Jashu:** "Not stolen. Erased. Like someone wanted nobody to remember who he was." (`l2_jashu_statues.wav`)
- **Nour:** "Front lock has fresh crowbar paint, yet the hinges sit inside the wall. Something does not add up." (`l2_nour_scan.wav`)
- **Jashu:** "Time to look inside the stone. Let's see the real break-in." (`l2_jashu_recall.wav`)

**Post-Level Story Debrief — THE FIRST ECHO:**
- **What Happened:** Nour scanned the Dahshur iron and triggered your first Stone Recall vision inside the museum hall. The room's timeline hid a lie about who erased the pharaoh's statues.
- **Next Lead:** Chase the thieves who snatched the manifest across Cairo's midnight metro viaduct.

### Level 03 — Viaduct Chase

**Canonical Spoken Lines (`data/dialogue_s1.json`):**
- `l3_nour_cuff_plant` [open] **Nour:** "Pack those gold wrist cuffs away. Metal bands make me uneasy."
- `l3_jashu_cuff_reply` [open] **Jashu:** "Fair enough. Stay behind the pillars when the train passes."
- `l3_nour_train_warn` [mid] **Nour:** "Snipers are riding the night train! Keep moving and roll past shields."
- `l3_shield_bark` [action] **Shield Guard:** "Hold the line! Shields forward!"
- `l3_nour_exit` [exit] **Nour:** "There is the Nile pier ahead. Kareem's ship is still docked."

**Live Inline Script Lines (`scenes/levels/`):**
- **Nour:** "Keep those antique gold wrist cuffs in the bag. Metal bands on my wrists always make me feel tied up." (`l3_nour_cuff_plant.wav`)
- **Jashu:** "Fair enough. Stay behind the concrete arch when the express train rolls past." (`l3_jashu_cuff_reply.wav`)
- **Nour:** "Iron Wing snipers are riding the night train! Dodge-roll behind the shield guards and stay moving." (`l3_nour_train_warn.wav`)

**Post-Level Story Debrief — NO TIME TO LOSE:**
- **What Happened:** You outran speeding trains and shielded guards along the viaduct while Nour tracked the stolen manifest signal. Kareem's men are loading relic shipments onto a river barge.
- **Next Lead:** Board the auction ship before the highest bidder leaves with the first shard.

### Level 04 — The Auction Ship

**Canonical Spoken Lines (`data/dialogue_s1.json`):**
- `l4_jashu_brief` [open] **Jashu:** "Quiet deck. Shard one must be inside the lower cargo hold."
- `l4_nour_brief` [open] **Nour:** "Take the catwalk or push the steel bay. Watch for shield guards."
- `l4_kareem_pa` [mid] **Kareem:** "Welcome aboard, thief. That shard sells at midnight. Lock the hold!"
- `l4_jashu_shard` [action] **Jashu:** "Got Shard one. This clay tag is stamped with Nesu-Nakht."
- `l4_nour_exit` [exit] **Nour:** "Boat is ready at the stern. Next stop is Dahshur."

**Live Inline Script Lines (`scenes/levels/`):**
- **Jashu:** "Quiet deck. Heart Scarab Shard number one has to be inside that lower hold." (`l4_jashu_brief.wav`)
- **Nour:** "You can slip up to the upper catwalk or push straight through the steel cargo bay. Watch for shield guards." (`l4_nour_brief.wav`)

**Post-Level Story Debrief — THE FIRST SHARD:**
- **What Happened:** You crashed Kareem's black-market auction on the Nile and grabbed Heart Scarab Shard number one. Kareem fled south toward the Bent Pyramid at Dahshur.
- **Next Lead:** Follow Nour into the desert sands before Kareem unseals the outer tomb.

### Level 05 — Fifty-Four Degrees

**Canonical Spoken Lines (`data/dialogue_s1.json`):**
- `l5_jashu_brief` [open] **Jashu:** "Steep smooth stone everywhere. No wonder they bent this pyramid."
- `l5_nour_brief` [open] **Nour:** "Switch to Weight Shift and jump. It keeps your boots on walls."
- `l5_nour_weight_hint` [mid] **Nour:** "Switch to Weight Shift and jump. It keeps your boots stuck on the wall."
- `l5_warden_roar` [action] **Sand Warden:** "Leave Dahshur now, or be buried under the sand!"
- `l5_nour_exit` [exit] **Nour:** "North shaft is open. Watch for two sealed doors inside."

**Live Inline Script Lines (`scenes/levels/`):**
- **Jashu:** "Fifty-four degrees of sheer casing stone. No wonder the ancients built it bent halfway up." (`l5_jashu_brief.wav`)
- **Nour:** "Thermal scan shows a sealed north chamber past that broken ramp. You will need Weight Shift to cross the slick limestone wall." (`l5_nour_brief.wav`)
- **The Sand Warden:** "Trespasser of Dahshur! Kneel beneath the weight of sand!" (`boss_sand_warden.gd ROAR_VO_PATH`)

**Post-Level Story Debrief — GUARDIAN OF THE SAND:**
- **What Happened:** You crossed the steep limestone wall and shattered the Sand Warden inside the pyramid entrance. Ancient markings prove this tomb was built to hide a second chamber.
- **Next Lead:** Descend past the twin clay doors beneath the Bent Pyramid.

### Level 06 — Two Doors, One Grave

**Canonical Spoken Lines (`data/dialogue_s1.json`):**
- `l6_nour_brief` [open] **Nour:** "Two doors ahead. One has gold leaf, one has cracked clay."
- `l6_jashu_brief` [open] **Jashu:** "I will use Stone Recall before opening the wrong door."
- `l6_mid_doors` [mid] **Jashu:** "Fresh spikes behind the clay door. Check the stone carefully."
- `l6_jashu_lie_broken` [action] **Jashu:** "Dust rose upward. West door is trapped. North seal is safe."
- `l6_nour_exit` [exit] **Nour:** "Crypt is clear. Follow the heat trail to the next tomb."

**Live Inline Script Lines (`scenes/levels/`):**
- **Nour:** "Radio static is thick down there. Two sealed doors ahead: one carries fresh gold leaf, the other cracked dry clay." (`l6_nour_brief.wav`)
- **Jashu:** "Two doors, one grave. Let me read the dust with Stone Recall before I pick the wrong seal." (`l6_jashu_brief.wav`)

**Post-Level Story Debrief — TWO DOORS, ONE GRAVE:**
- **What Happened:** Your Stone Recall broke the lie guarding the twin doors. Only one entrance led to the real burial shaft; the other was a deadly trap set centuries ago.
- **Next Lead:** Climb deeper into the bend where the pyramid's architecture twists.

### Level 07 — The Angle Breaks

**Canonical Spoken Lines (`data/dialogue_s1.json`):**
- `l7_jashu_brief` [open] **Jashu:** "The roof angle shifts here. Cracked pillars carry the whole weight."
- `l7_stone_whisper` [mid] **Stone Whisper:** "Count to forty-seven."
- `l7_jashu_linen` [action] **Jashu:** "Fresh torn cloth in a sealed shaft? Someone was here."
- `l7_nour_exit` [exit] **Nour:** "Daylight ahead. Meet Khaled and me at the Red Pyramid camp."

**Live Inline Script Lines (`scenes/levels/`):**
- **Jashu:** "The casing angle breaks right above this shaft. These cracked pillars are holding the entire upper seal." (`l7_jashu_brief.wav`)

**Post-Level Story Debrief — THE ANGLE BREAKS:**
- **What Happened:** Deep inside the shifting stone walls, you saw builders suddenly change the pyramid's slope mid-project. Someone panicked during construction and sealed something urgent below.
- **Next Lead:** Meet Nour and Old Khaled at the red dust camp to decode the inscription.

### Level 08 — Red Dust Workbench

**Canonical Spoken Lines (`data/dialogue_s1.json`):**
- `l8_nour_camp` [open] **Nour:** "Quiet night at last. Test the Cold-Weld bench before morning."
- `l8_khaled_tea` [open] **Old Khaled:** "Drink hot tea first. I am just an old farmer with a kettle."
- `l8_jashu_iron` [mid] **Jashu:** "Khaled, pass me that bare iron strip for the weld."
- `l8_khaled_refuse` [action] **Old Khaled:** "No. Keep raw iron away. Stiff fingers cannot touch old metal."
- `l8_nour_exit` [exit] **Nour:** "Red Pyramid sits east of camp. Go find Shard two."

**Live Inline Script Lines (`scenes/levels/`):**
- **Jashu:** "Khaled, pass me that bare iron bayonet strip for the weld." (`l8_jashu_iron.wav`)
- **Old Khaled:** "No, keep raw iron away from my hands. Stiff fingers cannot touch old metal." (`l8_khaled_refuse.wav`)
- **Nour:** "Quiet night finally. Test the Cold-Weld bench before we enter the Red Pyramid corbel halls." (`l8_nour_camp.wav`)
- **Old Khaled:** "Drink hot tea first, my boy. I am just the farmer who keeps the kettle warm." (`l8_khaled_tea.wav`)

**Post-Level Story Debrief — THE MAP TO RED STONE:**
- **What Happened:** Old Khaled kept the team steady while Nour pieced together the builder's notes. A matching seal waits inside the neighboring Red Pyramid.
- **Next Lead:** Enter the Red Pyramid's soaring corbelled halls and find Shard number two.

### Level 09 — Forty-Three Degrees

**Canonical Spoken Lines (`data/dialogue_s1.json`):**
- `l9_jashu_brief` [open] **Jashu:** "Tall red stone halls. Watch the upper ledges for snipers."
- `l9_jashu_mural` [mid] **Jashu:** "A hooded scribe leads a chained boy. The face is scraped off."
- `l9_jashu_shard2` [action] **Jashu:** "Shard two secured! Two more left before the eclipse."
- `l9_nour_exit` [exit] **Nour:** "Kareem moved heavy rigs south to Aswan quarry. Heading there now."

**Live Inline Script Lines (`scenes/levels/`):**
- **Jashu:** "Iron-red limestone soaring straight into the dark. Stay sharp for snipers in the upper corbel arches." (`l9_jashu_brief.wav`)

**Post-Level Story Debrief — SHARD OF RED STONE:**
- **What Happened:** You survived rolling tomb boulders and pendulum blades to claim Heart Scarab Shard number two. The mural confirms two eclipses were tracked across forty-seven days.
- **Next Lead:** Intercept Kareem's extraction crew at the Aswan granite quarry tonight.

### Level 10 — Aswan Quarry

**Canonical Spoken Lines (`data/dialogue_s1.json`):**
- `l10_jashu_brief` [open] **Jashu:** "That giant obelisk is cracked open. Follow the quartz line across."
- `l10_mid_crane` [mid] **Nour:** "Crane floodlights are sweeping the pit. Stay low behind steel blocks."
- `l10_nour_gunship` [action] **Nour:** "Gunship rig incoming! Watch the searchlight and shoot the rotor core!"
- `l10_jashu_down` [action] **Jashu:** "Gunship is down. Moving into the deep granite trench."
- `l10_nour_exit` [exit] **Nour:** "Kareem is just ahead in the canyon. Reload before dropping in."

**Live Inline Script Lines (`scenes/levels/`):**
- **Jashu:** "The Unfinished Obelisk is cracked right down the granite seam. Quartz sparks should light our way across." (`l10_jashu_brief.wav`)

**Post-Level Story Debrief — IRON WING DOWN:**
- **What Happened:** You grounded the Iron Wing gunship rig under the quarry floodlights. Captured radio chatter points to an illegal barge moving heavy pink granite down the Nile.
- **Next Lead:** Follow the granite trail before the river shipment disappears.

### Level 11 — Pink Stone Echo

**Canonical Spoken Lines (`data/dialogue_s1.json`):**
- `l11_jashu_brief` [open] **Jashu:** "Wet pink granite slopes down. Ricochet shots can clear corner cover."
- `l11_mid_ramp` [mid] **Nour:** "Loose granite overhead! Watch the rock ceiling above the trench."
- `l11_kareem_save` [action] **Kareem:** "Stop trusting Tariq's stories! That block almost crushed you. Stay back!"
- `l11_nour_exit` [exit] **Nour:** "Kareem shot the rock to save you. Reach the river dock."

**Live Inline Script Lines (`scenes/levels/`):**
- **Jashu:** "Wet granite ramps straight down into the trench. Angled walls should bounce a round around cover." (`l11_jashu_brief.wav`)
- **Kareem:** "Stop reading Tariq's fairy tales! That block would have flattened you. Stay out of Dahshur!" (`l11_kareem_save.wav`)
- **Nour:** "Wait... why did Kareem shoot the falling stone instead of you? Get to the Nile convoy dock!" (`l11_nour_exit.wav`)

**Post-Level Story Debrief — PINK STONE ECHO:**
- **What Happened:** Inside the flooded quarry ramp, Stone Recall revealed Kareem saving a trapped worker rather than killing him. His motives do not match the ruthless killer story.
- **Next Lead:** Board the granite barge moving downriver under cover of darkness.

### Level 12 — Barge on the Nile

**Canonical Spoken Lines (`data/dialogue_s1.json`):**
- `l12_jashu_brief` [open] **Jashu:** "Wet stone blocks Stone Recall. I need dry rock to check."
- `l12_mid_barge` [mid] **Nour:** "Use the center skiff to cross safely. Stay out of the water."
- `l12_jashu_lie` [action] **Jashu:** "That jacket was fake. My own memory lied to me."
- `l12_nour_exit` [exit] **Nour:** "Found a smelter kiln upriver. Keep your footing on deck."

**Live Inline Script Lines (`scenes/levels/`):**
- **Jashu:** "Wet stone blocks Stone Recall completely. Need dry deck granite to read the ambush." (`l12_jashu_brief.wav`)
- **Jashu:** "That jacket was painted over in my head... my own memory lied to me." (`l12_jashu_lie.wav`)

**Post-Level Story Debrief — LIES ON THE WATER:**
- **What Happened:** You cleared the moving Nile barge and broke another false memory on the deck. The stone was never meant for a museum; it matches the seal holding the eclipse tomb.
- **Next Lead:** Reach the quarry kilns where forged symbols are being burned onto new crates.

### Level 13 — Quarry Kiln

**Canonical Spoken Lines (`data/dialogue_s1.json`):**
- `l13_jashu_brief` [open] **Jashu:** "Auto turrets guard the kiln. Cold-Weld will jam their guns."
- `l13_mid_turret` [mid] **Nour:** "Follow the glowing floor cable to disable the smelter turret."
- `l13_nour_spell30b` [action] **Nour:** "Wait. Spell 30B on Shard two is carved backward."
- `l13_nour_exit` [exit] **Nour:** "Rail core secured. Head east into the granite shaft."

**Live Inline Script Lines (`scenes/levels/`):**
- **Jashu:** "Automated smelter turrets guarding the kiln. Cold-Weld should jam their barrels dead." (`l13_jashu_brief.wav`)
- **Nour:** "Look closely at the back of Shard number two. Spell thirty B is carved completely backward." (`l13_nour_spell30b.wav`)
- **Nour:** "Rail core salvaged. Watch the underground granite shaft east of the kiln." (`l13_nour_exit.wav`)

**Post-Level Story Debrief — SPELL 30B:**
- **What Happened:** Nour decoded a burnt papyrus marked Spell 30B near the firing kilns. It warns the Heart Scarab weighs truth against fear when the sky goes dark.
- **Next Lead:** Break into the granite prison cage holding the quarry witnesses.

### Level 14 — Granite Cage

**Canonical Spoken Lines (`data/dialogue_s1.json`):**
- `l14_jashu_brief` [open] **Jashu:** "Gate locked tight. Flip both switches or clear the hunters."
- `l14_mid_switches` [mid] **Nour:** "Two cell lock switches sit along the floor cables. Stay quiet."
- `l14_jashu_claws` [action] **Jashu:** "Fresh claw marks in sealed rock. Something inside is waking up."
- `l14_nour_exit` [exit] **Nour:** "Air shaft is open. Next stop is the Sinai cliffs."

**Live Inline Script Lines (`scenes/levels/`):**
- **Jashu:** "Portcullis sealed tight. Masked cult hunters are stalking strictly by sound in here." (`l14_jashu_brief.wav`)
- **Nour:** "Air shaft cleared! Next bearing leads straight into the Sinai cliffs." (`l14_nour_exit.wav`)
- **Jashu:** "Fresh claw scratches gouged inside solid sealed stone. Whatever made these is waking up." (`l14_jashu_claws.wav`)

**Post-Level Story Debrief — CLAW MARKS:**
- **What Happened:** You flipped the prison switches and found deep claw gouges scored inside solid granite. Something trapped in the dark wanted out long before Iron Wing arrived.
- **Next Lead:** Scale the high Sinai cliff road to reach the turquoise mines.

### Level 15 — Climb to Mefkat

**Canonical Spoken Lines (`data/dialogue_s1.json`):**
- `l15_jashu_brief` [open] **Jashu:** "High winds on these cliffs. Keep moving along the ridge."
- `l15_mid_ledge` [mid] **Nour:** "Iron Wing radar shows Captain Rashid waiting at the top."
- `l15_rashid_intro` [action] **Captain Rashid:** "Stand down! Dr. Tariq warned me you would lie your way here."
- `l15_rashid_fall` [action] **Captain Rashid:** "Count the days left. Ask Tariq who wrote the decree."
- `l15_nour_exit` [exit] **Nour:** "Rashid worked for Tariq. Cross the stone field to the mines."

**Live Inline Script Lines (`scenes/levels/`):**
- **Jashu:** "Eight hundred fifty meters up Serabit el-Khadim. Crosswinds are tearing right across the slabs." (`l15_jashu_brief.wav`)
- **Captain Rashid:** "Stand down, thief! Doctor Tariq warned me you would lie your way to the summit." (`l15_rashid_intro.wav`)
- **Captain Rashid:** "Wait... count how many days remain until the eclipse. Ask Tariq who wrote the decree." (`l15_rashid_fall.wav`)
- **Nour:** "Rashid was Tariq's own student! Push through the stelae field toward the turquoise mines." (`l15_nour_exit.wav`)

**Post-Level Story Debrief — DUEL AT MEFKAT:**
- **What Happened:** Rashid challenged you along the cliff ledge and fell after a brutal blade duel. Before collapsing, he whispered that Dr. Tariq already knew where the final shard sleeps.
- **Next Lead:** Cross the forest of standing stones toward the mine entrance.

### Level 16 — Forest of Stones

**Canonical Spoken Lines (`data/dialogue_s1.json`):**
- `l16_jashu_brief` [open] **Jashu:** "Tall standing stones everywhere. Snipers are hiding between the rows."
- `l16_khaled_tea` [mid] **Old Khaled:** "Bitter Sinai tea warms the chest before the mines. Drink up."
- `l16_jashu_vision` [action] **Jashu:** "Hold on. That tin mug flashed like a gold banquet cup."
- `l16_nour_exit` [exit] **Nour:** "Turquoise mine entry is just east. Watch your footing."

**Live Inline Script Lines (`scenes/levels/`):**
- **Jashu:** "Stelae packed shoulder to shoulder. Background spotters are watching through the narrow gaps." (`l16_jashu_brief.wav`)
- **Old Khaled:** "Bitter Sinai herb tea warms the chest before the mines, boy. Drink slowly." (`l16_khaled_tea.wav`)
- **Jashu:** "Whoa... why did that tin mug just flash like a golden banquet cup?" (`l16_jashu_vision.wav`)

**Post-Level Story Debrief — QUIET BEFORE DARK:**
- **What Happened:** Old Khaled poured tea beside the ancient stelae and warned you not to trust clean maps. A sudden vision showed shadows pouring out of the turquoise shafts.
- **Next Lead:** Enter the Proto-Sinaitic mines and secure Shard number three.

### Level 17 — The First Alphabet

**Canonical Spoken Lines (`data/dialogue_s1.json`):**
- `l17_jashu_brief` [open] **Jashu:** "Old alphabet letters carved in turquoise rock. Very clean cuts."
- `l17_mid_chasm` [mid] **Nour:** "Use the center trestle island to hop the collapsed track."
- `l17_jashu_ward_break` [action] **Jashu:** "Got Shard three! The seals cracked. Something wrapped is waking up!"
- `l17_jashu_miner_lie` [exit] **Jashu:** "Wall note says two lives paid for one eclipse. Run inside!"

**Live Inline Script Lines (`scenes/levels/`):**
- **Jashu:** "Proto-Sinaitic carvings etched into the mine wall... for Ba'alat, Lady of Turquoise." (`l17_jashu_brief.wav`)
- **Jashu:** "Shard number three! The alcove seals just cracked! Something wrapped in linen is moving!" (`l17_jashu_ward_break.wav`)
- **Jashu:** "Miner's wall note: a king paid two lives for one eclipse. Run for the Hathor cave shrine!" (`l17_jashu_miner_lie.wav`)

**Post-Level Story Debrief — THE WARD BREAKS:**
- **What Happened:** Claiming Shard number three shattered the ancient tomb ward and woke the Linen Husks. A miner's wall lie proved a king paid two lives for one eclipse.
- **Next Lead:** Sprint through the breached seal toward Hathor's cave shrine.

### Level 18 — Turquoise Cave

**Canonical Spoken Lines (`data/dialogue_s1.json`):**
- `l18_jashu_open` [open] **Jashu:** "Green turquoise glow lights the cave. Watch the ceiling crawlers."
- `l18_kareem_ally` [mid] **Kareem:** "Stop swinging at me! Back to back until these dead drop!"
- `l18_jashu_electrum` [action] **Jashu:** "Electrum welded clean. Even the loot chests bite down here."
- `l18_nour_exit` [exit] **Nour:** "Inner shrine ahead. Poison fumes are rising. Keep climbing fast!"

**Live Inline Script Lines (`scenes/levels/`):**
- **Nour:** "Inner shrine vault ahead. Fumes are rising fast, keep climbing!" (`l18_nour_exit.wav`)
- **Jashu:** "Electrum strip welded clean. Even mimic chests are biting back down here." (`l18_jashu_electrum.wav`)
- **Kareem:** "Stop swinging at me! Back to back until these waking dead drop!" (`l18_kareem_ally.wav`)

**Post-Level Story Debrief — UNLIKELY ALLY:**
- **What Happened:** Kareem stood beside you inside the turquoise cave to fight back the waking dead. He opened the inner electrum door and vowed to stop the ritual before dawn.
- **Next Lead:** Track the stolen keycard through the shattered seal corridors.

### Level 19 — The Broken Seal

**Canonical Spoken Lines (`data/dialogue_s1.json`):**
- `l19_jashu_brief` [open] **Jashu:** "Khopesh guards on both lanes. Use Weight Shift across the bridge."
- `l19_mid_portal` [mid] **Nour:** "Use the glowing portal to reach the rear lane guardian."
- `l19_jashu_keycard` [action] **Jashu:** "Shard four! These dead cultists hold Dr. Tariq's museum keycards."
- `l19_nour_exit` [exit] **Nour:** "Get to the summit Oath Stone now. A red storm is coming."

**Live Inline Script Lines (`scenes/levels/`):**
- **Jashu:** "Armored Khopesh Guardians on both lanes! Hold Weight Shift across the collapsing bridge." (`l19_jashu_brief.wav`)
- **Nour:** "Jashu, get to the summit Oath Stone now. A red sandstorm is closing over the shrine." (`l19_nour_exit.wav`)
- **Jashu:** "Heart Scarab Shard number four! Wait... these dead cultists carry Doctor Tariq's Cairo museum keycards." (`l19_jashu_keycard.wav`)

**Post-Level Story Debrief — NO TURNING BACK:**
- **What Happened:** You recovered the final access keycard as portals began humming across the mine floor. Everything points straight to the Oath Stone chamber at the heart of the ridge.
- **Next Lead:** Face Dr. Tariq and the truth behind the forty-seven day countdown.

### Level 20 — The Oath Stone

**Canonical Spoken Lines (`data/dialogue_s1.json`):**
- `l20_jashu_open` [open] **Jashu:** "Final climb in the red storm. Break the seals and finish this."
- `l20_mid_storm` [mid] **Nour:** "Kareem is waiting near the Oath Stone. Watch for mummies!"
- `l20_kareem_intro` [action] **Kareem:** "One last fight! Then touch that stone and learn the truth."
- `l20_oath_turn` [action] **Jashu:** "Kareem tried to save me. Tariq drugged my cup and framed him!"
- `l20_tariq_betray` [exit] **Dr. Tariq:** "Sorry, Jashu. You were never meant to remember. Sleep in the mountain."
- `l20_nour_finale` [exit] **Nour:** "Hold on, Jashu! Kareem and I are digging through the cave!"

**Live Inline Script Lines (`scenes/levels/`):**
- **Kareem:** "One last fight to the Oath Stone! Then test that rock before you swing again!" (`l20_kareem_intro.wav`)
- **Jashu:** "The Oath Stone... Kareem fought to save me. Tariq drugged the wine and wrote the death decree!" (`l20_oath_turn.wav`)
- **Dr. Tariq:** "Forgive me, Jashu. You were never meant to remember the real king. Sleep inside the mountain." (`l20_tariq_betray.wav`)
- **Nour:** "Jashu! Hold on! The cave mouth is sealed, but Kareem and I are digging through from the west ridge!" (`l20_nour_finale.wav`)

**Post-Level Story Debrief — SEASON I FINALE:**
- **What Happened:** Dr. Tariq showed his true hand beside the Oath Stone while storm clouds choked the eclipse sky. You survived the final duel, yet the cave seal cracked wide open beneath your feet.
- **Next Lead:** Season II awaits: Forty-Seven Days.

---

## 5. What We Have Developed So Far (Current Project State)

### Playable Content
- **Full Season 1 Campaign:** Levels 1–20 built, linked, and verified (`s1_l01_pier_nine.tscn` through `s1_l20_oath_stone.tscn`).
- **Core Player & Mechanics:** 2.5D dual-lane combat (`Z=0` / `Z=-4`), smooth 6–8 frame Jashu sprite atlas (`jashu_sheet.png`, `2048x2048`), wall-running (`wall_run` 6f), dodge-roll with afterimages, melee combo, pistol shooting & Gun Parry, Stone Recall + 3-step Mind Room Lie Breaker, and Weight Shift wall-run power.
- **Enemies (11 regular archetypes + 4 bosses):** Smuggler Melee, Iron Wing Rifleman, Iron Wing Shield Enforcer, Knife Flanker, Breacher Shotgun, Cultist Brute, Saboteur Grenadier, Scarab Swarm, Linen Husk, Tomb Crawler, Khopesh Guardian, plus Boss 1 Sand Warden (L5), Boss 2 Iron Wing Gunship Rig (L10), Boss 3 Captain Rashid (L15), and Boss 4 Kareem (L20).
- **Prince of Persia-Style Traps (5 reusable scenes + real art):** `FloorSpikeTrap`, `PendulumBladeTrap`, `CrumblingSlab`, `RollingBoulderTrap`, and `TimedPressurePlate` wired into L5, L6, L9, and L17 with 7 original copyright-free synthesized SFX WAVs.
- **Menus & Storytelling UI:** Sculpted 6-layer Eclipse Parallax Main Menu (hover-only molten gold arrow bar, 5 carved gold icons, mouse-tracking Mummy eyes, quit pop-out lunge scare), matching obsidian-gold Settings screen, 5-stage Intro + Field Dossier, and L1–L20 typed Chapter Story Debrief cards inside Level Complete.
- **Controls & Platforms:** PC keyboard/mouse plus direct-action Android touch controls (`LEFT/RIGHT`, `CYCLE`, single-tap `SHOOT`, zero virtual stick), F4 touch toggle, `gl_compatibility` renderer, max 4 active lights.
- **Builds Created Earlier:** Signed Android APK (`exports/android/jashu-tomb-of-the-eclipse.apk`, `116.39 MB`) and Web build deployed earlier to `jashuraj.github.io` alongside `the-game/` picker.
- **Note on 3D Model:** `assets/models/jashu_15k.glb` (`7.14 MB`, 15k tris, clean PBR textures) imports cleanly in Godot 4.7.2, **but has 0 bones and 0 animations**, so 2.5D animated Jashu (`jashu_sheet.png`) remains the live character.
- **Note on Pending Working File:** `data/levels/s1_l02.json` has an uncommitted local modification outside our recent commits; left untouched.

---

## 6. Future Plans (Low-Cost / Zero-Credit Roadmap)

### Phase A — Polish Season 1 To 10/10 (0 AI Credits)
1. **Unify Subtitle Text:** Load every `s1_l*.gd` spoken line directly from `data/dialogue_s1.json` so spoken text and VO match 100%.
2. **Real Voice Acting (Free):** Record Jashu, Tariq, Nour, Khaled, and Kareem lines on a phone mic in a quiet room to replace temporary TTS.
3. **Playtest Levels 1–5 End-to-End:** Log real bugs, pacing gaps, unfair jumps, and trap timings on paper; fix only real issues in code.
4. **Test Existing Android APK & Web Export:** Run on a real phone to check frame rate, touch button sizing, and text readability before publishing an updated build.
5. **Share With 5 Playtesters:** Watch where players get confused or smile; refine those exact beats.
6. **Camera Drama (Free):** Add quick pan/zoom cues for level openings, boss reveals, and the Level 20 Oath Stone turn.

### Phase B — Season 2: *Forty-Seven Days* (Levels 21–40 — Planned, Not Started)
- Public title remains strictly *Forty-Seven Days* (keep private twist concept strictly inside dev notes, never in menus).
- Picks up immediately after the Level 20 cliffhanger: Jashu trapped beneath the mountain while Nour and Kareem rescue him from the west ridge.
- Explores the mystery of the forty-seven day eclipse countdown, Dr. Tariq's true plan, and Old Khaled's connection to the iron relic.
- *Only start after Season 1 plays cleanly and feels finished.*

### Phase C — Season 3: *Twelve Hours of Silence* (Levels 41–60 — Planned, Not Started)
- Final eclipse climax wrapping the curse, Nesu-Nakht's legacy, and every character's arc.
- Optional future upgrade: swap 2.5D sprites for rigged 3D `.glb` characters only if time, budget, and animations justify the cost.
