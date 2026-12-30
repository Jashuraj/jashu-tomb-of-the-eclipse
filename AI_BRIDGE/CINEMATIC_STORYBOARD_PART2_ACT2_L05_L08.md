# Cinematic Storyboard Prompt Pack — Part 2: Act II (Levels 05–08)

**Season:** *Jashu: Tomb of the Eclipse — Season 1: The Second Crown*  
**Scope:** Act II (`L05`–`L08`, 18 canonical beats expanded into **59** photorealistic live-action 16:9 film frames)  
**Target Engine:** Nano Banana 3 in Google Flow (`16:9` widescreen, `1` primary slot per shot, `<= 24` images per batch)  
**Batches Owned:** `Batch 05` (`22` shots), `Batch 06` (`21` shots), `Batch 07` (`16` shots)  
**Master Reference:** [`CINEMATIC_STORYBOARD_16X9_MASTER_PACK.md`](./CINEMATIC_STORYBOARD_16X9_MASTER_PACK.md) | **Canon Lock:** [`LOCKED_CANON.md`](./LOCKED_CANON.md)

---

## Act II Canon & Spoiler Lock Summary (`L05`–`L08`)

- **Crate 09 & Knocking Motif:** Crate 09 is absent across `L05`–`L08` (`0` knocks). Never depict or mention Crate 09 opening or knocking.
- **Mummy Escalation Lock:**
  - `L05` (*The Bent Passage*): **ZERO** mummies, ghosts, or wrapped bodies. Weight Shift mechanic on angled walls; hidden seal opened. End Q: *"What is hidden behind the stone wall?"*
  - `L06` (*The Sand Warden*): Sunlit sandstone hypostyle boss arena (`bg_l06_sand_warden_arena.png`) + colossal jackal-headed Sand Warden. After victory, **deep claw marks inside sealed rock ONLY** (`prop_claw_marks_wall_decal.png`). **ZERO** physical mummies or wrapped bodies. End Q: *"What is hiding deeper inside the tomb?"*
  - `L07` (*The Red Dust Workbench*): Red Pyramid desert camp (`bg_l8_red_dust_workbench.png`), claw-mark rubbings, Cold-Weld introduction, and Old Khaled refusing bare Dahshur iron (fear remains unexplained). **ZERO** mummies. End Q: *"Why is Khaled so afraid of the old iron?"*
  - `L08` (*Forty-Three Degrees*): 43-degree Red Pyramid (`bg_l08_red_pyramid_exterior.png`, `bg_l9_red_pyramid.png`), **Shard 2** luminous faceted cyan-turquoise crystal + gold-bronze (`prop_shard_2.png`), backwards Spell 30B, and **static carved/painted wrapped-figure wall mural ONLY** (`prop_wrapped_figure_mural.png`). **ZERO** physical mummies. End Q: *"Why was this warning carved backwards?"*
- **L08 Speaker Crosswalk Note:** `data/season_1_reboot/comics/s1_l08_ending.json` assigns scene 1 (*"Spell 30B is carved backwards on the back of Shard 2."*) to `JASHU`, while `data/season_1_reboot/levels/s1r_l08.json` gameplay `story_beats` assigns Nour's observation (*"Look at Spell 30B on the back of Shard 2 — it's carved backwards!"*) to `NOUR`. Both characters collaborate closely on-frame in `L08-B03` to preserve exact comic and gameplay continuity.

---

## Batch 05 — `L05-B01`..`L05-B05` + `L06-B01`..`L06-B02` (22 Shots)

### Level 05: *The Bent Passage* (`L05-B01`..`L05-B05`, 15 Shots)

#### `S1-L05-B01-01` — `[ESTABLISHING]` Dahshur Desert Approach to the Bent Pyramid
- **Parent Beat:** `L05-B01` (`assets/comics/season_1/level_05/opening_01.webp`) | **Role:** `ESTABLISHING`
- **Batch:** `Batch 05` (`1/22`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Wide Establishing
- **Camera / Lens:** ARRI Alexa 65, 24mm anamorphic, 16:9, f/4.0, sweeping low-to-high crane tilt over desert dunes toward the Bent Pyramid
- **Blocking & Action:** Vast wind-swept sand flats of Dahshur stretching toward the massive limestone Bent Pyramid rising in center-right background with its unmistakable sudden angle change mid-slope; stone-lined causeway leads forward to a dark timber-shored entrance in the lower face.
- **Lighting & Color Grade:** Harsh crisp late-morning Egyptian sunlight (`#DEC3A0`) carving sharp shadows across eroded limestone blocks, pale ochre sand (`#D6B98C`), and dusty desert sky (`#C8C2B4`).
- **Mood:** Monumental, ancient, isolated, expedition-scale awe.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_05/s1_l05_b01_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_05/opening_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l5_bent_pyramid.png`, `@prop_ref`=`assets/sprites/props/prop_tomb_arch_exit.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** None — environmental establishing frame
- **Immutable Character Consistency Block(s):**
  - None — environmental establishing frame (no human faces visible)
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 24mm anamorphic, subtle natural film grain. Match architectural geometry of the Bent Pyramid with its abrupt mid-height slope change from `@panel_ref` and `@bg_ref`, framing the timber-braced limestone entrance `@prop_ref` at the end of an ancient weathered stone causeway across open Dahshur dunes. Fine sand blowing low across sun-bleached limestone blocks, harsh Egyptian desert sunlight, crisp shadows, natural atmospheric dust haze, authentic archaeological expedition photography.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L05-B01-02` — `[BEAT_CORE]` Kareem's Abandoned Map at the Causeway
- **Parent Beat:** `L05-B01` (`assets/comics/season_1/level_05/opening_01.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 05` (`2/22`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Two-Shot
- **Camera / Lens:** ARRI Alexa 65, 35mm anamorphic, 16:9, f/2.8, eye-level lateral tracking shot moving alongside characters
- **Blocking & Action:** Jashu walks left-of-center along the stone-curbed desert causeway holding an open brass field compass in his hands, glancing ahead toward the Bent Pyramid's timber-shored entrance (`x` background right); Nour walks beside him to his right holding Kareem's unfolded weathered paper map with both hands, cross-checking the pyramid's angled face.
- **Lighting & Color Grade:** Warm golden desert sun key (`#DEC3A0`) rim-lighting Jashu's leather jacket and Nour's teal denim sleeves, subtle sand bounce fill from ground (`#C9A87E`).
- **Mood:** Focused, investigative, cautious momentum.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_05/s1_l05_b01_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_05/opening_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l5_bent_pyramid.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
  - **Nour:** Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 35mm anamorphic, subtle natural film grain. Adapt composition and blocking of `@panel_ref` with `@bg_ref` behind them. STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. STRICT FACE AND WARDROBE LOCK to `@nour_face` and `@nour_master`: Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots. Jashu holds an open brass compass looking toward the timber-shored Bent Pyramid doorway behind them while Nour walks beside him examining Kareem's unfolded parchment map in crisp Dahshur sunlight.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L05-B01-03` — `[TENSION_INSERT]` Entering the Timber-Shored Bent Threshold
- **Parent Beat:** `L05-B01` (`assets/comics/season_1/level_05/opening_01.webp`) | **Role:** `TENSION_INSERT`
- **Batch:** `Batch 05` (`3/22`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Over-the-Shoulder
- **Camera / Lens:** ARRI Alexa 65, 50mm anamorphic, 16:9, f/2.0, slow push-in from behind Nour and Jashu into the dark pyramid mouth
- **Blocking & Action:** Over Nour's left shoulder in soft foreground focus, Jashu pauses at the timber-shored stone doorway of the Bent Pyramid, lighting a pitch-soaked wooden torch whose orange flame illuminates dust motes swirling inside the narrow inclined limestone throat.
- **Lighting & Color Grade:** High-contrast transition from bright desert daylight outside (`#DEC3A0`) to deep umber tomb shadow (`#1E140E`) kissed by flickering orange torchlight (`#FFB878`).
- **Mood:** Foreboding, threshold crossing, claustrophobic anticipation.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_05/s1_l05_b01_03.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_05/opening_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l5_bent_pyramid.png`, `@prop_ref`=`assets/sprites/props/prop_tomb_arch_exit.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
  - **Nour:** Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 50mm anamorphic, subtle natural film grain. Match the timber-braced Bent Pyramid entrance from `@panel_ref`, `@bg_ref`, and `@prop_ref`. STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. STRICT FACE AND WARDROBE LOCK to `@nour_face` and `@nour_master`: Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots. Over Nour's left shoulder in shallow foreground focus, Jashu stands inside the shadowed limestone threshold holding a freshly lit flaming torch, warm firelight illuminating suspended desert dust inside the descending passage.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L05-B02-01` — `[TRAVEL_TRANSITION]` Descending the Angled Bent Passage
- **Parent Beat:** `L05-B02` (`assets/comics/season_1/level_05/opening_02.webp`) | **Role:** `TRAVEL_TRANSITION`
- **Batch:** `Batch 05` (`4/22`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Wide Dutch-Angle Tracking
- **Camera / Lens:** ARRI Alexa 65, 28mm anamorphic, 16:9, f/2.8, subtle 12-degree Dutch cant matching the sloping masonry
- **Blocking & Action:** Jashu navigates single-file down the narrow inclined limestone passage braced by heavy weathered timber cross-beams; sand trickles from a dry mortar joint as his boot slips slightly on the tilted floor ledge.
- **Lighting & Color Grade:** Deep tomb shadow (`#17110C`) pierced by warm flickering torch flame (`#FFB878`) and a distant narrow shaft of pale desert daylight (`#E6C28F`) through a ceiling vent far behind.
- **Mood:** Unstable, tight, tactile stone peril.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_05/s1_l05_b02_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_05/opening_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l7_the_angle_breaks.png`, `@prop_ref`=`assets/sprites/props/prop_stone_pillar.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 28mm anamorphic, subtle natural film grain. Match the steep angled limestone masonry and overhead timber shoring from `@panel_ref` and `@bg_ref`, incorporating carved weathered stone architecture like `@prop_ref`. STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Slight Dutch camera tilt emphasizes the unnatural slope as Jashu braces against the rough stone corridor carrying a burning wooden torch while fine sand spills from cracked wall seams.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L05-B02-02` — `[BEAT_CORE]` *"Normal running won't hold."*
- **Parent Beat:** `L05-B02` (`assets/comics/season_1/level_05/opening_02.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 05` (`5/22`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Full Action
- **Camera / Lens:** ARRI Alexa 65, 35mm anamorphic, 16:9, f/2.8, eye-level slight low angle inside the pinched corridor
- **Blocking & Action:** Jashu stands crouched on a narrow fractured stone ledge along the steeply slanted left limestone wall, pressing his right black-gloved palm flat against a rough block where dry sand pours through the vertical crack, while raising a burning torch in his left hand and eyeing the narrowing timber-braced passage stretching deeper behind him.
- **Lighting & Color Grade:** Warm amber torchlight (`#FFB878`) raking across rough-hewn ochre limestone (`#9A8974`) and casting long angled shadows beneath the timber beams; cool dusty shaft light (`#E6C28F`) in far background.
- **Mood:** Tense, physical strain, problem-solving under gravity.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_05/s1_l05_b02_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_05/opening_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l7_the_angle_breaks.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 35mm anamorphic, subtle natural film grain. Match exact blocking, angled limestone walls, sand pouring from stone seam, and timber crossbeams of `@panel_ref` and `@bg_ref`. STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Jashu braces on a narrow limestone step, right gloved palm pressed against the tilted stone wall as dry sand trickles past his fingers, holding a burning cloth-wrapped torch in his left hand while gauging the steep slope ahead.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L05-B02-03` — `[TENSION_INSERT]` Faint Red Plumb Marks & Slipping Boot
- **Parent Beat:** `L05-B02` (`assets/comics/season_1/level_05/opening_02.webp`) | **Role:** `TENSION_INSERT`
- **Batch:** `Batch 05` (`6/22`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Close-Up Insert
- **Camera / Lens:** ARRI Alexa 65, 85mm macro-anamorphic, 16:9, f/2.0, tight low insert from boot-to-wall angle
- **Blocking & Action:** Tight angle on Jashu's laced brown leather boot losing grip on loose limestone scree beside a vertical wall block bearing faint faded ancient red-ochre survey plumb marks; loose pebbles skitter down into darkness below.
- **Lighting & Color Grade:** Flickering warm torch rim (`#FFB878`) catching red mineral pigment in the stone pores and flying dust grains against dark stone shadow (`#17110C`).
- **Mood:** Precarious, sharp sensory detail, archaeological clue.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_05/s1_l05_b02_03.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_05/opening_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l7_the_angle_breaks.png`, `@prop_ref`=`assets/sprites/props/prop_wall_relief.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu (lower limb / hand detail):** Distressed brown leather boot and dark olive cargo trouser cuff matching `@jashu_master`.
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 85mm anamorphic, shallow depth of field, subtle natural film grain. Match limestone texture and angled seam from `@panel_ref`, `@bg_ref`, and carved stone markings like `@prop_ref`. Anchor Jashu's laced brown leather field boot and olive cargo cuff to `@jashu_master`. Close-up insert as Jashu's boot sole scrapes and slips on sandy angled limestone beside faded ancient red-ochre mason plumb marks on the wall, pebbles spilling into a dark drop-off below under warm torchlight.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L05-B03-01` — `[REACTION_REVERSE]` Nour Studies the Inclined Masonry Seam
- **Parent Beat:** `L05-B03` (`assets/comics/season_1/level_05/opening_03.webp`) | **Role:** `REACTION_REVERSE`
- **Batch:** `Batch 05` (`7/22`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Close-Up
- **Camera / Lens:** ARRI Alexa 65, 50mm anamorphic, 16:9, f/2.2, reverse angle looking toward Nour on the left ledge
- **Blocking & Action:** Nour stands on the flat western ledge beside a burning iron wall sconce (`prop_wall_sconce.png`), shining her brass flashlight across the angled opposite masonry course while pointing forward toward the stepped friction grooves cut into the tilted stone.
- **Lighting & Color Grade:** Diagonal dusty sunbeam (`#E6C28F`) pouring from an upper ceiling break behind Nour, balanced by warm orange wall-sconce flame (`#FFB878`) on her teal denim jacket.
- **Mood:** Analytical, decisive, calm engineering insight.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_05/s1_l05_b03_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_05/opening_03.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l7_the_angle_breaks.png`, `@prop_ref`=`assets/sprites/props/prop_brazier.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`
- **Immutable Character Consistency Block(s):**
  - **Nour:** Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 50mm anamorphic, subtle natural film grain. Match the sunlit ceiling shaft and torch-lit limestone corridor from `@panel_ref` and `@bg_ref`, with warm firelight echoing `@prop_ref`. STRICT FACE AND WARDROBE LOCK to `@nour_face` and `@nour_master`: Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots. Medium close-up as Nour studies the inclined stone blocks across the floor crack, pointing decisively to explain how to angle his boots onto the limestone seam while dust motes drift through a sharp diagonal sunbeam.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L05-B03-02` — `[BEAT_CORE]` *"Try Weight Shift to lock your boots onto the stone."*
- **Parent Beat:** `L05-B03` (`assets/comics/season_1/level_05/opening_03.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 05` (`8/22`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Wide Two-Shot
- **Camera / Lens:** ARRI Alexa 65, 35mm anamorphic, 16:9, f/2.8, eye-level wide shot spanning the split floor chasm
- **Blocking & Action:** Nour stands left beside a blazing iron wall-bracket torch, extending her left arm and pointing across the jagged floor chasm toward Jashu; Jashu is right-of-center spanning the gap, left boot anchored on the ledge edge and right boot braced high onto the 54-degree angled limestone wall while his gloved left hand locks onto the stone ridge above.
- **Lighting & Color Grade:** Dramatic sunbeam (`#E6C28F`) bisecting the corbelled ceiling gap above the chasm, warm orange sconce flame (`#FFB878`) on left wall, natural limestone ochre (`#9A8974`) and deep fissure shadow (`#17110C`).
- **Mood:** Collaborative, athletic tension, breakthrough moment.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_05/s1_l05_b03_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_05/opening_03.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l7_the_angle_breaks.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`, `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Nour:** Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 35mm anamorphic, subtle natural film grain. Match exact wide composition, split limestone floor chasm, wall torch sconce on left, skylight sunbeam, and angled right stone wall of `@panel_ref` and `@bg_ref`. STRICT FACE AND WARDROBE LOCK to `@nour_face` and `@nour_master`: Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots. STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Nour stands left pointing across the chasm as Jashu shifts his center of gravity, locking his boots firmly onto the steeply angled right limestone wall.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L05-B03-03` — `[GAMEPLAY_BRIDGE]` Weight-Shift Wall Traverse Over Crumbling Slabs
- **Parent Beat:** `L05-B03` (`assets/comics/season_1/level_05/opening_03.webp`) | **Role:** `GAMEPLAY_BRIDGE`
- **Batch:** `Batch 05` (`9/22`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Dynamic Low-Angle Action
- **Camera / Lens:** ARRI Alexa 65, 28mm anamorphic, 16:9, f/2.8, low tracking pan moving rightward along the angled wall run
- **Blocking & Action:** Jashu sprints and vaults across the steep inclined limestone wall (`BentSteepWall`), body angled inward using Weight Shift momentum above a chasm of falling cracked stone slabs (`BentSlab_1..3`), kicking up bursts of limestone dust as he reaches a hanging counterweight chain (`BentChain`) ahead.
- **Lighting & Color Grade:** Flickering warm brazier light (`#FFB878`) below and harsh diagonal amber shafts (`#E6C28F`) across flying grit against deep chamber shadows (`#17110C`).
- **Mood:** Kinetic, exhilarating, precision traversal.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_05/s1_l05_b03_03.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_05/opening_03.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l7_the_angle_breaks.png`, `@prop_ref`=`assets/sprites/props/prop_stone_pillar.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 28mm anamorphic, subtle natural film grain. Match the angled Bent Passage limestone geometry of `@panel_ref` and `@bg_ref`, incorporating stone column structures like `@prop_ref`. STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Low-angle action shot as Jashu leans aggressively into the steep angled limestone wall using Weight Shift, boots gripping the slanted masonry while fractured floor slabs crumble away into the pit beneath him.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L05-B04-01` — `[TRAVEL_TRANSITION]` Entering the Corbelled Two-Doors Gallery
- **Parent Beat:** `L05-B04` (`assets/comics/season_1/level_05/ending_01.webp`) | **Role:** `TRAVEL_TRANSITION`
- **Batch:** `Batch 05` (`10/22`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Wide Architectural Shot
- **Camera / Lens:** ARRI Alexa 65, 24mm anamorphic, 16:9, f/3.2, slow forward Steadicam glide under stepping corbelled ceiling
- **Blocking & Action:** Jashu and Nour emerge from a narrow low stone doorway at the far end of a towering stepped corbelled limestone gallery (`bg_l6_two_doors.png`), Jashu sweeping his torch beam along carved sandstone reliefs and unlit braziers as dust shifts overhead.
- **Lighting & Color Grade:** Pale dusty shaft of desert light (`#E2B980`) descending from the high corbelled opening behind them, warm torchlight (`#FFB878`) bouncing off rough stepped stone blocks (`#68523D`).
- **Mood:** Reverent, ancient engineering wonder, creeping suspense.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_05/s1_l05_b04_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_05/ending_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l6_two_doors.png`, `@prop_ref`=`assets/sprites/props/prop_brazier.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
  - **Nour:** Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 24mm anamorphic, subtle natural film grain. Match the towering corbelled limestone chamber from `@panel_ref` and `@bg_ref` with ancient bronze floor braziers `@prop_ref`. STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. STRICT FACE AND WARDROBE LOCK to `@nour_face` and `@nour_master`: Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots. Wide architectural shot as Jashu raises his torch and Nour follows closely through the vast stepped limestone gallery.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L05-B04-02` — `[BEAT_CORE]` *"A sealed doorway lies behind the corbelled wall."*
- **Parent Beat:** `L05-B04` (`assets/comics/season_1/level_05/ending_01.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 05` (`11/22`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Two-Shot
- **Camera / Lens:** ARRI Alexa 65, 35mm anamorphic, 16:9, f/2.5, eye-level three-quarter angle facing the hidden limestone seal
- **Blocking & Action:** Jashu stands center-left raising a burning wooden torch toward a recessed hieroglyph-carved stone door revealed behind shifting corbelled blocks on the right wall (`prop_tomb_door_side.png`); fine sand cascades down the door's edges as a draft stirs the torch flame; Nour stands just behind Jashu's right shoulder peering intently at the recessed seal.
- **Lighting & Color Grade:** Warm flickering torch glow (`#FFB878`) illuminating crisp incised hieroglyphs on the recessed seal (`#E2B980`), backed by a dusty diagonal shaft of upper daylight (`#F2DFC2`) down the corridor behind them.
- **Mood:** Discovery, eerie draft, hidden threshold revealed.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_05/s1_l05_b04_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_05/ending_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l6_two_doors.png`, `@prop_ref`=`assets/sprites/props/prop_tomb_door_side.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
  - **Nour:** Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 35mm anamorphic, subtle natural film grain. Match exact staging, stepped corbelled corridor, falling sand curtains, and carved recessed stone doorway from `@panel_ref`, `@bg_ref`, and `@prop_ref`. STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. STRICT FACE AND WARDROBE LOCK to `@nour_face` and `@nour_master`: Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots. Jashu lifts a burning wooden torch toward the newly exposed hieroglyphic limestone seal as sand pours down the jambs while Nour leans behind his shoulder studying the glyphs.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L05-B04-03` — `[TENSION_INSERT]` Fresh Air Through the Cracked Seal Joint
- **Parent Beat:** `L05-B04` (`assets/comics/season_1/level_05/ending_01.webp`) | **Role:** `TENSION_INSERT`
- **Batch:** `Batch 05` (`12/22`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Extreme Close-Up Insert
- **Camera / Lens:** ARRI Alexa 65, 85mm anamorphic, 16:9, f/2.0, tight macro focus along the vertical seal crack
- **Blocking & Action:** Jashu's gloved hand holds the flaming torch close to the recessed stone seal edge; the torch flame bends visibly inward, pulled by cool draft air leaking out of the unsealing tomb seam as carved limestone dust trembles loose.
- **Lighting & Color Grade:** Intense golden firelight (`#FFB878`) grazing deeply chiselled hieroglyph edges against pitch-black shadow inside the widening crack (`#16100C`).
- **Mood:** Uncanny, breathless suspense, imminent breach.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_05/s1_l05_b04_03.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_05/ending_01.webp`, `@prop_ref`=`assets/sprites/props/prop_tomb_door_side.png`, `@prop_ref_2`=`assets/sprites/props/prop_wall_relief.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu (gloved hand detail):** Black tactical fingerless leather glove and distressed brown leather jacket cuff matching `@jashu_master`.
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 85mm anamorphic, shallow depth of field, subtle natural film grain. Match the carved recessed tomb door seal from `@panel_ref`, `@prop_ref`, and `@prop_ref_2`, keeping Jashu's black fingerless glove and rolled brown leather cuff anchored to `@jashu_master`. Macro insert of Jashu holding a burning torch close to the vertical limestone seal crack; the orange flame bends toward the fissure in an unseen underground draft while dry sand trickles out of the ancient carvings.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L05-B05-01` — `[BEAT_CORE]` The Descending Shaft Behind the Wall
- **Parent Beat:** `L05-B05` (`assets/comics/season_1/level_05/ending_02.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 05` (`13/22`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Wide
- **Camera / Lens:** ARRI Alexa 65, 35mm anamorphic, 16:9, f/2.8, eye-level slightly canted view from the upper landing
- **Blocking & Action:** Jashu stands inside the rough-cut stone threshold archway (bright ruined sunlit desert courtyard visible behind him on left), leaning forward and extending a blazing torch out into a steep, straight limestone staircase plunging down into pitch darkness on the right.
- **Lighting & Color Grade:** Stark split lighting: blinding warm desert daylight (`#FFEEDB`) flooding through the broken exterior arch behind Jashu versus consuming charcoal blackness (`#16100C`) down the descending stone shaft warmed only by orange torchlight (`#FFB878`).
- **Mood:** Ominous, tipping point into the unknown depths.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_05/s1_l05_b05_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_05/ending_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l6_two_doors.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 35mm anamorphic, subtle natural film grain. Match exact spatial layout of `@panel_ref` and limestone stonework of `@bg_ref`. STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Bright desert ruin daylight floods the rough stone portal behind Jashu on the left as he leans over steep descending stone steps on the right, holding out a burning torch whose glow cannot reach the pitch-black chamber below.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L05-B05-02` — `[REACTION_REVERSE]` Looking Back Before Descent
- **Parent Beat:** `L05-B05` (`assets/comics/season_1/level_05/ending_02.webp`) | **Role:** `REACTION_REVERSE`
- **Batch:** `Batch 05` (`14/22`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Close-Up Reaction
- **Camera / Lens:** ARRI Alexa 65, 85mm anamorphic, 16:9, f/2.0, slow push-in from the darkness below looking up at Jashu
- **Blocking & Action:** Jashu's face half-lit by dancing orange torch flame from below as he stares down the dark shaft, jaw set, eyes narrowing as faint displaced sand echoes up from the buried hall below; zero figures or creatures visible behind him.
- **Lighting & Color Grade:** Low-key warm orange underlight (`#FFB878`) on Jashu's cheek and left-ear silver stud, cool ambient shadow (`#3B424C`) along his right profile.
- **Mood:** Steeled resolve, uneasy curiosity.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_05/s1_l05_b05_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_05/ending_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l6_two_doors.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 85mm anamorphic, shallow depth of field, subtle natural film grain. Match the stone shaft atmosphere of `@panel_ref` and `@bg_ref`. STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Close-up reaction shot looking up from the dark stone stairs as warm flickering torchlight catches Jashu's eyes and furrowed brow while he listens to the silent abyss below.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L05-B05-03` — `[CLIFFHANGER_FINAL]` *"What is hidden behind the stone wall?"*
- **Parent Beat:** `L05-B05` (`assets/comics/season_1/level_05/ending_02.webp`) | **Role:** `CLIFFHANGER_FINAL`
- **Batch:** `Batch 05` (`15/22`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Wide High-Angle Silhouette
- **Camera / Lens:** ARRI Alexa 65, 24mm anamorphic, 16:9, f/2.8, stationary wide shot from halfway down the dark staircase looking back up
- **Blocking & Action:** Far up at the top of the steep stone stair corridor, Jashu becomes a small sunlit-and-torchlit silhouette stepping down into the swallowing darkness of the lower passage; only stone steps, rough-cut walls, and drifting sand fill the vast lower frame.
- **Lighting & Color Grade:** Luminous cream-gold doorway glow (`#FFEEDB`) framing Jashu at top left, falling rapidly into deep obsidian-brown shadow (`#16100C`) across the foreground steps.
- **Mood:** Haunting cliffhanger, small human figure vs. ancient mystery.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_05/s1_l05_b05_03.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_05/ending_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l6_two_doors.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu (distant silhouette):** Young South Asian explorer in distressed brown leather jacket, olive backpack, and dark cargo trousers matching `@jashu_master`.
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 24mm anamorphic, subtle natural film grain. Match the descending limestone staircase of `@panel_ref` and `@bg_ref`, grounding Jashu's distant explorer silhouette to `@jashu_master`. Wide high-contrast shot from deep inside the unlit descending shaft looking up at Jashu as a small figure holding a lone burning torch at the threshold, descending into complete stone darkness below with zero creatures or tombs revealed yet.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

---

### Level 06: *The Sand Warden* (`L06-B01`..`L06-B02`, 7 Shots)

#### `S1-L06-B01-01` — `[ESTABLISHING]` Sunlit Hypostyle Boss Arena
- **Parent Beat:** `L06-B01` (`assets/comics/season_1/level_06/opening_01.webp`) | **Role:** `ESTABLISHING`
- **Batch:** `Batch 05` (`16/22`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Wide Establishing
- **Camera / Lens:** ARRI Alexa 65, 24mm anamorphic, 16:9, f/4.0, slow majestic push-in across the sunken sandstone arena
- **Blocking & Action:** Jashu steps onto the lower sandstone pavement of a colossal sunken hypostyle hall (`bg_l06_sand_warden_arena.png`) ringed by carved hieroglyphic columns, burning bronze floor braziers (`prop_brazier.png`), and drifted dunes; shattered roof blocks above pour golden shafts of desert sunlight down onto a raised central stone dais where a towering jackal-headed limestone-and-obsidian colossus sits motionless like a statue.
- **Lighting & Color Grade:** Dramatic cathedral-like desert sunbeams (`#EED09B`) piercing swirling sand dust against warm sandstone walls (`#BBA686`) and flickering orange floor braziers (`#FFA64D`).
- **Mood:** Mythic, monumental, ominous stillness before awakening.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_06/s1_l06_b01_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_06/opening_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l06_sand_warden_arena.png`, `@prop_ref`=`assets/sprites/props/prop_stone_pillar.png`, `@prop_ref_2`=`assets/sprites/props/prop_brazier.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@sand_warden`=`raw_art/photorealistic_masters/ref_sand_warden_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
  - **Sand Warden:** Monumental ancient Egyptian jackal-headed sandstone-and-black-obsidian guardian colossus, glowing amber eyes, striped nemes headdress, cracked stone musculature with chipped gilded bronze armor plates, tattered dark kilt, massive carved hieroglyphic stone battle staff.
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 24mm anamorphic, subtle natural film grain. Match the sunlit broken-roof sandstone hypostyle hall of `@panel_ref` and `@bg_ref`, furnished with carved hieroglyphic columns `@prop_ref` and burning bronze braziers `@prop_ref_2`. STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. STRICT CREATURE LOCK to `@sand_warden`: Monumental ancient Egyptian jackal-headed sandstone-and-black-obsidian guardian colossus, glowing amber eyes, striped nemes headdress, cracked stone musculature with chipped gilded bronze armor plates, tattered dark kilt, massive carved hieroglyphic stone battle staff. Wide establishing shot as Jashu enters left foreground facing the towering Sand Warden standing motionless on the sunlit central dais.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L06-B01-02` — `[BEAT_CORE]` The Sand Warden Awakens
- **Parent Beat:** `L06-B01` (`assets/comics/season_1/level_06/opening_01.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 05` (`17/22`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Low-Angle Hero Confrontation
- **Camera / Lens:** ARRI Alexa 65, 35mm anamorphic, 16:9, f/2.8, dramatic low angle looking up past Jashu at the 14-foot colossus
- **Blocking & Action:** Jashu stands left foreground on the lower stone step, planted in a guarded stance looking up; towering on the dais to the right, the Sand Warden's glowing amber eyes ignite as it lifts its colossal carved hieroglyphic stone battle staff diagonally across its chest, spilling heavy streams of loose desert sand from cracks in its obsidian-and-sandstone armor.
- **Lighting & Color Grade:** Blazing golden sunbeams (`#EED09B`) cascading through the fractured roof behind the colossus, glowing amber eye flares (`#FFA64D`), deep shadows under carved column capitals (`#19130D`).
- **Mood:** Awe-inspiring terror, mythic boss reveal.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_06/s1_l06_b01_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_06/opening_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l06_sand_warden_arena.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@sand_warden`=`raw_art/photorealistic_masters/ref_sand_warden_master.png`, `@sand_warden_sheet`=`assets/sprites/enemies/boss_sand_warden_sheet.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
  - **Sand Warden:** Monumental ancient Egyptian jackal-headed sandstone-and-black-obsidian guardian colossus, glowing amber eyes, striped nemes headdress, cracked stone musculature with chipped gilded bronze armor plates, tattered dark kilt, massive carved hieroglyphic stone battle staff.
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 35mm anamorphic, subtle natural film grain. Match exact heroic low-angle framing, raised stone dais, sunlit broken ceiling shafts, and streaming sand off the battle staff from `@panel_ref` and `@bg_ref`. STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. STRICT CREATURE LOCK to `@sand_warden` and `@sand_warden_sheet`: Monumental ancient Egyptian jackal-headed sandstone-and-black-obsidian guardian colossus, glowing amber eyes, striped nemes headdress, cracked stone musculature with chipped gilded bronze armor plates, tattered dark kilt, massive carved hieroglyphic stone battle staff. Sand pours down from the colossus's shoulder joints and huge stone staff as its amber eyes ignite and Jashu braces on the lower steps.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L06-B01-03` — `[REACTION_REVERSE]` Jashu Draws His Revolver
- **Parent Beat:** `L06-B01` (`assets/comics/season_1/level_06/opening_01.webp`) | **Role:** `REACTION_REVERSE`
- **Batch:** `Batch 05` (`18/22`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Close-Up Reverse
- **Camera / Lens:** ARRI Alexa 65, 50mm anamorphic, 16:9, f/2.0, fast push-in on Jashu as heavy stone footsteps shake sand off the dais
- **Blocking & Action:** Jashu's eyes lock upward onto the colossus off-frame right; his right gloved hand snaps his steel revolver free from its hip leather holster while grains of sand bounce off his leather shoulder under heavy off-screen stone footfalls.
- **Lighting & Color Grade:** Warm overhead sunbeam (`#EED09B`) backlighting Jashu's dark hair and dust clouds, warm orange brazier rim (`#FFA64D`) across his jawline.
- **Mood:** Adrenaline surge, outnumbered determination.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_06/s1_l06_b01_03.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_06/opening_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l06_sand_warden_arena.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 50mm anamorphic, subtle natural film grain. Match sandstone hypostyle column background of `@panel_ref` and `@bg_ref`. STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Medium close-up as Jashu stares up toward the towering shadow ahead, drawing his steel revolver from his hip holster as sand vibrates loose off the stone floor.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L06-B02-01` — `[GAMEPLAY_BRIDGE]` Amber Spark Deflection & Staff Parry
- **Parent Beat:** `L06-B02` (`assets/comics/season_1/level_06/opening_02.webp`) | **Role:** `GAMEPLAY_BRIDGE`
- **Batch:** `Batch 05` (`19/22`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Dynamic Medium Action
- **Camera / Lens:** ARRI Alexa 65, 35mm anamorphic, 16:9, f/2.8, whip-pan low angle at impact height
- **Blocking & Action:** Sand Warden lunges forward from the left swinging its massive hieroglyphic stone staff head-on; Jashu drops low into a braced parry, steel survival knife raised across his forearm catching the stone shaft with a bright shower of real physical amber friction sparks (`l06_engage`: *"Watch its shield slam — wait for the amber spark to deflect!"*) as sandstone splinters fly.
- **Lighting & Color Grade:** Hot amber impact sparks (`#FFA64D`) flaring brightly against dark carved column shadows (`#19130D`) and sunlit dust haze (`#EED09B`).
- **Mood:** Explosive kinetic clash, razor-edge timing.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_06/s1_l06_b02_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_06/opening_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l06_sand_warden_arena.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@sand_warden`=`raw_art/photorealistic_masters/ref_sand_warden_master.png`, `@sand_warden_sheet`=`assets/sprites/enemies/boss_sand_warden_sheet.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
  - **Sand Warden:** Monumental ancient Egyptian jackal-headed sandstone-and-black-obsidian guardian colossus, glowing amber eyes, striped nemes headdress, cracked stone musculature with chipped gilded bronze armor plates, tattered dark kilt, massive carved hieroglyphic stone battle staff.
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 35mm anamorphic, subtle natural film grain. Match the sunlit sandstone arena and smashed relics of `@panel_ref` and `@bg_ref`. STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. STRICT CREATURE LOCK to `@sand_warden` and `@sand_warden_sheet`: Monumental ancient Egyptian jackal-headed sandstone-and-black-obsidian guardian colossus, glowing amber eyes, striped nemes headdress, cracked stone musculature with chipped gilded bronze armor plates, tattered dark kilt, massive carved hieroglyphic stone battle staff. Dynamic action shot as Jashu braces hard and parries the charging Sand Warden's bronze-banded staff thrust, throwing a sharp burst of glowing amber metal-on-stone sparks across dusty sunlit air.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L06-B02-02` — `[BEAT_CORE]` *"Parry the thrust, then shoot during the red sand slam!"*
- **Parent Beat:** `L06-B02` (`assets/comics/season_1/level_06/opening_02.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 05` (`20/22`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Wide Action Two-Shot
- **Camera / Lens:** ARRI Alexa 65, 35mm anamorphic, 16:9, f/2.8, eye-level lateral combat frame
- **Blocking & Action:** Mirroring `opening_02.webp`, the colossal Sand Warden stands left-of-center lunging forward with its giant carved stone staff trailing swirling red-ochre desert sand; on the right in a wide braced combat lunge beside carved hieroglyphic pillars and shattered gilded pots, Jashu aims his steel revolver straight at the exposed glowing fissure on the colossus's torso.
- **Lighting & Color Grade:** Warm brazier torchlight (`#FFA64D`) against golden sandstone columns (`#BBA686`), red-tinted sand plumes kicking up across the cracked floor pavers, crisp natural film contrast.
- **Mood:** Fierce, disciplined, high-stakes boss duel.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_06/s1_l06_b02_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_06/opening_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l06_sand_warden_arena.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@sand_warden`=`raw_art/photorealistic_masters/ref_sand_warden_master.png`, `@sand_warden_sheet`=`assets/sprites/enemies/boss_sand_warden_sheet.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
  - **Sand Warden:** Monumental ancient Egyptian jackal-headed sandstone-and-black-obsidian guardian colossus, glowing amber eyes, striped nemes headdress, cracked stone musculature with chipped gilded bronze armor plates, tattered dark kilt, massive carved hieroglyphic stone battle staff.
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 35mm anamorphic, subtle natural film grain. Match exact wide combat composition, hieroglyphic columns, shattered gilded jars, and swirling red sand trails around the staff from `@panel_ref` and `@bg_ref`. STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. STRICT CREATURE LOCK to `@sand_warden` and `@sand_warden_sheet`: Monumental ancient Egyptian jackal-headed sandstone-and-black-obsidian guardian colossus, glowing amber eyes, striped nemes headdress, cracked stone musculature with chipped gilded bronze armor plates, tattered dark kilt, massive carved hieroglyphic stone battle staff. Jashu plants a wide combat stance on the right aiming his steel revolver at the lunging Sand Warden while red sand whips off its massive stone battle staff.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L06-B02-03` — `[GAMEPLAY_BRIDGE]` Red Sand Slam Shockwave & Revolver Fire
- **Parent Beat:** `L06-B02` (`assets/comics/season_1/level_06/opening_02.webp`) | **Role:** `GAMEPLAY_BRIDGE`
- **Batch:** `Batch 05` (`21/22`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Low-Angle Action
- **Camera / Lens:** ARRI Alexa 65, 28mm anamorphic, 16:9, f/2.8, rapid push-in through flying sand shockwave
- **Blocking & Action:** The Sand Warden slams the butt of its stone staff into the fractured pavement, erupting a ring of crimson-ochre desert sand and shattered limestone chunks; leaping back onto the stone perch (`WardenPerch_R`), Jashu fires his revolver mid-recoil, muzzle flash illuminating the dust cloud as bullets crack the colossus's gilded chest plate.
- **Lighting & Color Grade:** Sharp orange revolver muzzle flash (`#FFA64D`) cutting through billowing red-ochre sand plumes (`#B09972`) under sunlit shaft highlights (`#EED09B`).
- **Mood:** Explosive climax, counter-attack impact.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_06/s1_l06_b02_03.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_06/opening_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l06_sand_warden_arena.png`, `@prop_ref`=`assets/sprites/props/prop_brazier.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@sand_warden`=`raw_art/photorealistic_masters/ref_sand_warden_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
  - **Sand Warden:** Monumental ancient Egyptian jackal-headed sandstone-and-black-obsidian guardian colossus, glowing amber eyes, striped nemes headdress, cracked stone musculature with chipped gilded bronze armor plates, tattered dark kilt, massive carved hieroglyphic stone battle staff.
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 28mm anamorphic, subtle natural film grain. Match the hypostyle sandstone combat hall from `@panel_ref` and `@bg_ref` with floor brazier `@prop_ref`. STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. STRICT CREATURE LOCK to `@sand_warden`: Monumental ancient Egyptian jackal-headed sandstone-and-black-obsidian guardian colossus, glowing amber eyes, striped nemes headdress, cracked stone musculature with chipped gilded bronze armor plates, tattered dark kilt, massive carved hieroglyphic stone battle staff. As the Sand Warden drives its stone staff down in a red sand slam shockwave, Jashu fires his steel revolver from a raised side stone ledge, muzzle flash lighting the airborne debris.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L06-B02-04` — `[TENSION_INSERT]` Collapse of the Sandstone Colossus
- **Parent Beat:** `L06-B02` (`assets/comics/season_1/level_06/opening_02.webp`) | **Role:** `TENSION_INSERT`
- **Batch:** `Batch 05` (`22/22`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Wide Aftermath Pull-Back
- **Camera / Lens:** ARRI Alexa 65, 35mm anamorphic, 16:9, f/2.8, slow dolly-back as dust settles across the arena
- **Blocking & Action:** The towering Sand Warden drops to one knee and fractures apart into dead sandstone blocks and black obsidian shards across the sunlit dais, amber eye glow extinguishing completely; Jashu stands breathing hard with lowered smoking revolver, looking past the crumbled colossus toward the newly unlocked tomb exit gate (`WardenExitGate`).
- **Lighting & Color Grade:** Soft golden sunbeams (`#EED09B`) cutting through settling stone dust (`#BBA686`), calm warm torch glow (`#FFA64D`) against shadowed doorway ahead.
- **Mood:** Breathless victory, eerie quiet returning to the chamber.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_06/s1_l06_b02_04.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_06/opening_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l06_sand_warden_arena.png`, `@prop_ref`=`assets/sprites/props/prop_tomb_arch_exit.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@sand_warden`=`raw_art/photorealistic_masters/ref_sand_warden_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
  - **Sand Warden (shattered torso/head):** Cracked sandstone-and-obsidian guardian colossus fragments matching `@sand_warden`, amber eyes extinguished.
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 35mm anamorphic, subtle natural film grain. Match the sunlit sandstone arena of `@panel_ref` and `@bg_ref` with stone exit arch `@prop_ref` beyond. STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Anchor broken obsidian-and-sandstone fragments of the defeated guardian to `@sand_warden`, eyes dark and lifeless. Jashu stands exhausted with his smoking revolver lowered as settling desert dust drifts across the ruined colossus toward an unsealed inner corridor.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

---

## Batch 06 — `L06-B03`..`L06-B04` + `L07-B01`..`L07-B05` (21 Shots)

### Level 06: *The Sand Warden* (`L06-B03`..`L06-B04`, 6 Shots)

#### `S1-L06-B03-01` — `[TRAVEL_TRANSITION]` Stepping Beyond the Warden's Gate
- **Parent Beat:** `L06-B03` (`assets/comics/season_1/level_06/ending_01.webp`) | **Role:** `TRAVEL_TRANSITION`
- **Batch:** `Batch 06` (`1/21`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Tracking
- **Camera / Lens:** ARRI Alexa 65, 35mm anamorphic, 16:9, f/2.5, slow handheld push behind Jashu and Nour
- **Blocking & Action:** Jashu and Nour step past the parted stone portal beyond the defeated Sand Warden's arena into a sealed inner sandstone clue hall (`WardenClueHall`); Jashu sweeps his brass-and-steel tactical flashlight beam across rough masonry while Nour checks the damp draft against the wall. Zero mummies, sarcophagi, or human remains anywhere.
- **Lighting & Color Grade:** Narrow cool-warm flashlight cone (`#FFF5E6`) cutting across dusty amber limestone blocks (`#BBA686`) in deep tomb shadow (`#17110C`).
- **Mood:** Hushed, cautious aftermath, creeping dread.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_06/s1_l06_b03_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_06/ending_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l6_two_doors.png`, `@prop_ref`=`assets/sprites/props/prop_tomb_door_side.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
  - **Nour:** Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 35mm anamorphic, subtle natural film grain. Match the sealed inner limestone corridor from `@panel_ref` and `@bg_ref`, passing heavy stone portal `@prop_ref`. STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. STRICT FACE AND WARDROBE LOCK to `@nour_face` and `@nour_master`: Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots. Jashu sweeps his flashlight beam into the silent sealed limestone chamber behind the boss arena with Nour close behind him; empty stone corridor, zero mummies or bodies.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L06-B03-02` — `[BEAT_CORE]` Deep Claw Marks Inside Sealed Rock
- **Parent Beat:** `L06-B03` (`assets/comics/season_1/level_06/ending_01.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 06` (`2/21`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Two-Shot
- **Camera / Lens:** ARRI Alexa 65, 50mm anamorphic, 16:9, f/2.2, eye-level tight two-shot angled over the scarred stone slab
- **Blocking & Action:** Mirroring `ending_01.webp`, Jashu leans over an angled ancient hieroglyphic limestone block (`prop_claw_marks_wall_decal.png`) holding his flashlight in his right hand to illuminate deep parallel jagged claw gouges torn violently across the carved rock face while bracing his left gloved hand on the unscarred edge; Nour stands beside him to his right, brows furrowed in disbelief as she examines the unnatural grooves. Stone scars ONLY — zero mummies or wrapped remains.
- **Lighting & Color Grade:** Concentrated warm-white flashlight beam (`#FFF5E6`) raking across fractured limestone ridges (`#BBA686`) to carve deep shadow inside the four parallel claw troughs; subtle warm ambient bounce on Jashu and Nour's faces.
- **Mood:** Unnerving discovery, chilling mystery.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_06/s1_l06_b03_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_06/ending_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l6_two_doors.png`, `@prop_ref`=`assets/sprites/props/prop_claw_marks_wall_decal.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
  - **Nour:** Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 50mm anamorphic, subtle natural film grain. Match exact framing, angled hieroglyphic stone block, and deep jagged parallel claw gouges from `@panel_ref`, `@bg_ref`, and `@prop_ref`. STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. STRICT FACE AND WARDROBE LOCK to `@nour_face` and `@nour_master`: Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots. Jashu shines his handheld flashlight closely across deep claw marks gouged into solid sealed limestone while Nour leans beside him studying the impossible fractures; claw marks on rock only, zero mummies.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L06-B03-03` — `[TENSION_INSERT]` Macro Study of the Gouged Stone & Recall Dust
- **Parent Beat:** `L06-B03` (`assets/comics/season_1/level_06/ending_01.webp`) | **Role:** `TENSION_INSERT`
- **Batch:** `Batch 06` (`3/21`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Macro Insert
- **Camera / Lens:** ARRI Alexa 65, 85mm anamorphic, 16:9, f/2.0, extreme raking macro close-up along the torn rock surface
- **Blocking & Action:** Extreme raking light from Jashu's flashlight grazes across the four deep parallel claw gouges torn right through ancient chiselled hieroglyphs (`prop_claw_marks_wall_decal.png`); fine ancient stone dust still sits undisturbed in the lower troughs (`l06_claws`), proving the marks were made from the sealed inside long ago, not by modern tools.
- **Lighting & Color Grade:** Razor-sharp raking beam (`#FFF5E6`) exposing crystalline limestone fractures and ochre dust shadow (`#69543F`) inside the deep troughs.
- **Mood:** Visceral, forensic dread.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_06/s1_l06_b03_03.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_06/ending_01.webp`, `@prop_ref`=`assets/sprites/props/prop_claw_marks_wall_decal.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu (gloved fingertips detail):** Black fingerless tactical glove near edge of stone matching `@jashu_master`.
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 85mm anamorphic, shallow depth of field, subtle natural film grain. Match the deep parallel claw gouges carved into cracked beige limestone from `@panel_ref` and `@prop_ref`, with Jashu's black fingerless glove tip anchored to `@jashu_master` hovering near the rock edge without touching the scar. Macro raking flashlight beam exposes jagged fractured stone edges and ancient settled powder inside the claw troughs, proving they tore outward from inside sealed rock; stone grooves only, zero bodies or mummies.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L06-B04-01` — `[ESTABLISHING]` The Timber-Shored Inner Relief Chamber
- **Parent Beat:** `L06-B04` (`assets/comics/season_1/level_06/ending_02.webp`) | **Role:** `ESTABLISHING`
- **Batch:** `Batch 06` (`4/21`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Wide Establishing
- **Camera / Lens:** ARRI Alexa 65, 24mm anamorphic, 16:9, f/2.8, slow low push toward the back relief wall
- **Blocking & Action:** Inside the deeper corbelled vault braced on both sides by weathered cedar timber shoring beams (`ending_02.webp`), drifted red-ochre sand lies banked against the base of a monumental carved limestone back wall depicting a standing ancient jackal guardian relief slashed repeatedly across its chest, arms, and thighs by massive diagonal claw marks (`prop_claw_marks_wall_decal.png`). Nobody is inside the room yet.
- **Lighting & Color Grade:** Dim subterranean gloom (`#17110C`) with a faint distant shaft of warm dusty torch glow (`#E8C48B`) entering from the archway behind camera.
- **Mood:** Oppressive, haunted architecture, silent warning.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_06/s1_l06_b04_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_06/ending_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l6_two_doors.png`, `@prop_ref`=`assets/sprites/props/prop_claw_marks_wall_decal.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** None — empty chamber establishing frame
- **Immutable Character Consistency Block(s):**
  - None — empty architectural chamber (zero mummies, zero characters)
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 24mm anamorphic, subtle natural film grain. Match the corbelled limestone vault, heavy weathered timber support beams along both side walls, sand-drifted stone floor, and towering carved jackal-guardian relief slashed with deep diagonal claw marks from `@panel_ref`, `@bg_ref`, and `@prop_ref`. Empty subterranean stone chamber illuminated by faint warm ambient glow from off-frame entrance; deep claw gouges across solid carved limestone only, zero mummies or living figures.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L06-B04-02` — `[BEAT_CORE]` Torchlight Over the Clawed Guardian Wall
- **Parent Beat:** `L06-B04` (`assets/comics/season_1/level_06/ending_02.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 06` (`5/21`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Wide Character-in-Environment
- **Camera / Lens:** ARRI Alexa 65, 28mm anamorphic, 16:9, f/2.8, stationary wide shot from behind Jashu's left rear three-quarter angle
- **Blocking & Action:** Mirroring `ending_02.webp`, Jashu stands small in left-center foreground inside the timber-shored corbelled stone vault, holding a blazing wooden torch aloft in his right hand; dancing firelight spills across the towering carved jackal-guardian bas-relief ahead, revealing violent sets of three-and-four parallel claw gouges raked deep across the ancient limestone wall (`prop_claw_marks_wall_decal.png`). Zero mummies anywhere.
- **Lighting & Color Grade:** Flickering warm orange torchlight (`#FFA64D`) throwing long sharp shadows behind Jashu across cracked floor flagstones and illuminating jagged stone scars on the relief wall (`#E8C48B`) against pitch-dark upper corbel corners (`#17110C`).
- **Mood:** Smallness against vast ancient terror, breathless awe.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_06/s1_l06_b04_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_06/ending_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l6_two_doors.png`, `@prop_ref`=`assets/sprites/props/prop_claw_marks_wall_decal.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 28mm anamorphic, subtle natural film grain. Match exact wide framing, timber-shored side walls, sand-edged stone pavers, and huge carved jackal relief slashed with deep diagonal claw gouges from `@panel_ref`, `@bg_ref`, and `@prop_ref`. STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Standing small on the left in three-quarter rear profile, Jashu raises a burning torch toward the scarred stone relief wall; claw marks on sealed stone only, zero physical mummies.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L06-B04-03` — `[CLIFFHANGER_FINAL]` *"What is hiding deeper inside the tomb?"*
- **Parent Beat:** `L06-B04` (`assets/comics/season_1/level_06/ending_02.webp`) | **Role:** `CLIFFHANGER_FINAL`
- **Batch:** `Batch 06` (`6/21`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Close-Up Reverse
- **Camera / Lens:** ARRI Alexa 65, 85mm anamorphic, 16:9, f/2.0, slow creeping push-in on Jashu's torchlit profile against the clawed wall
- **Blocking & Action:** Soft-focus foreground claw gouges across the carved stone relief (`prop_claw_marks_wall_decal.png`) frame Jashu in sharp midground focus as he lowers his torch slightly and gazes past the scarred wall toward an unlit sealed threshold deeper down the tomb; Nour holds up a rolled charcoal rubbing sheet behind him in dark shadow.
- **Lighting & Color Grade:** Warm flickering flame (`#FFA64D`) grazing Jashu's face and eyes while cold tomb shadow (`#17110C`) swallows the deeper recess behind them.
- **Mood:** Lingering suspense, unresolved dread.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_06/s1_l06_b04_03.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_06/ending_02.webp`, `@prop_ref`=`assets/sprites/props/prop_claw_marks_wall_decal.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
  - **Nour:** Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 85mm anamorphic, shallow depth of field, subtle natural film grain. Match the torchlit limestone relief atmosphere of `@panel_ref` with out-of-focus foreground claw gouges `@prop_ref`. STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. STRICT FACE AND WARDROBE LOCK to `@nour_face` and `@nour_master`: Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots. Close-up reverse shot framed past jagged claw marks in stone as Jashu stares grimly into the unlit depths while Nour holds a freshly pressed paper rubbing behind him; zero mummies.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

---

### Level 07: *The Red Dust Workbench* (`L07-B01`..`L07-B05`, 15 Shots)

#### `S1-L07-B01-01` — `[ESTABLISHING]` Red Pyramid Desert Camp at Midday
- **Parent Beat:** `L07-B01` (`assets/comics/season_1/level_07/opening_01.webp`) | **Role:** `ESTABLISHING`
- **Batch:** `Batch 06` (`7/21`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Wide Establishing
- **Camera / Lens:** ARRI Alexa 65, 24mm anamorphic, 16:9, f/4.0, wide crane settle overlooking the desert base camp
- **Blocking & Action:** Beneath a bright dusty Saharan sky, the smooth reddish-ochre 43-degree Red Pyramid looms in the left background beyond a weathered archaeological camp (`bg_l8_red_dust_workbench.png`) featuring canvas supply tents (`prop_desert_camp_tent.png`), parked off-road expedition van (`prop_escape_van.png`), wooden supply crates, a crackling rock-ringed campfire, and a timber-framed awning sheltering a heavy wooden field workbench (`prop_workbench.png`).
- **Lighting & Color Grade:** Warm sun-drenched desert palette (`#DEB89D`) with terracotta red dust haze (`#D6BE96`) and cool canvas awning shade (`#6E564B`).
- **Mood:** Grounded respite, weathered field camp realism.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_07/s1_l07_b01_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_07/opening_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l8_red_dust_workbench.png`, `@prop_ref`=`assets/sprites/props/prop_desert_camp_tent.png`, `@prop_ref_2`=`assets/sprites/props/prop_workbench.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** None — camp establishing shot
- **Immutable Character Consistency Block(s):**
  - None — environmental camp establishing shot
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 24mm anamorphic, subtle natural film grain. Match the Red Pyramid rising in background left above a sun-baked Dahshur desert camp from `@panel_ref` and `@bg_ref`, featuring canvas field tents `@prop_ref`, wooden crates, smoking stone-ringed campfire, and heavy timber workbench `@prop_ref_2` under a canvas shade canopy. Warm terracotta sand haze, gentle desert wind rippling canvas flaps, crisp natural daylight.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L07-B01-02` — `[BEAT_CORE]` Claw-Mark Rubbings at the Workbench
- **Parent Beat:** `L07-B01` (`assets/comics/season_1/level_07/opening_01.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 06` (`8/21`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Ensemble Shot
- **Camera / Lens:** ARRI Alexa 65, 35mm anamorphic, 16:9, f/2.8, eye-level wide-medium framing under the canvas awning
- **Blocking & Action:** Mirroring `opening_01.webp`, beneath the wooden-post canvas awning with the Red Pyramid and smoking campfire behind them on the left, Nour stands left of the wooden workbench pressing both hands flat around large charcoal claw-mark paper rubbings beside a burning brass hurricane lantern, field notebook, magnifying loupe, and vernier calipers; Jashu stands opposite her right-of-center leaning forward on both gloved hands; farther right outside the white canvas tent, Old Khaled approaches leaning on his wooden walking cane (`prop_workbench.png`, `prop_desert_camp_tent.png`).
- **Lighting & Color Grade:** Soft warm shade under the canvas awning (`#6E564B`) lit by glowing amber hurricane lantern (`#FFBF82`) and sunlit terracotta desert dunes (`#D6BE96`) behind them.
- **Mood:** Tense reunion, quiet unease entering the camp.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_07/s1_l07_b01_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_07/opening_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l8_red_dust_workbench.png`, `@prop_ref`=`assets/sprites/props/prop_workbench.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@khaled_face`=`assets/sprites/ui/khaled_portrait.png`, `@khaled_master`=`raw_art/photorealistic_masters/ref_khaled_master.png`
- **Immutable Character Consistency Block(s):**
  - **Nour:** Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
  - **Old Khaled:** Elderly Egyptian desert guide, late-60s, warm weathered bronze skin, deep forehead creases and laugh lines around kind dark brown eyes, short combed white-grey hair, full neatly trimmed white beard and mustache; worn tan-brown utility field vest over faded slate-blue collared shirt and cream undershirt, grey-taupe canvas trousers, worn brown leather boots, wooden walking cane.
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 35mm anamorphic, subtle natural film grain. Match exact camp awning blocking, Red Pyramid and campfire behind left, wooden workbench `@prop_ref` strewn with charcoal claw-mark rubbings, brass hurricane lantern, calipers, and magnifying glass from `@panel_ref` and `@bg_ref`. STRICT FACE AND WARDROBE LOCK to `@nour_face`: Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots. STRICT FACE AND WARDROBE LOCK to `@jashu_face`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. STRICT FACE AND WARDROBE LOCK to `@khaled_face` and `@khaled_master`: Elderly Egyptian desert guide, late-60s, warm weathered bronze skin, deep forehead creases and laugh lines around kind dark brown eyes, short combed white-grey hair, full neatly trimmed white beard and mustache; worn tan-brown utility field vest over faded slate-blue collared shirt and cream undershirt, grey-taupe canvas trousers, worn brown leather boots, wooden walking cane. Nour spreads the claw-mark rubbings across the table with Jashu leaning across while Old Khaled stands watching carefully by the tent on the right.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L07-B01-03` — `[REACTION_REVERSE]` Khaled's Watchful Gaze from the Tent
- **Parent Beat:** `L07-B01` (`assets/comics/season_1/level_07/opening_01.webp`) | **Role:** `REACTION_REVERSE`
- **Batch:** `Batch 06` (`9/21`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Close-Up
- **Camera / Lens:** ARRI Alexa 65, 85mm anamorphic, 16:9, f/2.0, tight over-shoulder reverse past Jashu's edge toward Old Khaled
- **Blocking & Action:** Old Khaled stands at the edge of the canvas camp tent leaning firmly on his wooden cane, his warm weathered eyes narrowing slightly as he watches Nour unroll the Bent Pyramid claw rubbings onto the workbench; his left hand rests stiffly inside his vest pocket.
- **Lighting & Color Grade:** Soft warm desert sidelight (`#DEB89D`) etching deep laugh lines and silver beard hairs against shaded tent canvas (`#6E564B`).
- **Mood:** Quiet caution, unspoken history.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_07/s1_l07_b01_03.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_07/opening_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l8_red_dust_workbench.png`, `@prop_ref`=`assets/sprites/props/prop_desert_camp_tent.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@khaled_face`=`assets/sprites/ui/khaled_portrait.png`, `@khaled_master`=`raw_art/photorealistic_masters/ref_khaled_master.png`
- **Immutable Character Consistency Block(s):**
  - **Old Khaled:** Elderly Egyptian desert guide, late-60s, warm weathered bronze skin, deep forehead creases and laugh lines around kind dark brown eyes, short combed white-grey hair, full neatly trimmed white beard and mustache; worn tan-brown utility field vest over faded slate-blue collared shirt and cream undershirt, grey-taupe canvas trousers, worn brown leather boots, wooden walking cane.
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 85mm anamorphic, shallow depth of field, subtle natural film grain. Match the Red Pyramid camp tent setting of `@panel_ref`, `@bg_ref`, and `@prop_ref`. STRICT FACE AND WARDROBE LOCK to `@khaled_face` and `@khaled_master`: Elderly Egyptian desert guide, late-60s, warm weathered bronze skin, deep forehead creases and laugh lines around kind dark brown eyes, short combed white-grey hair, full neatly trimmed white beard and mustache; worn tan-brown utility field vest over faded slate-blue collared shirt and cream undershirt, grey-taupe canvas trousers, worn brown leather boots, wooden walking cane. Medium close-up as Old Khaled pauses beside his wooden cane outside the tent, his expression growing guarded and solemn as he notices what Nour and Jashu have brought back from Dahshur.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L07-B02-01` — `[TENSION_INSERT]` Calipers Against the Charcoal Grooves
- **Parent Beat:** `L07-B02` (`assets/comics/season_1/level_07/opening_02.webp`) | **Role:** `TENSION_INSERT`
- **Batch:** `Batch 06` (`10/21`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Close-Up Overhead Insert
- **Camera / Lens:** ARRI Alexa 65, 85mm anamorphic, 16:9, f/2.0, tilted overhead macro across the workbench surface
- **Blocking & Action:** Nour's bare fingers slide steel vernier calipers beside the dark charcoal claw-mark rubbing and a grooved limestone fragment on the wooden workbench (`prop_workbench.png`); a brass storm lantern glows beside a dusting brush and pencil as the caliper jaws prove irregular organic claw spacing rather than chisel marks.
- **Lighting & Color Grade:** Rich golden lantern light (`#FFBF82`) blending with soft awning daylight (`#DEB89D`) across paper grain, wood knots, and polished steel calipers.
- **Mood:** Forensic precision, mounting anomaly.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_07/s1_l07_b02_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_07/opening_02.webp`, `@prop_ref`=`assets/sprites/props/prop_workbench.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`
- **Immutable Character Consistency Block(s):**
  - **Nour (hands/forearm detail):** Olive-skinned hands and rolled teal-blue denim sleeve cuff matching `@nour_master`.
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 85mm anamorphic, shallow depth of field, subtle natural film grain. Match the wooden field workbench, brass storm lantern, magnifying glass, calipers, dusting brush, limestone slab, and charcoal claw-mark rubbings from `@panel_ref` and `@prop_ref`, keeping Nour's hands and rolled teal denim cuffs anchored to `@nour_master`. Close-up insert as Nour measures the uneven claw-mark paper rubbing against a grooved stone sample, confirming the marks match neither iron chisels nor natural erosion.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L07-B02-02` — `[BEAT_CORE]` *"Those grooves don't match iron tools or stone wear."*
- **Parent Beat:** `L07-B02` (`assets/comics/season_1/level_07/opening_02.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 06` (`11/21`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Two-Shot
- **Camera / Lens:** ARRI Alexa 65, 50mm anamorphic, 16:9, f/2.4, eye-level slightly angled two-shot over the workbench
- **Blocking & Action:** Mirroring `opening_02.webp`, inside the canvas camp awning hung with coiled rope and wooden crates behind them, Nour stands left leaning over the workbench, holding the edge of the charcoal claw rubbing with her right hand while pointing with her left index finger onto the parallel-scored limestone fragment; Jashu leans across from the right beside the lit brass hurricane lantern and open field notebook, eyes locked on the grooves.
- **Lighting & Color Grade:** Warm amber lantern glow (`#FFBF82`) lighting Nour and Jashu's faces and hands from the center table, soft warm desert sunlight (`#DEB89D`) filtering in from the rocky camp ridge on the right.
- **Mood:** Serious, analytical tension.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_07/s1_l07_b02_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_07/opening_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l8_red_dust_workbench.png`, `@prop_ref`=`assets/sprites/props/prop_workbench.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`, `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Nour:** Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 50mm anamorphic, subtle natural film grain. Match exact blocking, canvas tent interior with coiled rope and crates, and wooden workbench `@prop_ref` tools from `@panel_ref` and `@bg_ref`. STRICT FACE AND WARDROBE LOCK to `@nour_face` and `@nour_master`: Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots. STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Nour points onto the grooved stone block beside the claw rubbing while Jashu leans over the burning brass lantern studying the anomaly.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L07-B02-03` — `[GAMEPLAY_BRIDGE]` Hands-On Cold-Weld Calibration
- **Parent Beat:** `L07-B02` (`assets/comics/season_1/level_07/opening_02.webp`) | **Role:** `GAMEPLAY_BRIDGE`
- **Batch:** `Batch 06` (`12/21`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Action Close-Up
- **Camera / Lens:** ARRI Alexa 65, 50mm anamorphic, 16:9, f/2.2, tight side-angle on Jashu's hands and tools at the bench
- **Blocking & Action:** Beside the wooden camp bench (`l07_cold_weld_bench`), Jashu binds a fractured ancient iron bracket using heavy bronze clamping wire and a compact field Cold-Weld torch/flux rig (`iron` -> `weld` -> `bind`), producing a crisp cool-blue sparkless compression seam without heating the surrounding old metal, while Nour inspects the repaired lock mechanism.
- **Lighting & Color Grade:** Practical brass bench lantern (`#FFBF82`) mixed with subtle cool metallic glint (`#C4D6E6`) off the clamped iron joint under canvas awning shade (`#6E564B`).
- **Mood:** Practical craftsmanship, focused mechanical problem-solving.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_07/s1_l07_b02_03.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_07/opening_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l8_red_dust_workbench.png`, `@prop_ref`=`assets/sprites/props/prop_workbench.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
  - **Nour:** Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 50mm anamorphic, subtle natural film grain. Match the Red Dust camp workbench environment from `@panel_ref`, `@bg_ref`, and `@prop_ref`. STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. STRICT FACE AND WARDROBE LOCK to `@nour_face` and `@nour_master`: Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots. Jashu clamps and cold-welds a cracked iron bracket with field pressure-bonding tongs and wire on the wooden workbench while Nour watches the joint lock seamlessly without flame.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L07-B03-01` — `[TENSION_INSERT]` Raw Dahshur Iron Through Torn Burlap
- **Parent Beat:** `L07-B03` (`assets/comics/season_1/level_07/opening_03.webp`) | **Role:** `TENSION_INSERT`
- **Batch:** `Batch 06` (`13/21`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Close-Up Insert
- **Camera / Lens:** ARRI Alexa 65, 85mm anamorphic, 16:9, f/2.0, tight push-in on the bundle resting on the wooden bench
- **Blocking & Action:** On the scratched timber surface of the Red Dust Workbench beside a brass storm lantern and open notebook, a heavy hemp-twine-tied burlap bundle lies slightly torn at its front corner, exposing a dense chunk of dark, pitted, rust-veined ancient Dahshur iron (`opening_03.webp`); Jashu's fingerless gloved right hand reaches smoothly downward toward the exposed metal edge.
- **Lighting & Color Grade:** Warm lantern amber (`#FFBF82`) glinting off dark metallic facets inside the torn sacking, deep warm wood grain shadows (`#201210`).
- **Mood:** Tactile peril, suspended instant before contact.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_07/s1_l07_b03_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_07/opening_03.webp`, `@prop_ref`=`assets/sprites/props/prop_workbench.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu (hand/wrist detail):** Black tactical fingerless glove and rolled brown leather cuff matching `@jashu_master`.
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 85mm anamorphic, shallow depth of field, subtle natural film grain. Match the twine-tied burlap bundle exposing raw dark ancient iron, brass storm lantern, and wooden workbench `@prop_ref` from `@panel_ref`, keeping Jashu's black fingerless glove anchored to `@jashu_master`. Close-up insert as Jashu's fingers reach within inches of the jagged dark Dahshur iron peeking through the torn burlap sack.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L07-B03-02` — `[BEAT_CORE]` *"Do not touch Dahshur iron with bare hands, Jashu."*
- **Parent Beat:** `L07-B03` (`assets/comics/season_1/level_07/opening_03.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 06` (`14/21`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Two-Shot
- **Camera / Lens:** ARRI Alexa 65, 50mm anamorphic, 16:9, f/2.4, eye-level two-shot across the camp bench
- **Blocking & Action:** Mirroring `opening_03.webp`, Old Khaled stands left leaning lightly with his right hand on his cane while lunging forward with his left hand to firmly grip Jashu's right wrist in mid-air, halting Jashu's fingertips inches above the torn burlap bundle of dark Dahshur iron on the workbench; Jashu freezes right-of-center, startled and staring across at Khaled's urgent face.
- **Lighting & Color Grade:** Warm flickering lantern glow (`#FFBF82`) on Khaled's weathered hand gripping Jashu's wrist and illuminating the dark iron bundle between them; desert daylight (`#DEB89D`) illuminating the canvas tent flap behind right.
- **Mood:** Sudden alarm, urgent protective warning.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_07/s1_l07_b03_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_07/opening_03.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l8_red_dust_workbench.png`, `@prop_ref`=`assets/sprites/props/prop_workbench.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@khaled_face`=`assets/sprites/ui/khaled_portrait.png`, `@khaled_master`=`raw_art/photorealistic_masters/ref_khaled_master.png`, `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Old Khaled:** Elderly Egyptian desert guide, late-60s, warm weathered bronze skin, deep forehead creases and laugh lines around kind dark brown eyes, short combed white-grey hair, full neatly trimmed white beard and mustache; worn tan-brown utility field vest over faded slate-blue collared shirt and cream undershirt, grey-taupe canvas trousers, worn brown leather boots, wooden walking cane.
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 50mm anamorphic, subtle natural film grain. Match exact blocking, camp shelves, brass lantern, brush, magnifying glass, and torn burlap iron bundle on wooden workbench `@prop_ref` from `@panel_ref` and `@bg_ref`. STRICT FACE AND WARDROBE LOCK to `@khaled_face` and `@khaled_master`: Elderly Egyptian desert guide, late-60s, warm weathered bronze skin, deep forehead creases and laugh lines around kind dark brown eyes, short combed white-grey hair, full neatly trimmed white beard and mustache; worn tan-brown utility field vest over faded slate-blue collared shirt and cream undershirt, grey-taupe canvas trousers, worn brown leather boots, wooden walking cane. STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Old Khaled reaches across the table to seize Jashu's right wrist mid-reach, stopping him inches above the raw Dahshur iron while Jashu stares back in shock.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L07-B03-03` — `[REACTION_REVERSE]` Jashu Pulls His Hand Back
- **Parent Beat:** `L07-B03` (`assets/comics/season_1/level_07/opening_03.webp`) | **Role:** `REACTION_REVERSE`
- **Batch:** `Batch 06` (`15/21`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Close-Up Two-Shot Reverse
- **Camera / Lens:** ARRI Alexa 65, 85mm anamorphic, 16:9, f/2.0, over-Khaled's-shoulder reverse onto Jashu's face
- **Blocking & Action:** Framed past Khaled's white hair and tan vest shoulder in soft foreground left, Jashu pulls his right hand slowly back toward his chest, eyes shifting rapidly from Khaled's shaken expression down to the wrapped dark iron on the table.
- **Lighting & Color Grade:** Warm lantern side-fill (`#FFBF82`) catching the surprise in Jashu's brown eyes against soft warm afternoon bounce (`#DEB89D`).
- **Mood:** Sudden tension, realization of an unseen taboo.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_07/s1_l07_b03_03.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_07/opening_03.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l8_red_dust_workbench.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@khaled_master`=`raw_art/photorealistic_masters/ref_khaled_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
  - **Old Khaled (foreground shoulder):** White-grey hair and tan utility field vest shoulder matching `@khaled_master`.
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 85mm anamorphic, shallow depth of field, subtle natural film grain. Match the camp tent lighting and textures of `@panel_ref` and `@bg_ref`. STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Keep foreground out-of-focus shoulder anchored to `@khaled_master`. Over Old Khaled's shoulder, Jashu draws his gloved hand back from the bench, searching Khaled's eyes in wary confusion.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L07-B04-01` — `[BEAT_CORE]` Khaled Steps Back from the Bench
- **Parent Beat:** `L07-B04` (`assets/comics/season_1/level_07/ending_01.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 06` (`16/21`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Ensemble Three-Shot
- **Camera / Lens:** ARRI Alexa 65, 35mm anamorphic, 16:9, f/2.5, eye-level wide-medium under the dusk camp awning
- **Blocking & Action:** Mirroring `ending_01.webp`, Jashu stands left resting his gloved hand lightly on the top of the tied burlap iron bundle on the workbench (hammer, calipers, and open notebook beside it); Nour stands center-left watching sharply; on the right beneath a glowing hanging hurricane lantern, Old Khaled steps abruptly backward away from the desk, left hand tightening on his cane and right hand raised defensively as sunset light glows over the Red Pyramid behind him.
- **Lighting & Color Grade:** Dusk peach-gold sunset (`#DEB89D`) illuminating the Red Pyramid outside right, countered by warm glowing brass lanterns (`#FFBF82`) hanging from the awning poles inside the deepening evening camp shadow (`#201210`).
- **Mood:** Unexplained fear, widening emotional distance.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_07/s1_l07_b04_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_07/ending_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l8_red_dust_workbench.png`, `@prop_ref`=`assets/sprites/props/prop_workbench.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@khaled_face`=`assets/sprites/ui/khaled_portrait.png`, `@khaled_master`=`raw_art/photorealistic_masters/ref_khaled_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
  - **Nour:** Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.
  - **Old Khaled:** Elderly Egyptian desert guide, late-60s, warm weathered bronze skin, deep forehead creases and laugh lines around kind dark brown eyes, short combed white-grey hair, full neatly trimmed white beard and mustache; worn tan-brown utility field vest over faded slate-blue collared shirt and cream undershirt, grey-taupe canvas trousers, worn brown leather boots, wooden walking cane.
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 35mm anamorphic, subtle natural film grain. Match exact blocking, dusk Red Pyramid silhouette right, hanging hurricane lanterns, crates, and workbench `@prop_ref` with wrapped iron bundle, hammer, and calipers from `@panel_ref` and `@bg_ref`. STRICT FACE AND WARDROBE LOCK to `@jashu_face`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. STRICT FACE AND WARDROBE LOCK to `@nour_face`: Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots. STRICT FACE AND WARDROBE LOCK to `@khaled_face` and `@khaled_master`: Elderly Egyptian desert guide, late-60s, warm weathered bronze skin, deep forehead creases and laugh lines around kind dark brown eyes, short combed white-grey hair, full neatly trimmed white beard and mustache; worn tan-brown utility field vest over faded slate-blue collared shirt and cream undershirt, grey-taupe canvas trousers, worn brown leather boots, wooden walking cane. Old Khaled recoils backward from the workbench as the wrapped Dahshur iron settles on the wood, while Jashu and Nour stare after him in silence.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L07-B04-02` — `[REACTION_REVERSE]` Nour Connects the Fear to the Stone
- **Parent Beat:** `L07-B04` (`assets/comics/season_1/level_07/ending_01.webp`) | **Role:** `REACTION_REVERSE`
- **Batch:** `Batch 06` (`17/21`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Close-Up Reverse
- **Camera / Lens:** ARRI Alexa 65, 50mm anamorphic, 16:9, f/2.0, tight reverse angle across the bench onto Nour and Jashu
- **Blocking & Action:** Framed from Khaled's perspective looking past his out-of-focus shoulder, Nour's gaze shifts from Khaled's retreating figure down to the torn burlap corner showing the dark ancient iron, her brow tightening as she silently notes the correlation; Jashu watches Khaled intently beside her.
- **Lighting & Color Grade:** Warm golden lantern light (`#FFBF82`) grazing Nour's cheekbone and dark eyes against deep dusk indigo-violet shadows (`#201210`) outside.
- **Mood:** Silent deduction, suspicious restraint.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_07/s1_l07_b04_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_07/ending_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l8_red_dust_workbench.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`, `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Nour:** Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 50mm anamorphic, shallow depth of field, subtle natural film grain. Match the dusk camp awning and warm hanging lantern lighting of `@panel_ref` and `@bg_ref`. STRICT FACE AND WARDROBE LOCK to `@nour_face` and `@nour_master`: Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots. STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Medium close-up reverse shot as Nour glances thoughtfully between Khaled and the wrapped Dahshur iron while Jashu watches Khaled back away.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L07-B04-03` — `[TENSION_INSERT]` Khaled's Trembling Grip on His Cane
- **Parent Beat:** `L07-B04` (`assets/comics/season_1/level_07/ending_01.webp`) | **Role:** `TENSION_INSERT`
- **Batch:** `Batch 06` (`18/21`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Close-Up Insert
- **Camera / Lens:** ARRI Alexa 65, 85mm anamorphic, 16:9, f/2.0, tight portrait-to-hand focus on Old Khaled
- **Blocking & Action:** Close-up on Old Khaled's weathered hand tightening whitely over the curved wooden handle of his walking cane (`ending_01.webp`), his eyes glistening faintly in the warm lantern reflection as he refuses to look back at the iron bundle on the desk.
- **Lighting & Color Grade:** Warm amber lantern light (`#FFBF82`) rimming Khaled's silver beard and weathered knuckles against cool twilight purple-blue sky (`#6E564B`).
- **Mood:** Deep personal trauma kept unspoken.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_07/s1_l07_b04_03.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_07/ending_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l8_red_dust_workbench.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@khaled_face`=`assets/sprites/ui/khaled_portrait.png`, `@khaled_master`=`raw_art/photorealistic_masters/ref_khaled_master.png`
- **Immutable Character Consistency Block(s):**
  - **Old Khaled:** Elderly Egyptian desert guide, late-60s, warm weathered bronze skin, deep forehead creases and laugh lines around kind dark brown eyes, short combed white-grey hair, full neatly trimmed white beard and mustache; worn tan-brown utility field vest over faded slate-blue collared shirt and cream undershirt, grey-taupe canvas trousers, worn brown leather boots, wooden walking cane.
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 85mm anamorphic, shallow depth of field, subtle natural film grain. Match the dusk desert camp atmosphere of `@panel_ref` and `@bg_ref`. STRICT FACE AND WARDROBE LOCK to `@khaled_face` and `@khaled_master`: Elderly Egyptian desert guide, late-60s, warm weathered bronze skin, deep forehead creases and laugh lines around kind dark brown eyes, short combed white-grey hair, full neatly trimmed white beard and mustache; worn tan-brown utility field vest over faded slate-blue collared shirt and cream undershirt, grey-taupe canvas trousers, worn brown leather boots, wooden walking cane. Tight portrait as Old Khaled grips his wooden cane tightly and averts his eyes from the workbench, haunted by a memory he will not explain.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L07-B05-01` — `[ESTABLISHING]` Twilight Over the Red Pyramid Camp
- **Parent Beat:** `L07-B05` (`assets/comics/season_1/level_07/ending_02.webp`) | **Role:** `ESTABLISHING`
- **Batch:** `Batch 06` (`19/21`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Wide Establishing
- **Camera / Lens:** ARRI Alexa 65, 24mm anamorphic, 16:9, f/4.0, static wide twilight shot across the Red Pyramid basin
- **Blocking & Action:** Deep dusk settles over the Dahshur desert (`ending_02.webp`): the massive 43-degree Red Pyramid stands silhouetted against a bruised amber-and-indigo horizon; far in the camp valley, distant silhouettes of Jashu and Nour stand talking near a bright orange campfire between canvas tents while desert wind lifts faint red dust.
- **Lighting & Color Grade:** Deep twilight indigo sky (`#201210`) grading into burnt coral dusk (`#DEB89D`) behind the pyramid, dotted by tiny warm campfire orange (`#FFBF82`).
- **Mood:** Vast desert dusk, quiet foreboding.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_07/s1_l07_b05_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_07/ending_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l8_red_dust_workbench.png`, `@prop_ref`=`assets/sprites/props/prop_desert_camp_tent.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** None — wide twilight camp landscape
- **Immutable Character Consistency Block(s):**
  - None — wide twilight landscape with distant campfire figures
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 24mm anamorphic, subtle natural film grain. Match the dusk desert palette, distant glowing campfire with two tiny silhouetted explorers between canvas tents `@prop_ref`, and monumental 43-degree Red Pyramid silhouette from `@panel_ref` and `@bg_ref`. Wide atmospheric twilight establishing frame as evening chills the Dahshur sands.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L07-B05-02` — `[BEAT_CORE]` Khaled Alone Beside the Wrapped Iron
- **Parent Beat:** `L07-B05` (`assets/comics/season_1/level_07/ending_02.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 06` (`20/21`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Full Shot
- **Camera / Lens:** ARRI Alexa 65, 35mm anamorphic, 16:9, f/2.8, eye-level slightly angled shot from behind the foreground workbench
- **Blocking & Action:** Mirroring `ending_02.webp`, in foreground left sits the weathered outdoor wooden workbench holding a hammer, rock-pinned notebook, glowing brass hurricane lantern, and the neatly re-tied burlap bundle containing the Dahshur iron; standing right-of-center beside the desk is Old Khaled, resting his left hand on his wooden cane while gazing solemnly across the dusk desert away from the distant campfire silhouettes of Jashu and Nour and the Red Pyramid looming behind left.
- **Lighting & Color Grade:** Warm golden lantern glow (`#FFBF82`) spilling across the burlap bundle and Khaled's tan utility vest against cool twilight red-purple dunes (`#6E564B`) and indigo evening sky (`#201210`).
- **Mood:** Solitary burden, lingering mystery.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_07/s1_l07_b05_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_07/ending_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l8_red_dust_workbench.png`, `@prop_ref`=`assets/sprites/props/prop_workbench.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@khaled_face`=`assets/sprites/ui/khaled_portrait.png`, `@khaled_master`=`raw_art/photorealistic_masters/ref_khaled_master.png`
- **Immutable Character Consistency Block(s):**
  - **Old Khaled:** Elderly Egyptian desert guide, late-60s, warm weathered bronze skin, deep forehead creases and laugh lines around kind dark brown eyes, short combed white-grey hair, full neatly trimmed white beard and mustache; worn tan-brown utility field vest over faded slate-blue collared shirt and cream undershirt, grey-taupe canvas trousers, worn brown leather boots, wooden walking cane.
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 35mm anamorphic, subtle natural film grain. Match exact twilight composition, foreground wooden workbench `@prop_ref` with tied burlap bundle, hammer, stone-weighted notebook, and glowing brass lantern, distant campfire silhouettes and Red Pyramid silhouette left from `@panel_ref` and `@bg_ref`. STRICT FACE AND WARDROBE LOCK to `@khaled_face` and `@khaled_master`: Elderly Egyptian desert guide, late-60s, warm weathered bronze skin, deep forehead creases and laugh lines around kind dark brown eyes, short combed white-grey hair, full neatly trimmed white beard and mustache; worn tan-brown utility field vest over faded slate-blue collared shirt and cream undershirt, grey-taupe canvas trousers, worn brown leather boots, wooden walking cane. Old Khaled stands alone beside the lantern-lit workbench in the evening chill, cane planted in the red sand, eyes lost in silent dread.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L07-B05-03` — `[CLIFFHANGER_FINAL]` *"Why is Khaled so afraid of the old iron?"*
- **Parent Beat:** `L07-B05` (`assets/comics/season_1/level_07/ending_02.webp`) | **Role:** `CLIFFHANGER_FINAL`
- **Batch:** `Batch 06` (`21/21`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Close-Up Table-to-Pyramid Frame
- **Camera / Lens:** ARRI Alexa 65, 50mm anamorphic, 16:9, f/2.0, low close-up rack focus from the twine-bound iron bundle to the Red Pyramid
- **Blocking & Action:** The wrapped burlap bundle of Dahshur iron sits tight in lower-left foreground beside the warm glowing brass storm lantern; beyond it in soft twilight focus, Old Khaled's motionless figure stands beneath the towering silhouette of the Red Pyramid waiting under the first desert stars.
- **Lighting & Color Grade:** Warm amber lantern aura (`#FFBF82`) kissing rough burlap weave in foreground, fading into deep burnt-umber and violet twilight (`#201210`) toward the silent pyramid.
- **Mood:** Unanswered riddle, slow-burn suspense.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_07/s1_l07_b05_03.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_07/ending_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l8_red_dust_workbench.png`, `@prop_ref`=`assets/sprites/props/prop_workbench.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@khaled_master`=`raw_art/photorealistic_masters/ref_khaled_master.png`
- **Immutable Character Consistency Block(s):**
  - **Old Khaled (soft background figure):** Elderly guide in tan utility vest and slate-blue shirt standing with cane matching `@khaled_master`.
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 50mm anamorphic, shallow depth of field, subtle natural film grain. Match the tied burlap bundle, brass hurricane lantern, workbench `@prop_ref`, and twilight Red Pyramid silhouette from `@panel_ref` and `@bg_ref`, with soft-focus background figure anchored to `@khaled_master`. Low close-up across the tightly wrapped Dahshur iron bundle glowing in lantern light as Old Khaled stands motionless against the looming dusk silhouette of the Red Pyramid.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

---

## Batch 07 — `L08-B01`..`L08-B04` (16 Shots)

### Level 08: *Forty-Three Degrees* (`L08-B01`..`L08-B04`, 16 Shots)

#### `S1-L08-B01-01` — `[ESTABLISHING]` The Forty-Three-Degree Red Pyramid
- **Parent Beat:** `L08-B01` (`assets/comics/season_1/level_08/opening_01.webp`) | **Role:** `ESTABLISHING`
- **Batch:** `Batch 07` (`1/16`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Wide Establishing
- **Camera / Lens:** ARRI Alexa 65, 24mm anamorphic, 16:9, f/4.0, wide low-to-eye crane rise across rust-red desert sand
- **Blocking & Action:** The monumental Red Pyramid of Dahshur fills the horizon with its unmistakable shallow 43-degree rose-red limestone slope (`bg_l08_red_pyramid_exterior.png`), a dark rectangular lintel-topped entrance cut deep into the lower masonry face at center above wind-rippled sand tracks and scattered fallen stone blocks.
- **Lighting & Color Grade:** Crisp pale desert morning sun (`#C4D6E6` cool sky fill against `#F5EBE4` warm stone highlights) catching iron-oxide terracotta limestone courses (`#B88A74`).
- **Mood:** Imposing, mathematical precision, quiet foreboding.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_08/s1_l08_b01_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_08/opening_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l08_red_pyramid_exterior.png`, `@prop_ref`=`assets/sprites/props/prop_tomb_arch_exit.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** None — monumental exterior establishing shot
- **Immutable Character Consistency Block(s):**
  - None — environmental exterior establishing frame
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 24mm anamorphic, subtle natural film grain. Match the distinctive 43-degree slope of the rose-red limestone Red Pyramid and its central rectangular stone doorway `@prop_ref` from `@panel_ref` and `@bg_ref`. Wide desert establishing shot across wind-blown ochre sand and scattered fallen blocks as morning desert wind carries fine red dust past the silent tomb mouth.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L08-B01-02` — `[TRAVEL_TRANSITION]` Following the Iron Trail Across Red Sand
- **Parent Beat:** `L08-B01` (`assets/comics/season_1/level_08/opening_01.webp`) | **Role:** `TRAVEL_TRANSITION`
- **Batch:** `Batch 07` (`2/16`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Wide Tracking Shot
- **Camera / Lens:** ARRI Alexa 65, 35mm anamorphic, 16:9, f/2.8, lateral dolly tracking Nour and Jashu across the sand dune
- **Blocking & Action:** Nour walks briskly ahead along the sandy path leading straight toward the Red Pyramid's entrance, checking survey notes and a brass compass while Jashu follows close behind adjusting the strap of his olive backpack (`opening_01.webp`), both leaning slightly into dry desert gusts as they trace the old Dahshur iron back to its source.
- **Lighting & Color Grade:** Crisp desert sun (`#F5EBE4`) casting long sharp morning shadows across terracotta sand ripples (`#B88A74`) and highlighting dust swirling around their boots.
- **Mood:** Purposeful pursuit, unspoken tension over Khaled's silence.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_08/s1_l08_b01_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_08/opening_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l08_red_pyramid_exterior.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`, `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Nour:** Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 35mm anamorphic, subtle natural film grain. Match the sunlit 43-degree Red Pyramid slope and sandy approach from `@panel_ref` and `@bg_ref`. STRICT FACE AND WARDROBE LOCK to `@nour_face` and `@nour_master`: Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots. STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Lateral tracking shot as Nour leads the way toward the Red Pyramid doorway checking her field notes while Jashu strides behind her through wind-blown desert dust.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L08-B01-03` — `[BEAT_CORE]` At the Red Pyramid Portal
- **Parent Beat:** `L08-B01` (`assets/comics/season_1/level_08/opening_01.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 07` (`3/16`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Wide Two-Shot (Over-Shoulder / Rear Three-Quarter)
- **Camera / Lens:** ARRI Alexa 65, 35mm anamorphic, 16:9, f/2.8, stationary eye-level framing from behind Jashu and Nour
- **Blocking & Action:** Mirroring `opening_01.webp`, Nour walks left of the sandy foot-track facing forward toward the dark lintel-framed Red Pyramid portal while holding her unfolded parchment map open in both hands and looking back right toward Jashu; in right foreground in three-quarter rear profile showing his olive backpack with coiled rope, leather belt knife, and revolver holster, Jashu turns his head left to meet Nour's gaze beneath the massive rust-red limestone face.
- **Lighting & Color Grade:** Clear desert sky light (`#C4D6E6`) and warm sun glaze (`#F5EBE4`) across weathered terracotta pyramid blocks (`#B88A74`), contrasting sharply with the black doorway void (`#1A0F0D`).
- **Mood:** Charged anticipation, quiet determination.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_08/s1_l08_b01_03.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_08/opening_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l08_red_pyramid_exterior.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`, `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Nour:** Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 35mm anamorphic, subtle natural film grain. Match exact blocking, sandy path, foreground stone rubble, and towering 43-degree rose-red limestone facade with dark rectangular doorway from `@panel_ref` and `@bg_ref`. STRICT FACE AND WARDROBE LOCK to `@nour_face` and `@nour_master`: Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots. STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Nour steps left along the track holding an open paper map and glancing back at Jashu in right foreground, whose rear three-quarter stance displays his olive rope-rigged backpack, knife, and revolver before the black tomb entrance.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L08-B01-04` — `[REACTION_REVERSE]` Threshold Reverse Before Descent
- **Parent Beat:** `L08-B01` (`assets/comics/season_1/level_08/opening_01.webp`) | **Role:** `REACTION_REVERSE`
- **Batch:** `Batch 07` (`4/16`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Two-Shot Reverse
- **Camera / Lens:** ARRI Alexa 65, 50mm anamorphic, 16:9, f/2.2, reverse shot from just inside the shadowed stone threshold looking out
- **Blocking & Action:** Framed from inside the cool dark limestone vestibule looking outward into glaring desert sun, Nour lowers her folded map and pulls her brass flashlight from her satchel strap while Jashu clicks on his tactical flashlight beside her, both stepping out of sunlight into the warm red-walled descending corridor.
- **Lighting & Color Grade:** Blinding sunlit sand (`#F5EBE4`) rimming their hair and shoulders against deep dark interior jambs (`#1A0F0D`).
- **Mood:** Threshold commitment, heat rising from the stone.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_08/s1_l08_b01_04.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_08/opening_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l08_red_pyramid_exterior.png`, `@prop_ref`=`assets/sprites/props/prop_tomb_arch_exit.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`, `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Nour:** Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 50mm anamorphic, subtle natural film grain. Match the stone entrance jambs `@prop_ref` and bright desert glare of `@panel_ref` and `@bg_ref`. STRICT FACE AND WARDROBE LOCK to `@nour_face` and `@nour_master`: Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots. STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Reverse shot from inside the dark pyramid entrance looking out as Nour and Jashu step across the threshold out of bright desert sun, switching on flashlights as they enter.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L08-B02-01` — `[TRAVEL_TRANSITION]` Heat and Red Stone Inside the 43-Degree Tunnel
- **Parent Beat:** `L08-B02` (`assets/comics/season_1/level_08/opening_02.webp`) | **Role:** `TRAVEL_TRANSITION`
- **Batch:** `Batch 07` (`5/16`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Tracking
- **Camera / Lens:** ARRI Alexa 65, 28mm anamorphic, 16:9, f/2.8, claustrophobic handheld forward glide down the narrow red corridor
- **Blocking & Action:** Jashu and Nour move carefully down a cramped, hot rose-red limestone corridor (`bg_l9_red_pyramid.png`) lined with faint carved wall reliefs (`L08_ReliefBackwards`) and dry sand drifts; slight sweat gleams on their brows in the stagnant subterranean heat (`l08_start`: *"That old iron came straight from this Red Pyramid room. Khaled went silent when I asked."*).
- **Lighting & Color Grade:** Warm dusty flashlight beam (`#FFB475`) cutting through suspended desert grit against warm rust-terracotta stone (`#B88A74`) and deep umber shadows (`#1A0F0D`).
- **Mood:** Suffocating heat, quiet suspicion over Khaled's evasion.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_08/s1_l08_b02_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_08/opening_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l9_red_pyramid.png`, `@prop_ref`=`assets/sprites/props/prop_wall_relief.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
  - **Nour:** Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 28mm anamorphic, subtle natural film grain. Match the tight rose-red limestone tunnel of `@panel_ref` and `@bg_ref` with faint carved stone relief `@prop_ref`. STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. STRICT FACE AND WARDROBE LOCK to `@nour_face` and `@nour_master`: Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots. Tight corridor tracking shot as Jashu leads with his flashlight beam slicing through stifling hot dust while Nour closely inspects the rust-red blocks beside him.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L08-B02-02` — `[BEAT_CORE]` *"Old Khaled said nothing when she named the room."*
- **Parent Beat:** `L08-B02` (`assets/comics/season_1/level_08/opening_02.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 07` (`6/16`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Two-Shot
- **Camera / Lens:** ARRI Alexa 65, 50mm anamorphic, 16:9, f/2.4, eye-level tight corridor two-shot
- **Blocking & Action:** Mirroring `opening_02.webp`, Jashu stands left-of-center holding his heavy brass-yellow flashlight angled down at the dusty corridor floor while glancing intently back right toward the carved wall; behind him right-of-center, Nour reaches out with her left index finger pointing directly at incised reversed hieroglyphs carved into a rust-red limestone block on the right corridor wall.
- **Lighting & Color Grade:** Warm amber flashlight spill (`#FFB475`) reflecting off the dusty stone floor onto Jashu's leather jacket and Nour's denim sleeves, warm terracotta wall bounce (`#A67D6B`) contrasting with the black void down the passage behind them (`#1A0F0D`).
- **Mood:** Tense mystery, uneasy clue uncovered.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_08/s1_l08_b02_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_08/opening_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l9_red_pyramid.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
  - **Nour:** Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 50mm anamorphic, subtle natural film grain. Match exact cramped red limestone corridor blocking, dark tunnel depth, and carved hieroglyphs on the right wall from `@panel_ref` and `@bg_ref`. STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. STRICT FACE AND WARDROBE LOCK to `@nour_face` and `@nour_master`: Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots. Jashu holds his lit flashlight downward in left foreground glancing sideways while Nour points directly at reversed ancient hieroglyphs incised into the rust-red corridor wall behind him.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L08-B02-03` — `[GAMEPLAY_BRIDGE]` The Bronze Gimbal Mirror Puzzle
- **Parent Beat:** `L08-B02` (`assets/comics/season_1/level_08/opening_02.webp`) | **Role:** `GAMEPLAY_BRIDGE`
- **Batch:** `Batch 07` (`7/16`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Action Shot
- **Camera / Lens:** ARRI Alexa 65, 35mm anamorphic, 16:9, f/2.5, low-angle over-plinth shot across the bronze mirror mechanism
- **Blocking & Action:** Inside the vaulted Red Shrine chamber (`bg_l9_red_pyramid.png`), Jashu rotates a heavy geared bronze oval gimbal mirror mounted on a winged-scarab limestone plinth (`prop_mirror_plate.png`), catching a blazing beam of torch/brazier light and angling it cleanly onto a backwards-carved stone stela (`prop_stela.png` / wall cipher) to unlock the inner seal.
- **Lighting & Color Grade:** Sharp reflected golden mirror beam (`#FFB475`) slicing diagonally through dusty red air against warm stone braziers (`#B88A74`) and deep chamber shadow (`#1A0F0D`).
- **Mood:** Ancient mechanical ingenuity, mounting revelation.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_08/s1_l08_b02_03.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_08/opening_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l9_red_pyramid.png`, `@prop_ref`=`assets/sprites/props/prop_mirror_plate.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
  - **Nour:** Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 35mm anamorphic, subtle natural film grain. Match the red limestone vault of `@panel_ref` and `@bg_ref`, anchoring the ornate bronze-geared gimbal mirror on its carved stone plinth to `@prop_ref`. STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. STRICT FACE AND WARDROBE LOCK to `@nour_face` and `@nour_master`: Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots. Jashu turns the geared bronze gimbal mirror `@prop_ref` while Nour watches the reflected golden light beam align across reversed wall hieroglyphs, unlocking the seal.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L08-B02-04` — `[TENSION_INSERT]` Reversed Hieroglyphs Reflected Upright
- **Parent Beat:** `L08-B02` (`assets/comics/season_1/level_08/opening_02.webp`) | **Role:** `TENSION_INSERT`
- **Batch:** `Batch 07` (`8/16`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Close-Up Mirror Reflection Insert
- **Camera / Lens:** ARRI Alexa 65, 85mm anamorphic, 16:9, f/2.0, tight macro focus onto the tarnished silvered bronze mirror surface
- **Blocking & Action:** Close-up on the oval silver-bronze mirror glass bordered by finely engraved hieroglyphs (`prop_mirror_plate.png`); in the mirror's reflection, the backwards-carved stone wall glyphs behind camera appear cleanly flipped right-way-round under warm torchlight, revealing deliberate mirror-cipher craftsmanship.
- **Lighting & Color Grade:** Warm amber flame reflection (`#FFB475`) gleaming across patinated bronze gear teeth and tarnished silver glass against soft red-stone shadows (`#1A0F0D`).
- **Mood:** Eerie epiphany, ancient puzzle unlocked.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_08/s1_l08_b02_04.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_08/opening_02.webp`, `@prop_ref`=`assets/sprites/props/prop_mirror_plate.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu (gloved hand detail):** Black fingerless tactical glove gripping bronze gimbal knob matching `@jashu_master`.
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 85mm anamorphic, shallow depth of field, subtle natural film grain. Match the bronze-geared gimbal mirror and engraved frame `@prop_ref` inside the red limestone passage of `@panel_ref`, with Jashu's black fingerless glove anchored to `@jashu_master` turning the brass side knob. Tight macro insert on the tarnished silvered mirror surface reflecting backwards-carved Egyptian hieroglyphs cleanly right-way-round under warm torchlight.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L08-B03-01` — `[TENSION_INSERT]` Cyan-Turquoise Shard 2 on the Shrine Pedestal
- **Parent Beat:** `L08-B03` (`assets/comics/season_1/level_08/ending_01.webp`) | **Role:** `TENSION_INSERT`
- **Batch:** `Batch 07` (`9/16`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Macro Relic Insert
- **Camera / Lens:** ARRI Alexa 65, 85mm anamorphic, 16:9, f/2.0, slow intimate push-in onto the shrine altar
- **Blocking & Action:** Resting in an ancient carved recess of the Red Shrine (`RedShrine`), **Heart Scarab Shard 2** (`prop_shard_2.png`) glows softly with natural internal mineral luminescence: a faceted cyan-turquoise scarab gemstone framed by weathered turquoise stone wings and tarnished gold-bronze legs and solar disc, dusted with red pyramid sand. Zero mummies in frame.
- **Lighting & Color Grade:** Luminous cyan-turquoise jewel refraction (`#38D4D0`) contrasting vividly against warm terracotta stone (`#B88A74`) and flickering orange torchlight (`#FFB475`).
- **Mood:** Sacred jewel discovery, mesmerizing power.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_08/s1_l08_b03_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_08/ending_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l9_red_pyramid.png`, `@prop_ref`=`assets/sprites/props/prop_shard_2.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** None — relic close-up insert
- **Immutable Character Consistency Block(s):**
  - None — sacred relic macro insert (cyan-turquoise Shard 2 ONLY)
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 85mm anamorphic, shallow depth of field, subtle natural film grain. Match exact artifact design of Heart Scarab Shard 2 `@prop_ref`: a luminous faceted cyan-turquoise gemstone scarab inlaid with tarnished gold-bronze legs, wings, and solar disc set in carved turquoise stone, resting on a dusty red limestone shrine niche from `@panel_ref` and `@bg_ref`. Rich cyan jewel light refracts across red sand grains and warm torch shadows; relic only, zero mummies.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L08-B03-02` — `[BEAT_CORE]` Backwards Spell 30B & Static Wrapped Mural
- **Parent Beat:** `L08-B03` (`assets/comics/season_1/level_08/ending_01.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 07` (`10/16`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Two-Shot
- **Camera / Lens:** ARRI Alexa 65, 50mm anamorphic, 16:9, f/2.2, eye-level two-shot inside the timber-braced Red Shrine
- **Blocking & Action:** Mirroring `ending_01.webp` (aligning both `s1_l08_ending.json` speaker `JASHU` and `s1r_l08.json` Nour beat *"Look at Spell 30B on the back of Shard 2 — it's carved backwards!"*), Jashu stands left holding the rough carved turquoise-slate **Shard 2** (`prop_shard_2.png`) with both black-gloved hands tilted forward to inspect the backwards-carved Spell 30B hieroglyphs incised into its reverse stone back; Nour leans close on the right shining her brass flashlight down onto the inscription while holding an open brass field compass in her left hand. Directly behind Jashu on the flat plaster-and-limestone wall is a **static painted/carved ancient Egyptian wrapped-figure wall mural ONLY** (`prop_wrapped_figure_mural.png`) — flat 2D wall art in stone, **ZERO physical mummies or living undead**.
- **Lighting & Color Grade:** Bright warm-white brass flashlight cone (`#FFF5E6`) illuminating the cyan-turquoise stone plaque and Jashu/Nour's intently focused faces, backed by warm wall-sconce torch flame (`#FFB475`) against timber-shored red stone walls (`#A67D6B`).
- **Mood:** Breathless revelation, creeping dread over the backwards spell.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_08/s1_l08_b03_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_08/ending_01.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l9_red_pyramid.png`, `@prop_ref`=`assets/sprites/props/prop_shard_2.png`, `@prop_ref_2`=`assets/sprites/props/prop_wrapped_figure_mural.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
  - **Nour:** Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 50mm anamorphic, subtle natural film grain. Match exact two-shot blocking, timber ceiling shoring, burning wall torch, and flat painted-and-carved static wrapped-figure wall mural `@prop_ref_2` on the stone wall behind Jashu from `@panel_ref` and `@bg_ref`. STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. STRICT FACE AND WARDROBE LOCK to `@nour_face` and `@nour_master`: Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots. Jashu holds the cyan-turquoise plaque of Shard 2 `@prop_ref` turned over to inspect backwards-carved Spell 30B hieroglyphs on its reverse face while Nour shines her brass flashlight onto the stone and holds a brass compass; ONLY a flat static carved wall mural behind them, ZERO physical mummies.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L08-B03-03` — `[REACTION_REVERSE]` Cyan Shimmer on Nour & Jashu
- **Parent Beat:** `L08-B03` (`assets/comics/season_1/level_08/ending_01.webp`) | **Role:** `REACTION_REVERSE`
- **Batch:** `Batch 07` (`11/16`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Close-Up Two-Shot Reverse
- **Camera / Lens:** ARRI Alexa 65, 85mm anamorphic, 16:9, f/2.0, tight low reverse looking up from Shard 2 onto their faces
- **Blocking & Action:** Looking up past the blurred top edge of cyan-turquoise **Shard 2** (`prop_shard_2.png`) in lower foreground, Jashu and Nour lock eyes for a tense beat—Nour pointing out the reversed Spell 30B direction while Jashu realizes the warning was carved to face *inward* from the sealed side, not outward toward tomb robbers.
- **Lighting & Color Grade:** Subtle cool cyan-turquoise up-bounce (`#38D4D0`) from Shard 2 mixing with warm brass flashlight bounce (`#FFB475`) across their cheekbones and eyes.
- **Mood:** Sudden chill, shared realization.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_08/s1_l08_b03_03.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_08/ending_01.webp`, `@prop_ref`=`assets/sprites/props/prop_shard_2.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
  - **Nour:** Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 85mm anamorphic, shallow depth of field, subtle natural film grain. Match the red stone chamber lighting of `@panel_ref` with out-of-focus cyan-turquoise edge of `@prop_ref` in lower foreground. STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. STRICT FACE AND WARDROBE LOCK to `@nour_face` and `@nour_master`: Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots. Low reverse close-up as faint cyan refraction from Shard 2 washes across Jashu and Nour's faces as they exchange a stunned look over the backwards warning.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L08-B03-04` — `[TENSION_INSERT]` Macro of Shard 2 & Reversed Spell 30B
- **Parent Beat:** `L08-B03` (`assets/comics/season_1/level_08/ending_01.webp`) | **Role:** `TENSION_INSERT`
- **Batch:** `Batch 07` (`12/16`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Extreme Close-Up Insert
- **Camera / Lens:** ARRI Alexa 65, 85mm anamorphic, 16:9, f/2.0, overhead tight detail on Jashu's gloved hands holding Shard 2
- **Blocking & Action:** Jashu's black fingerless-gloved hands cradle cyan-turquoise **Shard 2** (`prop_shard_2.png`) angled next to a polished brass pocket-mirror edge (`prop_mirror_plate.png` / mirror surface): the front faceted cyan scarab crystal glints brightly beside the gold-bronze solar disc while the mirror surface reveals the reverse-side incised Spell 30B hieroglyphic lines flipped cleanly into readable orientation.
- **Lighting & Color Grade:** Crisp warm flashlight beam (`#FFF5E6`) hitting faceted cyan crystal (`#38D4D0`) and tarnished gold-bronze (`#D4A459`) against dark glove leather.
- **Mood:** Tactile artifact authenticity, unmistakable cipher proof.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_08/s1_l08_b03_04.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_08/ending_01.webp`, `@prop_ref`=`assets/sprites/props/prop_shard_2.png`, `@prop_ref_2`=`assets/sprites/props/prop_mirror_plate.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu (hands/gloves detail):** Black tactical fingerless gloves and rolled distressed leather cuffs matching `@jashu_master`.
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 85mm anamorphic, shallow depth of field, subtle natural film grain. Match the cyan-turquoise faceted crystal scarab and gold-bronze relic `@prop_ref` and backwards carved Spell 30B plaque from `@panel_ref`, positioned beside the bronze mirror edge `@prop_ref_2`, keeping Jashu's black fingerless gloves anchored to `@jashu_master`. Macro insert showing Jashu turning Shard 2 beside the mirror surface so the reversed ancient hieroglyphs flip legibly in the reflection while cyan facets catch the flashlight.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L08-B04-01` — `[ESTABLISHING]` The Wrapped-Figure Wall Mural & 43-Degree Diagram
- **Parent Beat:** `L08-B04` (`assets/comics/season_1/level_08/ending_02.webp`) | **Role:** `ESTABLISHING`
- **Batch:** `Batch 07` (`13/16`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Wide Architectural Shot
- **Camera / Lens:** ARRI Alexa 65, 28mm anamorphic, 16:9, f/2.8, straight-on slow glide along the carved red sandstone shrine wall
- **Blocking & Action:** Inside the deepest chamber of the Red Pyramid (`ending_02.webp`), an iron basket sconce mounts beside a vast carved limestone relief wall (`bg_l9_red_pyramid.png`): left-of-center stands a tall **static carved bas-relief of a wrapped figure** (`prop_wrapped_figure_mural.png`) flanked by reversed hieroglyphic cartouches and a crisp incised geometric 43-degree pyramid cross-section showing an internal counterweight shaft. Flat carved stone relief ONLY — **ZERO physical mummies or living creatures**.
- **Lighting & Color Grade:** Flickering warm amber iron-sconce light (`#FFB475`) raking horizontally across incised reliefs (`#B88A74`) against deep dark chamber corners (`#1A0F0D`).
- **Mood:** Ancient architectural warning, uncanny symmetry.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_08/s1_l08_b04_01.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_08/ending_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l9_red_pyramid.png`, `@prop_ref`=`assets/sprites/props/prop_wrapped_figure_mural.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** None — empty relief wall establishing shot
- **Immutable Character Consistency Block(s):**
  - None — flat carved stone mural only (zero physical mummies, zero characters)
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 28mm anamorphic, subtle natural film grain. Match the carved red limestone wall relief depicting a static wrapped royal figure `@prop_ref` beside an incised 43-degree pyramid cross-section schematic, reversed hieroglyphic columns, and mounted iron wall sconce from `@panel_ref` and `@bg_ref`. Empty subterranean shrine illuminated by warm flickering firelight; flat stone wall carving ONLY, zero physical mummies.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L08-B04-02` — `[BEAT_CORE]` Torchlight on the Backwards Warning Relief
- **Parent Beat:** `L08-B04` (`assets/comics/season_1/level_08/ending_02.webp`) | **Role:** `BEAT_CORE`
- **Batch:** `Batch 07` (`14/16`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Medium Character-to-Wall Shot
- **Camera / Lens:** ARRI Alexa 65, 35mm anamorphic, 16:9, f/2.5, eye-level slightly angled shot facing the relief wall
- **Blocking & Action:** Mirroring `ending_02.webp`, Jashu stands left in three-quarter profile holding a blazing wooden torch in his left hand while raising his right fingerless-gloved hand toward the flat carved **static wrapped-figure mural** (`prop_wrapped_figure_mural.png`) etched beside the geometric 43-degree pyramid schematic and backwards hieroglyphic cartouches; an empty iron basket wall sconce is bolted on the far right stone block. Static carved stone relief ONLY — **ZERO physical mummies**.
- **Lighting & Color Grade:** Vibrant orange-gold torch flame (`#FFB475`) casting sharp moving shadows inside every reversed hieroglyph and across Jashu's weathered leather jacket against smoky scorched upper blocks (`#1A0F0D`).
- **Mood:** Eerie reverence, haunting mystery.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_08/s1_l08_b04_02.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_08/ending_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l9_red_pyramid.png`, `@prop_ref`=`assets/sprites/props/prop_wrapped_figure_mural.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 35mm anamorphic, subtle natural film grain. Match exact blocking, blazing hand torch, flat carved static wrapped-figure bas-relief `@prop_ref`, incised 43-degree pyramid diagram, reversed hieroglyphs, and iron wall sconce right from `@panel_ref` and `@bg_ref`. STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. Jashu stands left lifting a burning torch as he reaches carefully toward the carved wrapped-figure mural and pyramid diagram; static wall carving ONLY, ZERO physical mummies.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L08-B04-03` — `[REACTION_REVERSE]` Jashu Studies the Inverted Warning
- **Parent Beat:** `L08-B04` (`assets/comics/season_1/level_08/ending_02.webp`) | **Role:** `REACTION_REVERSE`
- **Batch:** `Batch 07` (`15/16`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Close-Up Reaction
- **Camera / Lens:** ARRI Alexa 65, 85mm anamorphic, 16:9, f/2.0, tight profile-to-three-quarter close-up from the stone wall side
- **Blocking & Action:** Firelight from the torch in Jashu's hand dances across his brow and dark eyes as he studies the reversed hieroglyphs and static wrapped-figure relief (`prop_wrapped_figure_mural.png`) reflected softly in shadow; Nour stands just visible behind him in soft bokeh holding cyan-turquoise **Shard 2** (`prop_shard_2.png`) wrapped safely in cloth.
- **Lighting & Color Grade:** Warm flickering flame (`#FFB475`) across Jashu's face and left-ear silver stud, faint cyan jewel glint (`#38D4D0`) in soft background depth.
- **Mood:** Troubled contemplation, tightening conspiracy.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_08/s1_l08_b04_03.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_08/ending_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l9_red_pyramid.png`, `@prop_ref`=`assets/sprites/props/prop_shard_2.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_face`=`assets/sprites/ui/jashu_portrait_normal.png`, `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@nour_face`=`assets/sprites/ui/nour_portrait.png`, `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu:** Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots.
  - **Nour:** Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots.
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 85mm anamorphic, shallow depth of field, subtle natural film grain. Match the torchlit red stone shrine of `@panel_ref` and `@bg_ref`, with cyan-turquoise Shard 2 `@prop_ref` partially visible in Nour's hands in soft background depth. STRICT FACE AND WARDROBE LOCK to `@jashu_face` and `@jashu_master`: Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. STRICT FACE AND WARDROBE LOCK to `@nour_face` and `@nour_master`: Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots. Close-up on Jashu's torchlit face narrowing in suspicion over why the ancient warning was carved backwards while Nour stands behind him securing Shard 2.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.

#### `S1-L08-B04-04` — `[CLIFFHANGER_FINAL]` *"Why was this warning carved backwards?"*
- **Parent Beat:** `L08-B04` (`assets/comics/season_1/level_08/ending_02.webp`) | **Role:** `CLIFFHANGER_FINAL`
- **Batch:** `Batch 07` (`16/16`) | **Aspect Ratio:** `16:9` (`1` primary slot)
- **Shot Type:** Wide Slow Pull-Back
- **Camera / Lens:** ARRI Alexa 65, 24mm anamorphic, 16:9, f/2.8, slow eerie dolly-back down the exit corridor
- **Blocking & Action:** As Jashu and Nour retreat down the narrow red sandstone exit passage (`prop_tomb_arch_exit.png`) carrying their flashlight and torch toward the distant Aswan rail clues ahead, the camera lingers inside the silent Red Shrine on the **static carved wrapped-figure mural** (`prop_wrapped_figure_mural.png`) and the 43-degree pyramid cross-section slowly fading into dying ember shadow. Static carved stone mural ONLY — **ZERO physical mummies**.
- **Lighting & Color Grade:** Dying warm orange brazier embers (`#FFB475`) leaving the wrapped-figure carving half-swallowed by deep blood-umber tomb darkness (`#1A0F0D`).
- **Mood:** Haunting cliffhanger, unresolved mystery closing Act II.
- **Destination Path:** `raw_art/cinematic_storyboard_16x9/level_08/s1_l08_b04_04.png`
- **Attached Scene/Prop Ref(s):** `@panel_ref`=`assets/comics/season_1/level_08/ending_02.webp`, `@bg_ref`=`assets/textures/backgrounds/bg_l9_red_pyramid.png`, `@prop_ref`=`assets/sprites/props/prop_wrapped_figure_mural.png`, `@prop_ref_2`=`assets/sprites/props/prop_tomb_arch_exit.png`
- **Attached Face-Lock Anchor(s) (<= 4 char refs):** `@jashu_master`=`raw_art/photorealistic_masters/ref_jashu_master.png`, `@nour_master`=`raw_art/photorealistic_masters/ref_nour_master.png`
- **Immutable Character Consistency Block(s):**
  - **Jashu (receding figure):** Explorer in distressed brown leather jacket and olive backpack walking away in corridor matching `@jashu_master`.
  - **Nour (receding figure):** Engineer in teal-blue denim jacket and leather satchel walking beside him matching `@nour_master`.
- **Full Generation Prompt:**
  > Photorealistic live-action Hollywood film frame, 16:9 widescreen, ARRI Alexa 65, 24mm anamorphic, subtle natural film grain. Match the carved wrapped-figure stone relief `@prop_ref`, 43-degree pyramid cross-section, and reversed hieroglyphs from `@panel_ref` and `@bg_ref`, with receding exit portal `@prop_ref_2`. Keep distant retreating silhouettes of Jashu and Nour anchored to `@jashu_master` and `@nour_master`. Wide slow pull-back leaving the static carved wrapped-figure wall mural bathed in dying ember light as Jashu and Nour disappear into the red stone corridor ahead; carved flat stone relief ONLY, ZERO physical mummies.
- **Negative Constraints:**
  > Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.
