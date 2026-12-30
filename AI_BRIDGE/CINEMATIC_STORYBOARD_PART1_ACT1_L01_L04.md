# Jashu: Tomb of the Eclipse — 16:9 Live-Action Cinematic Storyboard Prompt Pack (Part 1: Act I, Levels 01–04)

**Master Index:** [`AI_BRIDGE/CINEMATIC_STORYBOARD_16X9_MASTER_PACK.md`](CINEMATIC_STORYBOARD_16X9_MASTER_PACK.md)  
**Scope:** Act I (`L01` Rain on Pier Nine, `L02` Hall of Erased Faces, `L03` The Night Viaduct, `L04` The Auction Ship)  
**Coverage:** `23` Canonical Beats (`L01-B01`..`L04-B05`) expanded into **`70` Photorealistic 16:9 Shots** across **Batches 02, 03, and 04** (`<= 24` shots/batch)  
**Target Engine:** Nano Banana 3 in Google Flow (`16:9` widescreen, `1` primary generation slot per shot)

---

## Act I Summary & Canon Guardrails

| Batch ID | Levels & Beats Covered | Beat Count | Shot Count (`<= 24`) | Non-Negotiable Act I Canon Locks |
|---|---|---|---|---|
| **Batch 02** | `L01-B01`..`L01-B04` (`12`) + `L02-B01`..`L02-B04` (`12`) | `8` | **24** | `L01`: Crate 09 strictly sealed (`prop_crate_09.png`); **3 slow knocks** inside Crate 09 in hold (`L01-B03`/`B04` with Hold Worker); Tariq radio-only & helpful; Kareem offscreen; human security/Iron Wing only; ZERO undead. `L02` opens with Crate 09 sealed at Cairo Museum, Nour introduction, exterior-scan-only rule, and erased royal statues (`prop_museum_statue_erased.png`). |
| **Batch 03** | `L02-B05`..`L02-B09` (`15`) + `L03-B01`..`L03-B03` (`9`) | `8` | **24** | `L02`: Stone Recall incomplete whisper (`L02-B05`/`B06`, zero Kareem twist or Tariq betrayal); **EXACTLY 1 isolated knock** during Nour's exterior scan (`L02-B08`); end Q *"Who wanted this king to be forgotten?"*. `L03`: Crate 09 absent (`0` knocks); Cairo Metro Viaduct night chase; human Iron Wing raiders only. |
| **Batch 04** | `L03-B04`..`L03-B05` (`6`) + `L04-B01`..`L04-B05` (`16`) | `7` | **22** | `L03`: Manifest names Kareem's Nile barge; end Q *"Who is selling the king's secret tonight?"*. `L04`: Crate 09 absent (`0` knocks); **Shard 1 = honey-amber** translucent gemstone + gold-bronze winged scarab (`prop_shard_1.png`), clay tag Nesu-Nakht; Kareem drops stone and flees terrified (fear unexplained); Zodiac boat escape; end Q *"Why does Kareem fear this old stone?"*. |
| **TOTAL** | **`L01`–`L04` (`L01-B01`..`L04-B05`)** | **23** | **70** | **100% live-action photorealism; ZERO live `.webp` overwrites; ZERO protected legacy data access.** |

---

## Batch 02 — Act I Part A: Alexandria Pier Nine & Cairo Museum Arrival (`24` Shots)

**Assigned Beats:** `L01-B01`..`L01-B04` (`12` shots) + `L02-B01`..`L02-B04` (`12` shots) = **`24` Shots (`<= 24` cap)**

### Level 01 — Rain on Pier Nine (`L01-B01`..`L01-B04`, `12` Shots)

#### `S1-L01-B01-01` — `[ESTABLISHING]` Rain-Slick Pier Nine Approach
- **Parent Beat:** `L01-B01` (`assets/comics/season_1/level_01/opening_01.webp`) | **Role:** `ESTABLISHING`
- **Batch:** `Batch 02` (`1/24`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Wide Establishing
- **Camera / Lens:** ARRI Alexa 65, 35mm anamorphic, 16:9, f/2.8, low slow dolly-in across rain-pooled dock asphalt
- **Blocking & Action:** Rain-lashed Pier Nine stretches toward a dark iron cargo barge moored beside steel gantry cranes before dawn; Jashu walks frame left-of-center away from camera toward the ship's stern gangway, shoulders hunched against downpour.
- **Lighting & Color Grade:** Cold Mediterranean storm-blue key (`#3B5875`) countered by warm amber sodium dock lamps (`#FFB357`) reflecting across wet black tarmac and puddles.
- **Mood:** Tense, secretive, noir maritime thriller.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_01/s1_l01_b01_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_01/opening_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l1_pier_nine.png`, `@prop_ref`=`assets/sprites/props/prop_mooring_bollard.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_exact`=`raw_art/JASHU CONCEPT/JASHU EXACT.png`, `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 35mm anamorphic, f/2.8, subtle natural film grain. Match the nocturnal harbor layout, gantry cranes, and rain-drenched atmosphere of `@panel_ref` and `@bg_ref`, anchoring heavy wet iron `@prop_ref` with coiled hawser rope in the left foreground. STRICT FACE AND WARDROBE LOCK to `@jashu_exact`, `@jashu_face`, and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Alexandria Harbor at midnight in driving rain; Jashu strides purposefully along Pier Nine toward a dark moored cargo barge whose diesel exhaust churns mist into amber sodium floodlights.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L01-B01-02` — `[BEAT_CORE]` Kareem's Barge Preparing to Sail
- **Parent Beat:** `L01-B01` (`assets/comics/season_1/level_01/opening_01.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 02` (`2/24`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium-Wide Side Profile
- **Camera / Lens:** ARRI Alexa 65, 40mm anamorphic, 16:9, f/2.8, slow tracking pan right along dockside
- **Blocking & Action:** Jashu pauses beside stacked steel drums and cargo netting near the hull of the rust-streaked barge as crewmen cast off heavy deck lines on the upper rail in rain; Jashu shields his eyes, gauging the gangway and crane rigging.
- **Lighting & Color Grade:** Deep slate storm shadows (`#1C2B3B`), rain-streaked white work floodlights on the barge superstructure, warm sodium reflections rippling across harbor water.
- **Mood:** Urgent, atmospheric, countdown pressure before departure.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_01/s1_l01_b01_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_01/opening_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l1_pier_nine.png`, `@prop_ref`=`assets/sprites/props/prop_shipping_barrels.png`, `@prop_ref_2`=`assets/sprites/props/prop_crane_container_load.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_exact`=`raw_art/JASHU CONCEPT/JASHU EXACT.png`, `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Full Generation Prompt:**
  > Photorealistic live-action film frame, 16:9 widescreen, ARRI Alexa 65, 40mm anamorphic, f/2.8, natural rain mist and film grain. Adapt `@panel_ref` into live action against the harbor skyline of `@bg_ref`, placing wet rusted `@prop_ref` beside Jashu and suspended cargo container `@prop_ref_2` swaying from a dockside crane overhead. STRICT FACE AND WARDROBE LOCK to `@jashu_exact`, `@jashu_face`, and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Jashu stands three-quarters to camera, rain dripping off his wet leather collar and thick dark hair, eyes locked on the dark cargo barge preparing to sail before dawn.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L01-B01-03` — `[TENSION_INSERT]` Dockside Gate & Watchers
- **Parent Beat:** `L01-B01` (`assets/comics/season_1/level_01/opening_01.webp`) | **Role:** `TENSION_INSERT`
- **Batch:** `Batch 02` (`3/24`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Over-the-Shoulder Tight Medium
- **Camera / Lens:** ARRI Alexa 65, 65mm anamorphic, 16:9, f/2.0, shallow depth of field
- **Blocking & Action:** Over Jashu's rain-darkened leather shoulder, two distant armed deck guards in dark rain slickers patrol under a flickering bulkhead lamp along the barge rail while steam hisses from a dock vent pipe.
- **Lighting & Color Grade:** High-contrast chiaroscuro; razor-sharp cold blue rain streaks backlit by one warm amber wall lamp (`#FFA245`) in background.
- **Mood:** Watchful, hazardous, hostile perimeter.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_01/s1_l01_b01_03.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_01/opening_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l1_pier_nine.png`, `@prop_ref`=`assets/sprites/props/prop_dock_lamp_wall.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Full Generation Prompt:**
  > Photorealistic live-action thriller frame, 16:9 widescreen, ARRI Alexa 65, 65mm anamorphic, f/2.0, shallow depth of field. Grounded in `@panel_ref` and `@bg_ref` with wet industrial `@prop_ref` illuminating the distant steel bulkhead. STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Tight over-the-shoulder shot past Jashu's silver-studded left ear and wet dark bandana as he watches two silhouetted human dock guards sweep flashlights across the barge rail in heavy rain.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L01-B02-01` — `[TRAVEL_TRANSITION]` Radio Chirp Beneath the Pier Roof
- **Parent Beat:** `L01-B02` (`assets/comics/season_1/level_01/opening_02.webp`) | **Role:** `TRAVEL_TRANSITION`
- **Batch:** `Batch 02` (`4/24`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Close-Up
- **Camera / Lens:** ARRI Alexa 65, 50mm anamorphic, 16:9, f/2.0, steady push-in under corrugated awning
- **Blocking & Action:** Jashu ducks briefly under a dripping steel crane shelter near a mounted signal relay box; his gloved right hand raises a battered matte-black field radio to his chin as a green indicator LED blinks on.
- **Lighting & Color Grade:** Cool wet cyan-slate shelter shadows (`#293D52`) with subtle green radio-LED bounce (`#5CD685`) and distant harbor amber glow.
- **Mood:** Covert, focused, calm before contact.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_01/s1_l01_b02_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_01/opening_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l1_pier_nine.png`, `@prop_ref`=`assets/sprites/props/prop_signal_relay.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_exact`=`raw_art/JASHU CONCEPT/JASHU EXACT.png`, `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Full Generation Prompt:**
  > Photorealistic live-action film frame, 16:9 widescreen, ARRI Alexa 65, 50mm anamorphic, f/2.0, natural grain. Match the nighttime Pier Nine rain context of `@panel_ref` and `@bg_ref`, placing rusted industrial `@prop_ref` mounted on a wet concrete piling behind Jashu. STRICT FACE AND WARDROBE LOCK to `@jashu_exact`, `@jashu_face`, and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Jashu stands beneath a dripping corrugated pier overhang, raising a rugged handheld radio in his black fingerless-gloved hand, raindrops beading on his distressed brown leather jacket.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L01-B02-02` — `[BEAT_CORE]` Dr. Tariq's Radio Contract Briefing
- **Parent Beat:** `L01-B02` (`assets/comics/season_1/level_01/opening_02.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 02` (`5/24`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Close-Up (Remote Intercut — Cairo Study)
- **Camera / Lens:** ARRI Alexa 65, 50mm anamorphic, 16:9, f/2.0, locked tripod slightly below eye level
- **Blocking & Action:** Intercut to Dr. Tariq inside a quiet wood-paneled Cairo museum office at night; he leans beside a desk lamp holding a base-station radio handset, speaking calmly and authoritatively with measured concern, entirely helpful and composed.
- **Lighting & Color Grade:** Warm tungsten banker-lamp amber (`#E8A458`) against deep mahogany bookshelves and cool midnight window glass (`#1B2838`).
- **Mood:** Controlled, dignified, urgent mentorship.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_01/s1_l01_b02_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_01/opening_02.webp`, `@bg_ref`=`assets/sprites/ui/loading/loading_l01.jpg`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@tariq_face`=`assets/sprites/ui/tariq_portrait.png`, `@tariq_master`=`raw_art/photorealistic_masters/ref_tariq_master.png`
- **Immutable Character Consistency Block(s):**
  - **Dr. Tariq:** Refined Egyptian museum director, late-50s, sharp thoughtful features, grey-streaked swept-back hair, neat salt-and-pepper trimmed beard, thin round wire-rim eyeglasses; tailored olive-brown trench coat over dusty-rose burgundy collared button shirt, worn brown leather crossbody satchel, dark slacks, polished brown leather shoes.
- **Full Generation Prompt:**
  > Photorealistic live-action drama frame, 16:9 widescreen, ARRI Alexa 65, 50mm anamorphic, f/2.0, crisp film grain. Translate the radio-briefing beat of `@panel_ref` into an authentic live-action intercut matching the moody nocturnal tone of `@bg_ref`. STRICT FACE AND WARDROBE LOCK to `@tariq_face` and `@tariq_master`: Refined Egyptian museum director, late-50s, sharp thoughtful features, grey-streaked swept-back hair, neat salt-and-pepper trimmed beard, thin round wire-rim eyeglasses; tailored olive-brown trench coat over dusty-rose burgundy collared button shirt, worn brown leather crossbody satchel, dark slacks, polished brown leather shoes. Inside a dark wood-lined Cairo office lit by a single warm brass desk lamp, Dr. Tariq holds a corded VHF radio microphone near his mouth, speaking with calm, urgent professionalism and genuine mentorship while rain streaks the tall window behind him.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L01-B02-03` — `[REACTION_REVERSE]` Jashu Receives the Target Order
- **Parent Beat:** `L01-B02` (`assets/comics/season_1/level_01/opening_02.webp`) | **Role:** `REACTION_REVERSE`
- **Batch:** `Batch 02` (`6/24`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Tight Close-Up
- **Camera / Lens:** ARRI Alexa 65, 85mm anamorphic, 16:9, f/1.8, subtle handheld breathing
- **Blocking & Action:** Tight close-up on Jashu back at Pier Nine listening intently to the radio pressed to his ear; his brow narrows slightly at the warning of rival thieves, jaw set, eyes flicking toward the barge crane.
- **Lighting & Color Grade:** Wet slate-blue rain key on cheek and silver ear stud, warm amber bokeh dock lights blurred across dark harbor background.
- **Mood:** Sharp, focused, accepting the risk.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_01/s1_l01_b02_03.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_01/opening_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l1_pier_nine.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_exact`=`raw_art/JASHU CONCEPT/JASHU EXACT.png`, `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Full Generation Prompt:**
  > Photorealistic live-action film close-up, 16:9 widescreen, ARRI Alexa 65, 85mm anamorphic, f/1.8, shallow depth of field, subtle film grain. Match the Pier Nine rain night atmosphere of `@panel_ref` and `@bg_ref`. STRICT FACE AND WARDROBE LOCK to `@jashu_exact`, `@jashu_face`, and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Tight 85mm portrait of Jashu listening to his handheld radio in pouring rain, rainwater glistening on skin and charcoal bandana, dark brown eyes focused intently off-frame toward the cargo ship.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L01-B03-01` — `[TRAVEL_TRANSITION]` Slipping into the Barge Cargo Hold
- **Parent Beat:** `L01-B03` (`assets/comics/season_1/level_01/opening_03.webp`) | **Role:** `TRAVEL_TRANSITION`
- **Batch:** `Batch 02` (`7/24`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium-Wide Low-Angle
- **Camera / Lens:** ARRI Alexa 65, 28mm anamorphic, 16:9, f/2.8, slow crane-down from hatch ladder
- **Blocking & Action:** Jashu climbs silently down a wet steel ladder into the creaking timber-and-ribbed-iron cargo hold of Kareem's barge; water drips from his leather jacket as overhead chain lanterns sway gently.
- **Lighting & Color Grade:** Dim warm oil-lantern tungsten pools (`#D98A3A`) slicing through cool damp blue-grey hull shadows (`#182430`).
- **Mood:** Claustrophobic, creaking timber suspense.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_01/s1_l01_b03_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_01/opening_03.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l01_cargo_hold_interior.png`, `@prop_ref`=`assets/sprites/props/prop_hanging_lantern.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_exact`=`raw_art/JASHU CONCEPT/JASHU EXACT.png`, `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Full Generation Prompt:**
  > Photorealistic live-action film frame, 16:9 widescreen, ARRI Alexa 65, 28mm anamorphic, f/2.8, natural film grain. Match the enclosed wooden ship hold architecture of `@panel_ref` and `@bg_ref`, lit by swaying iron `@prop_ref` overhead. STRICT FACE AND WARDROBE LOCK to `@jashu_exact`, `@jashu_face`, and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Jashu steps quietly off a wet steel rung onto damp cargo-hold floorboards amid lashed timber crates and tarps, peering into the shadowed hold.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L01-B03-02` — `[BEAT_CORE]` Sealed Crate 09 Under the Swaying Lantern
- **Parent Beat:** `L01-B03` (`assets/comics/season_1/level_01/opening_03.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 02` (`8/24`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Two-Shot / Relic Reveal (Gameplay Bridge)
- **Camera / Lens:** ARRI Alexa 65, 35mm anamorphic, 16:9, f/2.4, slow measured push-in
- **Blocking & Action:** In the center of the cargo hold, chained beneath a swaying lantern, sits the heavy riveted dark-iron Crate 09 strictly sealed with twin padlocks and an intact seam; a fearful Hold Worker stands back clutching a yellow industrial lantern, warning Jashu away as Jashu freezes mid-step.
- **Lighting & Color Grade:** Warm swaying lantern amber (`#E59A42`) carving out the pitted iron rivets of Crate 09; cool flashlight beam from the worker's yellow lantern cutting across dusty air.
- **Mood:** Uncanny dread, sudden stillness.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_01/s1_l01_b03_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_01/opening_03.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l01_cargo_hold_interior.png`, `@prop_ref`=`assets/sprites/props/prop_crate_09.png`, `@prop_ref_2`=`assets/sprites/props/prop_hanging_lantern.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@worker_master`=`raw_art/photorealistic_masters/ref_hold_worker_master.png`, `@worker_sheet`=`assets/sprites/npcs/hold_worker_sheet.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
  - **Hold Worker:** Lean tired Egyptian laborer, mid-30s, dark charcoal knit beanie cap, short stubble, exhausted dark eyes; brown plaid flannel shirt under worn olive-grey work vest, dusty dark cargo trousers, worn brown boots, heavy yellow industrial lantern flashlight.
- **Full Generation Prompt:**
  > Photorealistic live-action film frame, 16:9 widescreen, ARRI Alexa 65, 35mm anamorphic, f/2.4, natural film grain. Match the dark timber ship hold of `@panel_ref` and `@bg_ref`, lit by swaying `@prop_ref_2`. Place `@prop_ref` center-left as a completely sealed heavy dark riveted iron chest with two locked iron padlocks, verdigris bronze corner brackets, blank riveted center plate, and zero lid gap or crack. STRICT FACE AND WARDROBE LOCK: bind Jashu to `@jashu_face` and `@jashu_master` (Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots) and bind the fearful laborer on frame right to `@worker_master` and `@worker_sheet` (Lean tired Egyptian laborer, mid-30s, dark charcoal knit beanie cap, short stubble, exhausted dark eyes; brown plaid flannel shirt under worn olive-grey work vest, dusty dark cargo trousers, worn brown boots, heavy yellow industrial lantern flashlight). The terrified worker holds up one warning hand while backing away from the sealed iron chest as Jashu steps cautiously closer.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L01-B03-03` — `[TENSION_INSERT]` Three Slow Knocks Inside the Sealed Iron
- **Parent Beat:** `L01-B03` (`assets/comics/season_1/level_01/opening_03.webp`) | **Role:** `TENSION_INSERT`
- **Batch:** `Batch 02` (`9/24`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Extreme Close-Up Insert
- **Camera / Lens:** ARRI Alexa 65, 85mm macro anamorphic, 16:9, f/2.0, razor-thin focus plane
- **Blocking & Action:** Jashu's gloved hand hovers an inch above the locked iron padlock and sealed lid seam of Crate 09 as three slow, heavy internal knocks rattle invisible dust grains off the dark iron lid without shifting or opening the seal.
- **Lighting & Color Grade:** Warm flickering lantern rim skimming across cold wet iron texture, dark bronze patina, and black tactical glove weave.
- **Mood:** Spine-chilling mystery, locked-box tension.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_01/s1_l01_b03_03.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_01/opening_03.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l01_cargo_hold_interior.png`, `@prop_ref`=`assets/sprites/props/prop_crate_09.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Full Generation Prompt:**
  > Photorealistic live-action macro film insert, 16:9 widescreen, ARRI Alexa 65, 85mm anamorphic, f/2.0, ultra-sharp material detail, subtle film grain. Match `@panel_ref` and `@bg_ref` hold ambiance, focusing tightly on `@prop_ref` strictly closed and intact with twin locked padlocks, riveted straps, and zero hinge gap. STRICT WARDROBE AND FACE LOCK to `@jashu_face` and `@jashu_master` (Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots). Jashu's black fingerless-gloved fingers hover motionless just above the vibrating iron lid of the sealed box as tiny specks of dry rust dust jump off the cold metal from three slow internal knocks, his blurred face behind the chest frozen in disbelief.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L01-B04-01` — `[BEAT_CORE]` Jashu Commits Before the Barge Sails
- **Parent Beat:** `L01-B04` (`assets/comics/season_1/level_01/opening_04.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 02` (`10/24`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Action Shot
- **Camera / Lens:** ARRI Alexa 65, 35mm anamorphic, 16:9, f/2.4, whip-tilt up onto Jashu
- **Blocking & Action:** Ignoring the knock's temptation to pry the locks, Jashu hooks heavy canvas extraction straps onto Crate 09's side handles while red harbor klaxon lights begin flashing along the bulkhead; the Hold Worker retreats up the companionway.
- **Lighting & Color Grade:** Red emergency alarm wash (`#D93B32`) pulsing over warm lantern gold and cold wet steel deck shadows.
- **Mood:** High-stakes resolve, alarm escalation.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_01/s1_l01_b04_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_01/opening_04.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l01_cargo_hold_interior.png`, `@prop_ref`=`assets/sprites/props/prop_crate_09.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_exact`=`raw_art/JASHU CONCEPT/JASHU EXACT.png`, `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Full Generation Prompt:**
  > Photorealistic live-action action frame, 16:9 widescreen, ARRI Alexa 65, 35mm anamorphic, f/2.4, natural grain. Grounded in `@panel_ref` and `@bg_ref`, keeping `@prop_ref` strictly sealed and chained on deck with twin padlocks intact. STRICT FACE AND WARDROBE LOCK to `@jashu_exact`, `@jashu_face`, and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Red bulkhead warning lamps pulse across Jashu's determined face as he cinches heavy nylon hoisting straps around the sealed dark iron chest, preparing to haul it out before the barge sails.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L01-B04-02` — `[GAMEPLAY_BRIDGE]` Rain-Swept Deck Chase Through Iron Wing Raiders
- **Parent Beat:** `L01-B04` (`assets/comics/season_1/level_01/opening_04.webp`) | **Role:** `GAMEPLAY_BRIDGE`
- **Batch:** `Batch 02` (`11/24`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Dynamic Tracking Wide-Medium
- **Camera / Lens:** ARRI Alexa 65, 28mm anamorphic, 16:9, f/2.8, low-angle Steadicam sprint alongside Jashu
- **Blocking & Action:** On the wet open loading deck in driving rain, Jashu sprints past steel containers using a wheeled hand-truck bearing strapped sealed Crate 09 while two masked Iron Wing knife raiders rush from shipping crates to intercept him; human mercenaries only.
- **Lighting & Color Grade:** Storm-blue rain streaks (`#36516E`), amber floodlight flares on wet steel deck, muted crimson scarf accents on raiders.
- **Mood:** Kinetic, urgent, wet-dock combat chase.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_01/s1_l01_b04_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_01/opening_04.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l1_pier_nine.png`, `@prop_ref`=`assets/sprites/props/prop_crate_09.png`, `@prop_ref_2`=`assets/sprites/props/prop_crane_container_load.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@raider_face`=`assets/sprites/ui/knife_flanker_portrait.png`, `@raider_master`=`raw_art/photorealistic_masters/ref_knife_flanker_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
  - **Knife Flanker / Iron Wing Raider:** Hooded mercenary raider, lean athletic build, sharp menacing dark eyes visible above a deep crimson-maroon cloth scarf masking nose and mouth, dark charcoal hooded tactical jacket, combat harness, dark knuckle gloves, twin silver combat knives, dark tactical trousers and boots.
- **Full Generation Prompt:**
  > Photorealistic live-action thriller action shot, 16:9 widescreen, ARRI Alexa 65, 28mm anamorphic, f/2.8, dynamic motion droplets, natural film grain. Match the rainy Pier Nine deck and shipping containers of `@panel_ref`, `@bg_ref`, and `@prop_ref_2`, with strapped sealed `@prop_ref` secured upright on a steel cargo dolly. STRICT FACE AND WARDROBE LOCK: bind Jashu to `@jashu_face` and `@jashu_master` (Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots) and bind the charging human mercenary attackers to `@raider_face` and `@raider_master` (Hooded mercenary raider, lean athletic build, sharp menacing dark eyes visible above a deep crimson-maroon cloth scarf masking nose and mouth, dark charcoal hooded tactical jacket, combat harness, dark knuckle gloves, twin silver combat knives, dark tactical trousers and boots). Jashu pivots mid-stride on wet steel deck plating, drawing his revolver while shielding the strapped iron chest as two hooded raiders vault over dockside cargo in pouring midnight rain.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L01-B04-03` — `[REACTION_REVERSE]` Sealed Van Extraction & Unanswered Question
- **Parent Beat:** `L01-B04` (`assets/comics/season_1/level_01/opening_04.webp`) | **Role:** `REACTION_REVERSE`
- **Batch:** `Batch 02` (`12/24`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Two-Shot / Reverse Tail-Gate Frame
- **Camera / Lens:** ARRI Alexa 65, 50mm anamorphic, 16:9, f/2.4, slow dolly backward as van doors close
- **Blocking & Action:** Inside the dim rear cargo bay of the waiting Cairo extraction van, sealed Crate 09 sits lashed to floor rings; Jashu stands half-in the rain outside the rear doors, one hand resting on the cold iron chest, looking back toward the dark receding harbor as the barge casts off, pondering: *"Why is something knocking inside the box?"*
- **Lighting & Color Grade:** Warm dome light inside van (`#F2B866`) framing Jashu in silhouette edge against cold blue harbor rain and taillights (`#D64B3A`).
- **Mood:** Lingering unease, unresolved mystery.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_01/s1_l01_b04_03.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_01/opening_04.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l1_pier_nine.png`, `@prop_ref`=`assets/sprites/props/prop_escape_van.png`, `@prop_ref_2`=`assets/sprites/props/prop_crate_09.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_exact`=`raw_art/JASHU CONCEPT/JASHU EXACT.png`, `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Full Generation Prompt:**
  > Photorealistic live-action film frame, 16:9 widescreen, ARRI Alexa 65, 50mm anamorphic, f/2.4, natural film grain. Grounded in `@panel_ref`, `@bg_ref`, and extraction van `@prop_ref`, with `@prop_ref_2` securely strapped inside the open rear cargo bay completely sealed with twin padlocks intact. STRICT FACE AND WARDROBE LOCK to `@jashu_exact`, `@jashu_face`, and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Rain drips from Jashu's soaked leather jacket as he pauses inside the open rear doors of the extraction van, one gloved hand resting thoughtfully on the sealed iron chest while staring back toward the dark departing barge at Pier Nine.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

---

### Level 02 — Hall of Erased Faces (Part A: `L02-B01`..`L02-B04`, `12` Shots)

#### `S1-L02-B01-01` — `[ESTABLISHING]` Dawn Arrival at Cairo Museum
- **Parent Beat:** `L02-B01` (`assets/comics/season_1/level_02/opening_01.webp`) | **Role:** `ESTABLISHING`
- **Batch:** `Batch 02` (`13/24`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Wide Architectural Establishing
- **Camera / Lens:** ARRI Alexa 65, 24mm anamorphic, 16:9, f/4.0, gentle rising crane shot across museum courtyard
- **Blocking & Action:** Crisp morning sunlight washes over neoclassical sandstone colonnades and the grand service courtyard of the Cairo Museum; an unmarked flatbed transport truck backs slowly toward the stone loading ramp carrying Crate 09 lashed under heavy canvas.
- **Lighting & Color Grade:** Clear early-morning Cairo golden hour (`#F4C98A`) casting long cool slate shadows (`#4D5D70`) across limestone flagstones.
- **Mood:** Daylight contrast to Pier Nine, institutional gravity.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_02/s1_l02_b01_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_02/opening_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l2_cairo_museum.png`, `@prop_ref`=`assets/sprites/props/prop_crate_09.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** None (environment/prop establishing shot)
- **Immutable Character Consistency Block(s):**
  - None — environment/prop establishing shot.
- **Full Generation Prompt:**
  > Photorealistic live-action architectural film shot, 16:9 widescreen, ARRI Alexa 65, 24mm anamorphic, f/4.0, crisp natural film grain. Match the grand Cairo Museum limestone architecture and vaulted skylights of `@panel_ref` and `@bg_ref`. On the rear deck of a dusty utility flatbed truck backing into the stone courtyard, `@prop_ref` sits strapped and strictly sealed with twin padlocks intact, partially uncovered from tarp. Clean morning sunlight pours over weathered limestone arches, dusty palm shadows, and quiet museum workers waiting at the heavy bronze loading doors.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L02-B01-02` — `[BEAT_CORE]` Sealed Crate 09 Enters the Grand Skylight Hall
- **Parent Beat:** `L02-B01` (`assets/comics/season_1/level_02/opening_01.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 02` (`14/24`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Wide-Medium Interior Tracking
- **Camera / Lens:** ARRI Alexa 65, 35mm anamorphic, 16:9, f/2.8, smooth backward Steadicam lead
- **Blocking & Action:** Jashu walks beside a heavy steel hydraulic pallet cart rolling sealed Crate 09 across polished marble beneath the soaring vaulted glass skylight of the Cairo Museum gallery, flanked by towering limestone pharaoh statues.
- **Lighting & Color Grade:** Soft diffused morning daylight (`#E9DEC8`) pouring from overhead iron skylights, dust motes suspended in sunbeams over cool stone floor reflections.
- **Mood:** Reverent, quiet before opening the archive, false sense of completion.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_02/s1_l02_b01_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_02/opening_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l2_cairo_museum.png`, `@prop_ref`=`assets/sprites/props/prop_crate_09.png`, `@prop_ref_2`=`assets/sprites/props/prop_museum_statue.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_exact`=`raw_art/JASHU CONCEPT/JASHU EXACT.png`, `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Full Generation Prompt:**
  > Photorealistic live-action film frame, 16:9 widescreen, ARRI Alexa 65, 35mm anamorphic, f/2.8, natural film grain. Match the grand vaulted Cairo Museum hall of `@panel_ref` and `@bg_ref`, lining the stone gallery with towering carved `@prop_ref_2` monuments while `@prop_ref` rolls along on a low steel transport dolly, strictly sealed with twin padlocks intact. STRICT FACE AND WARDROBE LOCK to `@jashu_exact`, `@jashu_face`, and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Jashu walks attentively beside the iron chest through shafts of dusty morning sunlight, one hand resting lightly on his backpack strap.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L02-B01-03` — `[TENSION_INSERT]` Unbroken Iron Seal Under Museum Daylight
- **Parent Beat:** `L02-B01` (`assets/comics/season_1/level_02/opening_01.webp`) | **Role:** `TENSION_INSERT`
- **Batch:** `Batch 02` (`15/24`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Close-Up Insert
- **Camera / Lens:** ARRI Alexa 65, 75mm anamorphic, 16:9, f/2.2, slow slide past foreground statue plinth
- **Blocking & Action:** The heavy steel service-lift cage doors (`prop_archive_lift.png`) rattle down as sealed Crate 09 settles inside the storage lift; Jashu watches the untouched padlocks in the warm tungsten lift light before descending below the museum.
- **Lighting & Color Grade:** Transition from bright cool museum skylight behind Jashu to dim warm industrial tungsten (`#D89B54`) inside the iron elevator cage.
- **Mood:** Descent into buried secrets.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_02/s1_l02_b01_03.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_02/opening_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l2_cairo_museum.png`, `@prop_ref`=`assets/sprites/props/prop_archive_lift.png`, `@prop_ref_2`=`assets/sprites/props/prop_crate_09.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Full Generation Prompt:**
  > Photorealistic live-action film frame, 16:9 widescreen, ARRI Alexa 65, 75mm anamorphic, f/2.2, natural film grain. Grounded in `@panel_ref` and `@bg_ref`, framing the heavy steel freight cage `@prop_ref` holding strictly sealed `@prop_ref_2` with intact padlocks. STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Jashu stands beside the freight lift grating looking down at the quiet iron chest as warm tungsten elevator lights flicker on for the descent to the lower wing.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L02-B02-01` — `[TRAVEL_TRANSITION]` Entering the Lower Storage Wing
- **Parent Beat:** `L02-B02` (`assets/comics/season_1/level_02/opening_02.webp`) | **Role:** `TRAVEL_TRANSITION`
- **Batch:** `Batch 02` (`16/24`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium-Wide Establishing
- **Camera / Lens:** ARRI Alexa 65, 35mm anamorphic, 16:9, f/2.8, lateral dolly along workbench aisle
- **Blocking & Action:** Inside the vaulted limestone storage wing below Cairo Museum, Nour stands at an archival steel-and-wood workbench laying out portable acoustic probes and calipers beside ancient wooden crates; she turns toward the archway as Jashu arrives with Crate 09.
- **Lighting & Color Grade:** Cool subterranean fluorescent-and-stone ambient (`#5B6E7D`) balanced by warm desk task lamps (`#F2B463`) over the workbench.
- **Mood:** Methodical, grounded scientific curiosity.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_02/s1_l02_b02_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_02/opening_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l2_cairo_museum.png`, `@prop_ref`=`assets/sprites/props/prop_workbench.png`, `@prop_ref_2`=`assets/sprites/props/prop_ancient_crate.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`
- **Immutable Character Consistency Block(s):**
  - **Nour:** Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.
- **Full Generation Prompt:**
  > Photorealistic live-action film frame, 16:9 widescreen, ARRI Alexa 65, 35mm anamorphic, f/2.8, crisp natural grain. Match the museum lower storage wing of `@panel_ref` and `@bg_ref`, featuring heavy timber `@prop_ref` cluttered with brass calipers and field sensors beside stacked `@prop_ref_2`. STRICT FACE AND WARDROBE LOCK to `@nour_face` and `@nour_master`: Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots. Nour turns sharply toward the stone corridor entrance, analytical dark eyes sizing up the newcomer as warm task-lamp light catches her teal denim jacket and leather satchel.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L02-B02-02` — `[BEAT_CORE]` Nour & Jashu Meet Over Crate 09
- **Parent Beat:** `L02-B02` (`assets/comics/season_1/level_02/opening_02.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 02` (`17/24`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Two-Shot
- **Camera / Lens:** ARRI Alexa 65, 50mm anamorphic, 16:9, f/2.2, balanced eye-level profile two-shot across Crate 09
- **Blocking & Action:** Nour stands on the right beside the workbench, chin slightly lifted and composed ("Nour. Field engineering. I'm responsible for the scan."); Jashu stands opposite on the left with arms loosely folded near the strapped Crate 09, guarded yet curious ("Depends who's asking.").
- **Lighting & Color Grade:** Warm overhead storage work-lamp (`#EAB364`) splitting cleanly across both faces against cool limestone shelving (`#3C4A57`).
- **Mood:** Sharp, professional sparring, instant mutual competence.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_02/s1_l02_b02_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_02/opening_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l2_cairo_museum.png`, `@prop_ref`=`assets/sprites/props/prop_crate_09.png`, `@prop_ref_2`=`assets/sprites/props/prop_workbench.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
  - **Nour:** Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.
- **Full Generation Prompt:**
  > Photorealistic live-action film frame, 16:9 widescreen, ARRI Alexa 65, 50mm anamorphic, f/2.2, natural film grain. Adapt `@panel_ref` in the limestone storage wing of `@bg_ref` with wooden `@prop_ref_2` and strictly sealed `@prop_ref` resting between them with twin padlocks intact. STRICT FACE AND WARDROBE LOCK: bind Jashu on frame left to `@jashu_face` and `@jashu_master` (Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots) and bind Nour on frame right to `@nour_face` and `@nour_master` (Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots). The two face each other calmly over the dark riveted chest, Nour confident and direct as she introduces herself, Jashu dry and observant.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L02-B02-03` — `[REACTION_REVERSE]` Nour's Analytical Eye on Jashu
- **Parent Beat:** `L02-B02` (`assets/comics/season_1/level_02/opening_02.webp`) | **Role:** `REACTION_REVERSE`
- **Batch:** `Batch 02` (`18/24`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Over-the-Shoulder Close-Up
- **Camera / Lens:** ARRI Alexa 65, 85mm anamorphic, 16:9, f/1.8, shallow focus over Jashu's shoulder onto Nour
- **Blocking & Action:** Over Jashu's blurred brown leather shoulder, Nour glances briefly down toward the sealed iron chest and back up into Jashu's eyes, her gloved fingers resting on a brass scanning caliper.
- **Lighting & Color Grade:** Soft warm tungsten key on Nour's oval olive face, natural catchlight in intelligent dark brown eyes, cool stone archive shadows behind her.
- **Mood:** Assessing, sharp, independent agency.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_02/s1_l02_b02_03.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_02/opening_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l2_cairo_museum.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`, `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Nour:** Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Full Generation Prompt:**
  > Photorealistic live-action reverse close-up, 16:9 widescreen, ARRI Alexa 65, 85mm anamorphic, f/1.8, shallow depth of field, film grain. Match the museum storage lighting of `@panel_ref` and `@bg_ref`. STRICT FACE AND WARDROBE LOCK: bind Nour in crisp sharp focus to `@nour_face` and `@nour_master` (Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots) and bind Jashu's soft-focus foreground shoulder and charcoal bandana edge to `@jashu_face` and `@jashu_master` (Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots). Nour regards Jashu with composed engineering poise, wispy dark strands framing her face under warm storage light.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L02-B03-01` — `[TENSION_INSERT]` Exterior-Scan-Only Seal Inspection
- **Parent Beat:** `L02-B03` (`assets/comics/season_1/level_02/opening_03.webp`) | **Role:** `TENSION_INSERT`
- **Batch:** `Batch 02` (`19/24`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Close-Up Detail
- **Camera / Lens:** ARRI Alexa 65, 65mm anamorphic, 16:9, f/2.4, slow horizontal pan along front iron plate
- **Blocking & Action:** Nour's hand lifts a brass field flashlight beam across the two heavy locked iron padlocks and blank riveted front plaque of Crate 09 without touching the clasps, inspecting the outer seal integrity.
- **Lighting & Color Grade:** Crisp golden flashlight cone (`#FFD48A`) raking across dark forged iron rivets, oxidized verdigris corners, and brushed slate storage shadows.
- **Mood:** Careful restraint, respect for the seal.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_02/s1_l02_b03_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_02/opening_03.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l2_cairo_museum.png`, `@prop_ref`=`assets/sprites/props/prop_crate_09.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`
- **Immutable Character Consistency Block(s):**
  - **Nour:** Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.
- **Full Generation Prompt:**
  > Photorealistic live-action close-up, 16:9 widescreen, ARRI Alexa 65, 65mm anamorphic, f/2.4, natural film grain. Grounded in `@panel_ref` and `@bg_ref`, showcasing `@prop_ref` strictly closed with twin iron padlocks, riveted vertical straps, and zero lid gap. STRICT WARDROBE AND FACE LOCK to `@nour_face` and `@nour_master` (Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots). Nour sweeps a handheld brass flashlight beam carefully across the unmarred iron seal and padlocks without touching them, her teal denim cuff visible at frame edge.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L02-B03-02` — `[BEAT_CORE]` One Condition: Never Loosen the Outer Seal
- **Parent Beat:** `L02-B03` (`assets/comics/season_1/level_02/opening_03.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 02` (`20/24`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Two-Shot
- **Camera / Lens:** ARRI Alexa 65, 40mm anamorphic, 16:9, f/2.4, slow circular arc around workbench
- **Blocking & Action:** Nour straightens up beside the sealed Crate 09 holding a rolled museum blueprint scroll, stating plainly: *"I was told not to open it. Not even to loosen the outer seal."* Jashu nods firmly from across the table: *"Good. That's the only instruction I was given."*
- **Lighting & Color Grade:** Balanced warm practical workbench glow (`#EBB163`) against cool archival blue-grey racks (`#384857`).
- **Mood:** Shared pact, quiet intrigue.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_02/s1_l02_b03_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_02/opening_03.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l2_cairo_museum.png`, `@prop_ref`=`assets/sprites/props/prop_crate_09.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`
- **Immutable Character Consistency Block(s):**
  - **Nour:** Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Full Generation Prompt:**
  > Photorealistic live-action film frame, 16:9 widescreen, ARRI Alexa 65, 40mm anamorphic, f/2.4, crisp grain. Translate `@panel_ref` inside the museum storage room of `@bg_ref`, keeping strictly sealed `@prop_ref` centered on the table with intact padlocks. STRICT FACE AND WARDROBE LOCK: bind Nour to `@nour_face` and `@nour_master` (Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots) and bind Jashu to `@jashu_face` and `@jashu_master` (Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots). Nour holds a rolled architectural scroll near her satchel while setting the strict outer-seal rule; Jashu leans slightly forward, agreeing with focused intensity.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L02-B03-03` — `[TRAVEL_TRANSITION]` Unlocking the Lower Archive Corridor
- **Parent Beat:** `L02-B03` (`assets/comics/season_1/level_02/opening_03.webp`) | **Role:** `TRAVEL_TRANSITION`
- **Batch:** `Batch 02` (`21/24`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Wide Tracking Back-Follow
- **Camera / Lens:** ARRI Alexa 65, 28mm anamorphic, 16:9, f/2.8, Steadicam following behind Nour and Jashu
- **Blocking & Action:** Leaving Crate 09 locked under storage lock-and-key behind them, Nour pulls a heavy steel archive door open into the deeper subterranean limestone vault; Jashu follows close behind, unclipping his flashlight as dust drifts out of the dark hall.
- **Lighting & Color Grade:** Cool subterranean vault darkness ahead (`#1A222B`) contrasted by warm amber storage corridor light spilling behind their silhouettes.
- **Mood:** Stepping beyond the official archive into buried history.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_02/s1_l02_b03_03.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_02/opening_03.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l2_cairo_museum.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`, `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Nour:** Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Full Generation Prompt:**
  > Photorealistic live-action film frame, 16:9 widescreen, ARRI Alexa 65, 28mm anamorphic, f/2.8, natural dust motes and film grain. Grounded in `@panel_ref` and `@bg_ref` limestone museum sub-basements. STRICT FACE AND WARDROBE LOCK: bind Nour to `@nour_face` and `@nour_master` (Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots) and bind Jashu to `@jashu_face` and `@jashu_master` (Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots). Nour leads with her brass flashlight through a heavy vaulted iron doorway into the dark lower archive below the museum, Jashu stepping close behind into the dusty beam.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L02-B04-01` — `[ESTABLISHING]` Lower Archive Hall of Erased Statues
- **Parent Beat:** `L02-B04` (`assets/comics/season_1/level_02/opening_04.webp`) | **Role:** `ESTABLISHING`
- **Batch:** `Batch 02` (`22/24`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Wide Establishing
- **Camera / Lens:** ARRI Alexa 65, 24mm anamorphic, 16:9, f/3.2, slow creeping glide down central aisle
- **Blocking & Action:** Beneath the museum, row upon row of ancient limestone pharaoh statues stand on dusty numbered plinths, every royal face violently chiseled away into jagged scars; Jashu and Nour move slowly down the aisle sweeping flashlight beams across empty stone pedestals.
- **Lighting & Color Grade:** Dusty limestone slate shadows (`#262F38`), twin warm flashlight cones (`#F5C57B`) slicing through suspended basement dust.
- **Mood:** Unsettling historical erasure, eerie reverence.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_02/s1_l02_b04_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_02/opening_04.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l2_cairo_museum.png`, `@prop_ref`=`assets/sprites/props/prop_museum_statue_erased.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
  - **Nour:** Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.
- **Full Generation Prompt:**
  > Photorealistic live-action film frame, 16:9 widescreen, ARRI Alexa 65, 24mm anamorphic, f/3.2, atmospheric dust and natural film grain. Adapt `@panel_ref` inside the shadowy lower vault of `@bg_ref`, lining the chamber with ancient limestone statues matching `@prop_ref` whose faces are brutally gouged and chiseled flat while their nemes headdresses and pleated kilts remain intact. STRICT FACE AND WARDROBE LOCK: bind Jashu to `@jashu_face` and `@jashu_master` (Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots) and bind Nour to `@nour_face` and `@nour_master` (Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots). Both characters walk slowly between the defaced royal monoliths, flashlight beams revealing rough chisel marks where royal faces once stood.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L02-B04-02` — `[BEAT_CORE]` Chiseled Faces & Incomplete Royal Records
- **Parent Beat:** `L02-B04` (`assets/comics/season_1/level_02/opening_04.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 02` (`23/24`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Close-Up Profile
- **Camera / Lens:** ARRI Alexa 65, 50mm anamorphic, 16:9, f/2.0, slow side-dolly across statue face
- **Blocking & Action:** Nour holds a leather-bound catalog open with torn/scraped pages beside an erased limestone statue (`prop_museum_statue_erased.png`); Jashu shines a side-angled beam across the statue's defaced brow, highlighting fresh-looking ancient chisel scars.
- **Lighting & Color Grade:** Sharp raking flashlight side-key (`#F2BF74`) across rough gouged limestone texture; cool teal-blue basement shadows behind Nour and Jashu.
- **Mood:** Forensic discovery, deliberate erasure.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_02/s1_l02_b04_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_02/opening_04.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l2_cairo_museum.png`, `@prop_ref`=`assets/sprites/props/prop_museum_statue_erased.png`, `@prop_ref_2`=`assets/sprites/props/prop_wall_relief.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
  - **Nour:** Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.
- **Full Generation Prompt:**
  > Photorealistic live-action film frame, 16:9 widescreen, ARRI Alexa 65, 50mm anamorphic, f/2.0, crisp stone texture and natural film grain. Match `@panel_ref` and `@bg_ref` with carved limestone `@prop_ref_2` in the background and standing defaced statue `@prop_ref` center-left, its pharaonic face deliberately hacked away by ancient chisels. STRICT FACE AND WARDROBE LOCK: bind Jashu to `@jashu_face` and `@jashu_master` (Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots) and bind Nour to `@nour_face` and `@nour_master` (Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots). Nour holds an incomplete archive ledger while Jashu angles a bright beam across the scarred stone face, both studying the systematic erasure of a forgotten king.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L02-B04-03` — `[TENSION_INSERT]` Scraped Cartouche on the Limestone Relief
- **Parent Beat:** `L02-B04` (`assets/comics/season_1/level_02/opening_04.webp`) | **Role:** `TENSION_INSERT`
- **Batch:** `Batch 02` (`24/24`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Extreme Close-Up Insert
- **Camera / Lens:** ARRI Alexa 65, 85mm macro anamorphic, 16:9, f/2.0, slow horizontal drift
- **Blocking & Action:** Jashu's black fingerless-gloved fingertips brush limestone dust off a carved wall relief where an oval royal cartouche has been scraped blank down to raw pitted sandstone, leaving only faint edges of forgotten glyphs.
- **Lighting & Color Grade:** Warm grazing flashlight beam (`#FFCF7D`) carving deep shadows across chipped sandstone grooves.
- **Mood:** Silent tactile connection right before Stone Recall triggers.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_02/s1_l02_b04_03.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_02/opening_04.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l2_cairo_museum.png`, `@prop_ref`=`assets/sprites/props/prop_wall_relief.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Full Generation Prompt:**
  > Photorealistic live-action macro film insert, 16:9 widescreen, ARRI Alexa 65, 85mm anamorphic, f/2.0, natural grain. Grounded in `@panel_ref` and `@bg_ref`, focusing on weathered limestone `@prop_ref` showing a royal cartouche violently scraped clean with ancient chisel marks. STRICT WARDROBE AND FACE LOCK to `@jashu_face` and `@jashu_master` (Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots). Jashu's bare fingertips extending from his black tactical fingerless glove press firmly against the warm carved sandstone scar, stirring faint dust into the raking amber light.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

---

## Batch 03 — Act I Part B: Stone Recall, Isolated Scan Knock & Night Viaduct (`24` Shots)

**Assigned Beats:** `L02-B05`..`L02-B09` (`15` shots) + `L03-B01`..`L03-B03` (`9` shots) = **`24` Shots (`<= 24` cap)**

### Level 02 — Hall of Erased Faces (Part B: `L02-B05`..`L02-B09`, `15` Shots)

#### `S1-L02-B05-01` — `[TENSION_INSERT]` Stone Recall Resonance Awakens
- **Parent Beat:** `L02-B05` (`assets/comics/season_1/level_02/stone_recall_mid_01.webp`) | **Role:** `TENSION_INSERT`
- **Batch:** `Batch 03` (`1/24`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Close-Up Profile
- **Camera / Lens:** ARRI Alexa 65, 85mm anamorphic, 16:9, f/1.8, subtle slow push-in toward Jashu's eyes
- **Blocking & Action:** As Jashu's fingertips remain pressed against the scraped limestone wall relief, his breathing stills; warm golden memory motes swirl faintly off the carved surface across his cheek while the museum vault dims behind him.
- **Lighting & Color Grade:** Warm amber-gold stone shimmer (`#E8AD50`) illuminating Jashu's face against deep charcoal-blue archive darkness (`#151D26`).
- **Mood:** Hypnotic, sudden memory trigger.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_02/s1_l02_b05_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_02/stone_recall_mid_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l2_cairo_museum.png`, `@prop_ref`=`assets/sprites/props/prop_wall_relief.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_exact`=`raw_art/JASHU CONCEPT/JASHU EXACT.png`, `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Full Generation Prompt:**
  > Photorealistic live-action film close-up, 16:9 widescreen, ARRI Alexa 65, 85mm anamorphic, f/1.8, shallow depth of field, natural film grain. Match the ethereal Stone Recall mood of `@panel_ref` within the lower limestone archive of `@bg_ref`, beside carved `@prop_ref`. STRICT FACE AND WARDROBE LOCK to `@jashu_exact`, `@jashu_face`, and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Jashu's dark brown eyes widen slightly as faint warm amber dust-motes drift off the ancient sandstone wall across his face, signaling an uncanny memory echo.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L02-B05-02` — `[BEAT_CORE]` The Crowned Figure in Obscured Shadow
- **Parent Beat:** `L02-B05` (`assets/comics/season_1/level_02/stone_recall_mid_01.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 03` (`2/24`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium-Wide Atmospheric Vision Frame
- **Camera / Lens:** ARRI Alexa 65, 40mm anamorphic, 16:9, f/2.0, dreamy vintage anamorphic halation
- **Blocking & Action:** Inside the incomplete Stone Recall vision, a dignified young ancient Egyptian king in a simple royal linen tunic and gold crown stands framed by warm golden dust haze before tall indistinct pillar shapes swallowed in deep darkness—no recognizable villain faces, no wrapped figures, no betrayers visible.
- **Lighting & Color Grade:** Burnished antique gold backlight (`#F0B75C`) cutting through dense swirling obsidian-brown shadow (`#19140E`).
- **Mood:** Fragmentary, ancient, half-remembered palace echo.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_02/s1_l02_b05_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_02/stone_recall_mid_01.webp`, `@bg_ref`=`assets/sprites/ui/loading/loading_l02.jpg`, `@prop_ref`=`assets/sprites/props/prop_wall_relief.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** None (obscured ancient Stone Recall vision figure)
- **Immutable Character Consistency Block(s):**
  - None — obscured ancient Stone Recall memory silhouette (zero modern cast, zero wrapped figures, zero betrayer reveals).
- **Full Generation Prompt:**
  > Photorealistic live-action memory-echo film frame, 16:9 widescreen, ARRI Alexa 65, 40mm anamorphic, f/2.0, soft golden halation and natural film grain. Adapt `@panel_ref` in dusty ancient sandstone tone matching `@bg_ref` and carved `@prop_ref`. Within swirling amber stone-dust haze, a lone young ancient Egyptian crowned ruler stands in half-shadowed profile facing towering indistinct stone columns obscured by deep ink-black darkness; all surrounding shapes remain unreadable silhouettes with zero recognizable modern faces and zero wrapped figures.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L02-B05-03` — `[REACTION_REVERSE]` "I've Seen This Place..."
- **Parent Beat:** `L02-B05` (`assets/comics/season_1/level_02/stone_recall_mid_01.webp`) | **Role:** `REACTION_REVERSE`
- **Batch:** `Batch 03` (`3/24`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Tight Close-Up
- **Camera / Lens:** ARRI Alexa 65, 85mm anamorphic, 16:9, f/1.8, locked intimate close-up
- **Blocking & Action:** Cut tightly back to Jashu blinking slowly against the warm fading amber glow off the wall relief, murmuring softly under his breath: *"I've seen this place..."* as his hand remains pressed flat to the stone.
- **Lighting & Color Grade:** Soft warm gold glow dying down on Jashu's cheek and jaw, cool museum archive slate reclaiming the edges of frame.
- **Mood:** Intimate, disoriented recognition.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_02/s1_l02_b05_03.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_02/stone_recall_mid_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l2_cairo_museum.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_exact`=`raw_art/JASHU CONCEPT/JASHU EXACT.png`, `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Full Generation Prompt:**
  > Photorealistic live-action portrait frame, 16:9 widescreen, ARRI Alexa 65, 85mm anamorphic, f/1.8, shallow focus, natural film grain. Match the mood of `@panel_ref` in the dim museum vault of `@bg_ref`. STRICT FACE AND WARDROBE LOCK to `@jashu_exact`, `@jashu_face`, and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Tight close-up on Jashu staring at the ancient limestone wall, lips parted softly in quiet awe and confusion as fading amber light reflects in his dark brown eyes.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L02-B06-01` — `[TENSION_INSERT]` Fracturing Memory Shards
- **Parent Beat:** `L02-B06` (`assets/comics/season_1/level_02/stone_recall_mid_02.webp`) | **Role:** `TENSION_INSERT`
- **Batch:** `Batch 03` (`4/24`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Abstract Live-Action Optical Fragment
- **Camera / Lens:** ARRI Alexa 65, 50mm anamorphic, 16:9, f/2.0, subtle shatter-focus rack
- **Blocking & Action:** The golden crowned vision fractures across dark optical glass and airborne stone dust like cracked alabaster, dissolving back into cold shadowy limestone relief cracks—a subtle incomplete tear in the memory, revealing zero perpetrators.
- **Lighting & Color Grade:** Warm amber fragments (`#E2A44D`) breaking apart into cold subterranean slate darkness (`#1B242E`).
- **Mood:** Elusive, tampered-with emptiness without revealing why.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_02/s1_l02_b06_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_02/stone_recall_mid_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l2_cairo_museum.png`, `@prop_ref`=`assets/sprites/props/prop_wall_relief.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** None (vision fracture insert)
- **Immutable Character Consistency Block(s):**
  - None — fractured Stone Recall optical insert (zero modern cast, zero villain identities).
- **Full Generation Prompt:**
  > Photorealistic live-action optical vision frame, 16:9 widescreen, ARRI Alexa 65, 50mm anamorphic, f/2.0, crisp film grain. Adapt `@panel_ref` over the weathered limestone texture of `@prop_ref` and dim vault of `@bg_ref`. Photorealistic golden memory reflections of an ancient colonnade splinter and dissolve like cracked sandstone dust into cold basement darkness, leaving an incomplete void where half the scene refuses to form.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L02-B06-02` — `[BEAT_CORE]` Breaking Contact: "Not the Whole Memory"
- **Parent Beat:** `L02-B06` (`assets/comics/season_1/level_02/stone_recall_mid_02.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 03` (`5/24`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Close-Up
- **Camera / Lens:** ARRI Alexa 65, 40mm anamorphic, 16:9, f/2.2, slight handheld recoil step back
- **Blocking & Action:** Jashu snaps his gloved hand back off the carved relief wall, frowning hard and shaking his head slightly as reality snaps back into cold archive lighting: *"No. That wasn't the whole memory."*
- **Lighting & Color Grade:** Cold slate basement flashlight return (`#4C6275`), one warm tungsten corridor lamp cutting across Jashu's shoulder.
- **Mood:** Troubled doubt, subtle wrongness.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_02/s1_l02_b06_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_02/stone_recall_mid_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l2_cairo_museum.png`, `@prop_ref`=`assets/sprites/props/prop_wall_relief.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_exact`=`raw_art/JASHU CONCEPT/JASHU EXACT.png`, `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Full Generation Prompt:**
  > Photorealistic live-action film frame, 16:9 widescreen, ARRI Alexa 65, 40mm anamorphic, f/2.2, subtle handheld energy, film grain. Adapt `@panel_ref` inside the dark lower archive of `@bg_ref` beside cracked limestone `@prop_ref`. STRICT FACE AND WARDROBE LOCK to `@jashu_exact`, `@jashu_face`, and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Jashu jerks his hand back from the wall relief, staring down at his trembling gloved fingers with a furrowed brow as the incomplete echo fades into cold archive dust.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L02-B06-03` — `[REACTION_REVERSE]` Nour Checks Jashu in the Dim Hall
- **Parent Beat:** `L02-B06` (`assets/comics/season_1/level_02/stone_recall_mid_02.webp`) | **Role:** `REACTION_REVERSE`
- **Batch:** `Batch 03` (`6/24`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Two-Shot
- **Camera / Lens:** ARRI Alexa 65, 50mm anamorphic, 16:9, f/2.2, slow push toward Nour and Jashu
- **Blocking & Action:** Nour steps up beside Jashu holding her brass flashlight toward the blank carved panel, noticing his sudden tension; Jashu steadies himself and gestures down the gallery toward the sealed stela records.
- **Lighting & Color Grade:** Cool limestone vault shadows (`#2C3A47`), warm brass flashlight beam bouncing gently off the sandstone onto Nour's and Jashu's faces.
- **Mood:** Grounded partnership, quiet question left unspoken.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_02/s1_l02_b06_03.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_02/stone_recall_mid_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l2_cairo_museum.png`, `@prop_ref`=`assets/sprites/props/prop_wall_relief.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`, `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Nour:** Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Full Generation Prompt:**
  > Photorealistic live-action film frame, 16:9 widescreen, ARRI Alexa 65, 50mm anamorphic, f/2.2, natural film grain. Match `@panel_ref` and `@bg_ref` with carved `@prop_ref` behind them. STRICT FACE AND WARDROBE LOCK: bind Nour to `@nour_face` and `@nour_master` (Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots) and bind Jashu to `@jashu_face` and `@jashu_master` (Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots). Nour steps alongside Jashu with concern in her dark eyes, shining her flashlight onto the scraped stone as Jashu regains his composure.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L02-B07-01` — `[ESTABLISHING]` Cairo Archive of Missing Names
- **Parent Beat:** `L02-B07` (`assets/comics/season_1/level_02/ending_01.webp`) | **Role:** `ESTABLISHING`
- **Batch:** `Batch 03` (`7/24`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Wide Archival Frame
- **Camera / Lens:** ARRI Alexa 65, 28mm anamorphic, 16:9, f/3.2, slow lateral glide between steel shelving rows
- **Blocking & Action:** Deep inside the Cairo Archive vault, tall steel map drawers and ancient carved stone stelae stand in orderly rows; Nour and Jashu spread battered papyrus catalog folders across an archival cart beside an erased limestone statue and standing stela.
- **Lighting & Color Grade:** Warm green-shaded archival desk lamps (`#E5B769`) piercing cool dusty vault steel (`#2B3845`).
- **Mood:** Investigative gravity, vast institutional memory.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_02/s1_l02_b07_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_02/ending_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l2_cairo_museum.png`, `@prop_ref`=`assets/sprites/props/prop_stela.png`, `@prop_ref_2`=`assets/sprites/props/prop_museum_statue_erased.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`, `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Nour:** Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Full Generation Prompt:**
  > Photorealistic live-action film frame, 16:9 widescreen, ARRI Alexa 65, 28mm anamorphic, f/3.2, natural grain. Adapt `@panel_ref` within the Cairo Museum archive of `@bg_ref`, positioning inscribed stone `@prop_ref` and defaced royal statue `@prop_ref_2` amid tall metal archival cabinets. STRICT FACE AND WARDROBE LOCK: bind Nour to `@nour_face` and `@nour_master` (Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots) and bind Jashu to `@jashu_face` and `@jashu_master` (Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots). Nour and Jashu lean over an archival table comparing yellowed registry sheets against the erased royal monument.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L02-B07-02` — `[BEAT_CORE]` Erased From Every Registry
- **Parent Beat:** `L02-B07` (`assets/comics/season_1/level_02/ending_01.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 03` (`8/24`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Two-Shot
- **Camera / Lens:** ARRI Alexa 65, 50mm anamorphic, 16:9, f/2.2, slow push-in past ledger pages
- **Blocking & Action:** Nour slides a finger down a catalog index where entire king-list lines have been inked out or ripped clean away; Jashu stands beside her looking toward the chiseled stela—someone made sure this ruler vanished from history.
- **Lighting & Color Grade:** Warm task-lamp amber (`#EBB96B`) glowing upward onto Nour's and Jashu's faces against dark rows of archive files.
- **Mood:** Cold realization, deliberate historical cover-up.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_02/s1_l02_b07_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_02/ending_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l2_cairo_museum.png`, `@prop_ref`=`assets/sprites/props/prop_stela.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`, `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Nour:** Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Full Generation Prompt:**
  > Photorealistic live-action film frame, 16:9 widescreen, ARRI Alexa 65, 50mm anamorphic, f/2.2, crisp grain. Adapt `@panel_ref` inside the Cairo Archive of `@bg_ref`, with weathered stone `@prop_ref` standing behind the worktable. STRICT FACE AND WARDROBE LOCK: bind Nour to `@nour_face` and `@nour_master` (Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots) and bind Jashu to `@jashu_face` and `@jashu_master` (Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots). Nour points to missing torn pages in a thick museum ledger while Jashu studies the blank cartouche on the stone stela behind them, both realizing the king's name was systematically purged.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L02-B07-03` — `[TRAVEL_TRANSITION]` Returning to Secure Storage for the Scan
- **Parent Beat:** `L02-B07` (`assets/comics/season_1/level_02/ending_01.webp`) | **Role:** `TRAVEL_TRANSITION`
- **Batch:** `Batch 03` (`9/24`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Walking Shot
- **Camera / Lens:** ARRI Alexa 65, 35mm anamorphic, 16:9, f/2.8, Steadicam leading backwards ahead of Nour and Jashu
- **Blocking & Action:** Nour clips a compact matte-black ultrasonic/acoustic field scanner onto her leather satchel strap as she and Jashu walk briskly back through the iron archive door toward the secure storage bay holding Crate 09.
- **Lighting & Color Grade:** Transition from cool subterranean vault blue (`#344454`) into warm amber tungsten storage corridor light (`#E6A75A`).
- **Mood:** Purposeful, tightening focus on Crate 09.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_02/s1_l02_b07_03.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_02/ending_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l2_cairo_museum.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`, `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Nour:** Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Full Generation Prompt:**
  > Photorealistic live-action film frame, 16:9 widescreen, ARRI Alexa 65, 35mm anamorphic, f/2.8, natural grain. Grounded in `@panel_ref` and `@bg_ref` limestone museum corridors. STRICT FACE AND WARDROBE LOCK: bind Nour to `@nour_face` and `@nour_master` (Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots) and bind Jashu to `@jashu_face` and `@jashu_master` (Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots). Nour walks briskly down the stone corridor clutching a handheld matte-black acoustic scan wand, Jashu striding half a pace beside her back toward the secure storage bay.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L02-B08-01` — `[GAMEPLAY_BRIDGE]` Non-Invasive Exterior Scan of Sealed Crate 09
- **Parent Beat:** `L02-B08` (`assets/comics/season_1/level_02/ending_02.webp`) | **Role:** `GAMEPLAY_BRIDGE`
- **Batch:** `Batch 03` (`10/24`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Close-Up Over-Table
- **Camera / Lens:** ARRI Alexa 65, 50mm anamorphic, 16:9, f/2.2, slow creeping push-in
- **Blocking & Action:** In secure storage, Nour holds a non-invasive handheld acoustic/radar scanner wand two inches above the intact, locked iron lid of Crate 09 without touching the padlocks; Jashu watches from across the workbench as **EXACTLY ONE single isolated knock** rings sharply from inside the sealed iron box.
- **Lighting & Color Grade:** Overhead warm storage work-lamp (`#F2BF70`), subtle cool cyan scan-beam edge (`#4BB5C9`) skimming the cold forged iron lid without breaking the seal.
- **Mood:** Breath-held shock at the single isolated knock.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_02/s1_l02_b08_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_02/ending_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l2_cairo_museum.png`, `@prop_ref`=`assets/sprites/props/prop_crate_09.png`, `@prop_ref_2`=`assets/sprites/props/prop_workbench.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`, `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Nour:** Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Full Generation Prompt:**
  > Photorealistic live-action film frame, 16:9 widescreen, ARRI Alexa 65, 50mm anamorphic, f/2.2, crisp natural grain. Match `@panel_ref` and `@bg_ref` secure storage bay, placing strictly sealed `@prop_ref` with intact twin padlocks resting on `@prop_ref_2`. STRICT FACE AND WARDROBE LOCK: bind Nour to `@nour_face` and `@nour_master` (Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots) and bind Jashu to `@jashu_face` and `@jashu_master` (Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots). Nour freezes mid-sweep holding her handheld exterior scanner two inches above the sealed dark iron lid, both Nour and Jashu stiffening instantly as one single sharp acoustic knock reverberates from inside the unopened chest.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L02-B08-02` — `[BEAT_CORE]` "Somebody Is Afraid of What We'll Find"
- **Parent Beat:** `L02-B08` (`assets/comics/season_1/level_02/ending_02.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 03` (`11/24`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Two-Shot
- **Camera / Lens:** ARRI Alexa 65, 50mm anamorphic, 16:9, f/2.0, steady tense standoff across Crate 09
- **Blocking & Action:** Nour lowers the scanner slightly, eyes locked onto the unbroken padlocks ("Whatever this is, somebody went to a lot of trouble to hide it."); Jashu meets her gaze across the sealed iron lid, grimly resolute ("Then somebody is afraid of what we'll find.").
- **Lighting & Color Grade:** Warm overhead storage tungsten (`#E6AE5E`) rimmed by cool blue shadow behind steel storage racks (`#263442`).
- **Mood:** Shared conspiracy awareness, quiet resolve.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_02/s1_l02_b08_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_02/ending_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l2_cairo_museum.png`, `@prop_ref`=`assets/sprites/props/prop_crate_09.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`, `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Nour:** Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Full Generation Prompt:**
  > Photorealistic live-action film frame, 16:9 widescreen, ARRI Alexa 65, 50mm anamorphic, f/2.0, natural grain. Adapt `@panel_ref` in the secure museum storage bay of `@bg_ref` with strictly sealed `@prop_ref` resting untouched between them with twin padlocks intact. STRICT FACE AND WARDROBE LOCK: bind Nour to `@nour_face` and `@nour_master` (Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots) and bind Jashu to `@jashu_face` and `@jashu_master` (Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots). Nour lowers her scanning wand slightly and exchanges a razor-sharp, sober look with Jashu across the dark locked chest after the isolated knock fades into silence.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L02-B08-03` — `[REACTION_REVERSE]` Nour Locks the Storage Vault & Checks Logs
- **Parent Beat:** `L02-B08` (`assets/comics/season_1/level_02/ending_02.webp`) | **Role:** `REACTION_REVERSE`
- **Batch:** `Batch 03` (`12/24`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Close-Up
- **Camera / Lens:** ARRI Alexa 65, 65mm anamorphic, 16:9, f/2.0, rack focus from sealed Crate 09 in foreground to Nour
- **Blocking & Action:** Nour shuts the heavy storage vault grille behind sealed Crate 09 and pulls a fresh shipping manifest sheet from her leather satchel, tracing a penciled northern Cairo transit route under warm corridor light.
- **Lighting & Color Grade:** Foreground dark iron Crate 09 in soft shadow behind steel bars; warm corridor tungsten (`#EDB86A`) catching Nour's focused expression.
- **Mood:** Pivoting from museum mystery to active night pursuit.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_02/s1_l02_b08_03.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_02/ending_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l2_cairo_museum.png`, `@prop_ref`=`assets/sprites/props/prop_crate_09.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`
- **Immutable Character Consistency Block(s):**
  - **Nour:** Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.
- **Full Generation Prompt:**
  > Photorealistic live-action film frame, 16:9 widescreen, ARRI Alexa 65, 65mm anamorphic, f/2.0, shallow depth of field, film grain. Match `@panel_ref` and `@bg_ref`, showing strictly sealed `@prop_ref` safely locked inside the background storage cage. STRICT FACE AND WARDROBE LOCK to `@nour_face` and `@nour_master`: Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots. Nour secures the heavy iron storage latch behind her and inspects a weathered museum shipping sheet, her dark eyes narrowing on a fresh clue leading north.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L02-B09-01` — `[ESTABLISHING]` Silent Hall of Erased Faces at Dusk
- **Parent Beat:** `L02-B09` (`assets/comics/season_1/level_02/ending_03.webp`) | **Role:** `ESTABLISHING`
- **Batch:** `Batch 03` (`13/24`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Wide Symmetrical Pull-Back
- **Camera / Lens:** ARRI Alexa 65, 24mm anamorphic, 16:9, f/4.0, slow symmetrical backward crane pull
- **Blocking & Action:** Empty twilight descends through the upper Cairo Museum skylights onto the long colonnade of erased limestone pharaoh statues (`prop_museum_statue_erased.png`); dust settles in long diagonal indigo beams over silent plinths.
- **Lighting & Color Grade:** Deep twilight museum slate-indigo (`#253242`) with fading pale sunset gold grazing the high clerestory stone arches (`#C99A5B`).
- **Mood:** Haunting historical silence, lingering question.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_02/s1_l02_b09_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_02/ending_03.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l2_cairo_museum.png`, `@prop_ref`=`assets/sprites/props/prop_museum_statue_erased.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** None (environment/statue atmosphere frame)
- **Immutable Character Consistency Block(s):**
  - None — empty twilight museum hall with erased royal statues.
- **Full Generation Prompt:**
  > Photorealistic live-action architectural film frame, 16:9 widescreen, ARRI Alexa 65, 24mm anamorphic, f/4.0, rich film grain. Adapt `@panel_ref` and `@bg_ref` at twilight, featuring a symmetrical row of standing limestone royal statues matching `@prop_ref` with their faces brutally chiseled away. Dying late-afternoon light spills from tall iron-framed museum skylights onto dusty marble floors and headless-looking scarred sandstone brows, steeped in silent historical mystery.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L02-B09-02` — `[BEAT_CORE]` The Forgotten King's Scarred Visage
- **Parent Beat:** `L02-B09` (`assets/comics/season_1/level_02/ending_03.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 03` (`14/24`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Close-Up Portrait of Statue
- **Camera / Lens:** ARRI Alexa 65, 65mm anamorphic, 16:9, f/2.4, slow measured push-in on statue face
- **Blocking & Action:** Slow push-in onto the chiseled-blank face of the limestone pharaoh statue (`prop_museum_statue_erased.png`) standing sentinel in twilight shadow—the crown and uraeus intact, the royal features erased cleanly away.
- **Lighting & Color Grade:** Cool dusk blue-grey skylight (`#3E5066`) raking across deep diagonal chisel scars, warm distant gallery sconce ember (`#C47E3E`) far behind.
- **Mood:** Unanswered riddle: *"Who wanted this king to be forgotten?"*
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_02/s1_l02_b09_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_02/ending_03.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l2_cairo_museum.png`, `@prop_ref`=`assets/sprites/props/prop_museum_statue_erased.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** None (statue relic focal shot)
- **Immutable Character Consistency Block(s):**
  - None — defaced ancient limestone statue (`prop_museum_statue_erased.png`).
- **Full Generation Prompt:**
  > Photorealistic live-action film frame, 16:9 widescreen, ARRI Alexa 65, 65mm anamorphic, f/2.4, crisp stone grain and natural film grain. Adapt `@panel_ref` inside the twilight museum gallery of `@bg_ref`, framing the upper torso and shoulders of `@prop_ref` dead center. The royal striped nemes headdress and uraeus cobra remain sharp above a violently chiseled, scarred blank limestone face, softly lit by cold dusk skylight from above and faint distant warm wall sconces.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L02-B09-03` — `[TENSION_INSERT]` Sealed Crate 09 Resting Quietly Behind Bars
- **Parent Beat:** `L02-B09` (`assets/comics/season_1/level_02/ending_03.webp`) | **Role:** `TENSION_INSERT`
- **Batch:** `Batch 03` (`15/24`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Locked Insert
- **Camera / Lens:** ARRI Alexa 65, 50mm anamorphic, 16:9, f/2.8, completely motionless tripod frame
- **Blocking & Action:** Far below in the locked museum storage cage, sealed Crate 09 sits dead silent under a single warm ceiling cage bulb (`0` movement, `0` knocks, padlocks untouched), bridging Level 02's quiet mystery into the night chase of Level 03.
- **Lighting & Color Grade:** Single overhead tungsten cage bulb (`#D89B54`) casting vertical steel-bar shadows across the dark riveted iron chest and stone floor.
- **Mood:** Cold stillness, ticking calm before nightfall.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_02/s1_l02_b09_03.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_02/ending_03.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l2_cairo_museum.png`, `@prop_ref`=`assets/sprites/props/prop_crate_09.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** None (sealed relic insert)
- **Immutable Character Consistency Block(s):**
  - None — locked storage bay with strictly sealed Crate 09.
- **Full Generation Prompt:**
  > Photorealistic live-action film frame, 16:9 widescreen, ARRI Alexa 65, 50mm anamorphic, f/2.8, natural film grain. Grounded in `@panel_ref` and `@bg_ref`, showing strictly sealed `@prop_ref` with intact twin iron padlocks resting undisturbed behind locked steel storage bars in an empty museum basement. A single caged tungsten ceiling bulb casts stark vertical shadows across the motionless dark iron chest in total silence.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

---

### Level 03 — The Night Viaduct (`L03-B01`..`L03-B03`, `9` Shots)

#### `S1-L03-B01-01` — `[ESTABLISHING]` Cairo Metro Viaduct Under Night Rain
- **Parent Beat:** `L03-B01` (`assets/comics/season_1/level_03/opening_01.webp`) | **Role:** `ESTABLISHING`
- **Batch:** `Batch 03` (`16/24`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Wide Elevated Skyline Establishing
- **Camera / Lens:** ARRI Alexa 65, 24mm anamorphic, 16:9, f/2.8, sweeping aerial-to-trackside descent
- **Blocking & Action:** Elevated concrete Cairo Metro viaduct arches cut across the rain-misted northern city skyline at night; an express commuter/freight train streaks across wet steel rails throwing amber sparks and headlight beams past glowing red signal masts.
- **Lighting & Color Grade:** Cool storm-blue Cairo night sky (`#1D3247`) pierced by warm sodium viaduct streetlights (`#FFAE52`) and crisp red rail signals (`#E04638`).
- **Mood:** Urban kinetic scale, urgent night chase.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_03/s1_l03_b01_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_03/opening_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l3_viaduct_chase.png`, `@prop_ref`=`assets/sprites/props/prop_metro_train.png`, `@prop_ref_2`=`assets/sprites/props/prop_dock_lamp_wall.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** None (urban viaduct establishing shot)
- **Immutable Character Consistency Block(s):**
  - None — Cairo Metro Viaduct establishing shot (`Crate 09` absent).
- **Full Generation Prompt:**
  > Photorealistic live-action thriller establishing frame, 16:9 widescreen, ARRI Alexa 65, 24mm anamorphic, f/2.8, rain mist and natural film grain. Match the elevated concrete Cairo Metro viaduct, distant illuminated city towers, and wet trackways of `@panel_ref` and `@bg_ref`, featuring speeding `@prop_ref` streaking along wet steel rails beside mounted industrial `@prop_ref_2` lamps. Rain blurs amber sodium lights and glowing red signal beacons across wet concrete parapets above bustling night streets below.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L03-B01-02` — `[BEAT_CORE]` Platform 9 Tracks & Stolen Records Trail
- **Parent Beat:** `L03-B01` (`assets/comics/season_1/level_03/opening_01.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 03` (`17/24`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium-Wide Trackside Action
- **Camera / Lens:** ARRI Alexa 65, 35mm anamorphic, 16:9, f/2.4, low-angle dolly-in onto Platform 9 edge
- **Blocking & Action:** Jashu and Nour stride onto the rain-slick concrete apron of elevated Platform 9 as the tail lights of an outbound express metro train recede down the twin steel viaduct toward the northern switchyard; red signal lamps glint on wet puddles.
- **Lighting & Color Grade:** Cool rain-soaked steel blue (`#3A526B`) rimmed by warm orange station lamps (`#FFAE52`) and crimson tail-light trails (`#D94336`).
- **Mood:** High-momentum pursuit, ticking clock.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_03/s1_l03_b01_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_03/opening_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l3_viaduct_chase.png`, `@prop_ref`=`assets/sprites/props/prop_metro_train.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
  - **Nour:** Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.
- **Full Generation Prompt:**
  > Photorealistic live-action film frame, 16:9 widescreen, ARRI Alexa 65, 35mm anamorphic, f/2.4, natural rain spray and film grain. Adapt `@panel_ref` on the elevated rainy station deck of `@bg_ref`, with `@prop_ref` pulling fast along the wet steel tracks into the dark city horizon. STRICT FACE AND WARDROBE LOCK: bind Jashu to `@jashu_face` and `@jashu_master` (Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots) and bind Nour to `@nour_face` and `@nour_master` (Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots). Both reach the wet Platform 9 parapet in midnight rain, eyes tracking the fleeing train's red tail lamps down the elevated viaduct.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L03-B01-03` — `[TENSION_INSERT]` Signal Relay Box & Iron Wing Couriers
- **Parent Beat:** `L03-B01` (`assets/comics/season_1/level_03/opening_01.webp`) | **Role:** `TENSION_INSERT`
- **Batch:** `Batch 03` (`18/24`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Telephoto Insert
- **Camera / Lens:** ARRI Alexa 65, 100mm anamorphic, 16:9, f/2.8, compressed telephoto track perspective
- **Blocking & Action:** Farther down the rain-swept viaduct catwalk near a glowing red signal relay box, two hooded human Iron Wing raiders crouch along the express train roof edge clutching a waterproof leather manifest satchel, scanning back for pursuers.
- **Lighting & Color Grade:** Compressed sodium backlight (`#FFAE52`) rimming rain droplets off dark tactical hoods and crimson face scarves against cool night haze (`#1D2E40`).
- **Mood:** Hostile human quarry, moving target.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_03/s1_l03_b01_03.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_03/opening_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l3_viaduct_chase.png`, `@prop_ref`=`assets/sprites/props/prop_signal_relay.png`, `@prop_ref_2`=`assets/sprites/props/prop_metro_train.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@raider_face`=`assets/sprites/ui/knife_flanker_portrait.png`, `@raider_master`=`raw_art/photorealistic_masters/ref_knife_flanker_master.png`
- **Immutable Character Consistency Block(s):**
  - **Knife Flanker / Iron Wing Raider:** Hooded mercenary raider, lean athletic build, sharp menacing dark eyes visible above a deep crimson-maroon cloth scarf masking nose and mouth, dark charcoal hooded tactical jacket, combat harness, dark knuckle gloves, twin silver combat knives, dark tactical trousers and boots.
- **Full Generation Prompt:**
  > Photorealistic live-action telephoto action frame, 16:9 widescreen, ARRI Alexa 65, 100mm anamorphic, f/2.8, shallow compression, natural film grain. Match the rainy night viaduct of `@panel_ref` and `@bg_ref`, framing wet industrial `@prop_ref` beside the steel roof of `@prop_ref_2`. STRICT FACE AND WARDROBE LOCK to `@raider_face` and `@raider_master`: Hooded mercenary raider, lean athletic build, sharp menacing dark eyes visible above a deep crimson-maroon cloth scarf masking nose and mouth, dark charcoal hooded tactical jacket, combat harness, dark knuckle gloves, twin silver combat knives, dark tactical trousers and boots. Two hooded human Iron Wing operatives crouch low atop the speeding wet metro car gripping a heavy leather dispatch folio, glaring back through driving rain toward Platform 9.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L03-B02-01` — `[TRAVEL_TRANSITION]` Nour Spots the Express Roof Route
- **Parent Beat:** `L03-B02` (`assets/comics/season_1/level_03/opening_02.webp`) | **Role:** `TRAVEL_TRANSITION`
- **Batch:** `Batch 03` (`19/24`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Close-Up
- **Camera / Lens:** ARRI Alexa 65, 50mm anamorphic, 16:9, f/2.0, brisk handheld pan following Nour's gaze
- **Blocking & Action:** Rain blows across Nour's face as she braces one hand on a wet steel station stanchion near a wall-mounted viaduct lamp, checking a folded transit diagram against the elevated express track bridge ahead.
- **Lighting & Color Grade:** Warm orange station wall lamp (`#FFAE52`) washing one side of Nour's olive face and wet teal denim collar against cold rain-blue city lights.
- **Mood:** Sharp tactical calculation under rain pressure.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_03/s1_l03_b02_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_03/opening_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l3_viaduct_chase.png`, `@prop_ref`=`assets/sprites/props/prop_dock_lamp_wall.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`
- **Immutable Character Consistency Block(s):**
  - **Nour:** Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.
- **Full Generation Prompt:**
  > Photorealistic live-action film frame, 16:9 widescreen, ARRI Alexa 65, 50mm anamorphic, f/2.0, rain streaks and natural grain. Match the rainy night Cairo viaduct station of `@panel_ref` and `@bg_ref`, lit by a wet industrial `@prop_ref` mounted on the concrete pillar behind Nour. STRICT FACE AND WARDROBE LOCK to `@nour_face` and `@nour_master`: Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots. Rain-damp wispy dark strands frame Nour's sharp oval face as she checks a wet rail route sheet and looks up quickly toward the overhead express viaduct catwalk.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L03-B02-02` — `[BEAT_CORE]` "Check the Viaduct Train Roof"
- **Parent Beat:** `L03-B02` (`assets/comics/season_1/level_03/opening_02.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 03` (`20/24`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Two-Shot Over-Shoulder
- **Camera / Lens:** ARRI Alexa 65, 40mm anamorphic, 16:9, f/2.2, dynamic angled frame along wet rail platform
- **Blocking & Action:** Nour points sharply across the rain-lit steel gantry toward the second elevated rail line and signal cabin: *"Check the viaduct train roof. The manifest left minutes ago."* Jashu leans forward beside her, hand already shifting toward his coiled climbing rope and revolver holster.
- **Lighting & Color Grade:** Amber sodium flare (`#FFAE52`) slashing across rain-drenched concrete, cold steel-blue viaduct shadows (`#293D52`) in deep city background.
- **Mood:** Urgent launch into action.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_03/s1_l03_b02_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_03/opening_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l3_viaduct_chase.png`, `@prop_ref`=`assets/sprites/props/prop_signal_relay.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`, `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Nour:** Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Full Generation Prompt:**
  > Photorealistic live-action film frame, 16:9 widescreen, ARRI Alexa 65, 40mm anamorphic, f/2.2, natural grain. Adapt `@panel_ref` on the rain-swept viaduct platform of `@bg_ref` near glowing `@prop_ref`. STRICT FACE AND WARDROBE LOCK: bind Nour to `@nour_face` and `@nour_master` (Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots) and bind Jashu to `@jashu_face` and `@jashu_master` (Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots). Nour points urgently down the elevated train viaduct in pouring rain while Jashu leans into a sprint stance, ready to cross the tracks.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L03-B02-03` — `[TENSION_INSERT]` Signal Lever & Iron Switchyard Gate
- **Parent Beat:** `L03-B02` (`assets/comics/season_1/level_03/opening_02.webp`) | **Role:** `TENSION_INSERT`
- **Batch:** `Batch 03` (`21/24`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium-Low Environmental Insert
- **Camera / Lens:** ARRI Alexa 65, 35mm anamorphic, 16:9, f/2.8, quick tracking push toward signal cabin
- **Blocking & Action:** Above the wet switchyard trench, the steel Signal Cabin upper deck holds a heavy red-painted signal override lever beside locked iron ViaductGate bars as rain pours off overhead catenary wires and sparks crackle blue.
- **Lighting & Color Grade:** Sharp red signal relay glow (`#E5493B`) reflected across wet iron bars and glistening concrete beside cool night-sky blue (`#243647`).
- **Mood:** Mechanical obstacle waiting to be flipped.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_03/s1_l03_b02_03.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_03/opening_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l3_viaduct_chase.png`, `@prop_ref`=`assets/sprites/props/prop_signal_relay.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** None (environmental obstacle insert)
- **Immutable Character Consistency Block(s):**
  - None — Cairo Metro viaduct signal cabin & gate obstacle.
- **Full Generation Prompt:**
  > Photorealistic live-action thriller insert frame, 16:9 widescreen, ARRI Alexa 65, 35mm anamorphic, f/2.8, natural film grain. Grounded in `@panel_ref` and `@bg_ref`, highlighting industrial `@prop_ref` mounted beside a heavy mechanical steel track-switch lever and locked iron viaduct gate in pouring rain. Wet overhead catenary cables shimmer against blurred Cairo skyline lights as red indicator bulbs glow across slick steel decking.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L03-B03-01` — `[BEAT_CORE]` "I'll Cut Across the Track"
- **Parent Beat:** `L03-B03` (`assets/comics/season_1/level_03/opening_03.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 03` (`22/24`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Dynamic Low-Angle Medium
- **Camera / Lens:** ARRI Alexa 65, 28mm anamorphic, 16:9, f/2.4, low Dutch-tilt push-in as Jashu launches
- **Blocking & Action:** Jashu vaults cleanly off the wet Platform 9 concrete parapet mid-stride toward the parallel concrete bridge wall and hanging chain, declaring firmly: *"I'll cut across the track and stop whoever holds it."* Behind him on platform edge, Nour watches ready on comms.
- **Lighting & Color Grade:** Dramatic upward headlight beam (`#F2D8A7`) silhouetting spray behind Jashu's boots against storm-blue viaduct sky (`#2C445C`) and warm sodium highlights.
- **Mood:** Fearless athletic commitment, peak momentum.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_03/s1_l03_b03_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_03/opening_03.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l3_viaduct_chase.png`, `@prop_ref`=`assets/sprites/props/prop_metro_train.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_exact`=`raw_art/JASHU CONCEPT/JASHU EXACT.png`, `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Full Generation Prompt:**
  > Photorealistic live-action action frame, 16:9 widescreen, ARRI Alexa 65, 28mm anamorphic, f/2.4, dynamic water-spray droplets, film grain. Adapt `@panel_ref` along the elevated Cairo viaduct of `@bg_ref` with `@prop_ref` rushing beneath the track crossing. STRICT FACE AND WARDROBE LOCK to `@jashu_exact`, `@jashu_face`, and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Low-angle action shot as Jashu sprints and leaps across rain-slick viaduct rails toward the moving train roof, wet leather jacket flaring, eyes fierce and locked ahead.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L03-B03-02` — `[GAMEPLAY_BRIDGE]` Express Train Roof Duel With Iron Wing Raiders
- **Parent Beat:** `L03-B03` (`assets/comics/season_1/level_03/opening_03.webp`) | **Role:** `GAMEPLAY_BRIDGE`
- **Batch:** `Batch 03` (`23/24`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Wide-Medium Moving Action Tracking
- **Camera / Lens:** ARRI Alexa 65, 28mm anamorphic, 16:9, f/2.8, high-speed tracking rig skimming train roof
- **Blocking & Action:** Atop the corrugated wet steel roof of the speeding express metro train, Jashu ducks a lunging knife slash from a hooded human Iron Wing raider, bracing his boots against wind and rain as sodium viaduct lights strobe past every half-second.
- **Lighting & Color Grade:** Strobe-like warm sodium lamp streaks (`#FFAE52`) cutting across dark storm-blue roof metal (`#1E2E3E`) and crimson raider scarf accents.
- **Mood:** Breakneck rooftop stunt danger.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_03/s1_l03_b03_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_03/opening_03.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l3_viaduct_chase.png`, `@prop_ref`=`assets/sprites/props/prop_metro_train.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@raider_face`=`assets/sprites/ui/knife_flanker_portrait.png`, `@raider_master`=`raw_art/photorealistic_masters/ref_knife_flanker_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
  - **Knife Flanker / Iron Wing Raider:** Hooded mercenary raider, lean athletic build, sharp menacing dark eyes visible above a deep crimson-maroon cloth scarf masking nose and mouth, dark charcoal hooded tactical jacket, combat harness, dark knuckle gloves, twin silver combat knives, dark tactical trousers and boots.
- **Full Generation Prompt:**
  > Photorealistic live-action stunt action frame, 16:9 widescreen, ARRI Alexa 65, 28mm anamorphic, f/2.8, high-shutter rain spray and motion streaks, film grain. Match `@panel_ref` and `@bg_ref` above the wet corrugated steel roof of speeding `@prop_ref`. STRICT FACE AND WARDROBE LOCK: bind Jashu to `@jashu_face` and `@jashu_master` (Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots) and bind his hooded human attacker to `@raider_face` and `@raider_master` (Hooded mercenary raider, lean athletic build, sharp menacing dark eyes visible above a deep crimson-maroon cloth scarf masking nose and mouth, dark charcoal hooded tactical jacket, combat harness, dark knuckle gloves, twin silver combat knives, dark tactical trousers and boots). Jashu slips low beneath a silver blade sweep atop the moving train roof, countering with his survival knife as blurred amber viaduct lights streak past in pouring rain.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L03-B03-03` — `[GAMEPLAY_BRIDGE]` Throwing the Signal Cabin Override Lever
- **Parent Beat:** `L03-B03` (`assets/comics/season_1/level_03/opening_03.webp`) | **Role:** `GAMEPLAY_BRIDGE`
- **Batch:** `Batch 03` (`24/24`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Action Close-Up
- **Camera / Lens:** ARRI Alexa 65, 40mm anamorphic, 16:9, f/2.4, whip-pan from relay sparks onto Jashu
- **Blocking & Action:** Dropping onto the Signal Cabin upper gantry, Jashu yanks the heavy iron switch lever downward beside a sparking signal relay box (`prop_signal_relay.png`), snapping the viaduct signal green and forcing the manifest express onto the final siding platform.
- **Lighting & Color Grade:** Bright emerald-green signal flare (`#4DD48A`) mixing with orange spark shower and wet slate rain shadows.
- **Mood:** Decisive mechanical choke-point cleared.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_03/s1_l03_b03_03.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_03/opening_03.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l3_viaduct_chase.png`, `@prop_ref`=`assets/sprites/props/prop_signal_relay.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_exact`=`raw_art/JASHU CONCEPT/JASHU EXACT.png`, `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Full Generation Prompt:**
  > Photorealistic live-action film frame, 16:9 widescreen, ARRI Alexa 65, 40mm anamorphic, f/2.4, natural grain. Grounded in `@panel_ref` and `@bg_ref`, featuring wet mounted `@prop_ref` beside a heavy steel track-switch lever. STRICT FACE AND WARDROBE LOCK to `@jashu_exact`, `@jashu_face`, and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Jashu braces both boots on the wet steel catwalk and slams the heavy signal lever down with his black fingerless-gloved hands as bright green signal lights ignite across the rainy Cairo viaduct ahead.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

---

## Batch 04 — Act I Part C: Manifest Recovery, Auction Ship Vault & Shard 1 (`22` Shots)

**Assigned Beats:** `L03-B04`..`L03-B05` (`6` shots) + `L04-B01`..`L04-B05` (`16` shots) = **`22` Shots (`<= 24` cap)**

### Level 03 — The Night Viaduct (Ending: `L03-B04`..`L03-B05`, `6` Shots)

#### `S1-L03-B04-01` — `[GAMEPLAY_BRIDGE]` Disarming the Courier on Manifest Platform
- **Parent Beat:** `L03-B04` (`assets/comics/season_1/level_03/ending_01.webp`) | **Role:** `GAMEPLAY_BRIDGE`
- **Batch:** `Batch 04` (`1/22`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Action Framing
- **Camera / Lens:** ARRI Alexa 65, 35mm anamorphic, 16:9, f/2.4, quick low-angle tracking stop on concrete platform
- **Blocking & Action:** On the rain-drenched final Manifest Platform beside the braked metro train (`prop_metro_train.png`) and shipping barrels (`prop_shipping_barrels.png`), Jashu catches the retreating hooded Iron Wing courier's wrist, knocking his silver blade away and wrenching the black waterproof manifest folio free.
- **Lighting & Color Grade:** Warm orange dock/platform wall lamps (`#FFAE52`) cutting through misty blue rain (`#38516B`) and train headlight haze.
- **Mood:** Decisive interception, breath-catching victory.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_03/s1_l03_b04_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_03/ending_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l3_viaduct_chase.png`, `@prop_ref`=`assets/sprites/props/prop_metro_train.png`, `@prop_ref_2`=`assets/sprites/props/prop_shipping_barrels.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@raider_face`=`assets/sprites/ui/knife_flanker_portrait.png`, `@raider_master`=`raw_art/photorealistic_masters/ref_knife_flanker_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
  - **Knife Flanker / Iron Wing Raider:** Hooded mercenary raider, lean athletic build, sharp menacing dark eyes visible above a deep crimson-maroon cloth scarf masking nose and mouth, dark charcoal hooded tactical jacket, combat harness, dark knuckle gloves, twin silver combat knives, dark tactical trousers and boots.
- **Full Generation Prompt:**
  > Photorealistic live-action film frame, 16:9 widescreen, ARRI Alexa 65, 35mm anamorphic, f/2.4, rain spray and natural film grain. Match `@panel_ref` and `@bg_ref` on the wet elevated platform beside stopped `@prop_ref` and stacked `@prop_ref_2`. STRICT FACE AND WARDROBE LOCK: bind Jashu to `@jashu_face` and `@jashu_master` (Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots) and bind the hooded courier to `@raider_face` and `@raider_master` (Hooded mercenary raider, lean athletic build, sharp menacing dark eyes visible above a deep crimson-maroon cloth scarf masking nose and mouth, dark charcoal hooded tactical jacket, combat harness, dark knuckle gloves, twin silver combat knives, dark tactical trousers and boots). Jashu twists the courier's arm down against a wet steel cargo barrel and pulls a soaked black leather manifest folder free in the pouring night rain.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L03-B04-02` — `[BEAT_CORE]` Reading the Stolen Manifest on the Platform
- **Parent Beat:** `L03-B04` (`assets/comics/season_1/level_03/ending_01.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 04` (`2/22`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Close-Up Two-Shot
- **Camera / Lens:** ARRI Alexa 65, 50mm anamorphic, 16:9, f/2.0, slow push-in as Nour joins Jashu
- **Blocking & Action:** Beneath a glowing warm wall lamp on the wet Manifest Platform, Jashu flips open the rain-spotted waterproof ledger folio as Nour steps up beside him shining her brass flashlight across the shipping entry—the manifest names Kareem's auction barge on the Nile.
- **Lighting & Color Grade:** Warm amber flashlight pool (`#FFCF78`) bouncing off wet ledger vellum onto Jashu's and Nour's faces against dark blue rain-swept viaduct steel (`#25374A`).
- **Mood:** Breakthrough revelation, clear next target.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_03/s1_l03_b04_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_03/ending_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l3_viaduct_chase.png`, `@prop_ref`=`assets/sprites/props/prop_dock_lamp_wall.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
  - **Nour:** Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.
- **Full Generation Prompt:**
  > Photorealistic live-action film frame, 16:9 widescreen, ARRI Alexa 65, 50mm anamorphic, f/2.0, wet rain sheen and natural grain. Adapt `@panel_ref` on the rainy viaduct station deck of `@bg_ref` beneath warm glowing `@prop_ref`. STRICT FACE AND WARDROBE LOCK: bind Jashu to `@jashu_face` and `@jashu_master` (Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots) and bind Nour to `@nour_face` and `@nour_master` (Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots). Jashu holds the open damp shipping manifest while Nour aims her brass flashlight over his shoulder onto stamped port seals and river coordinates, both faces tightening with sharp realization.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L03-B04-03` — `[TENSION_INSERT]` Wax-Sealed Nile River Ledger Page
- **Parent Beat:** `L03-B04` (`assets/comics/season_1/level_03/ending_01.webp`) | **Role:** `TENSION_INSERT`
- **Batch:** `Batch 04` (`3/22`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Close-Up Over-Shoulder Insert
- **Camera / Lens:** ARRI Alexa 65, 85mm macro anamorphic, 16:9, f/2.0, shallow focus on folio paper & gloved thumb
- **Blocking & Action:** Raindrops speckle the open damp ledger folio held in Jashu's black fingerless-gloved hands—an inked river bend chart, crimson wax seal, and stamped shipping column identifying Kareem's Nile auction barge.
- **Lighting & Color Grade:** Warm brass flashlight spot (`#FFD485`) across wet cream parchment fibers and red wax seal against dark blurred steel viaduct background.
- **Mood:** Clandestine contraband evidence.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_03/s1_l03_b04_03.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_03/ending_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l3_viaduct_chase.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Full Generation Prompt:**
  > Photorealistic live-action macro insert, 16:9 widescreen, ARRI Alexa 65, 85mm anamorphic, f/2.0, shallow depth of field, film grain. Match `@panel_ref` and `@bg_ref` night rain mood. STRICT WARDROBE AND FACE LOCK to `@jashu_face` and `@jashu_master` (Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots). Raindrops glisten across a damp cream parchment shipping manifest gripped in Jashu's black tactical fingerless gloves, showing a hand-drawn Nile river bend sketch and broken crimson wax seal illuminated by a golden flashlight beam with zero readable text overlays.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L03-B05-01` — `[ESTABLISHING]` Viaduct Overlook Toward the Dark Nile
- **Parent Beat:** `L03-B05` (`assets/comics/season_1/level_03/ending_02.webp`) | **Role:** `ESTABLISHING`
- **Batch:** `Batch 04` (`4/22`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Wide Overlook Frame
- **Camera / Lens:** ARRI Alexa 65, 24mm anamorphic, 16:9, f/3.2, slow crane rise above viaduct parapet
- **Blocking & Action:** From the high concrete edge of the Cairo Metro viaduct, Jashu and Nour look westward past rain-veiled city bridges toward the dark winding ribbon of the Nile River shimmering faintly beneath cloud-broken moonlight.
- **Lighting & Color Grade:** Deep midnight indigo Nile horizon (`#102030`) with amber city bridge lights (`#F5A64A`) reflected dimly on black river water.
- **Mood:** Vast night transition, ominous destination ahead.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_03/s1_l03_b05_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_03/ending_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l3_viaduct_chase.png`, `@bg_ref_2`=`assets/sprites/ui/loading/loading_l03.jpg`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
  - **Nour:** Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.
- **Full Generation Prompt:**
  > Photorealistic live-action film frame, 16:9 widescreen, ARRI Alexa 65, 24mm anamorphic, f/3.2, atmospheric rain haze and film grain. Grounded in `@panel_ref`, `@bg_ref`, and `@bg_ref_2` Cairo viaduct skyline. STRICT FACE AND WARDROBE LOCK: bind Jashu to `@jashu_face` and `@jashu_master` (Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots) and bind Nour to `@nour_face` and `@nour_master` (Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots). Standing beside the wet concrete viaduct rail, Jashu and Nour gaze out across rainy Cairo rooftops toward the dark winding Nile River in the distance.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L03-B05-02` — `[BEAT_CORE]` "Who Is Selling the King's Secret Tonight?"
- **Parent Beat:** `L03-B05` (`assets/comics/season_1/level_03/ending_02.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 04` (`5/22`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Close-Up Profile
- **Camera / Lens:** ARRI Alexa 65, 85mm anamorphic, 16:9, f/1.8, slow push-in on Jashu's rain-streaked profile
- **Blocking & Action:** Rain drips from Jashu's wet jawline as he folds the damp manifest neatly into his leather jacket pocket, dark brown eyes hardened on the Nile riverfront lights, pondering: *"Who is selling the king's secret tonight?"*
- **Lighting & Color Grade:** Amber sodium rim light (`#FFB054`) sculpting wet brow, silver left-ear stud, and damp charcoal bandana against cool midnight indigo (`#182838`).
- **Mood:** Brooding determination, unanswered question.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_03/s1_l03_b05_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_03/ending_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l3_viaduct_chase.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_exact`=`raw_art/JASHU CONCEPT/JASHU EXACT.png`, `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Full Generation Prompt:**
  > Photorealistic live-action portrait frame, 16:9 widescreen, ARRI Alexa 65, 85mm anamorphic, f/1.8, shallow depth of field, natural film grain. Adapt `@panel_ref` against the rain-blurred Cairo viaduct night bokeh of `@bg_ref`. STRICT FACE AND WARDROBE LOCK to `@jashu_exact`, `@jashu_face`, and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Close-up profile of Jashu folding the wet leather manifest away in midnight rain, warm amber sodium light glinting off his wet hair and silver ear stud as he gazes gravely toward the distant Nile.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L03-B05-03` — `[TRAVEL_TRANSITION]` Descent Toward the Riverbank Skiff
- **Parent Beat:** `L03-B05` (`assets/comics/season_1/level_03/ending_02.webp`) | **Role:** `TRAVEL_TRANSITION`
- **Batch:** `Batch 04` (`6/22`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Wide-Medium Moving Follow
- **Camera / Lens:** ARRI Alexa 65, 35mm anamorphic, 16:9, f/2.8, smooth tracking down steel viaduct service stairs
- **Blocking & Action:** Jashu jogs down wet iron viaduct service stairs toward an awaiting dark river-access alley where Nour flashes her signal beacon once, launching the Nile river approach of Level 04.
- **Lighting & Color Grade:** Transition from warm orange viaduct lights above into cool dark Nile riverbank mist (`#142436`) below.
- **Mood:** Seamless bridge to river infiltration.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_03/s1_l03_b05_03.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_03/ending_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l3_viaduct_chase.png`, `@prop_ref`=`assets/sprites/props/prop_dock_lamp_wall.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_exact`=`raw_art/JASHU CONCEPT/JASHU EXACT.png`, `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Full Generation Prompt:**
  > Photorealistic live-action film frame, 16:9 widescreen, ARRI Alexa 65, 35mm anamorphic, f/2.8, rain mist and natural film grain. Match `@panel_ref` and `@bg_ref` with wet iron stairs beneath industrial `@prop_ref`. STRICT FACE AND WARDROBE LOCK to `@jashu_exact`, `@jashu_face`, and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Jashu descends the wet iron service stairs rapidly toward the dark Nile riverbank haze, checking the coiled rope strapped to his olive backpack.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

---

### Level 04 — The Auction Ship (`L04-B01`..`L04-B05`, `16` Shots)

#### `S1-L04-B01-01` — `[ESTABLISHING]` Nile River Night & Kareem's Auction Ship
- **Parent Beat:** `L04-B01` (`assets/comics/season_1/level_04/opening_01.webp`) | **Role:** `ESTABLISHING`
- **Batch:** `Batch 04` (`7/22`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Wide Waterline Establishing
- **Camera / Lens:** ARRI Alexa 65, 24mm anamorphic, 16:9, f/2.8, slow low water-skimming push across dark Nile swells
- **Blocking & Action:** Across black moon-silvered Nile water framed by dark riverside reeds, Kareem's large steel black-market auction ship steams slowly toward a broad river bend, draped in warm hanging oil lanterns along its crane rigging and timber-trimmed upper hold.
- **Lighting & Color Grade:** Deep cold Nile midnight blue (`#0E1D2E`) countered by golden-amber hanging ship lanterns (`#FFB459`) trembling in long reflections across black ripples.
- **Mood:** Floating illicit market, veiled danger on water.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_04/s1_l04_b01_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_04/opening_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l4_auction_ship.png`, `@prop_ref`=`assets/sprites/props/prop_hanging_lantern.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** None (waterline ship establishing shot)
- **Immutable Character Consistency Block(s):**
  - None — Kareem's nighttime Nile auction ship (`Crate 09` absent, `0` knocks).
- **Full Generation Prompt:**
  > Photorealistic live-action maritime film frame, 16:9 widescreen, ARRI Alexa 65, 24mm anamorphic, f/2.8, natural film grain. Match the nighttime Nile river silhouette, rigging cranes, and lantern-lit steel hull of `@panel_ref` and `@bg_ref`, illuminating the decks with warm swaying `@prop_ref`. Shot just above dark glassy Nile water as Kareem's heavy black-market auction barge glides slowly toward a misty river bend, golden lantern reflections rippling across black currents while armed sentries patrol the stern rail.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L04-B01-02` — `[BEAT_CORE]` Approaching the Stern Wake Under Cover of Mist
- **Parent Beat:** `L04-B01` (`assets/comics/season_1/level_04/opening_01.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 04` (`8/22`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium-Wide Boat POV
- **Camera / Lens:** ARRI Alexa 65, 35mm anamorphic, 16:9, f/2.4, gentle boat-bobbing stabilized frame behind Jashu
- **Blocking & Action:** Crouched near the bow of a low black inflatable Zodiac skiff (`prop_exit_zodiac_boat.png`) idling quietly inside the auction ship's dark stern wake, Jashu studies the steel boarding deck and hanging crane chains with binoculars lowered in hand.
- **Lighting & Color Grade:** Cold river mist blue (`#23384D`) on Jashu's shoulders and rubber Zodiac hull; warm amber hull lamps (`#FFB459`) spilling down the stern plating ahead.
- **Mood:** Covert boarding countdown.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_04/s1_l04_b01_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_04/opening_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l4_auction_ship.png`, `@prop_ref`=`assets/sprites/props/prop_exit_zodiac_boat.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_exact`=`raw_art/JASHU CONCEPT/JASHU EXACT.png`, `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Full Generation Prompt:**
  > Photorealistic live-action film frame, 16:9 widescreen, ARRI Alexa 65, 35mm anamorphic, f/2.4, river spray and natural film grain. Adapt `@panel_ref` and `@bg_ref`, seating Jashu low inside dark matte rubber `@prop_ref` gliding silently beside the towering steel stern of Kareem's auction barge. STRICT FACE AND WARDROBE LOCK to `@jashu_exact`, `@jashu_face`, and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Jashu peers up past the slick hull edge toward amber lanterns swinging above the boarding deck, one gloved hand gripping a grappling hook line.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L04-B01-03` — `[TENSION_INSERT]` Stern Mooring Bollard & Wet Boarding Rope
- **Parent Beat:** `L04-B01` (`assets/comics/season_1/level_04/opening_01.webp`) | **Role:** `TENSION_INSERT`
- **Batch:** `Batch 04` (`9/22`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Close-Up Action Insert
- **Camera / Lens:** ARRI Alexa 65, 65mm anamorphic, 16:9, f/2.2, tight upward tilt onto steel deck edge
- **Blocking & Action:** A dark carabiner and braided climbing rope from Jashu's backpack lock silently around the heavy iron stern mooring bollard (`prop_mooring_bollard.png`) on the auction ship's wet steel deck, pulling taut as Jashu hauls himself over the rail.
- **Lighting & Color Grade:** Warm lantern amber grazing wet rusted steel deck plates and iron bollard patina against pitch-black Nile water below.
- **Mood:** Silent infiltration breach.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_04/s1_l04_b01_03.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_04/opening_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l4_auction_ship.png`, `@prop_ref`=`assets/sprites/props/prop_mooring_bollard.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Full Generation Prompt:**
  > Photorealistic live-action thriller insert, 16:9 widescreen, ARRI Alexa 65, 65mm anamorphic, f/2.2, crisp material textures and film grain. Grounded in `@panel_ref` and `@bg_ref`, focusing on wet heavy cast-iron `@prop_ref` bolted to the auction ship's steel stern deck. STRICT WARDROBE AND FACE LOCK to `@jashu_face` and `@jashu_master` (Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots). Jashu's black fingerless-gloved hands pull taut on a silver carabiner and climbing rope looped around the iron mooring bollard as he vaults quietly onto the lantern-lit deck.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L04-B02-01` — `[TRAVEL_TRANSITION]` Slipping Through Stern Cargo Crates
- **Parent Beat:** `L04-B02` (`assets/comics/season_1/level_04/opening_02.webp`) | **Role:** `TRAVEL_TRANSITION`
- **Batch:** `Batch 04` (`10/22`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Low Tracking
- **Camera / Lens:** ARRI Alexa 65, 35mm anamorphic, 16:9, f/2.4, low Steadicam creeping behind ancient wooden crates
- **Blocking & Action:** Crouched behind stacked antique shipping crates (`prop_ancient_crate.png`) and steel barrels on the wet boarding deck, Jashu spots armed Iron Wing deck guards patrolling past velvet-draped auction lot pallets below the crane rigging.
- **Lighting & Color Grade:** Warm swaying deck lanterns (`#FFB459`) casting long shifting shadows across steel bulkheads; cool steel-blue moonlight along upper rigging (`#3E556B`).
- **Mood:** Cat-and-mouse stealth among illicit antiquities.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_04/s1_l04_b02_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_04/opening_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l4_auction_ship.png`, `@prop_ref`=`assets/sprites/props/prop_ancient_crate.png`, `@prop_ref_2`=`assets/sprites/props/prop_shipping_barrels.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_exact`=`raw_art/JASHU CONCEPT/JASHU EXACT.png`, `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Full Generation Prompt:**
  > Photorealistic live-action film frame, 16:9 widescreen, ARRI Alexa 65, 35mm anamorphic, f/2.4, natural film grain. Grounded in `@panel_ref` and `@bg_ref` on the steel boarding deck stacked with `@prop_ref` and `@prop_ref_2`. STRICT FACE AND WARDROBE LOCK to `@jashu_exact`, `@jashu_face`, and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Jashu crouches quietly behind weathered wooden excavation crates, eyes tracking two distant silhouetted deck guards moving under warm amber ship lanterns.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L04-B02-02` — `[BEAT_CORE]` "Kareem Is Selling Something From Nesu-Nakht's Past"
- **Parent Beat:** `L04-B02` (`assets/comics/season_1/level_04/opening_02.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 04` (`11/22`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Close-Up
- **Camera / Lens:** ARRI Alexa 65, 50mm anamorphic, 16:9, f/2.0, tight push-in as Jashu keys his radio
- **Blocking & Action:** Tucked beside a steel winch bulkhead beneath a warm hanging lantern, Jashu pulls the damp manifest sheet against a crate lid, whispering firmly into his collar radio mic: *"Kareem is selling something taken from King Nesu-Nakht's past."*
- **Lighting & Color Grade:** Warm lantern tungsten (`#F2B05E`) illuminating Jashu's cheek and brass bandolier shells against cold deep blue river shadows (`#172838`).
- **Mood:** Focused indignation, moral stake crystalizing.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_04/s1_l04_b02_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_04/opening_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l4_auction_ship.png`, `@prop_ref`=`assets/sprites/props/prop_hanging_lantern.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_exact`=`raw_art/JASHU CONCEPT/JASHU EXACT.png`, `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Full Generation Prompt:**
  > Photorealistic live-action film frame, 16:9 widescreen, ARRI Alexa 65, 50mm anamorphic, f/2.0, shallow depth of field, natural film grain. Adapt `@panel_ref` on the shadowed ship deck of `@bg_ref` lit by swaying `@prop_ref`. STRICT FACE AND WARDROBE LOCK to `@jashu_exact`, `@jashu_face`, and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Jashu speaks quietly into his handheld radio while glancing past a steel cargo bulkhead toward the illuminated upper auction hatch, determined and alert.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L04-B02-03` — `[TENSION_INSERT]` Masked Auction Crowd Through Hatch Grating
- **Parent Beat:** `L04-B02` (`assets/comics/season_1/level_04/opening_02.webp`) | **Role:** `TENSION_INSERT`
- **Batch:** `Batch 04` (`12/22`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** High-Angle Spy-Hole POV
- **Camera / Lens:** ARRI Alexa 65, 65mm anamorphic, 16:9, f/2.4, looking downward past iron ventilation slats
- **Blocking & Action:** Through heavy steel deck grating from above, black-market buyers in dark coats sit quietly inside the lantern-lit cargo auction hold before an empty velvet display pedestal guarded by armed Iron Wing sentries—the stolen shard still locked deeper in the ship's vault.
- **Lighting & Color Grade:** Warm amber chandelier/lantern glow (`#EFA54D`) below dark iron foreground grate silhouettes (`#121820`).
- **Mood:** Clandestine underworld stakes.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_04/s1_l04_b02_03.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_04/opening_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l04_ship_vault_interior.png`, `@prop_ref`=`assets/sprites/props/prop_hanging_lantern.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** None (clandestine auction hold POV)
- **Immutable Character Consistency Block(s):**
  - None — anonymous black-market buyers inside auction hold viewed through deck grate.
- **Full Generation Prompt:**
  > Photorealistic live-action POV spy shot, 16:9 widescreen, ARRI Alexa 65, 65mm anamorphic, f/2.4, natural film grain. Match the moody ship interior aesthetic of `@panel_ref` and `@bg_ref` illuminated by warm hanging `@prop_ref`. Looking sharply downward between heavy riveted steel deck ventilation bars into a dimly lit cargo auction hall where quiet suited black-market bidders wait around an empty velvet-draped stage guarded by armed mercenaries.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L04-B03-01` — `[BEAT_CORE]` Nour's Urgent Comms: "Before the River Bend"
- **Parent Beat:** `L04-B03` (`assets/comics/season_1/level_04/opening_03.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 04` (`13/22`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Close-Up (Remote Shoreline Intercut)
- **Camera / Lens:** ARRI Alexa 65, 50mm anamorphic, 16:9, f/2.0, steady handheld riverbank frame
- **Blocking & Action:** Intercut to Nour on a dark Nile shoreline stone embankment near a parked field vehicle, holding a glowing river-chart tablet and radio handset as she tracks the barge's navigation lights: *"Get the shard before the ship clears the river bend."*
- **Lighting & Color Grade:** Cool blue riverbank moonlight (`#2F4863`) balanced by warm soft tablet glow (`#E5BA73`) on Nour's chin and teal denim collar.
- **Mood:** Urgent race against river geography.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_04/s1_l04_b03_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_04/opening_03.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l4_auction_ship.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`
- **Immutable Character Consistency Block(s):**
  - **Nour:** Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.
- **Full Generation Prompt:**
  > Photorealistic live-action film frame, 16:9 widescreen, ARRI Alexa 65, 50mm anamorphic, f/2.0, shallow depth of field, natural grain. Adapt `@panel_ref` against the moonlit Nile riverbank night of `@bg_ref`. STRICT FACE AND WARDROBE LOCK to `@nour_face` and `@nour_master`: Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots. Standing on damp Nile embankment stones at night, Nour holds a rugged field radio to her lips while warm instrument glow from a handheld river map lights her urgent, focused features as distant barge lights round the river bend behind her.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L04-B03-02` — `[GAMEPLAY_BRIDGE]` Crane Rigging & Winch Gallery Sprint
- **Parent Beat:** `L04-B03` (`assets/comics/season_1/level_04/opening_03.webp`) | **Role:** `GAMEPLAY_BRIDGE`
- **Batch:** `Batch 04` (`14/22`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Wide Dynamic Action
- **Camera / Lens:** ARRI Alexa 65, 28mm anamorphic, 16:9, f/2.8, sweeping side-tracking gantry shot
- **Blocking & Action:** High above the wet barge mid-deck in the raised Winch Gallery, Jashu swings across an iron chain toward a hanging steel catwalk while dodging an Iron Wing knife flanker leaping down from rigging crates; dark Nile river rushes past below.
- **Lighting & Color Grade:** Cold river moonlight (`#45607D`) and warm amber winch lamps (`#FFB459`) slicing through steam from lower ballast vents.
- **Mood:** Vertical maritime agility, ticking deadline.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_04/s1_l04_b03_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_04/opening_03.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l4_auction_ship.png`, `@prop_ref`=`assets/sprites/props/prop_hanging_lantern.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@raider_face`=`assets/sprites/ui/knife_flanker_portrait.png`, `@raider_master`=`raw_art/photorealistic_masters/ref_knife_flanker_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
  - **Knife Flanker / Iron Wing Raider:** Hooded mercenary raider, lean athletic build, sharp menacing dark eyes visible above a deep crimson-maroon cloth scarf masking nose and mouth, dark charcoal hooded tactical jacket, combat harness, dark knuckle gloves, twin silver combat knives, dark tactical trousers and boots.
- **Full Generation Prompt:**
  > Photorealistic live-action action frame, 16:9 widescreen, ARRI Alexa 65, 28mm anamorphic, f/2.8, natural film grain. Match `@panel_ref` and `@bg_ref` across the barge's upper crane rigging and steel winch gallery lit by swaying `@prop_ref`. STRICT FACE AND WARDROBE LOCK: bind Jashu to `@jashu_face` and `@jashu_master` (Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots) and bind the pursuing mercenary to `@raider_face` and `@raider_master` (Hooded mercenary raider, lean athletic build, sharp menacing dark eyes visible above a deep crimson-maroon cloth scarf masking nose and mouth, dark charcoal hooded tactical jacket, combat harness, dark knuckle gloves, twin silver combat knives, dark tactical trousers and boots). Jashu swings dynamically by one gloved hand off a heavy iron hoist chain across a wet steel catwalk gap, kicking back a hooded knife raider above churning black Nile water.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L04-B03-03` — `[TRAVEL_TRANSITION]` Breaching the Nesu-Nakht Vault Bulkhead
- **Parent Beat:** `L04-B03` (`assets/comics/season_1/level_04/opening_03.webp`) | **Role:** `TRAVEL_TRANSITION`
- **Batch:** `Batch 04` (`15/22`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Low Over-Shoulder
- **Camera / Lens:** ARRI Alexa 65, 35mm anamorphic, 16:9, f/2.4, steady push through opened vault hatch
- **Blocking & Action:** Dropping down into the lower stern bulkhead, Jashu shoves the unlocked heavy iron Winch_BulkheadGate door inward into Kareem's timber-and-stone private relic vault (`bg_l04_ship_vault_interior.png`), revolver drawn low at his side.
- **Lighting & Color Grade:** Warm amber interior oil-lamp glow (`#F2CE8E`) pouring out around Jashu's shoulders into the cool blue steel corridor behind him.
- **Mood:** Threshold of truth inside the smuggler's sanctum.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_04/s1_l04_b03_03.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_04/opening_03.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l04_ship_vault_interior.png`, `@prop_ref`=`assets/sprites/props/prop_ancient_crate.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_exact`=`raw_art/JASHU CONCEPT/JASHU EXACT.png`, `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Full Generation Prompt:**
  > Photorealistic live-action film frame, 16:9 widescreen, ARRI Alexa 65, 35mm anamorphic, f/2.4, natural film grain. Transition from `@panel_ref` into the warm stone-and-timber relic vault interior of `@bg_ref` stacked with `@prop_ref`. STRICT FACE AND WARDROBE LOCK to `@jashu_exact`, `@jashu_face`, and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Jashu pushes open a heavy riveted iron vault bulkhead, stepping silently into a warm amber-lit smuggling chamber lined with ancient stone relics, revolver held low and ready.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L04-B04-01` — `[GAMEPLAY_BRIDGE]` Amber Shard 1 on the Nesu-Nakht Pedestal
- **Parent Beat:** `L04-B04` (`assets/comics/season_1/level_04/ending_01.webp`) | **Role:** `GAMEPLAY_BRIDGE`
- **Batch:** `Batch 04` (`16/22`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium-Wide Standoff Reveal
- **Camera / Lens:** ARRI Alexa 65, 35mm anamorphic, 16:9, f/2.4, slow dolly forward into vault center
- **Blocking & Action:** Inside the Nesu-Nakht vault, Jashu confronts Kareem standing beside an open velvet-lined iron display pedestal where **Shard 1** (`prop_shard_1.png` — translucent honey-amber gemstone mounted in a gold-bronze winged scarab corner piece with a hemp-tied terracotta clay tag) catches the warm lantern light; Kareem reaches to snatch it away before noticing the carved mark.
- **Lighting & Color Grade:** Rich honey-amber relic glow (`#F2B649`) illuminating the center table against warm stone vault walls (`#6B604C`) and shadowed riveted hull ribs.
- **Mood:** Sudden face-off over an ancient relic.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_04/s1_l04_b04_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_04/ending_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l04_ship_vault_interior.png`, `@prop_ref`=`assets/sprites/props/prop_shard_1.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@kareem_face`=`assets/sprites/ui/kareem_portrait.png`, `@kareem_master`=`raw_art/photorealistic_masters/ref_kareem_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
  - **Kareem:** Rugged Egyptian man, late-30s to early-40s, sharp angular jaw, prominent straight nose, intense dark brows, swept-back dark hair with subtle grey at temples, short trimmed dark beard with faint grey chin flecks; charcoal-black blazer with sleeves slightly pushed up over deep crimson-burgundy open-collar button shirt, dark tactical cargo trousers, brown leather belt hip holster with compact semi-auto pistol, black leather dress-field boots.
- **Full Generation Prompt:**
  > Photorealistic live-action film frame, 16:9 widescreen, ARRI Alexa 65, 35mm anamorphic, f/2.4, natural film grain. Match the vault atmosphere of `@panel_ref` and `@bg_ref`, featuring `@prop_ref` (a fractured corner piece of carved gold-bronze winged scarab housing glowing honey-amber translucent gemstone with a hemp-tied terracotta clay tag) resting in an open velvet vault case between the two men. STRICT FACE AND WARDROBE LOCK: bind Jashu on frame left to `@jashu_face` and `@jashu_master` (Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots) and bind Kareem on frame right to `@kareem_face` and `@kareem_master` (Rugged Egyptian man, late-30s to early-40s, sharp angular jaw, prominent straight nose, intense dark brows, swept-back dark hair with subtle grey at temples, short trimmed dark beard with faint grey chin flecks; charcoal-black blazer with sleeves slightly pushed up over deep crimson-burgundy open-collar button shirt, dark tactical cargo trousers, brown leather belt hip holster with compact semi-auto pistol, black leather dress-field boots). Jashu levels his revolver calmly toward Kareem across the display table just as Kareem lifts the amber-and-bronze scarab shard and notices the ancient terracotta tag.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L04-B04-02` — `[BEAT_CORE]` Kareem Drops the Stone in Unexplained Terror
- **Parent Beat:** `L04-B04` (`assets/comics/season_1/level_04/ending_01.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 04` (`17/22`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Close-Up Reaction
- **Camera / Lens:** ARRI Alexa 65, 50mm anamorphic, 16:9, f/2.0, tight push-in on Kareem's face and open hand
- **Blocking & Action:** The blood drains from Kareem's rugged face as he recognizes the Nesu-Nakht stone; his fingers jerk open in genuine, involuntary terror—NOT anger, NOT smugness—letting the honey-amber Shard 1 (`prop_shard_1.png`) drop onto the stone floor/velvet mat as he stumbles backward.
- **Lighting & Color Grade:** Warm amber bounce light from the dropped shard (`#FFB84D`) hitting Kareem's pale shocked jaw and wide dark eyes against deep shadowed crimson shirt folds (`#2B181A`).
- **Mood:** Sudden primal dread, shocking reversal of villain expectation.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_04/s1_l04_b04_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_04/ending_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l04_ship_vault_interior.png`, `@prop_ref`=`assets/sprites/props/prop_shard_1.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@kareem_face`=`assets/sprites/ui/kareem_portrait.png`, `@kareem_master`=`raw_art/photorealistic_masters/ref_kareem_master.png`
- **Immutable Character Consistency Block(s):**
  - **Kareem:** Rugged Egyptian man, late-30s to early-40s, sharp angular jaw, prominent straight nose, intense dark brows, swept-back dark hair with subtle grey at temples, short trimmed dark beard with faint grey chin flecks; charcoal-black blazer with sleeves slightly pushed up over deep crimson-burgundy open-collar button shirt, dark tactical cargo trousers, brown leather belt hip holster with compact semi-auto pistol, black leather dress-field boots.
- **Full Generation Prompt:**
  > Photorealistic live-action film frame, 16:9 widescreen, ARRI Alexa 65, 50mm anamorphic, f/2.0, shallow depth of field, natural film grain. Adapt `@panel_ref` inside the stone vault of `@bg_ref`, showing `@prop_ref` (a honey-amber translucent gemstone set in gold-bronze winged scarab bronze) tumbling from Kareem's startled hand onto the table below. STRICT FACE AND WARDROBE LOCK to `@kareem_face` and `@kareem_master`: Rugged Egyptian man, late-30s to early-40s, sharp angular jaw, prominent straight nose, intense dark brows, swept-back dark hair with subtle grey at temples, short trimmed dark beard with faint grey chin flecks; charcoal-black blazer with sleeves slightly pushed up over deep crimson-burgundy open-collar button shirt, dark tactical cargo trousers, brown leather belt hip holster with compact semi-auto pistol, black leather dress-field boots. Kareem recoils sharply with wide eyes, parted lips, and genuine, uncontrollable fear on his face—never drawing his holstered gun—as he drops the glowing amber scarab shard as if burned.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L04-B04-03` — `[REACTION_REVERSE]` Kareem Flees Into the Mist While Jashu Secures Shard 1
- **Parent Beat:** `L04-B04` (`assets/comics/season_1/level_04/ending_01.webp`) | **Role:** `REACTION_REVERSE`
- **Batch:** `Batch 04` (`18/22`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Two-Shot Depth-Split
- **Camera / Lens:** ARRI Alexa 65, 40mm anamorphic, 16:9, f/2.2, deep focus split across foreground Jashu and background hatch
- **Blocking & Action:** In the foreground, Jashu lowers his revolver in surprise and kneels swiftly to scoop up the dropped honey-amber Shard 1 (`prop_shard_1.png`) untouched; in the background doorway, Kareem sprints frantically through the open stern hatch into the river night without firing a shot.
- **Lighting & Color Grade:** Warm amber vault lamps (`#F2CE8E`) over Jashu in foreground; cold misty Nile river blue (`#16283B`) framing Kareem's fleeing silhouette at the stern hatch.
- **Mood:** Baffled victory, unanswered fear.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_04/s1_l04_b04_03.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_04/ending_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l04_ship_vault_interior.png`, `@prop_ref`=`assets/sprites/props/prop_shard_1.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@kareem_face`=`assets/sprites/ui/kareem_portrait.png`, `@kareem_master`=`raw_art/photorealistic_masters/ref_kareem_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
  - **Kareem:** Rugged Egyptian man, late-30s to early-40s, sharp angular jaw, prominent straight nose, intense dark brows, swept-back dark hair with subtle grey at temples, short trimmed dark beard with faint grey chin flecks; charcoal-black blazer with sleeves slightly pushed up over deep crimson-burgundy open-collar button shirt, dark tactical cargo trousers, brown leather belt hip holster with compact semi-auto pistol, black leather dress-field boots.
- **Full Generation Prompt:**
  > Photorealistic live-action film frame, 16:9 widescreen, ARRI Alexa 65, 40mm anamorphic, f/2.2, deep cinematic staging, natural film grain. Match `@panel_ref` and `@bg_ref`, with glowing honey-amber `@prop_ref` in Jashu's foreground gloved hand. STRICT FACE AND WARDROBE LOCK: bind Jashu in sharp foreground to `@jashu_face` and `@jashu_master` (Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots) and bind Kareem in the open background stern hatchway to `@kareem_face` and `@kareem_master` (Rugged Egyptian man, late-30s to early-40s, sharp angular jaw, prominent straight nose, intense dark brows, swept-back dark hair with subtle grey at temples, short trimmed dark beard with faint grey chin flecks; charcoal-black blazer with sleeves slightly pushed up over deep crimson-burgundy open-collar button shirt, dark tactical cargo trousers, brown leather belt hip holster with compact semi-auto pistol, black leather dress-field boots). Jashu bends to lift the dropped amber scarab shard while looking over his shoulder in astonishment as Kareem bolts desperately out through the misty open bulkhead hatch into the Nile night.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L04-B04-04` — `[TENSION_INSERT]` Macro Close-Up of Honey-Amber Shard 1 & Clay Tag
- **Parent Beat:** `L04-B04` (`assets/comics/season_1/level_04/ending_01.webp`) | **Role:** `TENSION_INSERT`
- **Batch:** `Batch 04` (`19/22`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Extreme Close-Up Insert
- **Camera / Lens:** ARRI Alexa 65, 85mm macro anamorphic, 16:9, f/2.0, razor-sharp jewel and bronze relief detail
- **Blocking & Action:** Jashu's black fingerless-gloved palm holds **Shard 1** (`prop_shard_1.png`) steady under warm lantern light—a luminous honey-amber translucent gemstone inlaid in an intricate gold-bronze winged scarab corner fragment, still tied by hemp twine to a small incised terracotta clay tag identifying King Nesu-Nakht.
- **Lighting & Color Grade:** Warm internal golden-honey refraction (`#F5A832`) glowing within translucent amber crystal and antiqued verdigris bronze wings against soft dark vault bokeh.
- **Mood:** Ancient majesty, tangible first piece of the broken Heart Scarab.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_04/s1_l04_b04_04.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_04/ending_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l04_ship_vault_interior.png`, `@prop_ref`=`assets/sprites/props/prop_shard_1.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Full Generation Prompt:**
  > Photorealistic live-action macro prop insert, 16:9 widescreen, ARRI Alexa 65, 85mm anamorphic, f/2.0, ultra-crisp optical refraction, natural film grain. Grounded in `@panel_ref` and `@bg_ref`, rendering `@prop_ref` with absolute fidelity as a triangular fractured corner relic of weathered gold-bronze carved into a winged Egyptian scarab clutching a radiant, translucent honey-amber gemstone with fractured crystal edges and a small ancient terracotta clay tag tied beside it with rough twine. STRICT WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots (black tactical fingerless glove and distressed brown leather jacket sleeve cuff cradling the relic). Warm lantern light refracts richly through the glowing honey-amber stone while dark vault shadows blur softly behind Jashu's gloved hand, with zero readable UI text or overlays.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L04-B05-01` — `[TRAVEL_TRANSITION]` Zodiac Boat Escape Off the Stern
- **Parent Beat:** `L04-B05` (`assets/comics/season_1/level_04/ending_02.webp`) | **Role:** `TRAVEL_TRANSITION`
- **Batch:** `Batch 04` (`20/22`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Wide Waterline Action
- **Camera / Lens:** ARRI Alexa 65, 28mm anamorphic, 16:9, f/2.8, low boat-mounted tracking chase shot
- **Blocking & Action:** Jashu vaults onto the waiting black inflatable Zodiac boat (`prop_exit_zodiac_boat.png`), cranks the outboard motor, and banks sharply away across moonlit Nile chop as auction ship alarms echo off the dark water and lantern light recedes behind him.
- **Lighting & Color Grade:** Cold midnight Nile blue (`#0E1F33`), white wake foam catching moonlight, receding warm amber lanterns (`#FFB459`) on the massive barge hull behind.
- **Mood:** Clean escape, breathless quiet returning over water.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_04/s1_l04_b05_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_04/ending_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l4_auction_ship.png`, `@prop_ref`=`assets/sprites/props/prop_exit_zodiac_boat.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_exact`=`raw_art/JASHU CONCEPT/JASHU EXACT.png`, `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Full Generation Prompt:**
  > Photorealistic live-action maritime film frame, 16:9 widescreen, ARRI Alexa 65, 28mm anamorphic, f/2.8, dynamic water spray and natural film grain. Adapt `@panel_ref` on the dark Nile River of `@bg_ref`, seating Jashu at the tiller of dark matte rubber `@prop_ref` carving white wake through midnight swells. STRICT FACE AND WARDROBE LOCK to `@jashu_exact`, `@jashu_face`, and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Jashu steers the speeding inflatable Zodiac skiff away from the receding lantern-lit auction ship, spray glistening on his brown leather jacket as he turns toward the open river bend.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L04-B05-02` — `[BEAT_CORE]` "Why Does Kareem Fear This Old Stone?"
- **Parent Beat:** `L04-B05` (`assets/comics/season_1/level_04/ending_02.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 04` (`21/22`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Close-Up on Dark Water
- **Camera / Lens:** ARRI Alexa 65, 50mm anamorphic, 16:9, f/2.0, steady bow-mounted frame looking back at Jashu
- **Blocking & Action:** Gliding smoothly through quiet mid-river mist far from the ship, Jashu throttles down the Zodiac outboard and holds honey-amber Shard 1 (`prop_shard_1.png`) up slightly between his eyes and the distant barge lights—the warm amber glow reflecting in his eyes as the unanswered Act I question hangs over the Nile: *"Why does Kareem fear this old stone?"*
- **Lighting & Color Grade:** Cool blue Nile moonlight (`#243B52`) contrasting sharply with warm honey-amber stone glow (`#F5A832`) on Jashu's cheek, nose bridge, and leather bandana.
- **Mood:** Haunting Act I cliff-turn, deep respect for an ancient secret.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_04/s1_l04_b05_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_04/ending_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l4_auction_ship.png`, `@prop_ref`=`assets/sprites/props/prop_shard_1.png`, `@prop_ref_2`=`assets/sprites/props/prop_exit_zodiac_boat.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_exact`=`raw_art/JASHU CONCEPT/JASHU EXACT.png`, `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Full Generation Prompt:**
  > Photorealistic live-action film frame, 16:9 widescreen, ARRI Alexa 65, 50mm anamorphic, f/2.0, shallow depth of field, natural film grain. Adapt `@panel_ref` on the dark moonlit Nile of `@bg_ref`, seating Jashu inside `@prop_ref_2` while holding glowing honey-amber `@prop_ref` (gold-bronze winged scarab corner piece with translucent amber stone) in his black fingerless-gloved hand. STRICT FACE AND WARDROBE LOCK to `@jashu_exact`, `@jashu_face`, and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Soft warm amber radiance from the relic washes across Jashu's thoughtful, troubled face as the auction ship's distant lights fade into river mist behind him.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L04-B05-03` — `[ESTABLISHING]` Zodiac Skiff Heading South Toward Dahshur Dawn
- **Parent Beat:** `L04-B05` (`assets/comics/season_1/level_04/ending_02.webp`) | **Role:** `ESTABLISHING`
- **Batch:** `Batch 04` (`22/22`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Wide Horizon Pull-Away
- **Camera / Lens:** ARRI Alexa 65, 24mm anamorphic, 16:9, f/3.5, slow rising aerial pull-back over Nile water
- **Blocking & Action:** The lone black Zodiac boat cuts a clean silver V-wake south down the wide dark Nile beneath pre-dawn stars, leaving Cairo's amber horizon behind as the trail of Kareem's abandoned map points toward the desert pyramids of Dahshur (Act II bridge).
- **Lighting & Color Grade:** Pre-dawn deep slate-blue sky (`#142438`) kissing dark mirror-like river ripples and faint pale silver desert haze on the southern horizon.
- **Mood:** Expansive transition from Act I urban/river noir into Act II desert mystery.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_04/s1_l04_b05_03.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_04/ending_02.webp`, `@bg_ref`=`assets/sprites/ui/loading/loading_l04.jpg`, `@prop_ref`=`assets/sprites/props/prop_exit_zodiac_boat.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Full Generation Prompt:**
  > Photorealistic live-action aerial wide frame, 16:9 widescreen, ARRI Alexa 65, 24mm anamorphic, f/3.5, crisp natural film grain. Match the nocturnal river mood of `@panel_ref` and `@bg_ref`, showing `@prop_ref` steaming southward across calm black Nile water. STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Framed from a rising aerial camera as Jashu pilots the small Zodiac at the stern, carving a pale silver wake toward the dark southern desert horizon before dawn, closing Act I in quiet mystery.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.
