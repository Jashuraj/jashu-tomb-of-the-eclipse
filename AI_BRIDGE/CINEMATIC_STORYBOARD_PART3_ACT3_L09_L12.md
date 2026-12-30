# CINEMATIC STORYBOARD PART 3: ACT III (`L09`–`L12`)

**Project:** *Jashu: Tomb of the Eclipse — Season 1: The Second Crown*  
**Master Pack:** [CINEMATIC_STORYBOARD_16X9_MASTER_PACK.md](./CINEMATIC_STORYBOARD_16X9_MASTER_PACK.md)  
**Previous Part:** [CINEMATIC_STORYBOARD_PART2_ACT2_L05_L08.md](./CINEMATIC_STORYBOARD_PART2_ACT2_L05_L08.md) | **Next Part:** [CINEMATIC_STORYBOARD_PART4_ACT4_L13_L16.md](./CINEMATIC_STORYBOARD_PART4_ACT4_L13_L16.md)  
**Scope:** Act III (`L09`–`L12`, 17 canonical beats expanded into **57** 16:9 photorealistic live-action shots across Google Flow **Batches 08, 09, 10**).  
**Target Staging Root:** `raw_art/cinematic_storyboard_16x9/` (live `assets/comics/season_1/` `.webp` files are NEVER overwritten).

---

## Act III Batch Summary & Canon Locks

| Batch ID | Levels & Beats Covered | Beat Count | Total Shots (`<= 24`) | Primary Canon & Reveal Locks |
|---|---|---|---|---|
| `Batch 08` | `L09-B01`..`L09-B04` (12), `L10-B01`..`L10-B02` (7) | 6 | **19** | `L09` Aswan quarry (`bg_l10_aswan_quarry.png`), controlled quarry turrets (`D06`), subtle Cairo funding clue (sponsor unnamed); `L10` Gunship Pit (`bg_l10_gunship_rig_arena.png`, `boss_gunship_rig.png`). |
| `Batch 09` | `L10-B03`..`L10-B04` (7), `L11-B01`..`L11-B04` (14) | 6 | **21** | `L10` crane collapse + stamped Cairo tag in wreck (`D09` suspicion only, unproven; includes `s1r_l10.json` Nour beat alongside Jashu speaker); `L11` daylight Nile barge (`bg_l11_nile_barge_day.png`), full false-memory reveal (`D05`) via 3-step Mind Room Lie Breaker. |
| `Batch 10` | `L11-B05` (3), `L12-B01`..`L12-B04` (14) | 5 | **17** | `L12` Granite Prison (`bg_l14_granite_cage.png`), 3 freed quarry workers (`ref_hold_worker_master.png` + `hold_worker_sheet.png`), Captain Rashid **SURVIVES** (`D04`, disarmed & captured alive), Rashid confirms Dr. Tariq funded gunship & signed kill orders (`D09`). |
| **PART 3 TOTAL** | **`L09-B01`..`L12-B04`** | **17** | **57** | **Crate 09 absent (`0` knocks), human adversaries and Gunship Rig only across `L09`–`L12`.** |

### Strict Act III Continuity & Safety Rules
1. **No Undead & Zero Crate 09 Knocks:** Crate 09 remains safely stored in Cairo (`0` knocks). Zero ancient undead or wrapped tomb threats appear anywhere in `L09`–`L12`.
2. **Background Path Discipline:** `L09` uses `bg_l10_aswan_quarry.png`; `L10` uses `bg_l10_gunship_rig_arena.png`; `L11` uses `bg_l11_nile_barge_day.png` and `bg_l12_barge_on_nile.png`; `L12` uses `bg_l14_granite_cage.png`. Deprecated quarry/echo backdrops are strictly excluded.
3. **Attachment Caps:** Every shot attaches `<= 4` character reference images and `<= 14` total reference images, binding every attached input with `@` tags inside `Full Generation Prompt`.

---

## Batch 08 (`19` Shots — `L09-B01`..`L09-B04`, `L10-B01`..`L10-B02`)

### Level 09: *The Unfinished Obelisk* (`L09-B01`..`L09-B04`, 12 Shots)

#### `S1-L09-B01-01` — `[ESTABLISHING]` Sunlit Aswan Pink-Granite Quarry Panorama
- **Parent Beat:** `L09-B01` (`assets/comics/season_1/level_09/opening_01.webp`) | **Role:** `ESTABLISHING`
- **Batch:** `Batch 08` (`1/19`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Wide Establishing
- **Camera / Lens:** ARRI Alexa 65, 24mm anamorphic, 16:9, f/4.0, high helicopter-rim slow push-in overlooking terraced quarry canyon
- **Blocking & Action:** Empty foreground granite ledge opening onto vast stepped pink-granite quarry benches; massive half-carved obelisk resting in central stone trench, gantry cranes, steel conveyor bridges, and flatbed rail tracks winding down into dusty floor while tiny distant laborers and patrol guards move along lower tracks.
- **Lighting & Color Grade:** Crisp Upper Egypt late-morning sunlight (`#FFDDB3`) slicing across rose-ochre granite (`#B58272`), deep cool quarry shadows (`#2B3542`), subtle windblown stone dust haze, halogen work towers glowing pale white.
- **Mood:** Industrial scale, secretive, ancient rock meeting modern extraction.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_09/s1_l09_b01_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_09/opening_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l10_aswan_quarry.png`, `@loading_ref`=`assets/sprites/ui/loading/loading_l09.jpg`, `@prop_ref`=`assets/sprites/props/prop_obelisk.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** None (environment/prop shot; 0 char refs)
- **Immutable Character Consistency Block(s):**
  - None — environment/prop insert
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 24mm anamorphic, subtle natural film grain. Match the stepped pink-granite Aswan quarry architecture and industrial scale of `@panel_ref`, `@bg_ref`, and `@loading_ref`, grounding the massive carved granite `@prop_ref` still bedded in the lower quarry trench surrounded by steel gantry cranes, rail tracks, and rising rock dust under bright Egyptian sunlight. Natural atmospheric depth, zero stylized outlines.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L09-B01-02` — `[BEAT_CORE]` Jashu and Nour Survey the Quarry Rim
- **Parent Beat:** `L09-B01` (`assets/comics/season_1/level_09/opening_01.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 08` (`2/19`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Two-Shot
- **Camera / Lens:** ARRI Alexa 65, 35mm anamorphic, 16:9, f/2.8, eye-level three-quarter profile on cliff edge
- **Blocking & Action:** Jashu stands foreground-left on rough pink-granite outcrop holding black field binoculars at waist level, scanning the pit; Nour stands beside him holding an unfolded paper quarry shipping sheet, pointing toward the carved obelisk trench and rail bridge below.
- **Lighting & Color Grade:** Warm desert sun key (`#FFE2BA`) rimming shoulders and hair, balanced dust-bounce fill from quarry walls (`#A67B6B`), cool steel-blue shadow pockets (`#2F3A48`).
- **Mood:** Focused, investigative, urgent discovery.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_09/s1_l09_b01_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_09/opening_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l10_aswan_quarry.png`, `@prop_ref`=`assets/sprites/props/prop_obelisk.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** `Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.`
  - **Nour:** `Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.`
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 35mm anamorphic, subtle natural film grain. Adapt the exact cliffside blocking of `@panel_ref` over `@bg_ref` with the massive granite `@prop_ref` visible in the quarry pit below. STRICT FACE AND WARDROBE LOCK for Jashu to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. STRICT FACE AND WARDROBE LOCK for Nour to `@nour_face` and `@nour_master`: Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots. Jashu holds black binoculars at his side while Nour points down at the stone shipment tracks below.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L09-B01-03` — `[REACTION_REVERSE]` Over-the-Shoulder Descent Toward Rail Tracks
- **Parent Beat:** `L09-B01` (`assets/comics/season_1/level_09/opening_01.webp`) | **Role:** `REACTION_REVERSE`
- **Batch:** `Batch 08` (`3/19`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Over-the-Shoulder Medium Close-Up
- **Camera / Lens:** ARRI Alexa 65, 50mm anamorphic, 16:9, f/2.0, shallow depth-of-field from behind Nour's shoulder toward Jashu and the quarry rail deck
- **Blocking & Action:** Nour's teal-denim shoulder softens foreground left; Jashu checks the sightline down onto loaded rail carts and floodlit steel catwalks, jaw tight, ready to move down the service ladder.
- **Lighting & Color Grade:** Directional dusty gold rim light along hair and leather jacket, muted warm quarry stone bokeh behind Jashu, crisp natural skin texture.
- **Mood:** Tense, tactical, calm before infiltration.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_09/s1_l09_b01_03.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_09/opening_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l10_aswan_quarry.png`, `@prop_ref`=`assets/sprites/props/prop_mine_cart.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** `Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.`
  - **Nour:** `Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.`
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 50mm anamorphic, f/2.0 shallow depth of field, subtle natural film grain. Over-the-shoulder reverse angle continuing `@panel_ref` inside `@bg_ref`, with `@prop_ref` ore carts blurred in the deep quarry rail trench below. STRICT FACE AND WARDROBE LOCK for Nour (foreground left shoulder/profile) to `@nour_face` and `@nour_master`: Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots. STRICT FACE AND WARDROBE LOCK for Jashu (focused mid-frame) to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Jashu studies the armed quarry tracks below before descending.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L09-B02-01` — `[TRAVEL_TRANSITION]` Catwalk Approach Under Automated Turret Sightlines
- **Parent Beat:** `L09-B02` (`assets/comics/season_1/level_09/opening_02.webp`) | **Role:** `TRAVEL_TRANSITION`
- **Batch:** `Batch 08` (`4/19`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Wide Tracking Action
- **Camera / Lens:** ARRI Alexa 65, 28mm anamorphic, 16:9, f/3.2, low tracking pan along rusted steel catwalk grating
- **Blocking & Action:** Jashu and Nour crouch-walk swiftly along an elevated steel quarry gantry behind iron guardrails; across the chasm on a stone-and-truss tower, an automated heavy gun turret swivels slowly scanning the rail lane.
- **Lighting & Color Grade:** Harsh desert midday glare off oxidized steel beams, cool shadowed catwalk underside, sharp metallic specular highlights on the gun barrel.
- **Mood:** High-alert stealth, mechanical menace.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_09/s1_l09_b02_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_09/opening_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l10_aswan_quarry.png`, `@prop_ref`=`assets/sprites/props/prop_turret.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** `Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.`
  - **Nour:** `Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.`
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 28mm anamorphic, subtle natural film grain. Set inside the sunlit granite chasm of `@bg_ref` matching the steel catwalk structure of `@panel_ref`, with an automated heavy weapon `@prop_ref` mounted on a steel tower across the quarry gap. STRICT FACE AND WARDROBE LOCK for Jashu to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. STRICT FACE AND WARDROBE LOCK for Nour to `@nour_face` and `@nour_master`: Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots. Both crouch low moving along the rusted grating toward a steel operator control box while keeping clear of the turret sweep.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L09-B02-02` — `[BEAT_CORE]` Operator Lever Cuts Quarry Turret Power
- **Parent Beat:** `L09-B02` (`assets/comics/season_1/level_09/opening_02.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 08` (`5/19`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Over-the-Shoulder Action
- **Camera / Lens:** ARRI Alexa 65, 35mm anamorphic, 16:9, f/2.8, tight shoulder frame from behind Nour facing Jashu and the distant turret
- **Blocking & Action:** Nour stands foreground-left in three-quarter rear view pointing toward the heavy steel operator lever console; Jashu grips the rusted steel lever handle with his black fingerless-gloved left hand, throwing it down while watching the automated quarry turret across the canyon.
- **Lighting & Color Grade:** Warm sunlit quarry backdrop (`#E8C6A3`), shaded steel canopy overhead casting crisp slat shadows across the control pedestal, clean natural metal wear.
- **Mood:** Decisive tactical teamwork.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_09/s1_l09_b02_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_09/opening_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l10_aswan_quarry.png`, `@prop_ref`=`assets/sprites/props/prop_turret.png`, `@prop_ref_2`=`assets/sprites/props/prop_signal_relay.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** `Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.`
  - **Nour:** `Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.`
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 35mm anamorphic, subtle natural film grain. Match the exact composition of `@panel_ref` on the elevated steel quarry catwalk of `@bg_ref`, featuring the heavy mechanical relay switch box inspired by `@prop_ref_2` and the automated quarry `@prop_ref` perched on the opposite stone ledge. STRICT FACE AND WARDROBE LOCK for Nour (foreground left pointing at the switch) to `@nour_face` and `@nour_master`: Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots. STRICT FACE AND WARDROBE LOCK for Jashu (standing at the lever) to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Jashu pulls the heavy iron operator lever to cut power to the quarry turret.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L09-B02-03` — `[GAMEPLAY_BRIDGE]` Powered-Down Turret and Weight-Shift Wall Traverse
- **Parent Beat:** `L09-B02` (`assets/comics/season_1/level_09/opening_02.webp`) | **Role:** `GAMEPLAY_BRIDGE`
- **Batch:** `Batch 08` (`6/19`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Low-Angle Wide Action
- **Camera / Lens:** ARRI Alexa 65, 24mm anamorphic, 16:9, f/3.5, dynamic low-angle upward tilt across pink-granite wall run
- **Blocking & Action:** The automated turret's barrel droops offline in background left with faint smoke from its junction box; foreground-right, Jashu sprints along a steep angled pink-granite quarry wall above chained boulders, boots gripping stone cleanly using Weight Shift momentum toward the eastern cut-stone trench.
- **Lighting & Color Grade:** Bright afternoon sun cutting diagonally into the quarry pit, rising golden dust plumes beneath Jashu's boots, high-contrast granite textures.
- **Mood:** Kinetic, agile, triumphant momentum.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_09/s1_l09_b02_03.png`
- **Attached Scene/Prop Ref(s):** `@bg_ref`=`assets/textures/backgrounds/bg_l10_aswan_quarry.png`, `@prop_ref`=`assets/sprites/props/prop_turret.png`, `@prop_ref_2`=`assets/sprites/props/prop_boulder.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** `Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.`
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 24mm anamorphic, high shutter speed crisp motion, subtle natural film grain. Inside the sunlit granite canyon of `@bg_ref`, the powered-down `@prop_ref` hangs dormant with drooping barrel in the background while cut granite `@prop_ref_2` blocks line the floor below. STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Jashu dashes horizontally across an angled pink-granite quarry wall face, boots locked firmly onto the stone as dust kicks behind him.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L09-B03-01` — `[TRAVEL_TRANSITION]` Stepping Into the Freshly Cut Granite Corridor
- **Parent Beat:** `L09-B03` (`assets/comics/season_1/level_09/ending_01.webp`) | **Role:** `TRAVEL_TRANSITION`
- **Batch:** `Batch 08` (`7/19`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Wide Tracking
- **Camera / Lens:** ARRI Alexa 65, 35mm anamorphic, 16:9, f/2.8, slow steady dolly-back leading Jashu down the deep quarry cut
- **Blocking & Action:** Jashu walks cautiously along an excavated pink-granite haul corridor flanked by timber shoring posts, rigging cables, and suspended blocks on steel crane hooks; far ahead looms a massive recessed stone-and-iron doorway under stark overhead floodlights.
- **Lighting & Color Grade:** Overcast dust-filtered daylight overhead transitioning to cool industrial tungsten work-beams (`#D9E4F0`) against warm pink granite walls.
- **Mood:** Eerie quiet, mounting suspicion.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_09/s1_l09_b03_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_09/ending_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l10_aswan_quarry.png`, `@prop_ref`=`assets/sprites/props/prop_mine_timber_post.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** `Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.`
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 35mm anamorphic, subtle natural film grain. Match the deep excavated granite trench environment of `@panel_ref` and `@bg_ref`, framed by timber shoring `@prop_ref` beams, heavy crane hoist cables, and massive cut pink-granite blocks staged in front of a towering dark sealed doorway under gantry floodlights. STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Jashu steps carefully between stacked granite blocks, eyes narrowing at the fresh chisel marks and stamped shipping markings.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L09-B03-02` — `[BEAT_CORE]` Red Freight Stamp on Fresh Pink Granite
- **Parent Beat:** `L09-B03` (`assets/comics/season_1/level_09/ending_01.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 08` (`8/19`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Shot
- **Camera / Lens:** ARRI Alexa 65, 40mm anamorphic, 16:9, f/2.4, slight low eye-level static push-in
- **Blocking & Action:** Jashu stands center-left beside a towering freshly split pink-granite block, pressing his right fingerless-gloved palm lightly against the dusty surface just above a weathered red square shipping seal; behind him, heavy crane hooks suspend another massive block in front of the sealed cliff doorway.
- **Lighting & Color Grade:** Cool diffuse canyon light from above (`#9CB0C4`) balanced by soft warm bounce off the pink stone (`#C48F7E`), crisp dust motes floating in gantry floodlight beams.
- **Mood:** Revelatory, uneasy, realization dawning.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_09/s1_l09_b03_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_09/ending_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l10_aswan_quarry.png`, `@prop_ref`=`assets/sprites/props/prop_boulder.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** `Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.`
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 40mm anamorphic, subtle natural film grain. Match the exact composition of `@panel_ref` in `@bg_ref` beside a rough-cut granite `@prop_ref` block stamped with a faint red geometric freight mark (purely abstract emblem, zero readable words or names). STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Jashu rests his gloved hand on the dry pink granite, looking thoughtfully toward the massive sealed doorway and hoisted stone blocks behind him.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L09-B03-03` — `[TENSION_INSERT]` Macro Close-Up of Cairo-Funded Freight Seal
- **Parent Beat:** `L09-B03` (`assets/comics/season_1/level_09/ending_01.webp`) | **Role:** `TENSION_INSERT`
- **Batch:** `Batch 08` (`9/19`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Extreme Close-Up Insert
- **Camera / Lens:** ARRI Alexa 65, 85mm macro anamorphic, 16:9, f/2.0, razor-thin focus on granite grain and red ink stamp
- **Blocking & Action:** Tight insert of Jashu's dust-powdered leather fingerless glove brushing granite grit away from an official red geometric Cairo museum-district customs seal stenciled on raw pink stone (abstract eagle-and-square emblem only, zero readable sponsor names); steel hoist cable hangs soft-focused behind.
- **Lighting & Color Grade:** Raking side sunlight bringing out quartz-and-feldspar sparkle in pink granite, deep red pigment saturation (`#8F2E28`).
- **Mood:** Forensic, ominous clue planting.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_09/s1_l09_b03_03.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_09/ending_01.webp`, `@prop_ref`=`assets/sprites/props/prop_boulder.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** None (environment/prop shot; 0 char refs)
- **Immutable Character Consistency Block(s):**
  - None — environment/prop insert
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 85mm macro anamorphic, shallow depth of field, subtle natural film grain. Macro insert inspired by `@panel_ref` and `@prop_ref`, showing a gloved explorer hand brushing pale granite dust off a weathered red-ink square freight emblem stamped directly onto rough pink granite rock. Only an abstract geometric crest without any text, letters, numbers, or recognizable character names. Crisp mineral crystals, steel rigging blurred in deep canyon background.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L09-B04-01` — `[ESTABLISHING]` Chained Granite Blocks Rolled Toward Sealed Cliff Gate
- **Parent Beat:** `L09-B04` (`assets/comics/season_1/level_09/ending_02.webp`) | **Role:** `ESTABLISHING`
- **Batch:** `Batch 08` (`10/19`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Wide Low-Angle Tracking
- **Camera / Lens:** ARRI Alexa 65, 24mm anamorphic, 16:9, f/4.0, slow track alongside heavy rail line
- **Blocking & Action:** Empty of cast; a long line of iron rail flatcars carrying chained multi-ton pink-granite blocks rolls down the canyon rail corridor toward a fortified steel quarry gate built straight into the rock wall, flanked by wooden safety fences, iron winches, and red-tinted perimeter spotlights.
- **Lighting & Color Grade:** Warm late-afternoon quarry rock (`#B88470`) contrasted against cool steel bulkhead (`#38414C`) and piercing crimson-amber halogen floodlights (`#D94A38`).
- **Mood:** Oppressive industrial secrecy.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_09/s1_l09_b04_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_09/ending_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l10_aswan_quarry.png`, `@prop_ref`=`assets/sprites/props/prop_mine_cart.png`, `@prop_ref_2`=`assets/sprites/props/prop_blast_shutter_side.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** None (environment/prop shot; 0 char refs)
- **Immutable Character Consistency Block(s):**
  - None — environment/prop insert
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 24mm anamorphic, subtle natural film grain. Match the exact canyon rail layout of `@panel_ref` inside `@bg_ref`, with heavy `@prop_ref` flatcars loaded with chained cut pink-granite monoliths rolling down steel tracks toward the towering fortified iron `@prop_ref_2` quarry gate set into the cliff face. Industrial winches, timber fences, and red-beam floodlights cut through rising quarry dust.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L09-B04-02` — `[BEAT_CORE]` Heavy Quarry Steel Gate and Obelisk Scaffolding
- **Parent Beat:** `L09-B04` (`assets/comics/season_1/level_09/ending_02.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 08` (`11/19`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Wide Architectural Shot
- **Camera / Lens:** ARRI Alexa 65, 28mm anamorphic, 16:9, f/4.0, elevated static hero angle mirroring ending panel
- **Blocking & Action:** Full scale of the hidden quarry operation: upper left scaffolding and tracked cranes cradle the massive pointed unfinished pink-granite obelisk, while below the continuous convoy of chained granite blocks feeds directly up to the locked steel bulkhead gate with red beacon lights.
- **Lighting & Color Grade:** Dramatic split between sunlit upper cliff ridge (`#DFC4A6`) and shadowed canyon floor lit by volumetric red-white floodlight cones.
- **Mood:** Monumental mystery, ominous scale.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_09/s1_l09_b04_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_09/ending_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l10_aswan_quarry.png`, `@prop_ref`=`assets/sprites/props/prop_obelisk.png`, `@prop_ref_2`=`assets/sprites/props/prop_blast_shutter_side.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** None (environment/prop shot; 0 char refs)
- **Immutable Character Consistency Block(s):**
  - None — environment/prop insert
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 28mm anamorphic, subtle natural film grain. Exact live-action adaptation of `@panel_ref` within `@bg_ref`: upper-left crane scaffolding supporting the giant unfinished pink-granite `@prop_ref` above a canyon floor lined with chained granite blocks on rail flatcars leading straight into the towering dark armored `@prop_ref_2` gate. Red warning beacons, dusty volumetric floodlights, realistic weathered steel and raw split granite.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L09-B04-03` — `[REACTION_REVERSE]` Jashu and Nour Watch Rail Convoy Enter Gate
- **Parent Beat:** `L09-B04` (`assets/comics/season_1/level_09/ending_02.webp`) | **Role:** `REACTION_REVERSE`
- **Batch:** `Batch 08` (`12/19`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Two-Shot Reaction
- **Camera / Lens:** ARRI Alexa 65, 50mm anamorphic, 16:9, f/2.0, tight foreground two-shot with red-lit steel gate softly blurred behind
- **Blocking & Action:** Jashu and Nour stand partially concealed behind a timber-and-granite loading berm, faces turned toward the towering steel gate; Jashu's brow furrows in silent disbelief while Nour clutches her leather satchel strap, both left with the unanswered question: *"What are they building with this stone?"*
- **Lighting & Color Grade:** Soft warm rim from canyon sky behind, cool shadow on faces with faint red bounce from quarry beacons (`#D44E3D`).
- **Mood:** Unanswered intrigue, escalating stakes.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_09/s1_l09_b04_03.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_09/ending_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l10_aswan_quarry.png`, `@prop_ref`=`assets/sprites/props/prop_blast_shutter_side.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** `Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.`
  - **Nour:** `Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.`
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 50mm anamorphic, f/2.0 shallow depth of field, subtle natural film grain. Reverse reaction shot continuing `@panel_ref` in `@bg_ref`, with the red-beaconed `@prop_ref` steel gate looming out of focus behind them. STRICT FACE AND WARDROBE LOCK for Jashu to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. STRICT FACE AND WARDROBE LOCK for Nour to `@nour_face` and `@nour_master`: Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots. Both stare grimly off-frame at the sealed stone convoy, silently questioning what massive structure is being built.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

---

### Level 10: *Iron Wing Down* (`L10-B01`..`L10-B02`, 7 Shots)

#### `S1-L10-B01-01` — `[ESTABLISHING]` Dusk Descent Into Aswan Gunship Pit
- **Parent Beat:** `L10-B01` (`assets/comics/season_1/level_10/opening_01.webp`) | **Role:** `ESTABLISHING`
- **Batch:** `Batch 08` (`13/19`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Wide Establishing
- **Camera / Lens:** ARRI Alexa 65, 24mm anamorphic, 16:9, f/3.5, slow crane-down into sunken industrial quarry pit
- **Blocking & Action:** Empty deep quarry excavation pit framed by steel truss cranes, ore carts, rusted shipping barrels, and red warning beacons atop perimeter watchtowers; heavy rotor downwash dust begins swirling from beyond the far rock wall.
- **Lighting & Color Grade:** Warm dusk amber (`#FFD194`) clashing with slate-brown quarry shadows (`#261E18`), dust plumes catching low sun beams.
- **Mood:** Foreboding, industrial battleground.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_10/s1_l10_b01_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_10/opening_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l10_gunship_rig_arena.png`, `@loading_ref`=`assets/sprites/ui/loading/loading_l10.jpg`, `@prop_ref`=`assets/sprites/props/prop_mine_cart.png`, `@prop_ref_2`=`assets/sprites/props/prop_shipping_barrels.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** None (environment/prop shot; 0 char refs)
- **Immutable Character Consistency Block(s):**
  - None — environment/prop insert
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 24mm anamorphic, subtle natural film grain. Establish the deep Aswan quarry pit of `@panel_ref`, `@bg_ref`, and `@loading_ref`, staged with `@prop_ref` steel ore carts, rusted `@prop_ref_2` barrels, and towering crane gantries beneath swirling golden-brown dust and red perimeter tower beacons.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L10-B01-02` — `[BEAT_CORE]` Intercepted Radio Tag and Gunship Hover Reveal
- **Parent Beat:** `L10-B01` (`assets/comics/season_1/level_10/opening_01.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 08` (`14/19`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Wide-Medium Action Two-Shot
- **Camera / Lens:** ARRI Alexa 65, 32mm anamorphic, 16:9, f/2.8, dynamic low angle from steel grating deck
- **Blocking & Action:** Jashu kneels foreground-left holding a captured tactical radio transceiver in his left hand; Nour kneels beside him gripping the steel railing; hovering over the canyon behind them, the twin-ducted Iron Wing Gunship Rig aims twin nose spotlights and its chin rotary cannon down into the pit as dust whips across the deck.
- **Lighting & Color Grade:** Blinding twin white-amber aircraft searchlight beams (`#FFF5DC`) slicing through dusty quarry air, dark gunmetal aircraft hull catching warm dusk rim light.
- **Mood:** Sudden ambush, overwhelming aerial threat.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_10/s1_l10_b01_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_10/opening_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l10_gunship_rig_arena.png`, `@gunship_ref`=`assets/sprites/enemies/boss_gunship_rig.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** `Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.`
  - **Nour:** `Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.`
  - **Iron Wing Gunship Rig:** `Dark gunmetal twin-ducted-fan tilt-rotor military gunship with nose searchlights, side rocket pods, chin rotary cannon, zero logos/tail markings.`
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 32mm anamorphic, subtle natural film grain. Match the exact composition of `@panel_ref` inside `@bg_ref`. STRICT VEHICLE LOCK to `@gunship_ref`: Dark gunmetal twin-ducted-fan tilt-rotor military gunship with nose searchlights, side rocket pods, chin rotary cannon, zero logos/tail markings, hovering aggressively over the quarry pit with spinning rotor blur and blinding searchlight cones. STRICT FACE AND WARDROBE LOCK for Jashu to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. STRICT FACE AND WARDROBE LOCK for Nour to `@nour_face` and `@nour_master`: Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots. Both crouch on the steel catwalk behind railings as rotor wash whips dust and hair.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L10-B01-03` — `[GAMEPLAY_BRIDGE]` Power Relay Cut Before Pit Drop
- **Parent Beat:** `L10-B01` (`assets/comics/season_1/level_10/opening_01.webp`) | **Role:** `GAMEPLAY_BRIDGE`
- **Batch:** `Batch 08` (`15/19`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Action Shot
- **Camera / Lens:** ARRI Alexa 65, 35mm anamorphic, 16:9, f/2.8, handheld whip-pan as sparks pop from relay box
- **Blocking & Action:** Jashu drops to one knee beside a steel power-routing relay pedestal on the western pit rim and slams the switch lever down, killing the arena support turret in the middle distance just before leaping toward the main pit chains.
- **Lighting & Color Grade:** Sharp orange electrical arc sparks (`#FFB347`) illuminating Jashu's gloved hand and jawline against cool twilight-stone quarry shadows.
- **Mood:** Urgent, tactical preparation.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_10/s1_l10_b01_03.png`
- **Attached Scene/Prop Ref(s):** `@bg_ref`=`assets/textures/backgrounds/bg_l10_gunship_rig_arena.png`, `@prop_ref`=`assets/sprites/props/prop_signal_relay.png`, `@prop_ref_2`=`assets/sprites/props/prop_turret.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** `Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.`
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 35mm anamorphic, subtle natural film grain. Set on the western quarry pit deck of `@bg_ref`, featuring the heavy industrial `@prop_ref` switch console in foreground and a powered-down `@prop_ref_2` support turret smoking in the background pit. STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Jashu slams the quarry power lever down with electrical sparks flaring from the relay box before jumping into the arena below.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L10-B02-01` — `[TENSION_INSERT]` Twin-Ducted Gunship Searchlight Sweep
- **Parent Beat:** `L10-B02` (`assets/comics/season_1/level_10/opening_02.webp`) | **Role:** `TENSION_INSERT`
- **Batch:** `Batch 08` (`16/19`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Low-Angle Threat Insert
- **Camera / Lens:** ARRI Alexa 65, 50mm anamorphic, 16:9, f/2.8, upward tilt beneath banking gunship nose
- **Blocking & Action:** Empty of human cast; the Iron Wing Gunship Rig banks hard across the smoky quarry pit, nose spotlight cutting through kicked-up dust while red missile-bay indicator flares glow hot inside its open side pod before launch.
- **Lighting & Color Grade:** Blinding white searchlight shaft (`#FFF8E6`), ominous crimson flare glow (`#FF3B2F`) around the missile pod, dark gunmetal plating reflecting quarry orange smoke.
- **Mood:** Predatory, explosive tension.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_10/s1_l10_b02_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_10/opening_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l10_gunship_rig_arena.png`, `@gunship_ref`=`assets/sprites/enemies/boss_gunship_rig.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** None (environment/prop shot; 0 char refs)
- **Immutable Character Consistency Block(s):**
  - **Iron Wing Gunship Rig:** `Dark gunmetal twin-ducted-fan tilt-rotor military gunship with nose searchlights, side rocket pods, chin rotary cannon, zero logos/tail markings.`
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 50mm anamorphic, subtle natural film grain. Match the quarry pit atmosphere of `@panel_ref` and `@bg_ref`. STRICT VEHICLE LOCK to `@gunship_ref`: Dark gunmetal twin-ducted-fan tilt-rotor military gunship with nose searchlights, side rocket pods, chin rotary cannon, zero logos/tail markings, banking low above dust-choked granite quarry walls as its bright nose searchlight sweeps the ground and red missile-bay lock lights glow inside the pod. Zero HUD overlays or target graphics.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L10-B02-02` — `[BEAT_CORE]` Jashu Takes Granite Cover During Rotor Fire
- **Parent Beat:** `L10-B02` (`assets/comics/season_1/level_10/opening_02.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 08` (`17/19`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Action Shot
- **Camera / Lens:** ARRI Alexa 65, 35mm anamorphic, 16:9, f/2.8, low cover-level three-quarter framing
- **Blocking & Action:** Jashu crouches tight behind a jagged pink-granite cover block foreground-left, right hand poised near his revolver holster, left gloved hand braced on stone, eyes locked on the hovering Gunship Rig mid-right whose port ducted rotor spews black smoke and orange fire as red missile-lock flares glow on its hull.
- **Lighting & Color Grade:** Fiery orange rotor-fire glow (`#FF7A29`) and white searchlight sweep against dusty granite shadow (`#42352D`), airborne grit and stone chips.
- **Mood:** High-adrenaline boss battle, split-second timing.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_10/s1_l10_b02_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_10/opening_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l10_gunship_rig_arena.png`, `@gunship_ref`=`assets/sprites/enemies/boss_gunship_rig.png`, `@prop_ref`=`assets/sprites/props/prop_boulder.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** `Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.`
  - **Iron Wing Gunship Rig:** `Dark gunmetal twin-ducted-fan tilt-rotor military gunship with nose searchlights, side rocket pods, chin rotary cannon, zero logos/tail markings.`
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 35mm anamorphic, subtle natural film grain. Adapt the exact foreground-cover and aerial-gunship blocking of `@panel_ref` in `@bg_ref`, using jagged pink granite `@prop_ref` for cover. STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. STRICT VEHICLE LOCK to `@gunship_ref`: Dark gunmetal twin-ducted-fan tilt-rotor military gunship with nose searchlights, side rocket pods, chin rotary cannon, zero logos/tail markings. Its left ducted rotor trails real flames and thick black smoke while red flare pods glow beneath its wing, no digital HUD crosshair overlay.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L10-B02-03` — `[GAMEPLAY_BRIDGE]` Overhead Chain Swing Under Rotary Cannon Fire
- **Parent Beat:** `L10-B02` (`assets/comics/season_1/level_10/opening_02.webp`) | **Role:** `GAMEPLAY_BRIDGE`
- **Batch:** `Batch 08` (`18/19`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Wide Dynamic Action
- **Camera / Lens:** ARRI Alexa 65, 24mm anamorphic, 16:9, f/3.2, sweeping tracking shot following airborne arc
- **Blocking & Action:** Jashu swings across the central quarry pit gripping a heavy rusted crane chain with one hand and firing his steel revolver mid-air with the other, while tracer sparks ricochet off steel gantry struts below and the twin-ducted Gunship Rig turns overhead.
- **Lighting & Color Grade:** Bright muzzle flash (`#FFE082`), hot metallic ricochet sparks along pit steel, sun-baked quarry walls glowing through swirling dust.
- **Mood:** Heroic stunt spectacle, relentless pressure.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_10/s1_l10_b02_03.png`
- **Attached Scene/Prop Ref(s):** `@bg_ref`=`assets/textures/backgrounds/bg_l10_gunship_rig_arena.png`, `@gunship_ref`=`assets/sprites/enemies/boss_gunship_rig.png`, `@prop_ref`=`assets/sprites/props/prop_climb_chain.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** `Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.`
  - **Iron Wing Gunship Rig:** `Dark gunmetal twin-ducted-fan tilt-rotor military gunship with nose searchlights, side rocket pods, chin rotary cannon, zero logos/tail markings.`
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 24mm anamorphic, fast shutter crisp stunt frame, subtle natural film grain. Inside the quarry pit of `@bg_ref`, Jashu swings across the gap holding a heavy industrial `@prop_ref` steel chain. STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. STRICT VEHICLE LOCK to `@gunship_ref`: Dark gunmetal twin-ducted-fan tilt-rotor military gunship with nose searchlights, side rocket pods, chin rotary cannon, zero logos/tail markings, banking in pursuit as cannon sparks tear across the steel catwalk below.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L10-B02-04` — `[REACTION_REVERSE]` Direct Shot Into Smoking Port Rotor Housing
- **Parent Beat:** `L10-B02` (`assets/comics/season_1/level_10/opening_02.webp`) | **Role:** `REACTION_REVERSE`
- **Batch:** `Batch 08` (`19/19`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Close-Up Reverse
- **Camera / Lens:** ARRI Alexa 65, 50mm anamorphic, 16:9, f/2.0, tight over-gun-barrel framing toward Jashu's eyes and exploding rotor in background reflection
- **Blocking & Action:** Jashu braces both hands steady on his revolver aiming upward; muzzle smoke curls past his squinted dark brown eyes as the Gunship Rig's damaged ducted rotor erupts into bright flame and spins downward toward the crane struts.
- **Lighting & Color Grade:** Warm explosive orange key flash (`#FF8C3B`) across Jashu's face and leather collar, cool steel-grey dust haze behind.
- **Mood:** Climax of battle, decisive strike.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_10/s1_l10_b02_04.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_10/opening_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l10_gunship_rig_arena.png`, `@gunship_ref`=`assets/sprites/enemies/boss_gunship_rig.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** `Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.`
  - **Iron Wing Gunship Rig:** `Dark gunmetal twin-ducted-fan tilt-rotor military gunship with nose searchlights, side rocket pods, chin rotary cannon, zero logos/tail markings.`
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 50mm anamorphic, f/2.0 shallow depth of field, subtle natural film grain. Reverse action beat from `@panel_ref` in `@bg_ref`. STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Jashu fires his revolver upward with resolute focus as fire engulfs the damaged rotor of `@gunship_ref` (Dark gunmetal twin-ducted-fan tilt-rotor military gunship with nose searchlights, side rocket pods, chin rotary cannon, zero logos/tail markings) spiraling out of frame in soft background focus.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

---

## Batch 09 (`21` Shots — `L10-B03`..`L10-B04`, `L11-B01`..`L11-B04`)

### Level 10: *Iron Wing Down* (`L10-B03`..`L10-B04`, 7 Shots)

#### `S1-L10-B03-01` — `[GAMEPLAY_BRIDGE]` Collapsing Steel Crane Bridge Sprint
- **Parent Beat:** `L10-B03` (`assets/comics/season_1/level_10/ending_01.webp`) | **Role:** `GAMEPLAY_BRIDGE`
- **Batch:** `Batch 09` (`1/21`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Wide Tracking Action
- **Camera / Lens:** ARRI Alexa 65, 24mm anamorphic, 16:9, f/3.2, handheld side-tracking sprint with falling steel debris
- **Blocking & Action:** Jashu sprints forward along a buckling steel gantry bridge as snapped crane cables whip through dust and massive truss sections collapse behind him into the burning Gunship Rig wreckage below; an iron blast shutter exit waits ahead.
- **Lighting & Color Grade:** Night-dusk halogen floodlights (`#E6F0FA`) slicing through orange firelight (`#FF7A2E`) and heavy grey collapse smoke.
- **Mood:** Frantic escape, collapsing steel chaos.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_10/s1_l10_b03_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_10/ending_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l10_gunship_rig_arena.png`, `@prop_ref`=`assets/sprites/props/prop_blast_shutter_side.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** `Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.`
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 24mm anamorphic, dynamic motion blur on falling steel, subtle natural film grain. Set in the night-dusk quarry chasm of `@panel_ref` and `@bg_ref`, leading toward the heavy armored `@prop_ref` exit shutter. STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Jashu leaps forward across steel gantry plates collapsing behind him as snapped crane trusses crash in sparks and smoke.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L10-B03-02` — `[BEAT_CORE]` Jashu Holds Brass Cairo Payment Tag Before Wrecked Crane
- **Parent Beat:** `L10-B03` (`assets/comics/season_1/level_10/ending_01.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 09` (`2/21`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Shot
- **Camera / Lens:** ARRI Alexa 65, 40mm anamorphic, 16:9, f/2.5, static eye-level medium frame
- **Blocking & Action:** Jashu stands foreground-left on the quarry cliff rim beside a split rusted winch housing with snapped steel cables; he holds up a small stamped brass Cairo payment tag in his black fingerless-gloved left hand, frowning closely at its embossed crest while behind him the broken quarry crane bridge burns and smokes beneath tower spotlights.
- **Lighting & Color Grade:** Cool nocturnal searchlight beams (`#B8D0E8`) rimming Jashu's hair and jacket, warm ember glow rising from the collapsed crane pit (`#FF8C42`).
- **Mood:** Grim discovery, unresolved suspicion.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_10/s1_l10_b03_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_10/ending_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l10_gunship_rig_arena.png`, `@prop_ref`=`assets/sprites/props/boss_gunship_rig_wrecked.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** `Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.`
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 40mm anamorphic, subtle natural film grain. Match the exact composition of `@panel_ref` in `@bg_ref`, showing the snapped iron winch gearbox beside Jashu and the collapsed crane and smoking `@prop_ref` wreckage down in the searchlit quarry chasm behind him. STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Jashu holds a small embossed brass payment tag up in his left hand, examining the stamped Cairo emblem (abstract crest only, zero readable names).
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L10-B03-03` — `[REACTION_REVERSE]` Nour Inspects Cairo Funding Seal on Radio Relay
- **Parent Beat:** `L10-B03` (`assets/comics/season_1/level_10/ending_01.webp`) | **Role:** `REACTION_REVERSE`
- **Batch:** `Batch 09` (`3/21`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Two-Shot
- **Camera / Lens:** ARRI Alexa 65, 50mm anamorphic, 16:9, f/2.0, tight foreground two-shot near pit edge
- **Blocking & Action:** Adapting `s1r_l10.json` story beat `l10_cairo_tag` alongside comic speaker Jashu: Nour joins Jashu on the rim, holding her brass flashlight beam steady across the stamped Cairo payment tag in Jashu's glove while pointing out the non-local Cairo treasury seal; smoking wreckage glows behind them, suspicion mounting while leaving the Cairo sponsor unnamed.
- **Lighting & Color Grade:** Focused warm flashlight cone (`#FFE29A`) illuminating both faces from below, cool blue night quarry fill (`#2E3B4E`).
- **Mood:** Guarded realization, shared dread.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_10/s1_l10_b03_03.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_10/ending_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l10_gunship_rig_arena.png`, `@prop_ref`=`assets/sprites/props/boss_gunship_rig_wrecked.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** `Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.`
  - **Nour:** `Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.`
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 50mm anamorphic, f/2.0 shallow depth of field, subtle natural film grain. Companion reaction beat to `@panel_ref` inside `@bg_ref`, with smoking `@prop_ref` wreckage softly out of focus in the pit below. STRICT FACE AND WARDROBE LOCK for Jashu to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. STRICT FACE AND WARDROBE LOCK for Nour to `@nour_face` and `@nour_master`: Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots. Nour shines her brass flashlight onto the brass Cairo seal in Jashu's palm, her eyes widening with quiet suspicion as smoke drifts past them.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L10-B03-04` — `[TENSION_INSERT]` Smoldering Winch Gears and Scorched Quarry Floor
- **Parent Beat:** `L10-B03` (`assets/comics/season_1/level_10/ending_01.webp`) | **Role:** `TENSION_INSERT`
- **Batch:** `Batch 09` (`4/21`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Low-Angle Environment Insert
- **Camera / Lens:** ARRI Alexa 65, 35mm anamorphic, 16:9, f/2.8, slow tilt up from cracked gearbox toward smoking chasm
- **Blocking & Action:** Empty of cast; sheared cast-iron winch teeth and coiled steel cable lie shattered in foreground stone dust while thick smoke curls up from the collapsed steel crane truss across the chasm.
- **Lighting & Color Grade:** Cold spotlight contrast over dark charred metal, orange ember reflections along sheared cable strands.
- **Mood:** Aftermath, heavy cost, lingering danger.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_10/s1_l10_b03_04.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_10/ending_01.webp`, `@prop_ref`=`assets/sprites/props/boss_gunship_rig_wrecked.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** None (environment/prop shot; 0 char refs)
- **Immutable Character Consistency Block(s):**
  - None — environment/prop insert
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 35mm anamorphic, subtle natural film grain. Atmospheric aftermath insert based on `@panel_ref` and `@prop_ref`, showing a shattered iron winch gearbox and frayed steel cable on broken pink granite in the foreground, while mangled crane trusses burn slowly inside the searchlit quarry pit behind.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L10-B04-01` — `[TENSION_INSERT]` Macro Close-Up of Stamped Brass Cairo Payment Tag
- **Parent Beat:** `L10-B04` (`assets/comics/season_1/level_10/ending_02.webp`) | **Role:** `TENSION_INSERT`
- **Batch:** `Batch 09` (`5/21`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Macro Foreground Insert
- **Camera / Lens:** ARRI Alexa 65, 85mm macro anamorphic, 16:9, f/2.0, deep-focus split foreground/background cue
- **Blocking & Action:** Extreme close-up foreground-left of the scratched brass Cairo payment tag attached to a frayed leather strap resting on broken granite gravel, embossed with an official Egyptian falcon-crest treasury stamp (abstract emblem, zero readable text or names); soft-focused in the quarry pit behind lies the smoking wrecked Gunship Rig.
- **Lighting & Color Grade:** Warm amber key glinting off brushed brass edges (`#D9B05B`), cool smoky slate quarry pit behind (`#262D35`).
- **Mood:** Forensic clue, chilling unanswered question.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_10/s1_l10_b04_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_10/ending_02.webp`, `@prop_ref`=`assets/sprites/props/boss_gunship_rig_wrecked.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** None (environment/prop shot; 0 char refs)
- **Immutable Character Consistency Block(s):**
  - None — environment/prop insert
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 85mm macro anamorphic, subtle natural film grain. Match the foreground tag composition of `@panel_ref` with the crashed `@prop_ref` blurred in the smoky quarry pit behind: a heavy brushed-brass identification tag on a worn leather loop lying on rough pink-granite rubble, stamped deeply with an abstract embossed eagle-and-crest seal (zero readable letters, numbers, or names).
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L10-B04-02` — `[BEAT_CORE]` Jashu Sweeps Flashlight Over Crashed Gunship Hull
- **Parent Beat:** `L10-B04` (`assets/comics/season_1/level_10/ending_02.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 09` (`6/21`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Wide Shot
- **Camera / Lens:** ARRI Alexa 65, 28mm anamorphic, 16:9, f/2.8, low wide angle across shattered cockpit glass and rock
- **Blocking & Action:** Jashu stands mid-left beside granite rubble sweeping his flashlight beam onto the ruined nose and shattered cockpit glass of the crashed twin-ducted Gunship Rig lying canted in the pit center-right; black smoke rises from its buckled rotor housings under distant guardtower searchlights.
- **Lighting & Color Grade:** Crisp flashlight beam (`#FFF3D1`) cutting through quarry dust, warm residual cockpit nose lamp glow, cool night quarry cliffs.
- **Mood:** Haunting investigation, mystery deepening.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_10/s1_l10_b04_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_10/ending_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l10_gunship_rig_arena.png`, `@prop_ref`=`assets/sprites/props/boss_gunship_rig_wrecked.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** `Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.`
  - **Iron Wing Gunship Rig:** `Dark gunmetal twin-ducted-fan tilt-rotor military gunship with nose searchlights, side rocket pods, chin rotary cannon, zero logos/tail markings.`
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 28mm anamorphic, subtle natural film grain. Adapt the wide quarry wreckage scene of `@panel_ref` inside `@bg_ref`, centering the smoking, shattered `@prop_ref` (Dark gunmetal twin-ducted-fan tilt-rotor military gunship with nose searchlights, side rocket pods, chin rotary cannon, zero logos/tail markings, collapsed on buckled skids with smashed cockpit glass). STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Jashu shines a bright tactical flashlight onto the crashed fuselage while distant quarry tower searchlights sweep behind him.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L10-B04-03` — `[REACTION_REVERSE]` Tight Close-Up on Jashu's Hardened Suspicion
- **Parent Beat:** `L10-B04` (`assets/comics/season_1/level_10/ending_02.webp`) | **Role:** `REACTION_REVERSE`
- **Batch:** `Batch 09` (`7/21`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Close-Up Reaction
- **Camera / Lens:** ARRI Alexa 65, 85mm anamorphic, 16:9, f/2.0, tight portrait close-up with burning wreck bokeh
- **Blocking & Action:** Tight close-up of Jashu looking down at the brass Cairo tag just out of frame, soot smudges across his cheek and leather collar, eyes hardened by the unanswered question: *"Who sent this machine to guard the quarry?"*
- **Lighting & Color Grade:** Flickering warm wreck-fire bounce on one cheekbone (`#FF9647`), cool slate moonlight rim (`#738BA6`) along hair and silver ear stud.
- **Mood:** Brooding, suspicious, determined.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_10/s1_l10_b04_03.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_10/ending_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l10_gunship_rig_arena.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** `Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.`
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 85mm anamorphic, f/2.0 shallow depth of field, subtle natural film grain. Tight close-up reaction shot closing `@panel_ref` in `@bg_ref`, with blurred orange wreck embers and cold night searchlights behind. STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Soot and dust smudge Jashu's skin as his jaw sets in quiet, troubled concentration.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

---

### Level 11: *Pink Stone Echo* (`L11-B01`..`L11-B04`, 14 Shots)

#### `S1-L11-B01-01` — `[ESTABLISHING]` Daylight Nile Canyon Granite Barge Approach
- **Parent Beat:** `L11-B01` (`assets/comics/season_1/level_11/opening_01.webp`) | **Role:** `ESTABLISHING`
- **Batch:** `Batch 09` (`8/21`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Wide Establishing
- **Camera / Lens:** ARRI Alexa 65, 24mm anamorphic, 16:9, f/4.0, gliding low aerial push toward moving river barge
- **Blocking & Action:** Empty of named leads; a long steel-and-timber Nile river barge heavily loaded with massive chained pink-granite blocks cuts smoothly through sunlit turquoise-green water between towering sandstone river cliffs; rusted deck crane and mooring bollards line the gunwale.
- **Lighting & Color Grade:** Crisp golden midday Upper Egypt sun (`#FFEED2`), glistening specular Nile ripples, warm sandstone canyon walls (`#C8A07A`).
- **Mood:** Sun-drenched maritime tension, deceptive calm.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_11/s1_l11_b01_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_11/opening_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l11_nile_barge_day.png`, `@bg_ref_2`=`assets/textures/backgrounds/bg_l12_barge_on_nile.png`, `@loading_ref`=`assets/sprites/ui/loading/loading_l11.jpg`, `@prop_ref`=`assets/sprites/props/prop_mooring_bollard.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** None (environment/prop shot; 0 char refs)
- **Immutable Character Consistency Block(s):**
  - None — environment/prop insert
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 24mm anamorphic, subtle natural film grain. Establish the daylight Nile canyon cargo barge of `@panel_ref`, `@bg_ref`, `@bg_ref_2`, and `@loading_ref`, showing a heavy steel river barge stacked high with cut pink-granite quarry blocks, rusted crane derrick, and cast-iron `@prop_ref` mooring bollards slicing through sunlit river water between steep canyon walls.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L11-B01-02` — `[BEAT_CORE]` Jashu and Nour Walk Past Radio Crate and Stacked Pink Granite
- **Parent Beat:** `L11-B01` (`assets/comics/season_1/level_11/opening_01.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 09` (`9/21`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium-Wide Walk-and-Talk
- **Camera / Lens:** ARRI Alexa 65, 35mm anamorphic, 16:9, f/2.8, slow dolly-back ahead of characters along wet steel deck
- **Blocking & Action:** Jashu and Nour walk forward down the barge walkway beside stacked multi-ton pink granite slabs braced by timber beams and steel winch cables; on a wooden crate left sits an olive military radio set; far astern near the crane, two distant river crewmen guide a slung stone block while water glistens along the iron railing.
- **Lighting & Color Grade:** Warm sunlit deck reflections (`#FFF2D6`), deep cool shadow along granite block faces, natural glistening wet steel plating.
- **Mood:** Watchful, investigative, moving deeper into conspiracy.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_11/s1_l11_b01_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_11/opening_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l11_nile_barge_day.png`, `@prop_ref`=`assets/sprites/props/prop_mooring_bollard.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** `Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.`
  - **Nour:** `Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.`
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 35mm anamorphic, subtle natural film grain. Match the exact barge deck blocking of `@panel_ref` in `@bg_ref`, with wet steel deck plates, `@prop_ref` bollards and coiled hemp rope right, huge stacked pink granite blocks left beside an olive field radio resting on a wooden crate, and steep Nile river cliffs astern. STRICT FACE AND WARDROBE LOCK for Jashu to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. STRICT FACE AND WARDROBE LOCK for Nour to `@nour_face` and `@nour_master`: Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots. Both walk alertly forward along the barge walkway past the winch and radio crate.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L11-B01-03` — `[TENSION_INSERT]` Close-Up on Vintage Field Radio and Cairo Origin Log
- **Parent Beat:** `L11-B01` (`assets/comics/season_1/level_11/opening_01.webp`) | **Role:** `TENSION_INSERT`
- **Batch:** `Batch 09` (`10/21`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Close-Up Insert
- **Camera / Lens:** ARRI Alexa 65, 50mm anamorphic, 16:9, f/2.0, tight angle over wooden radio crate
- **Blocking & Action:** Nour leans beside the olive military field radio transceiver resting on a weathered shipping crate, turning the brass frequency dial while eyeing a clipped Cairo dispatch slip stamped in red ink (abstract glyph seal, zero names); river glare sparkles behind her.
- **Lighting & Color Grade:** Natural sunlight glinting off brushed olive steel radio dials, warm skin key, soft river water bokeh.
- **Mood:** Methodical deduction, widening conspiracy.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_11/s1_l11_b01_03.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_11/opening_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l11_nile_barge_day.png`, `@prop_ref`=`assets/sprites/props/prop_shipping_barrels.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`
- **Immutable Character Consistency Block(s):**
  - **Nour:** `Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.`
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 50mm anamorphic, f/2.0 shallow depth of field, subtle natural film grain. Close-up detail shot continuing `@panel_ref` on `@bg_ref` near rusted `@prop_ref` deck drums. STRICT FACE AND WARDROBE LOCK to `@nour_face` and `@nour_master`: Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots. Nour tunes the heavy olive-drab field radio transceiver on the wooden crate, studying a blank-text red-stamped frequency card with sharp focus.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L11-B02-01` — `[TRAVEL_TRANSITION]` Spray-Slick Midship Deck Toward Dry Granite Stack
- **Parent Beat:** `L11-B02` (`assets/comics/season_1/level_11/opening_02.webp`) | **Role:** `TRAVEL_TRANSITION`
- **Batch:** `Batch 09` (`11/21`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Wide Tracking Shot
- **Camera / Lens:** ARRI Alexa 65, 28mm anamorphic, 16:9, f/3.2, low forward tracking across bow cargo bay
- **Blocking & Action:** Jashu and Nour move carefully across the rolling midship timber-and-steel deck dotted with spaced pink granite blocks strapped on wooden skids; river spray splashes over the low gunwale onto the closest stone block while dry, sunlit blocks wait further toward the bow.
- **Lighting & Color Grade:** Bright sun-haze over the Nile riverbanks, shimmering wet plank reflections, crisp dry stone highlights ahead.
- **Mood:** Urgent search, race against shifting cargo.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_11/s1_l11_b02_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_11/opening_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l11_nile_barge_day.png`, `@bg_ref_2`=`assets/textures/backgrounds/bg_l12_barge_on_nile.png`, `@prop_ref`=`assets/sprites/props/prop_boulder.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** `Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.`
  - **Nour:** `Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.`
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 28mm anamorphic, subtle natural film grain. Match the sunlit cargo deck of `@panel_ref`, `@bg_ref`, and `@bg_ref_2`, lined with cut pink-granite `@prop_ref` monoliths resting on timber skids beneath crane rigging. STRICT FACE AND WARDROBE LOCK for Jashu to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. STRICT FACE AND WARDROBE LOCK for Nour to `@nour_face` and `@nour_master`: Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots. Both advance toward the bow as Nile river spray splashes over wet pink granite in the foreground.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L11-B02-02` — `[BEAT_CORE]` Wet Granite Blocks Stone Recall
- **Parent Beat:** `L11-B02` (`assets/comics/season_1/level_11/opening_02.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 09` (`12/21`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Action Two-Shot
- **Camera / Lens:** ARRI Alexa 65, 35mm anamorphic, 16:9, f/2.8, low kneel-level frame across wet granite edge
- **Blocking & Action:** Jashu kneels foreground-left touching his black fingerless-gloved fingers onto a dark water-soaked pink granite block as river droplets trickle down its split edge; realizing the damp rock blocks Stone Recall, he looks up toward the dry pink blocks forward where Nour stands bracing her hand against a clean block ahead.
- **Lighting & Color Grade:** Specular wet sheen on drenched stone (`#C98C7C`), crisp sun highlights on dry chalky granite blocks behind, cool misty river sheen.
- **Mood:** Frustrated clarity, immediate pivot.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_11/s1_l11_b02_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_11/opening_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l11_nile_barge_day.png`, `@prop_ref`=`assets/sprites/props/prop_boulder.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** `Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.`
  - **Nour:** `Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.`
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 35mm anamorphic, subtle natural film grain. Match the exact foreground-kneel composition of `@panel_ref` on `@bg_ref`, with wet dripping pink granite `@prop_ref` in front and dry pale-pink granite blocks further down the barge deck. STRICT FACE AND WARDROBE LOCK for Jashu to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. STRICT FACE AND WARDROBE LOCK for Nour to `@nour_face` and `@nour_master`: Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots. Jashu presses his gloved hand to the soaked stone and looks ahead to where Nour gestures toward the dry blocks up-deck.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L11-B02-03` — `[GAMEPLAY_BRIDGE]` Barge Crane Chain and Raider Ambush Clearing
- **Parent Beat:** `L11-B02` (`assets/comics/season_1/level_11/opening_02.webp`) | **Role:** `GAMEPLAY_BRIDGE`
- **Batch:** `Batch 09` (`13/21`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Wide Action Shot
- **Camera / Lens:** ARRI Alexa 65, 28mm anamorphic, 16:9, f/3.2, dynamic deck-level tracking
- **Blocking & Action:** Jashu vaults off a barge crane chain onto timber dunnage midship, disarming a hooded crimson-scarved Iron Wing Knife Flanker rushing him with twin knives in front of stacked pink granite blocks.
- **Lighting & Color Grade:** High-noon river glare off steel crane beams, sharp sunlit shadows across deck planks, airborne wood splinters.
- **Mood:** Fast, close-quarters brawl.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_11/s1_l11_b02_03.png`
- **Attached Scene/Prop Ref(s):** `@bg_ref`=`assets/textures/backgrounds/bg_l11_nile_barge_day.png`, `@prop_ref`=`assets/sprites/props/prop_climb_chain.png`, `@prop_ref_2`=`assets/sprites/props/prop_boulder.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@raider_face`=`assets/sprites/ui/knife_flanker_portrait.png`, `@raider_master`=`raw_art/photorealistic_masters/ref_knife_flanker_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** `Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.`
  - **Knife Flanker / Iron Wing Raider:** `Hooded mercenary raider, lean athletic build, sharp menacing dark eyes visible above a deep crimson-maroon cloth scarf masking nose and mouth, dark charcoal hooded tactical jacket, combat harness, dark knuckle gloves, twin silver combat knives, dark tactical trousers and boots.`
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 28mm anamorphic, fast shutter speed crisp action, subtle natural film grain. Set on the sunlit Nile granite barge of `@bg_ref` beside hanging steel `@prop_ref` crane chains and strapped `@prop_ref_2` stone blocks. STRICT FACE AND WARDROBE LOCK for Jashu to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. STRICT FACE AND WARDROBE LOCK for the Raider to `@raider_face` and `@raider_master`: Hooded mercenary raider, lean athletic build, sharp menacing dark eyes visible above a deep crimson-maroon cloth scarf masking nose and mouth, dark charcoal hooded tactical jacket, combat harness, dark knuckle gloves, twin silver combat knives, dark tactical trousers and boots. Jashu drops off the crane chain and blocks the lunging raider's wrist mid-deck.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L11-B03-01` — `[TENSION_INSERT]` Snapped Rigging Groans Above Loose Pink Granite Slab
- **Parent Beat:** `L11-B03` (`assets/comics/season_1/level_11/ending_01.webp`) | **Role:** `TENSION_INSERT`
- **Batch:** `Batch 09` (`14/21`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Low-Angle Tension Shot
- **Camera / Lens:** ARRI Alexa 65, 35mm anamorphic, 16:9, f/2.5, sudden tilt upward from Jashu to tipping monolith overhead
- **Blocking & Action:** Jashu looks up in sudden shock from beside a dry granite block as a stacked upper pink-granite slab shifts violently off its timber shims above him, steel crane cable whipping loose and snapping sparks off the iron winch drum.
- **Lighting & Color Grade:** Harsh overhead sun blazing past the tipping slab edge, flying dust and timber splinters catching backlight.
- **Mood:** Split-second mortal peril.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_11/s1_l11_b03_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_11/ending_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l11_nile_barge_day.png`, `@prop_ref`=`assets/sprites/props/prop_boulder.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** `Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.`
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 35mm anamorphic, subtle natural film grain. Set on the daylight granite barge deck of `@panel_ref` and `@bg_ref` as a huge multi-ton pink granite `@prop_ref` slab tips sideways off splintering wood shims directly overhead. STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Jashu whips his head up in shock as dust pours off the sliding granite slab above him.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L11-B03-02` — `[BEAT_CORE]` Kareem Slashes Winch Cable to Save Jashu
- **Parent Beat:** `L11-B03` (`assets/comics/season_1/level_11/ending_01.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 09` (`15/21`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Wide Dynamic Action Two-Shot
- **Camera / Lens:** ARRI Alexa 65, 28mm anamorphic, 16:9, f/2.8, crisp explosive moment-of-impact frame
- **Blocking & Action:** Exact live-action adaptation of `ending_01.webp`: center-left, a massive pink-granite block crashes violently onto wooden deck planks, smashing timber splinters upward as Jashu dives clear left; foreground-right, Kareem stands braced at the railing holding a heavy steel blade, having just severed the taut winch steel cable in a shower of sparks to redirect the falling slab away from Jashu.
- **Lighting & Color Grade:** Bright desert daylight, hot orange-white cable snap sparks (`#FFE08A`), exploding oak plank splinters and pink granite dust cloud.
- **Mood:** Shocking salvation, decisive split-second intervention.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_11/s1_l11_b03_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_11/ending_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l11_nile_barge_day.png`, `@prop_ref`=`assets/sprites/props/prop_boulder.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@kareem_face`=`assets/sprites/ui/kareem_portrait.png`, `@kareem_master`=`raw_art/photorealistic_masters/ref_kareem_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** `Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.`
  - **Kareem:** `Rugged Egyptian man, late-30s to early-40s, sharp angular jaw, prominent straight nose, intense dark brows, swept-back dark hair with subtle grey at temples, short trimmed dark beard with faint grey chin flecks; charcoal-black blazer with sleeves slightly pushed up over deep crimson-burgundy open-collar button shirt, dark tactical cargo trousers, brown leather belt hip holster with compact semi-auto pistol, black leather dress-field boots.`
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 28mm anamorphic, ultra-fast shutter crisp debris, subtle natural film grain. Match the exact composition and impact physics of `@panel_ref` on `@bg_ref`: a giant pink-granite `@prop_ref` slab smashes through oak deck planks center-left while a severed steel winch cable whips apart in real metallic sparks. STRICT FACE AND WARDROBE LOCK for Jashu (leaping clear left) to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. STRICT FACE AND WARDROBE LOCK for Kareem (foreground right holding a heavy steel knife, barking an urgent warning) to `@kareem_face` and `@kareem_master`: Rugged Egyptian man, late-30s to early-40s, sharp angular jaw, prominent straight nose, intense dark brows, swept-back dark hair with subtle grey at temples, short trimmed dark beard with faint grey chin flecks; charcoal-black blazer with sleeves slightly pushed up over deep crimson-burgundy open-collar button shirt, dark tactical cargo trousers, brown leather belt hip holster with compact semi-auto pistol, black leather dress-field boots.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L11-B03-03` — `[REACTION_REVERSE]` Slab Shatters Deck Planks as Jashu Rolls Clear
- **Parent Beat:** `L11-B03` (`assets/comics/season_1/level_11/ending_01.webp`) | **Role:** `REACTION_REVERSE`
- **Batch:** `Batch 09` (`16/21`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Low-Angle Medium Reaction
- **Camera / Lens:** ARRI Alexa 65, 35mm anamorphic, 16:9, f/2.4, floor-level Dutch-slight angle from Jashu's POV toward Kareem
- **Blocking & Action:** Jashu lands hard on one knee on the dusty barge deck, chest heaving, hand instinctively dropping to his holster before freezing as he sees Kareem still gripping the heavy knife beside the parted winch rope, making zero move to draw his own holstered pistol.
- **Lighting & Color Grade:** Thick sunlit pink granite dust clouds filtering golden afternoon rays across both men.
- **Mood:** Breathless stun, sudden disbelief.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_11/s1_l11_b03_03.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_11/ending_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l11_nile_barge_day.png`, `@prop_ref`=`assets/sprites/props/prop_boulder.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@kareem_face`=`assets/sprites/ui/kareem_portrait.png`, `@kareem_master`=`raw_art/photorealistic_masters/ref_kareem_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** `Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.`
  - **Kareem:** `Rugged Egyptian man, late-30s to early-40s, sharp angular jaw, prominent straight nose, intense dark brows, swept-back dark hair with subtle grey at temples, short trimmed dark beard with faint grey chin flecks; charcoal-black blazer with sleeves slightly pushed up over deep crimson-burgundy open-collar button shirt, dark tactical cargo trousers, brown leather belt hip holster with compact semi-auto pistol, black leather dress-field boots.`
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 35mm anamorphic, subtle natural film grain. Low deck-level reverse angle following `@panel_ref` on `@bg_ref`, with the splintered `@prop_ref` slab smoking in the center background. STRICT FACE AND WARDROBE LOCK for Jashu (foreground left crouched on one knee) to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. STRICT FACE AND WARDROBE LOCK for Kareem (standing opposite by the winch, knife lowered, pistol holstered) to `@kareem_face` and `@kareem_master`: Rugged Egyptian man, late-30s to early-40s, sharp angular jaw, prominent straight nose, intense dark brows, swept-back dark hair with subtle grey at temples, short trimmed dark beard with faint grey chin flecks; charcoal-black blazer with sleeves slightly pushed up over deep crimson-burgundy open-collar button shirt, dark tactical cargo trousers, brown leather belt hip holster with compact semi-auto pistol, black leather dress-field boots. Both lock eyes through drifting sunlit dust.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L11-B03-04` — `[REACTION_REVERSE]` Kareem's Urgent Warning Across Settling Dust
- **Parent Beat:** `L11-B03` (`assets/comics/season_1/level_11/ending_01.webp`) | **Role:** `REACTION_REVERSE`
- **Batch:** `Batch 09` (`17/21`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Over-the-Shoulder Medium Close-Up
- **Camera / Lens:** ARRI Alexa 65, 50mm anamorphic, 16:9, f/2.0, over Jashu's shoulder onto Kareem's intense gaze
- **Blocking & Action:** Jashu's dusty leather shoulder frames left; Kareem points sharply toward an exposed dry pink granite block behind Jashu, barked warning raw and urgent, refusing to smile or soften as the barge glides through the sunlit Nile gorge.
- **Lighting & Color Grade:** Warm golden afternoon sunlight across Kareem's angular jaw and crimson shirt collar, soft river canyon bokeh behind.
- **Mood:** Rough, direct, urgent truth.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_11/s1_l11_b03_04.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_11/ending_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l12_barge_on_nile.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@kareem_face`=`assets/sprites/ui/kareem_portrait.png`, `@kareem_master`=`raw_art/photorealistic_masters/ref_kareem_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** `Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.`
  - **Kareem:** `Rugged Egyptian man, late-30s to early-40s, sharp angular jaw, prominent straight nose, intense dark brows, swept-back dark hair with subtle grey at temples, short trimmed dark beard with faint grey chin flecks; charcoal-black blazer with sleeves slightly pushed up over deep crimson-burgundy open-collar button shirt, dark tactical cargo trousers, brown leather belt hip holster with compact semi-auto pistol, black leather dress-field boots.`
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 50mm anamorphic, f/2.0 shallow depth of field, subtle natural film grain. Over-the-shoulder close-up continuing `@panel_ref` against `@bg_ref`. STRICT FACE AND WARDROBE LOCK for Jashu (softly blurred foreground-left shoulder) to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. STRICT FACE AND WARDROBE LOCK for Kareem (sharp focus center-right) to `@kareem_face` and `@kareem_master`: Rugged Egyptian man, late-30s to early-40s, sharp angular jaw, prominent straight nose, intense dark brows, swept-back dark hair with subtle grey at temples, short trimmed dark beard with faint grey chin flecks; charcoal-black blazer with sleeves slightly pushed up over deep crimson-burgundy open-collar button shirt, dark tactical cargo trousers, brown leather belt hip holster with compact semi-auto pistol, black leather dress-field boots. Kareem glares urgently toward the dry pink granite behind Jashu, gesturing for him to test the stone.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L11-B04-01` — `[GAMEPLAY_BRIDGE]` Lie Breaker Step 1 (BEFORE) — Genuine Cairo Courier Seal
- **Parent Beat:** `L11-B04` (`assets/comics/season_1/level_11/ending_02.webp`) | **Role:** `GAMEPLAY_BRIDGE`
- **Batch:** `Batch 09` (`18/21`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Atmospheric Shot
- **Camera / Lens:** ARRI Alexa 65, 35mm anamorphic, 16:9, f/2.4, slow push-in as Stone Recall vision opens
- **Blocking & Action:** Step 1 of the 3-step Mind Room Lie Breaker (`s1r_l11.json` `l11_false_memory` BEFORE): Jashu stands foreground-left touching his gloved palm to the dry pink granite stela/block; behind him in misty cyan-grey Stone Recall refracted light, translucent spectral silhouettes of dock crew loading granite blocks materialize as a Cairo courier hands a sealed red-stamped freight envelope over the barge rail — genuine and unbroken.
- **Lighting & Color Grade:** Pale cyan-turquoise harmonic resonance light (`#42D9F4`) pulsing cleanly out of raw dry pink granite, floating dust motes suspended in mid-air.
- **Mood:** Ethereal memory immersion, detective clarity.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_11/s1_l11_b04_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_11/ending_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l11_nile_barge_day.png`, `@prop_ref`=`assets/sprites/props/prop_stela.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** `Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.`
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 35mm anamorphic, subtle natural film grain. Step 1 (BEFORE) of the Mind Room Stone Recall sequence inspired by `@panel_ref`, `@bg_ref`, and carved `@prop_ref`. STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Jashu touches the dry pink granite, gazing into a misty luminous cyan optical memory projection behind him showing dock crewmen loading stone as a courier passes a red-sealed order over the rail. Live-action cinematic optical hologram aesthetic, zero cartoon lines.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L11-B04-02` — `[BEAT_CORE]` Lie Breaker Step 2 (EVENT) — False Kareem Revolver Echo Shatters
- **Parent Beat:** `L11-B04` (`assets/comics/season_1/level_11/ending_02.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 09` (`19/21`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Split-Reality Hero Shot
- **Camera / Lens:** ARRI Alexa 65, 40mm anamorphic, 16:9, f/2.2, locked front-facing portrait split with suspended stone fragments
- **Blocking & Action:** Exact live-action adaptation of `ending_02.webp` (Step 2 EVENT, `D05` full false-memory reveal): Jashu stands foreground-left in stunned realization, fingers lifted to his chest; floating around him in misty dark slate-blue space are fractured chunks of pink granite, while right-of-center the falsified memory image of Kareem aiming a revolver literally cracks and shatters along jagged glowing fault lines to expose the truth underneath.
- **Lighting & Color Grade:** Cool storm-slate Mind Room haze (`#2D3A46`) pierced by sharp white-gold fracture light (`#FFE6A3`) breaking through the false Kareem memory projection.
- **Mood:** Shattering revelation, emotional shockwave.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_11/s1_l11_b04_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_11/ending_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l11_nile_barge_day.png`, `@prop_ref`=`assets/sprites/props/prop_stela.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@kareem_face`=`assets/sprites/ui/kareem_portrait.png`, `@kareem_master`=`raw_art/photorealistic_masters/ref_kareem_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** `Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.`
  - **Kareem:** `Rugged Egyptian man, late-30s to early-40s, sharp angular jaw, prominent straight nose, intense dark brows, swept-back dark hair with subtle grey at temples, short trimmed dark beard with faint grey chin flecks; charcoal-black blazer with sleeves slightly pushed up over deep crimson-burgundy open-collar button shirt, dark tactical cargo trousers, brown leather belt hip holster with compact semi-auto pistol, black leather dress-field boots.`
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 40mm anamorphic, subtle natural film grain. Exact photorealistic live-action adaptation of `@panel_ref` over misty `@bg_ref` depth and carved `@prop_ref` fragments floating suspended in mid-air. STRICT FACE AND WARDROBE LOCK for Jashu (foreground left, shocked realization, gloved hand raised near chest) to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. STRICT FACE AND WARDROBE LOCK for the fracturing false-memory projection of Kareem (background right, aiming a revolver) to `@kareem_face` and `@kareem_master`: Rugged Egyptian man, late-30s to early-40s, sharp angular jaw, prominent straight nose, intense dark brows, swept-back dark hair with subtle grey at temples, short trimmed dark beard with faint grey chin flecks; charcoal-black blazer with sleeves slightly pushed up over deep crimson-burgundy open-collar button shirt, dark tactical cargo trousers, brown leather belt hip holster with compact semi-auto pistol, black leather dress-field boots. The Kareem figure literally fractures like cracked plaster and stone shards breaking apart in glowing white-amber dust as the edited lie dissolves.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L11-B04-03` — `[GAMEPLAY_BRIDGE]` Lie Breaker Step 3 (AFTER) — Kareem's Chalk Arrow to Granite Prison
- **Parent Beat:** `L11-B04` (`assets/comics/season_1/level_11/ending_02.webp`) | **Role:** `GAMEPLAY_BRIDGE`
- **Batch:** `Batch 09` (`20/21`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Atmospheric Two-Shot
- **Camera / Lens:** ARRI Alexa 65, 35mm anamorphic, 16:9, f/2.5, smooth transition out of cyan echo back to sunlit barge
- **Blocking & Action:** Step 3 of the Mind Room Lie Breaker (`s1r_l11.json` AFTER): As the false image clears, the genuine cyan memory echo reveals Kareem kneeling after the rockfall beside a split pink-granite block, drawing a quick pale chalk arrow pointing east along the river toward the Granite Prison hill before slipping away; Jashu watches from foreground-left as the echo fades into warm daylight.
- **Lighting & Color Grade:** Luminous cyan memory fade (`#4DE0F8`) blending seamlessly back into sunlit river haze (`#FFE8C4`).
- **Mood:** Clarity achieved, trail pointing forward.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_11/s1_l11_b04_03.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_11/ending_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l12_barge_on_nile.png`, `@prop_ref`=`assets/sprites/props/prop_stela.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@kareem_face`=`assets/sprites/ui/kareem_portrait.png`, `@kareem_master`=`raw_art/photorealistic_masters/ref_kareem_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** `Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.`
  - **Kareem:** `Rugged Egyptian man, late-30s to early-40s, sharp angular jaw, prominent straight nose, intense dark brows, swept-back dark hair with subtle grey at temples, short trimmed dark beard with faint grey chin flecks; charcoal-black blazer with sleeves slightly pushed up over deep crimson-burgundy open-collar button shirt, dark tactical cargo trousers, brown leather belt hip holster with compact semi-auto pistol, black leather dress-field boots.`
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 35mm anamorphic, subtle natural film grain. Step 3 (AFTER) of the Mind Room Stone Recall reveal continuing `@panel_ref` against `@bg_ref` and `@prop_ref`. STRICT FACE AND WARDROBE LOCK for Jashu (foreground left) to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. STRICT FACE AND WARDROBE LOCK for the fading cyan memory echo of Kareem (background right, marking a simple chalk arrow symbol on stone, zero words) to `@kareem_face` and `@kareem_master`: Rugged Egyptian man, late-30s to early-40s, sharp angular jaw, prominent straight nose, intense dark brows, swept-back dark hair with subtle grey at temples, short trimmed dark beard with faint grey chin flecks; charcoal-black blazer with sleeves slightly pushed up over deep crimson-burgundy open-collar button shirt, dark tactical cargo trousers, brown leather belt hip holster with compact semi-auto pistol, black leather dress-field boots. Warm sunlight breaks through the dissolving echo dust.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L11-B04-04` — `[REACTION_REVERSE]` Jashu Staggers Back as Real Rescue Memory Locks In
- **Parent Beat:** `L11-B04` (`assets/comics/season_1/level_11/ending_02.webp`) | **Role:** `REACTION_REVERSE`
- **Batch:** `Batch 09` (`21/21`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Close-Up Reaction
- **Camera / Lens:** ARRI Alexa 65, 85mm anamorphic, 16:9, f/2.0, tight portrait close-up on barge deck
- **Blocking & Action:** Jashu pulls his gloved hand sharply back from the dry pink granite block, blinking against harsh daylight as the truth sinks in: his own trusted memory was altered to frame Kareem, meaning someone close to him tampered with the recall.
- **Lighting & Color Grade:** Crisp natural sunlit contrast on sweat and stone dust across Jashu's brow, warm Nile river reflection behind.
- **Mood:** Shaken, betrayed, fiercely awake.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_11/s1_l11_b04_04.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_11/ending_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l11_nile_barge_day.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** `Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.`
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 85mm anamorphic, f/2.0 shallow depth of field, subtle natural film grain. Tight close-up reaction shot following `@panel_ref` in daylight on `@bg_ref`. STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Jashu stares forward in stunned realization, sweat and pink granite dust on his brow as sunlit Nile water shimmers out of focus behind him.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

---

## Batch 10 (`17` Shots — `L11-B05`, `L12-B01`..`L12-B04`)

### Level 11: *Pink Stone Echo* (`L11-B05`, 3 Shots)

#### `S1-L11-B05-01` — `[ESTABLISHING]` Nile River Road Toward Hilltop Granite Prison
- **Parent Beat:** `L11-B05` (`assets/comics/season_1/level_11/ending_03.webp`) | **Role:** `ESTABLISHING`
- **Batch:** `Batch 10` (`1/17`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Wide Establishing
- **Camera / Lens:** ARRI Alexa 65, 24mm anamorphic, 16:9, f/4.0, wide static push-in from riverside dock toward hilltop fortress
- **Blocking & Action:** Empty of named cast; an inflatable Zodiac boat and river barge sit moored by weathered timber pilings in a rocky Nile cove left, beside a puddle-rutted dirt road winding up between pink granite boulders and wooden utility poles toward the grim crenellated Granite Prison fortress crowning the ridge.
- **Lighting & Color Grade:** Pale hazy morning desert sky (`#DCE0DC`), warm rose-tan roadside boulders (`#B08675`), cool grey fortress granite (`#7D8287`).
- **Mood:** Bleak, austere, foreboding approach.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_11/s1_l11_b05_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_11/ending_03.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l12_barge_on_nile.png`, `@prop_ref`=`assets/sprites/props/prop_exit_zodiac_boat.png`, `@prop_ref_2`=`assets/sprites/props/prop_mooring_bollard.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** None (environment/prop shot; 0 char refs)
- **Immutable Character Consistency Block(s):**
  - None — environment/prop insert
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 24mm anamorphic, subtle natural film grain. Match the riverside fortress landscape of `@panel_ref` and `@bg_ref`: a puddle-slick dirt road curving past rocky pink-granite embankments, wooden utility poles, and a moored `@prop_ref` inflatable boat tied beside a cast-iron `@prop_ref_2` bollard on a timber dock, leading up toward the imposing barbed-wire Granite Prison fortress on the hilltop.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L11-B05-02` — `[BEAT_CORE]` Uneasy Truce Walk Toward the Prison Gates
- **Parent Beat:** `L11-B05` (`assets/comics/season_1/level_11/ending_03.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 10` (`2/17`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Wide-Medium Two-Shot
- **Camera / Lens:** ARRI Alexa 65, 35mm anamorphic, 16:9, f/2.8, slow low tracking backward ahead of walking men
- **Blocking & Action:** Exact live-action adaptation of `ending_03.webp`: Jashu strides forward center-left along the muddy riverside road away from the imposing Granite Prison behind him, while Kareem walks a guarded three paces behind and right, pistol holstered, both wary and silent against the Nile inlet and timber jetty.
- **Lighting & Color Grade:** Soft overcast Nile valley daylight (`#E6E4DC`), wet tire-rut puddle reflections mirroring the grey fortress walls, muted earthy wardrobe tones.
- **Mood:** Guarded truce, unspoken tension.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_11/s1_l11_b05_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_11/ending_03.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l12_barge_on_nile.png`, `@bg_ref_2`=`assets/textures/backgrounds/bg_l14_granite_cage.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@kareem_face`=`assets/sprites/ui/kareem_portrait.png`, `@kareem_master`=`raw_art/photorealistic_masters/ref_kareem_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** `Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.`
  - **Kareem:** `Rugged Egyptian man, late-30s to early-40s, sharp angular jaw, prominent straight nose, intense dark brows, swept-back dark hair with subtle grey at temples, short trimmed dark beard with faint grey chin flecks; charcoal-black blazer with sleeves slightly pushed up over deep crimson-burgundy open-collar button shirt, dark tactical cargo trousers, brown leather belt hip holster with compact semi-auto pistol, black leather dress-field boots.`
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 35mm anamorphic, subtle natural film grain. Match the exact composition of `@panel_ref` combining `@bg_ref` river inlet left and the fortress granite architecture of `@bg_ref_2` looming on the ridge behind. STRICT FACE AND WARDROBE LOCK for Jashu (walking forward center-left) to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. STRICT FACE AND WARDROBE LOCK for Kareem (walking guardedly a few paces behind right) to `@kareem_face` and `@kareem_master`: Rugged Egyptian man, late-30s to early-40s, sharp angular jaw, prominent straight nose, intense dark brows, swept-back dark hair with subtle grey at temples, short trimmed dark beard with faint grey chin flecks; charcoal-black blazer with sleeves slightly pushed up over deep crimson-burgundy open-collar button shirt, dark tactical cargo trousers, brown leather belt hip holster with compact semi-auto pistol, black leather dress-field boots. Wet muddy road puddles reflect the grey sky.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L11-B05-03` — `[REACTION_REVERSE]` Jashu Glances Back at Kareem Through Morning Haze
- **Parent Beat:** `L11-B05` (`assets/comics/season_1/level_11/ending_03.webp`) | **Role:** `REACTION_REVERSE`
- **Batch:** `Batch 10` (`3/17`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Over-the-Shoulder Medium Close-Up
- **Camera / Lens:** ARRI Alexa 65, 50mm anamorphic, 16:9, f/2.0, tight glance back past Jashu's shoulder toward Kareem
- **Blocking & Action:** Jashu slows mid-stride, looking back over his right shoulder at Kareem watching the prison perimeter ahead; Kareem meets his gaze briefly without warmth, leaving Jashu with the unanswered question: *"Why did Kareem save the man he was chasing?"*
- **Lighting & Color Grade:** Soft morning side-light catching Jashu's silver ear stud and Kareem's grey-flecked temple, fortress silhouettes blurred behind.
- **Mood:** Unanswered mystery, shifting allegiances.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_11/s1_l11_b05_03.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_11/ending_03.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l14_granite_cage.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@kareem_face`=`assets/sprites/ui/kareem_portrait.png`, `@kareem_master`=`raw_art/photorealistic_masters/ref_kareem_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** `Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.`
  - **Kareem:** `Rugged Egyptian man, late-30s to early-40s, sharp angular jaw, prominent straight nose, intense dark brows, swept-back dark hair with subtle grey at temples, short trimmed dark beard with faint grey chin flecks; charcoal-black blazer with sleeves slightly pushed up over deep crimson-burgundy open-collar button shirt, dark tactical cargo trousers, brown leather belt hip holster with compact semi-auto pistol, black leather dress-field boots.`
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 50mm anamorphic, f/2.0 shallow depth of field, subtle natural film grain. Intimate two-shot continuing `@panel_ref` against `@bg_ref` granite prison walls in soft focus. STRICT FACE AND WARDROBE LOCK for Jashu (foreground left, looking back over shoulder) to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. STRICT FACE AND WARDROBE LOCK for Kareem (mid-ground right, serious guarded expression) to `@kareem_face` and `@kareem_master`: Rugged Egyptian man, late-30s to early-40s, sharp angular jaw, prominent straight nose, intense dark brows, swept-back dark hair with subtle grey at temples, short trimmed dark beard with faint grey chin flecks; charcoal-black blazer with sleeves slightly pushed up over deep crimson-burgundy open-collar button shirt, dark tactical cargo trousers, brown leather belt hip holster with compact semi-auto pistol, black leather dress-field boots.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

---

### Level 12: *The Captain's Decree* (`L12-B01`..`L12-B04`, 14 Shots)

#### `S1-L12-B01-01` — `[ESTABLISHING]` Cold Interior Corridor of Granite Prison
- **Parent Beat:** `L12-B01` (`assets/comics/season_1/level_12/opening_01.webp`) | **Role:** `ESTABLISHING`
- **Batch:** `Batch 10` (`4/17`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Wide Establishing
- **Camera / Lens:** ARRI Alexa 65, 24mm anamorphic, 16:9, f/3.5, slow creep along harsh iron-barred stone cell gallery
- **Blocking & Action:** Empty cellblock gallery inside Granite Prison: towering cut pink-grey granite masonry walls, two-tier steel catwalk balconies, heavy riveted iron cell doors casting striped bar shadows across scarred flagstone floors, flickering iron wall sconces.
- **Lighting & Color Grade:** Cold slate skylight shafts (`#9BB2C9`) slicing steeply across dusty granite floor, warm amber sconce accents (`#E6A255`), hard geometric bar shadows.
- **Mood:** Oppressive captivity, cold stone dread.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_12/s1_l12_b01_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_12/opening_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l14_granite_cage.png`, `@loading_ref`=`assets/sprites/ui/loading/loading_l12.jpg`, `@prop_ref`=`assets/sprites/props/prop_iron_gate.png`, `@prop_ref_2`=`assets/sprites/props/prop_wall_sconce.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** None (environment/prop shot; 0 char refs)
- **Immutable Character Consistency Block(s):**
  - None — environment/prop insert
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 24mm anamorphic, subtle natural film grain. Establish the stark interior cellblock of `@panel_ref`, `@bg_ref`, and `@loading_ref`: rough-hewn granite block walls, two-tier steel walkways, heavy barred iron `@prop_ref` cell doors, and flickering `@prop_ref_2` wall sconces casting sharp prison-bar shadows across worn stone flagstones.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L12-B01-02` — `[BEAT_CORE]` Jashu Meets the Three Jailed Quarry Workers at the Padlock
- **Parent Beat:** `L12-B01` (`assets/comics/season_1/level_12/opening_01.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 10` (`5/17`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium-Wide Two-Group Shot
- **Camera / Lens:** ARRI Alexa 65, 32mm anamorphic, 16:9, f/2.8, eye-level angled corridor shot
- **Blocking & Action:** Exact live-action adaptation of `opening_01.webp`: Jashu stands left outside the heavy iron cell gate gripping the steel slide-bolt latch above twin heavy padlocks; inside the dim stone cell behind vertical iron bars stand three gaunt, exhausted Egyptian quarry workers gripping the bars urgently (`s1r_l12.json` `l12_workers`).
- **Lighting & Color Grade:** High-contrast skylight shaft falling across Jashu and the iron gate steel, cool shadowy interior cell holding the three workers' faces in dramatic chiaroscuro.
- **Mood:** Desperate alliance, urgent rescue mission.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_12/s1_l12_b01_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_12/opening_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l14_granite_cage.png`, `@prop_ref`=`assets/sprites/props/prop_iron_gate.png`, `@prop_ref_2`=`assets/sprites/props/prop_padlock.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@worker_master`=`raw_art/photorealistic_masters/ref_hold_worker_master.png`, `@worker_sheet`=`assets/sprites/npcs/hold_worker_sheet.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** `Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.`
  - **Hold Worker / Quarry Workers:** `Lean tired Egyptian laborer, mid-30s, dark charcoal knit beanie cap, short stubble, exhausted dark eyes; brown plaid flannel shirt under worn olive-grey work vest, dusty dark cargo trousers, worn brown boots, heavy yellow industrial lantern flashlight (L01 hold).`
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 32mm anamorphic, subtle natural film grain. Match the exact prison corridor blocking of `@panel_ref` inside `@bg_ref`, featuring the heavy iron-barred `@prop_ref` cell door locked with rusted iron `@prop_ref_2` padlocks. STRICT FACE AND WARDROBE LOCK for Jashu (standing left outside the bars testing the heavy latch) to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. STRICT FACE AND WARDROBE LOCK for the three jailed quarry workers gripping the bars inside (unarmed, no lanterns) to `@worker_master` and `@worker_sheet`: Lean tired Egyptian laborer, mid-30s, dark charcoal knit beanie cap, short stubble, exhausted dark eyes; brown plaid flannel shirt under worn olive-grey work vest, dusty dark cargo trousers, worn brown boots, heavy yellow industrial lantern flashlight (L01 hold) — rendered here as three distinct exhausted Egyptian laborers in dusty work clothes without flashlights, clinging to the iron cell bars.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L12-B01-03` — `[REACTION_REVERSE]` Through-the-Bars Close-Up on Quarry Worker's Plea
- **Parent Beat:** `L12-B01` (`assets/comics/season_1/level_12/opening_01.webp`) | **Role:** `REACTION_REVERSE`
- **Batch:** `Batch 10` (`6/17`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Over-the-Shoulder Close-Up
- **Camera / Lens:** ARRI Alexa 65, 50mm anamorphic, 16:9, f/2.0, tight shot from inside cell through iron bars onto Jashu and lead worker
- **Blocking & Action:** Lead jailed quarry worker leans tight against rusted vertical iron bars, whispering urgently to Jashu outside that Captain Rashid keeps the real kill orders and telling him to throw the wall lever.
- **Lighting & Color Grade:** Diagonal sunlight stripes cutting across weathered skin, dust, and iron rust.
- **Mood:** Urgent whisper, shared resolve.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_12/s1_l12_b01_03.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_12/opening_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l14_granite_cage.png`, `@prop_ref`=`assets/sprites/props/prop_iron_gate.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@worker_master`=`raw_art/photorealistic_masters/ref_hold_worker_master.png`, `@worker_sheet`=`assets/sprites/npcs/hold_worker_sheet.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** `Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.`
  - **Hold Worker / Quarry Workers:** `Lean tired Egyptian laborer, mid-30s, dark charcoal knit beanie cap, short stubble, exhausted dark eyes; brown plaid flannel shirt under worn olive-grey work vest, dusty dark cargo trousers, worn brown boots, heavy yellow industrial lantern flashlight (L01 hold).`
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 50mm anamorphic, f/2.0 shallow depth of field, subtle natural film grain. Close-up reverse angle through the rusted `@prop_ref` iron bars continuing `@panel_ref` in `@bg_ref`. STRICT FACE AND WARDROBE LOCK for the imprisoned quarry worker (foreground behind bars, no flashlight) to `@worker_master` and `@worker_sheet`: Lean tired Egyptian laborer, mid-30s, dark charcoal knit beanie cap, short stubble, exhausted dark eyes; brown plaid flannel shirt under worn olive-grey work vest, dusty dark cargo trousers, worn brown boots, heavy yellow industrial lantern flashlight (L01 hold) — depicted unarmed without flashlight. STRICT FACE AND WARDROBE LOCK for Jashu (listening intently outside bars) to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L12-B02-01` — `[TRAVEL_TRANSITION]` Clearing Cell Block Guards to Reach Wall Mechanism
- **Parent Beat:** `L12-B02` (`assets/comics/season_1/level_12/opening_02.webp`) | **Role:** `TRAVEL_TRANSITION`
- **Batch:** `Batch 10` (`7/17`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Action Shot
- **Camera / Lens:** ARRI Alexa 65, 32mm anamorphic, 16:9, f/2.8, low corridor whip-pan past wooden shipping barrels
- **Blocking & Action:** Jashu ducks past iron prison barrels and drops a crimson-scarved Iron Wing Knife Flanker guarding the stone cellblock bend, clearing the path straight toward the red mechanical wall lever mounted beside the cell gate.
- **Lighting & Color Grade:** Flickering sconce amber against cold granite shadow, crisp sparks off metal barrels.
- **Mood:** Fast, decisive combat clearance.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_12/s1_l12_b02_01.png`
- **Attached Scene/Prop Ref(s):** `@bg_ref`=`assets/textures/backgrounds/bg_l14_granite_cage.png`, `@prop_ref`=`assets/sprites/props/prop_cell_switch.png`, `@prop_ref_2`=`assets/sprites/props/prop_shipping_barrels.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@raider_face`=`assets/sprites/ui/knife_flanker_portrait.png`, `@raider_master`=`raw_art/photorealistic_masters/ref_knife_flanker_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** `Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.`
  - **Knife Flanker / Iron Wing Raider:** `Hooded mercenary raider, lean athletic build, sharp menacing dark eyes visible above a deep crimson-maroon cloth scarf masking nose and mouth, dark charcoal hooded tactical jacket, combat harness, dark knuckle gloves, twin silver combat knives, dark tactical trousers and boots.`
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 32mm anamorphic, fast shutter crisp combat frame, subtle natural film grain. Inside the granite prison corridor of `@bg_ref` lined with `@prop_ref_2` barrels and the red wall-mounted `@prop_ref` cell switch ahead. STRICT FACE AND WARDROBE LOCK for Jashu to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. STRICT FACE AND WARDROBE LOCK for the prison guard raider to `@raider_face` and `@raider_master`: Hooded mercenary raider, lean athletic build, sharp menacing dark eyes visible above a deep crimson-maroon cloth scarf masking nose and mouth, dark charcoal hooded tactical jacket, combat harness, dark knuckle gloves, twin silver combat knives, dark tactical trousers and boots. Jashu slams the raider's arm aside beside the barrels, advancing toward the cell switch.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L12-B02-02` — `[BEAT_CORE]` Jashu Throws the Red Cell Gate Lever
- **Parent Beat:** `L12-B02` (`assets/comics/season_1/level_12/opening_02.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 10` (`8/17`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Action Shot
- **Camera / Lens:** ARRI Alexa 65, 35mm anamorphic, 16:9, f/2.5, eye-level frame matching panel angle
- **Blocking & Action:** Exact live-action adaptation of `opening_02.webp`: Jashu stands foreground-left gripping the chipped red iron wall-mounted gear lever with his black fingerless-gloved left hand, pulling it decisively downward; behind him through the barred iron gate, the three jailed quarry workers grip the bars watching hopefully.
- **Lighting & Color Grade:** Warm dusty shaft of window light cutting through upper-left prison bars across Jashu's face and the weathered red painted steel gear wheel (`#B03E32`).
- **Mood:** Liberation, mechanical climax.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_12/s1_l12_b02_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_12/opening_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l14_granite_cage.png`, `@prop_ref`=`assets/sprites/props/prop_cell_switch.png`, `@prop_ref_2`=`assets/sprites/props/prop_iron_gate.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@worker_master`=`raw_art/photorealistic_masters/ref_hold_worker_master.png`, `@worker_sheet`=`assets/sprites/npcs/hold_worker_sheet.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** `Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.`
  - **Hold Worker / Quarry Workers:** `Lean tired Egyptian laborer, mid-30s, dark charcoal knit beanie cap, short stubble, exhausted dark eyes; brown plaid flannel shirt under worn olive-grey work vest, dusty dark cargo trousers, worn brown boots, heavy yellow industrial lantern flashlight (L01 hold).`
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 35mm anamorphic, subtle natural film grain. Match the exact composition of `@panel_ref` inside `@bg_ref`, showing the chipped red painted iron `@prop_ref` gear lever bolted to the rough granite wall right and the barred `@prop_ref_2` prison gate behind. STRICT FACE AND WARDROBE LOCK for Jashu (pulling the lever down with resolute focus) to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. STRICT FACE AND WARDROBE LOCK for the three quarry workers watching through the bars (unarmed, no lanterns) to `@worker_master` and `@worker_sheet`: Lean tired Egyptian laborer, mid-30s, dark charcoal knit beanie cap, short stubble, exhausted dark eyes; brown plaid flannel shirt under worn olive-grey work vest, dusty dark cargo trousers, worn brown boots, heavy yellow industrial lantern flashlight (L01 hold) — depicted as three exhausted Egyptian laborers peering eagerly through the cell bars without flashlights.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L12-B02-03` — `[TENSION_INSERT]` Iron Gate Bolts Retract as Three Workers Step Out
- **Parent Beat:** `L12-B02` (`assets/comics/season_1/level_12/opening_02.webp`) | **Role:** `TENSION_INSERT`
- **Batch:** `Batch 10` (`9/17`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Low-Angle Action
- **Camera / Lens:** ARRI Alexa 65, 40mm anamorphic, 16:9, f/2.4, low angle by swinging iron cell door
- **Blocking & Action:** Heavy rusted iron lock bolts slam open as the cell gate swings inward, spilling dust and flakes of rust onto the stone threshold; the three freed quarry workers step cautiously out into the light, gripping wooden pry-bars and quarry tools ready to aid Jashu.
- **Lighting & Color Grade:** Warm corridor light spilling across weathered work boots and swinging iron gate bars.
- **Mood:** Turning tide, freedom sparked.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_12/s1_l12_b02_03.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_12/opening_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l14_granite_cage.png`, `@prop_ref`=`assets/sprites/props/prop_iron_gate_side.png`, `@prop_ref_2`=`assets/sprites/props/prop_padlock.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@worker_master`=`raw_art/photorealistic_masters/ref_hold_worker_master.png`, `@worker_sheet`=`assets/sprites/npcs/hold_worker_sheet.png`
- **Immutable Character Consistency Block(s):**
  - **Hold Worker / Quarry Workers:** `Lean tired Egyptian laborer, mid-30s, dark charcoal knit beanie cap, short stubble, exhausted dark eyes; brown plaid flannel shirt under worn olive-grey work vest, dusty dark cargo trousers, worn brown boots, heavy yellow industrial lantern flashlight (L01 hold).`
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 40mm anamorphic, subtle natural film grain. Continuing `@panel_ref` inside `@bg_ref`, the heavy iron `@prop_ref` cell door swings open with unlatched `@prop_ref_2` padlock hanging loose, releasing dust from the stone threshold. STRICT FACE AND WARDROBE LOCK for the three freed quarry workers stepping into the corridor (no lanterns) to `@worker_master` and `@worker_sheet`: Lean tired Egyptian laborer, mid-30s, dark charcoal knit beanie cap, short stubble, exhausted dark eyes; brown plaid flannel shirt under worn olive-grey work vest, dusty dark cargo trousers, worn brown boots, heavy yellow industrial lantern flashlight (L01 hold) — rendered here as three freed tired Egyptian quarry laborers stepping out of the cell together into bright corridor daylight without flashlights.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L12-B03-01` — `[GAMEPLAY_BRIDGE]` Courtyard Confrontation With Captain Rashid
- **Parent Beat:** `L12-B03` (`assets/comics/season_1/level_12/ending_01.webp`) | **Role:** `GAMEPLAY_BRIDGE`
- **Batch:** `Batch 10` (`10/17`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Wide Standoff Two-Shot
- **Camera / Lens:** ARRI Alexa 65, 28mm anamorphic, 16:9, f/2.8, classic western-style wide courtyard confrontation
- **Blocking & Action:** Inside the sun-drenched walled Granite Prison courtyard framed by arched stone bays, stone pillars, and iron catwalks above, Captain Rashid stands center-left drawing his curved bronze-guarded sabre across his chest as Jashu steps forward right, boots planted and revolver cleared from his holster (`s1r_l12.json` `l12_engage`).
- **Lighting & Color Grade:** Stark overhead desert sunlight casting sharp steel catwalk shadows across cracked courtyard flagstones, flickering iron brazier smoke drifting left.
- **Mood:** Cold authority clashing with relentless truth.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_12/s1_l12_b03_01.png`
- **Attached Scene/Prop Ref(s):** `@bg_ref`=`assets/textures/backgrounds/bg_l14_granite_cage.png`, `@prop_ref`=`assets/sprites/props/prop_stone_pillar.png`, `@prop_ref_2`=`assets/sprites/props/prop_brazier.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@rashid_master`=`raw_art/photorealistic_masters/ref_rashid_master.png`, `@rashid_sheet`=`assets/sprites/enemies/boss_rashid_sheet.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** `Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.`
  - **Captain Rashid:** `Hardened mercenary commander, early-40s, square weathered jaw, intense narrowed eyes, short dark hair greying slightly at temples, short boxed beard; long weathered olive-khaki duster trench coat with shoulder rank stripes over dark charcoal tactical chest rig, dark brown cargo trousers, combat boots, curved bronze-guarded sabre and black semi-auto pistol (disarmed in L12 ending).`
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 28mm anamorphic, subtle natural film grain. Set inside the walled sunlit stone courtyard of `@bg_ref`, framed by carved `@prop_ref` pillars and a smoking iron `@prop_ref_2` brazier beneath steel prison walkways. STRICT FACE AND WARDROBE LOCK for Jashu (standing right, facing left in combat stance) to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. STRICT FACE AND WARDROBE LOCK for Captain Rashid (standing left, facing right with curved sabre drawn) to `@rashid_master` and `@rashid_sheet`: Hardened mercenary commander, early-40s, square weathered jaw, intense narrowed eyes, short dark hair greying slightly at temples, short boxed beard; long weathered olive-khaki duster trench coat with shoulder rank stripes over dark charcoal tactical chest rig, dark brown cargo trousers, combat boots, curved bronze-guarded sabre and black semi-auto pistol (disarmed in L12 ending). Both men face off across barred shadows in tense silence.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L12-B03-02` — `[GAMEPLAY_BRIDGE]` Non-Lethal Disarm — Sabre Knocked From Rashid's Hand
- **Parent Beat:** `L12-B03` (`assets/comics/season_1/level_12/ending_01.webp`) | **Role:** `GAMEPLAY_BRIDGE`
- **Batch:** `Batch 10` (`11/17`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Low-Angle Action Impact
- **Camera / Lens:** ARRI Alexa 65, 35mm anamorphic, 16:9, f/2.8, sharp low impact frame near flagstones
- **Blocking & Action:** Non-lethal boss climax (`D04`): Jashu parries Rashid's final lunge and sweeps his leg, knocking the curved bronze-guarded sabre clattering across the stone courtyard floor while Rashid drops painfully to one knee alive and unkilled, stunned by the counter.
- **Lighting & Color Grade:** Sharp sunlit dust exploding from boots hitting flagstones, bright glint off the spinning dropped steel sabre blade.
- **Mood:** Decisive non-lethal victory, kinetic release.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_12/s1_l12_b03_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_12/ending_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l14_granite_cage.png`, `@prop_ref`=`assets/sprites/props/prop_stone_pillar.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@rashid_master`=`raw_art/photorealistic_masters/ref_rashid_master.png`, `@rashid_surrender`=`assets/sprites/enemies/boss_rashid_surrender_strip.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** `Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.`
  - **Captain Rashid:** `Hardened mercenary commander, early-40s, square weathered jaw, intense narrowed eyes, short dark hair greying slightly at temples, short boxed beard; long weathered olive-khaki duster trench coat with shoulder rank stripes over dark charcoal tactical chest rig, dark brown cargo trousers, combat boots, curved bronze-guarded sabre and black semi-auto pistol (disarmed in L12 ending).`
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 35mm anamorphic, fast shutter speed crisp action, subtle natural film grain. Continuing into `@panel_ref` inside `@bg_ref` beside `@prop_ref` stone arches. STRICT FACE AND WARDROBE LOCK for Jashu to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. STRICT FACE AND WARDROBE LOCK for Captain Rashid (alive, non-lethally disarmed, dropping to one knee as his curved sabre skids across the stone floor) to `@rashid_master` and `@rashid_surrender`: Hardened mercenary commander, early-40s, square weathered jaw, intense narrowed eyes, short dark hair greying slightly at temples, short boxed beard; long weathered olive-khaki duster trench coat with shoulder rank stripes over dark charcoal tactical chest rig, dark brown cargo trousers, combat boots, curved bronze-guarded sabre and black semi-auto pistol (disarmed in L12 ending). Dust kicks up as the bronze-hilted sabre hits the flagstones.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L12-B03-03` — `[BEAT_CORE]` Three Freed Quarry Workers Capture Rashid Alive
- **Parent Beat:** `L12-B03` (`assets/comics/season_1/level_12/ending_01.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 10` (`12/17`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Wide Group Hero Shot
- **Camera / Lens:** ARRI Alexa 65, 28mm anamorphic, 16:9, f/3.2, exact courtyard ensemble frame
- **Blocking & Action:** Exact live-action adaptation of `ending_01.webp` (`D04` non-lethal capture): Center-left, Captain Rashid kneels disarmed on the flagstones with his curved sabre lying on the stone in front of him, both arms pinned firmly by two of the three freed quarry workers while the third freed worker stands guard nearby with an iron pry-bar; other freed prisoners crowd the courtyard arches behind as Rashid remains completely alive and subdued.
- **Lighting & Color Grade:** Bright afternoon courtyard sun pouring over the upper prison catwalks, casting barred shadow grids across the flagstones around the dropped sabre.
- **Mood:** Poetic justice, collective triumph, tension shifting to truth.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_12/s1_l12_b03_03.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_12/ending_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l14_granite_cage.png`, `@prop_ref`=`assets/sprites/props/prop_iron_gate.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@rashid_master`=`raw_art/photorealistic_masters/ref_rashid_master.png`, `@rashid_surrender`=`assets/sprites/enemies/boss_rashid_surrender_strip.png`, `@worker_master`=`raw_art/photorealistic_masters/ref_hold_worker_master.png`, `@worker_sheet`=`assets/sprites/npcs/hold_worker_sheet.png`
- **Immutable Character Consistency Block(s):**
  - **Captain Rashid:** `Hardened mercenary commander, early-40s, square weathered jaw, intense narrowed eyes, short dark hair greying slightly at temples, short boxed beard; long weathered olive-khaki duster trench coat with shoulder rank stripes over dark charcoal tactical chest rig, dark brown cargo trousers, combat boots, curved bronze-guarded sabre and black semi-auto pistol (disarmed in L12 ending).`
  - **Hold Worker / Quarry Workers:** `Lean tired Egyptian laborer, mid-30s, dark charcoal knit beanie cap, short stubble, exhausted dark eyes; brown plaid flannel shirt under worn olive-grey work vest, dusty dark cargo trousers, worn brown boots, heavy yellow industrial lantern flashlight (L01 hold).`
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 28mm anamorphic, subtle natural film grain. Match the exact courtyard composition of `@panel_ref` inside `@bg_ref` in front of arched `@prop_ref` cell doors and overhead steel walkways. STRICT FACE AND WARDROBE LOCK for Captain Rashid (kneeling center alive, disarmed, curved bronze-guarded sabre lying on the stone floor before him, empty holster or disarmed posture, open hands pleading/speaking) to `@rashid_master` and `@rashid_surrender`: Hardened mercenary commander, early-40s, square weathered jaw, intense narrowed eyes, short dark hair greying slightly at temples, short boxed beard; long weathered olive-khaki duster trench coat with shoulder rank stripes over dark charcoal tactical chest rig, dark brown cargo trousers, combat boots, curved bronze-guarded sabre and black semi-auto pistol (disarmed in L12 ending). STRICT FACE AND WARDROBE LOCK for the three freed quarry workers (two gripping Rashid firmly by the shoulders/arms, the third standing nearby holding an iron bar, no lanterns) to `@worker_master` and `@worker_sheet`: Lean tired Egyptian laborer, mid-30s, dark charcoal knit beanie cap, short stubble, exhausted dark eyes; brown plaid flannel shirt under worn olive-grey work vest, dusty dark cargo trousers, worn brown boots, heavy yellow industrial lantern flashlight (L01 hold) — depicted as three freed Egyptian laborers without flashlights restraining Rashid alive in the sunlit prison courtyard.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L12-B03-04` — `[REACTION_REVERSE]` Disarmed Rashid Confirms Dr. Tariq Funded Gunship and Kill Orders
- **Parent Beat:** `L12-B03` (`assets/comics/season_1/level_12/ending_01.webp`) | **Role:** `REACTION_REVERSE`
- **Batch:** `Batch 10` (`13/17`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Over-the-Shoulder Medium Close-Up
- **Camera / Lens:** ARRI Alexa 65, 50mm anamorphic, 16:9, f/2.0, over Jashu's shoulder down onto kneeling Captain Rashid
- **Blocking & Action:** Jashu's leather-jacketed shoulder frames right foreground looking down; kneeling center-left, disarmed Captain Rashid looks straight up at Jashu with desperate, defiant honesty, confirming the truth (`D09`): *"Tariq paid for the gunship and signed the order. Not me."*
- **Lighting & Color Grade:** Sharp daylight key across Rashid's weathered jaw and greying temples, deep shadow inside prison arches behind.
- **Mood:** Explosive confession, shattered trust.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_12/s1_l12_b03_04.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_12/ending_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l14_granite_cage.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@rashid_master`=`raw_art/photorealistic_masters/ref_rashid_master.png`, `@rashid_surrender`=`assets/sprites/enemies/boss_rashid_surrender_strip.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** `Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.`
  - **Captain Rashid:** `Hardened mercenary commander, early-40s, square weathered jaw, intense narrowed eyes, short dark hair greying slightly at temples, short boxed beard; long weathered olive-khaki duster trench coat with shoulder rank stripes over dark charcoal tactical chest rig, dark brown cargo trousers, combat boots, curved bronze-guarded sabre and black semi-auto pistol (disarmed in L12 ending).`
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 50mm anamorphic, f/2.0 shallow depth of field, subtle natural film grain. Over-the-shoulder confession shot continuing `@panel_ref` inside `@bg_ref`. STRICT FACE AND WARDROBE LOCK for Jashu (foreground right shoulder and side profile out of focus) to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. STRICT FACE AND WARDROBE LOCK for Captain Rashid (kneeling center-left in sharp focus, alive, disarmed, hands open, shouting the truth upward) to `@rashid_master` and `@rashid_surrender`: Hardened mercenary commander, early-40s, square weathered jaw, intense narrowed eyes, short dark hair greying slightly at temples, short boxed beard; long weathered olive-khaki duster trench coat with shoulder rank stripes over dark charcoal tactical chest rig, dark brown cargo trousers, combat boots, curved bronze-guarded sabre and black semi-auto pistol (disarmed in L12 ending).
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L12-B03-05` — `[REACTION_REVERSE]` Jashu's Tight Reaction as Tariq's Betrayal Lands
- **Parent Beat:** `L12-B03` (`assets/comics/season_1/level_12/ending_01.webp`) | **Role:** `REACTION_REVERSE`
- **Batch:** `Batch 10` (`14/17`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Close-Up Reaction
- **Camera / Lens:** ARRI Alexa 65, 85mm anamorphic, 16:9, f/2.0, tight portrait close-up on Jashu
- **Blocking & Action:** Reverse onto Jashu's face: his dark brown eyes widen fractionally before hardening into cold betrayal as Rashid's words connect Alexandria Harbor, the Cairo seal, the Gunship Rig, and the altered Nile barge echo straight back to Dr. Tariq.
- **Lighting & Color Grade:** Clean afternoon key light cutting diagonally across Jashu's face and silver ear stud, prison stonework blurred behind.
- **Mood:** Devastating betrayal, icy clarity.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_12/s1_l12_b03_05.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_12/ending_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l14_granite_cage.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** `Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.`
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 85mm anamorphic, f/2.0 shallow depth of field, subtle natural film grain. Tight close-up reaction shot following `@panel_ref` inside `@bg_ref`. STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Jashu absorbs the devastating revelation in silence, jaw clenched and dark eyes cold with realization against soft-focused granite prison bars behind him.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L12-B04-01` — `[TRAVEL_TRANSITION]` Open Prison Cell Tiers Flooded With Afternoon Light
- **Parent Beat:** `L12-B04` (`assets/comics/season_1/level_12/ending_02.webp`) | **Role:** `TRAVEL_TRANSITION`
- **Batch:** `Batch 10` (`15/17`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Wide Architectural Shot
- **Camera / Lens:** ARRI Alexa 65, 24mm anamorphic, 16:9, f/3.5, high-to-eye level tilt down into open central cell block
- **Blocking & Action:** Every iron cell door stands swung wide open along the sun-drenched multi-tier Granite Prison yard; freed quarry workers gather in relieved clusters across the flagstones while overhead iron grates cast geometric shadows down into the empty quiet block.
- **Lighting & Color Grade:** Warm late-afternoon sunbeams pouring down through open roof grilles, crisp contrast between sunlit flagstones and cool shaded archways.
- **Mood:** Calm after storm, bitter victory.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_12/s1_l12_b04_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_12/ending_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l14_granite_cage.png`, `@prop_ref`=`assets/sprites/props/prop_iron_gate_side.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@worker_master`=`raw_art/photorealistic_masters/ref_hold_worker_master.png`, `@worker_sheet`=`assets/sprites/npcs/hold_worker_sheet.png`
- **Immutable Character Consistency Block(s):**
  - **Hold Worker / Quarry Workers:** `Lean tired Egyptian laborer, mid-30s, dark charcoal knit beanie cap, short stubble, exhausted dark eyes; brown plaid flannel shirt under worn olive-grey work vest, dusty dark cargo trousers, worn brown boots, heavy yellow industrial lantern flashlight (L01 hold).`
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 24mm anamorphic, subtle natural film grain. Wide architectural view matching the central prison yard of `@panel_ref` and `@bg_ref`, with open `@prop_ref` iron cell doors standing ajar beneath multi-tier steel walkways and sunlit overhead skylights. STRICT FACE AND WARDROBE LOCK for the small groups of freed quarry workers standing together in the yard (background scale, no lanterns) to `@worker_master` and `@worker_sheet`: Lean tired Egyptian laborer, mid-30s, dark charcoal knit beanie cap, short stubble, exhausted dark eyes; brown plaid flannel shirt under worn olive-grey work vest, dusty dark cargo trousers, worn brown boots, heavy yellow industrial lantern flashlight (L01 hold) — depicted as freed Egyptian quarry workers talking quietly across the sunlit flagstones without flashlights.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L12-B04-02` — `[BEAT_CORE]` Jashu Turns Back in Stone Archway Leaving Freed Yard Behind
- **Parent Beat:** `L12-B04` (`assets/comics/season_1/level_12/ending_02.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 10` (`16/17`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Three-Quarter Rear Shot
- **Camera / Lens:** ARRI Alexa 65, 35mm anamorphic, 16:9, f/2.8, framed inside rough granite exit arch
- **Blocking & Action:** Exact live-action adaptation of `ending_02.webp`: Jashu stands foreground-left inside the heavy stone exit archway, resting his black fingerless-gloved left hand on the rough granite block jamb while glancing back over his right shoulder toward the freed quarry workers clustered across the sunlit barred yard below.
- **Lighting & Color Grade:** Shadowed stone archway foreground framing bright afternoon sunlight across the central courtyard (`#EDE0CE`), crisp detail on Jashu's backpack, coiled rope, leather jacket, and revolver holster.
- **Mood:** Heavy departure, haunting unanswered betrayal.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_12/s1_l12_b04_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_12/ending_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l14_granite_cage.png`, `@prop_ref`=`assets/sprites/props/prop_iron_gate_side.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@worker_master`=`raw_art/photorealistic_masters/ref_hold_worker_master.png`, `@worker_sheet`=`assets/sprites/npcs/hold_worker_sheet.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** `Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.`
  - **Hold Worker / Quarry Workers:** `Lean tired Egyptian laborer, mid-30s, dark charcoal knit beanie cap, short stubble, exhausted dark eyes; brown plaid flannel shirt under worn olive-grey work vest, dusty dark cargo trousers, worn brown boots, heavy yellow industrial lantern flashlight (L01 hold).`
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 35mm anamorphic, subtle natural film grain. Exact live-action adaptation of `@panel_ref` inside `@bg_ref`, framed by the rough granite archway and open `@prop_ref` cell doors across the multi-tier sunlit yard behind. STRICT FACE AND WARDROBE LOCK for Jashu (standing foreground left inside the arch, gloved left hand braced on the stone block wall, looking back over his right shoulder) to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. STRICT FACE AND WARDROBE LOCK for the freed quarry workers in the sunlit courtyard behind (no lanterns) to `@worker_master` and `@worker_sheet`: Lean tired Egyptian laborer, mid-30s, dark charcoal knit beanie cap, short stubble, exhausted dark eyes; brown plaid flannel shirt under worn olive-grey work vest, dusty dark cargo trousers, worn brown boots, heavy yellow industrial lantern flashlight (L01 hold) — depicted as distant freed Egyptian laborers gathered safely in the open prison yard without flashlights.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L12-B04-03` — `[REACTION_REVERSE]` Close-Up on Jashu's Betrayed Resolve Before Sinai
- **Parent Beat:** `L12-B04` (`assets/comics/season_1/level_12/ending_02.webp`) | **Role:** `REACTION_REVERSE`
- **Batch:** `Batch 10` (`17/17`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Close-Up Reaction
- **Camera / Lens:** ARRI Alexa 65, 85mm anamorphic, 16:9, f/2.0, tight lingering portrait inside shadow of prison gate
- **Blocking & Action:** Jashu turns slowly forward out of the prison arch into open desert light, eyes haunted by the Act III ending question: *"How long has Tariq been lying to Jashu?"*
- **Lighting & Color Grade:** Half-lit profile emerging from cool archway shadow (`#36404A`) into warm golden Sinai-bound desert light (`#FFE0B2`).
- **Mood:** Cold determination, transition toward Act IV.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_12/s1_l12_b04_03.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_12/ending_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l14_granite_cage.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** `Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.`
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 85mm anamorphic, f/2.0 shallow depth of field, subtle natural film grain. Closing Act III portrait following `@panel_ref` at the exit threshold of `@bg_ref`. STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Warm desert sunlight cuts across half of Jashu's face as he steps out of the prison shadow, resolute and guarded before heading toward Sinai.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.
