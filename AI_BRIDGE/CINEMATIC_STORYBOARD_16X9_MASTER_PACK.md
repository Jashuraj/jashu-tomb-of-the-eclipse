# JASHU: TOMB OF THE ECLIPSE — Season 1: The Second Crown
## 16:9 Photorealistic Live-Action Cinematic Storyboard Master Pack (Nano Banana 3 / Google Flow)

**Document Role:** Master Technical Specification, Face-Lock Registry, Canon Lock Matrix, and 14-Batch Execution Index  
**Target Style:** `16:9` widescreen photorealistic live-action Hollywood film frame (ARRI Alexa 65, 35mm/50mm/85mm anamorphic prime lenses, natural skin pores, realistic film grain, physical practical lighting)  
**Target Pipeline:** Nano Banana 3 in Google Flow (`<= 24` generated images per batch request)  
**Total Campaign Coverage:** `86` verified existing beats (`8` Prologue + `78` Levels 01–16) expanded into `285` cinematic shots across `14` numbered batches (`Batch 01`–`Batch 14`)  
**Non-Overwriting Staging Root:** `raw_art/cinematic_storyboard_16x9/` (live `assets/comics/season_1/**/*.webp` files are NEVER overwritten)

---

## 1. Executive Overview & Linked Part Files

This Master Pack translates the complete Season 1 narrative of **Jashu: Tomb of the Eclipse — The Second Crown** from graphic-novel comic beats into a continuous, live-action `16:9` cinematic storyboard. Every existing beat on disk (`86` `.webp` panels across Prologue and Levels 01–16) is preserved and expanded with **pre-beat establishing/travel transitions**, **core beat frames**, **post-beat reaction/reverse/insert shots**, and **gameplay-bridge set-pieces** while enforcing strict spoiler containment and identity consistency.

### Storyboard Part Index (5 Linked Deliverables)

| Part | Scope | Beats Covered | Batch IDs | Total Shots | Deliverable File |
|---|---|---|---|---|---|
| **Part 0** | Prologue (`P00` — *The Fall of Nesu-Nakht*) | `P00-B01`..`P00-B08` (8) | `Batch 01` | **24** | [CINEMATIC_STORYBOARD_PART0_PROLOGUE.md](CINEMATIC_STORYBOARD_PART0_PROLOGUE.md) |
| **Part 1** | Act I (`L01`–`L04`: Pier Nine to Nile Auction Ship) | `L01-B01`..`L04-B05` (23) | `Batch 02`–`Batch 04` | **70** | [CINEMATIC_STORYBOARD_PART1_ACT1_L01_L04.md](CINEMATIC_STORYBOARD_PART1_ACT1_L01_L04.md) |
| **Part 2** | Act II (`L05`–`L08`: Bent Pyramid to Red Pyramid) | `L05-B01`..`L08-B04` (18) | `Batch 05`–`Batch 07` | **59** | [CINEMATIC_STORYBOARD_PART2_ACT2_L05_L08.md](CINEMATIC_STORYBOARD_PART2_ACT2_L05_L08.md) |
| **Part 3** | Act III (`L09`–`L12`: Aswan Quarry to Granite Prison) | `L09-B01`..`L12-B04` (17) | `Batch 08`–`Batch 10` | **57** | [CINEMATIC_STORYBOARD_PART3_ACT3_L09_L12.md](CINEMATIC_STORYBOARD_PART3_ACT3_L09_L12.md) |
| **Part 4** | Act IV (`L13`–`L16`: Sinai Stones to Oath Stone Summit) | `L13-B01`..`L16-B08` (20) | `Batch 11`–`Batch 14` | **75** | [CINEMATIC_STORYBOARD_PART4_ACT4_L13_L16.md](CINEMATIC_STORYBOARD_PART4_ACT4_L13_L16.md) |
| **TOTAL** | **Prologue + Levels 01–16** | **86 Beats** | **14 Batches** | **285** | **100% Canon-Locked & Disk-Verified** |

### Non-Negotiable Repository Safety Locks
- **Protected Legacy File (`D08`):** NEVER open, read, edit, format, restore, migrate, rename, stage, commit, delete, or touch `data/levels/s1_l02.json`.
- **Locked Player Sprite Sheet:** NEVER modify `assets/sprites/player/jashu_sheet.png` (SHA-256: `484FF2044F2FCE88DED1730FF223B2BDB1577FCC99AE50146B8FD25F6DACC7D3`).
- **Live Comics, Audio & Approval Locks:** Do NOT overwrite any of the `86` live `.webp` files in `assets/comics/season_1/`, do NOT restore `assets/audio/generated_s1/`, and keep `user_approved: false` in `AI_BRIDGE/LEVEL_STATUS.json`.

---

## 2. Nano Banana 3 / Google Flow Technical Analysis & Face-Lock Architecture

### 2.1 Verified Model Mapping, Aspect Ratios & Operational Limits
Grounded in the official Gemini API Image Generation documentation (`gemini-api-guides/image-generation.md`, `changelog.md`) and Google Flow workspace constraints:

| Dimension | Verified Specification | Production Rule for This Storyboard |
|---|---|---|
| **UI Label vs API Model IDs** | **"Nano Banana 3"** is the Google Flow workspace UI label. Underlying Gemini API image models are: **`gemini-nano-banana-2.1`** (Nano Banana 2.1, primary workhorse), **`gemini-3.1-flash-image`** (Nano Banana 2), **`gemini-3-pro-image`** (Nano Banana Pro, Reasoning/"Thinking" tier), **`gemini-3.1-flash-lite-image`** (Nano Banana 2 Lite, single-shot/low-ref), and legacy `gemini-2.5-flash-image`. | Prefer **Nano Banana 3** (Google Flow) / **`gemini-nano-banana-2.1`** (or **`gemini-3-pro-image`** for 3+ subject ensemble frames). Avoid `Lite` for multi-reference character locks. |
| **Native `16:9` Output** | Native `16:9` widescreen generation without forced padding or crop: **`1376x768`** (`1K`), **`2752x1536`** (`2K`), **`5504x3072`** (`4K`). | Always set `aspect_ratio: "16:9"`. Generate storyboards at **`2K` (`2752x1536`)** for final keyframe clarity (`1K` `1376x768` acceptable for rapid blocking passes). |
| **Total Reference Cap** | **`<= 14` total reference images** per generation request. | Attach `<= 8` total references per shot (`1–4` char refs + `1` comic/bg ref + `0–2` prop refs) for maximum attention weight per reference. |
| **Character Consistency Cap** | **`<= 4` character images** on `gemini-nano-banana-2.1` and `gemini-3.1-flash-image` (+ up to `10` high-fidelity object refs); **`<= 5` character images** on `gemini-3-pro-image` (+ up to `6` object + `3` style refs). | Hard ceiling of **`<= 4` character anchors per shot** (`1` close-up face portrait + `1` full-body master for 1–2 focal characters; `1` portrait each if 3–4 characters appear). |
| **Google Flow Batch Cap** | **`<= 24` generated images per batch request**. | Under **`1 shot = 1 primary generation slot`**, every numbered batch (`Batch 01`–`Batch 14`) stays at `16–24` shots. If requesting `k` variants per shot (`k = 2..4`), ensure `shots_in_request * k <= 24` by splitting into sub-runs (`A/B`). |
| **`@` Asset-Tag Binding** | Google Flow binds uploaded assets explicitly in prompt text using `@tag` identifiers so geometry, clothing, and props attach to the right subject. | Every Field 12 prompt uses canonical `@` tags (`@jashu_face`, `@jashu_master`, `@panel_ref`, `@bg_ref`, `@prop_ref`, etc.) mapped directly to Field 9 and Field 10 paths. |
| **Watermark Metadata** | All Nano Banana outputs embed an invisible **SynthID** watermark; web UI outputs may occasionally place a corner sparkle artifact. | Inspect corners in post-generation QA and reject/clean visible corner sparkles while preserving framing. |

### 2.2 Strengths (Pros) & Identity-Drift Failure Modes (Cons)

#### Verified Strengths (Pros)
1. **Native 16:9 Anamorphic Framing:** Directly composes wide cinematic frames at `2752x1536` (`2K`) or `5504x3072` (`4K`) without side-stretching or letterbox hacks.
2. **Zero-LoRA Multi-Reference Identity Transfer:** Combines portrait facial anchors, full-body costume plates, environment plates, and hero props in one pass using `@` asset bindings.
3. **Sequential Multi-Turn Continuity:** Supports feeding an approved previous shot back as a pose/lighting reference (per Gemini's 360-degree character consistency workflow) to keep reverse angles and medium-to-close transitions cohesive.
4. **High-Fidelity Live-Action Material Rendering:** Accurately renders skin pores, rain sheen on leather, limestone dust, sodium vapor reflections, and anamorphic shallow depth of field.

#### Identity-Drift Failure Modes (Cons)
1. **Focal-Length & Perspective Distortion:** Shifting from `24mm` wide to `85mm` tight close-up alters nose-to-ear proportions and jaw width if only a full-body anchor is provided.
2. **Color-Temperature & Harsh-Shadow Shift:** Extreme red eclipse glow, neon cyan turquoise veins, or dim torchlight can shift perceived skin undertone, eye color, or greying temple hair.
3. **Extreme Angles & Expressions:** Looking sharply downward, yelling mid-combat, or side-profile silhouettes reduce visible facial landmarks, allowing the model to regress toward a generic face.
4. **Multi-Subject Attribute Cross-Bleed:** Shots with `3+` bearded male characters (`Jashu` + `Kareem` + `Rashid` or `Khaled`) risk beard shape, eyewear (`Tariq`), or jacket collar bleeding across bodies without explicit `@` tag binding.
5. **2D Comic Reference Pull:** Attaching stylized `.webp` comic panels (`@panel_ref`) for composition can pull skin shading toward comic ink lines or cel-shading unless counter-weighted by live-action lens cues and strict negative constraints.
6. **Semantic Tropes Override:** Prompts containing `"ancient Egypt"`, `"tomb"`, or `"mummy"` bias the generator toward Hollywood gold-bling or rotting zombie tropes unless constrained by canon props and negative blocks.

### 2.3 Honest Technical Boundary (Why Text Alone Cannot Guarantee 0% Facial Drift)
> **Technical Reality Statement:** Neither Google Flow nor the underlying Gemini Nano Banana diffusion/autoregressive image architecture can **mathematically guarantee literally 0.0% pixel-level facial invariance** from text prompts alone. Even with identical seeds and locked text blocks, image generation performs probabilistic sampling conditioned on competing spatial constraints (pose, focal length, illumination direction, occlusion, and expression deformation). Textual descriptors (`"neat mustache connected to short chin beard"`) specify a *semantic region* in latent space rather than a deterministic 3D facial mesh. **Near-zero perceptible visual drift** across a 285-shot feature storyboard is therefore achieved not by prompt wording alone, but by combining **(a) Dual-Tier Photographic Anchors**, **(b) Strict `@` Slot Binding**, **(c) Sequential Keyframe Chaining**, and **(d) Mandatory Post-Generation Visual Verification with Reject/Regenerate Gates**.

### 2.4 Multi-Anchor Priority Hierarchy & 6-Point Post-Generation Verification Workflow

#### Multi-Anchor Priority Hierarchy (Per Character)
1. **Priority 1 — Close-Up Photorealistic Face Anchor (`*_portrait*.png` / `JASHU EXACT.png`):** Locks inter-pupillary distance, brow ridge, nose bridge, jawline, facial hair trim, and micro-details (Jashu's left-ear silver stud, Tariq's round wire-rim glasses). Always required for close-ups and medium shots.
2. **Priority 2 — Full-Body Photorealistic Master (`raw_art/photorealistic_masters/ref_*_master.png`):** Locks silhouette, proportions, footwear, holsters, backpacks, and layered fabrics on `#00FF00` neutral background without background clutter.
3. **Priority 3 — Action/Pose Fallback Sheet (`assets/sprites/.../*_sheet.png` or `*_strip.png`):** Used **ONLY** when Priority 1/2 lacks a specialized pose or enemy/NPC lacks a portrait (`Tomb Crawler`, `Khopesh Guardian`, `Rashid` surrender). Always pair with explicit photorealistic live-action overrides to suppress pixel/2D-art bleed. (NEVER use `jashu_sheet.png` as a face anchor.)
4. **Canonical `@` Binding Rule:** Never dump unlabelled attachments. Every prompt must state both the anchor role and exact physical fingerprint: e.g., `STRICT FACE AND WARDROBE LOCK to @jashu_face (facial geometry) and @jashu_master (full outfit): <verbatim fingerprint>`.

#### Actionable 6-Point Post-Generation Facial & Continuity Verification Checklist
Run every generated image in `raw_art/cinematic_storyboard_16x9/` through all 6 gates before promoting it to approved storyboard status:

1. **Gate 1 — Cranial & Facial Geometry Match:** Side-by-side compare generated face against Priority 1 portrait (`JASHU EXACT.png`, `*_portrait.png`). Check eye spacing, nose tip/bridge, brow arch, cheekbone width, and chin line. **Reject if >10% structural drift.**
2. **Gate 2 — Micro-Signature & Grooming Audit:** Verify mandatory identity markers:
   - *Jashu:* Left-ear tiny silver stud visible (when left ear faces camera), connected mustache + short chin beard, frayed charcoal bandana, swept-up wavy black hair with faded sides.
   - *Nour:* Loose low dark-brown ponytail with wispy cheek-framing strands, weathered teal-blue denim jacket over cream collar.
   - *Kareem:* Silver-grey flecks at temples and chin beard, charcoal-black blazer over deep crimson-burgundy open-collar shirt.
   - *Old Khaled:* Full neatly trimmed white beard, deep forehead/laugh creases, tan-brown utility vest over faded slate-blue shirt.
   - *Dr. Tariq:* Thin round wire-rim eyeglasses, salt-and-pepper swept hair & trimmed beard, olive-brown trench coat over dusty-rose shirt.
3. **Gate 3 — Multi-Subject Cross-Bleed Check:** In 2–4 person frames, verify no character inherited another's glasses, beard length, scarf, or jacket color.
4. **Gate 4 — Prop & Biome Continuity:** Confirm Crate 09 is strictly sealed (zero openings, zero contents), Shard colors match level canon (`L04` Amber, `L08`/`L14`/`L15` Cyan), and zero anachronistic weapons or modern clothing appear in `P00`.
5. **Gate 5 — Live-Action Aesthetic & Artifact Purge:** Confirm `16:9` widescreen framing, natural film grain, zero comic ink outlines, zero cel-shading, zero floating text/captions/speech bubbles, and zero bottom-right Gemini corner sparkles.
6. **Gate 6 — Sequential Keyframe Lock & Reject/Regenerate Loop:**
   - Generate `-01` / `-02` (`BEAT_CORE`) first; pass Gates 1–5.
   - For `-03` / `-04` (`REACTION_REVERSE` / `TENSION_INSERT`), attach the approved `-02` output as an auxiliary `@prev_shot` continuity ref if lighting/angle shifts drastically, while keeping Priority 1 face anchor attached.
   - If any shot fails Gates 1–5: **REJECT**, isolate the offending variable (e.g., drop `@panel_ref` weight if comic outlines bled, or switch from `2.1` to `gemini-3-pro-image` for 3+ faces), and **REGENERATE** before moving to the next beat.

---

## 3. Immutable Character Face-Lock Registry (100% Disk-Verified)

All paths below are verified on disk. Every shot featuring a character MUST copy the **Immutable Face & Wardrobe Fingerprint** verbatim into Field 11 and Field 12.

| Character | Canonical `@` Tag(s) | Priority 1: Close-Up / Primary Anchor | Priority 2: Full-Body Master | Priority 3: Pose Fallback | Immutable Face & Wardrobe Fingerprint (Repeat Verbatim) |
|---|---|---|---|---|---|
| **Jashu** | `@jashu_face`, `@jashu_master` | `raw_art/JASHU CONCEPT/JASHU EXACT.png` + `assets/sprites/ui/jashu_portrait_normal.png` *(swap to `assets/sprites/ui/jashu_portrait_low.png` for injured L14–L16 shots)* | `raw_art/photorealistic_masters/ref_jashu_master.png` | N/A *(NEVER attach `jashu_sheet.png`)* | Young South Asian man, mid-20s, thick wavy black hair faded on sides and swept slightly up, warm dark brown eyes, neat mustache connected to short chin beard, tiny silver stud earring in left ear; frayed dark charcoal bandana scarf, distressed brown leather jacket with rolled cuffs, dark charcoal Henley, brown leather ammo bandolier with brass shells, olive backpack with silver carabiner and coiled rope, leather revolver holster, black tactical fingerless gloves, survival knife, dark olive cargo trousers, laced brown leather boots. |
| **Nour** | `@nour_face`, `@nour_master` | `assets/sprites/ui/nour_portrait.png` | `raw_art/photorealistic_masters/ref_nour_master.png` | `assets/sprites/npcs/nour_sheet.png` | Young Middle Eastern woman, late-20s, sharp oval face, defined dark eyebrows, intelligent dark brown eyes, natural olive skin, wavy dark brown hair tied in a loose low ponytail with wispy face-framing strands; weathered teal-blue denim field jacket with rolled cuffs over cream collared shirt, brown leather crossbody satchel with brass flashlight & rolled scroll, dark olive-grey cargo pants, brown laced hiking boots. |
| **Kareem** | `@kareem_face`, `@kareem_master` | `assets/sprites/ui/kareem_portrait.png` | `raw_art/photorealistic_masters/ref_kareem_master.png` | `assets/sprites/enemies/boss_kareem_sheet.png` / `assets/sprites/enemies/boss_kareem_surrender_strip.png` | Rugged Egyptian man, late-30s to early-40s, sharp angular jaw, prominent straight nose, intense dark brows, swept-back dark hair with subtle grey at temples, short trimmed dark beard with faint grey chin flecks; charcoal-black blazer with sleeves slightly pushed up over deep crimson-burgundy open-collar button shirt, dark tactical cargo trousers, brown leather belt hip holster with compact semi-auto pistol, black leather dress-field boots. |
| **Old Khaled** | `@khaled_face`, `@khaled_master` | `assets/sprites/ui/khaled_portrait.png` | `raw_art/photorealistic_masters/ref_khaled_master.png` | `assets/sprites/npcs/tariq_khaled_sheet.png` / `assets/sprites/npcs/khaled_tea_strip.png` | Elderly Egyptian desert guide, late-60s, warm weathered bronze skin, deep forehead creases and laugh lines around kind dark brown eyes, short combed white-grey hair, full neatly trimmed white beard and mustache; worn tan-brown utility field vest over faded slate-blue collared shirt and cream undershirt, grey-taupe canvas trousers, worn brown leather boots, wooden walking cane (and brushed-steel camp cup in camp scenes). |
| **Dr. Tariq** | `@tariq_face`, `@tariq_master` | `assets/sprites/ui/tariq_portrait.png` | `raw_art/photorealistic_masters/ref_tariq_master.png` | `assets/sprites/npcs/tariq_khaled_sheet.png` | Refined Egyptian museum director, late-50s, sharp thoughtful features, grey-streaked swept-back hair, neat salt-and-pepper trimmed beard, thin round wire-rim eyeglasses; tailored olive-brown trench coat over dusty-rose burgundy collared button shirt, worn brown leather crossbody satchel, dark slacks, polished brown leather shoes. |
| **Captain Rashid** (`L12`) | `@rashid_master`, `@rashid_pose` | `raw_art/photorealistic_masters/ref_rashid_master.png` | `assets/sprites/enemies/boss_rashid_sheet.png` | `assets/sprites/enemies/boss_rashid_surrender_strip.png` | Hardened mercenary commander, early-40s, square weathered jaw, intense narrowed eyes, short dark hair greying slightly at temples, short boxed beard; long weathered olive-khaki duster trench coat with shoulder rank stripes over dark charcoal tactical chest rig, dark brown cargo trousers, combat boots, curved bronze-guarded sabre and black semi-auto pistol (disarmed in L12 ending). |
| **Hold / Quarry Workers** (`L01`, `L12`) | `@worker_master`, `@worker_pose` | `raw_art/photorealistic_masters/ref_hold_worker_master.png` | `assets/sprites/npcs/hold_worker_sheet.png` | `assets/sprites/npcs/hold_worker_walk_sheet.png` | Lean tired Egyptian laborer, mid-30s, dark charcoal knit beanie cap, short stubble, exhausted dark eyes; brown plaid flannel shirt under worn olive-grey work vest, dusty dark cargo trousers, worn brown boots, heavy yellow industrial lantern flashlight (`L01` hold). |
| **Knife Flanker / Iron Wing Raider** | `@raider_face`, `@raider_master` | `assets/sprites/ui/knife_flanker_portrait.png` | `raw_art/photorealistic_masters/ref_knife_flanker_master.png` | `assets/sprites/enemies/knife_flanker_sheet.png` | Hooded mercenary raider, lean athletic build, sharp menacing dark eyes visible above a deep crimson-maroon cloth scarf masking nose and mouth, dark charcoal hooded tactical jacket, combat harness, dark knuckle gloves, twin silver combat knives, dark tactical trousers and boots. |
| **Sand Warden** (`L06`) | `@sand_warden` | `raw_art/photorealistic_masters/ref_sand_warden_master.png` | `assets/sprites/enemies/boss_sand_warden_sheet.png` | N/A | Monumental ancient Egyptian jackal-headed sandstone-and-black-obsidian guardian colossus, glowing amber eyes, striped nemes headdress, cracked stone musculature with chipped gilded bronze armor plates, tattered dark kilt, massive carved hieroglyphic stone battle staff. |
| **Linen Husk** (`L14`–`L16` ONLY) | `@linen_husk` | `raw_art/photorealistic_masters/ref_linen_husk_master.png` | `assets/sprites/enemies/linen_husk_sheet.png` | N/A | Gaunt desiccated ancient Egyptian mummy warrior wrapped in aged torn ochre-grey linen bandages exposing dry dark skin and gaunt skull-like jaw, hollow shadowed sockets with dim ember glint, chipped bronze collar plate, stiff hunched stance. |
| **Tomb Crawler & Khopesh Guardian** (`L15`–`L16` ONLY) | `@crawler_ref`, `@khopesh_ref` | `assets/sprites/enemies/tomb_crawler_sheet.png` / `assets/sprites/enemies/khopesh_guardian_sheet.png` | N/A *(stylized sprite anchors; force photorealistic film-creature rendering)* | N/A | Tomb Crawler: low armored quadrupedal stone/chitin scarab-husk predator with glowing cyan fissures; Khopesh Guardian: tall ancient linen-and-bronze armored sentinel wielding twin curved bronze khopesh blades. |
| **Iron Wing Gunship Rig** (`L10`) | `@gunship_ref` | `assets/sprites/enemies/boss_gunship_rig.png` | `assets/sprites/props/boss_gunship_rig_wrecked.png` *(wreckage)* | N/A | Dark gunmetal twin-ducted-fan tilt-rotor military gunship with nose searchlights, side rocket pods, chin rotary cannon, zero logos/tail markings. |
| **Ancient Cast** (`P00` ONLY) | `@panel_ref` *(visual lock only)* | `assets/comics/season_1/prologue/panel_02.webp`..`panel_07.webp` | N/A *(NEVER attach modern cast anchors to `P00`)* | N/A | King Nesu-Nakht (dignified young ancient Egyptian ruler, early-20s, clean-shaven, royal linen tunic, gold collar, golden crown/nemes); Four Loyal Keepers (robed elders/scholars); Court Leader (cold aristocratic vizier in dark gold-trimmed robes). |

---

## 4. Verified Environment Backdrop & Key Prop Registry (100% Disk-Verified)

**HARD EXCLUSION WARNING:** NEVER reference deprecated/mismatched files `assets/textures/backgrounds/bg_l13_quarry_kiln.png` (lava furnace mismatch) or `assets/textures/backgrounds/bg_l11_pink_stone_echo.png` (dry pit mismatch). All paths below are verified on disk; note the project's offset background filenames (`bg_l10_*`, `bg_l14_*`, `bg_l16_*`–`bg_l20_*`).

| Unit | Verified Environment Backdrop Path(s) (`@bg_ref`) | Verified Key Prop / Relic Path(s) (`@prop_ref` / `@prop_ref_2`) |
|---|---|---|
| `P00` | `assets/sprites/ui/loading/loading_prologue.jpg`, `assets/sprites/ui/title_bg.png` | `assets/sprites/props/prop_sarcophagus.png`, `assets/sprites/props/prop_wall_relief.png`, `assets/sprites/props/prop_brazier.png`, `assets/sprites/props/prop_stone_pillar.png`, `assets/sprites/props/prop_tomb_arch_exit.png`, `assets/sprites/props/prop_museum_statue_erased.png`, `assets/sprites/props/prop_ancient_crate.png`, `assets/sprites/props/prop_crate_09.png` *(modern transit epilogue `P00-B08-03` ONLY)* |
| `L01` | `assets/textures/backgrounds/bg_l1_pier_nine.png`, `assets/textures/backgrounds/bg_l01_cargo_hold_interior.png`, `assets/sprites/ui/loading/loading_l01.jpg` | `assets/sprites/props/prop_crate_09.png`, `assets/sprites/props/prop_crane_container_load.png`, `assets/sprites/props/prop_mooring_bollard.png`, `assets/sprites/props/prop_hanging_lantern.png`, `assets/sprites/props/prop_escape_van.png`, `assets/sprites/props/prop_signal_relay.png` |
| `L02` | `assets/textures/backgrounds/bg_l2_cairo_museum.png`, `assets/sprites/ui/loading/loading_l02.jpg` | `assets/sprites/props/prop_crate_09.png`, `assets/sprites/props/prop_museum_statue_erased.png`, `assets/sprites/props/prop_museum_statue.png`, `assets/sprites/props/prop_archive_lift.png`, `assets/sprites/props/prop_workbench.png`, `assets/sprites/props/prop_wall_relief.png`, `assets/sprites/props/prop_stela.png` |
| `L03` | `assets/textures/backgrounds/bg_l3_viaduct_chase.png`, `assets/sprites/ui/loading/loading_l03.jpg` | `assets/sprites/props/prop_metro_train.png`, `assets/sprites/props/prop_signal_relay.png`, `assets/sprites/props/prop_dock_lamp_wall.png`, `assets/sprites/props/prop_shipping_barrels.png` |
| `L04` | `assets/textures/backgrounds/bg_l4_auction_ship.png`, `assets/textures/backgrounds/bg_l04_ship_vault_interior.png`, `assets/sprites/ui/loading/loading_l04.jpg` | `assets/sprites/props/prop_shard_1.png`, `assets/sprites/props/prop_exit_zodiac_boat.png`, `assets/sprites/props/prop_hanging_lantern.png`, `assets/sprites/props/prop_ancient_crate.png`, `assets/sprites/props/prop_mooring_bollard.png` |
| `L05` | `assets/textures/backgrounds/bg_l5_bent_pyramid.png`, `assets/textures/backgrounds/bg_l7_the_angle_breaks.png`, `assets/textures/backgrounds/bg_l6_two_doors.png`, `assets/sprites/ui/loading/loading_l05.jpg` | `assets/sprites/props/prop_tomb_door_side.png`, `assets/sprites/props/prop_tomb_arch_exit.png`, `assets/sprites/props/prop_stone_pillar.png`, `assets/sprites/props/prop_brazier.png`, `assets/sprites/props/prop_wall_relief.png` |
| `L06` | `assets/textures/backgrounds/bg_l06_sand_warden_arena.png`, `assets/textures/backgrounds/bg_l6_two_doors.png`, `assets/sprites/ui/loading/loading_l06.jpg` | `assets/sprites/props/prop_claw_marks_wall_decal.png`, `assets/sprites/props/prop_tomb_arch_exit.png`, `assets/sprites/props/prop_stone_pillar.png`, `assets/sprites/props/prop_brazier.png` |
| `L07` | `assets/textures/backgrounds/bg_l8_red_dust_workbench.png`, `assets/sprites/ui/loading/loading_l07.jpg` | `assets/sprites/props/prop_workbench.png`, `assets/sprites/props/prop_desert_camp_tent.png`, `assets/sprites/props/prop_escape_van.png`, `assets/sprites/props/prop_ancient_crate.png`, `assets/sprites/props/prop_stela.png` |
| `L08` | `assets/textures/backgrounds/bg_l08_red_pyramid_exterior.png`, `assets/textures/backgrounds/bg_l9_red_pyramid.png`, `assets/sprites/ui/loading/loading_l08.jpg` | `assets/sprites/props/prop_shard_2.png`, `assets/sprites/props/prop_wrapped_figure_mural.png`, `assets/sprites/props/prop_mirror_plate.png`, `assets/sprites/props/prop_tomb_arch_exit.png` |
| `L09` | `assets/textures/backgrounds/bg_l10_aswan_quarry.png`, `assets/sprites/ui/loading/loading_l09.jpg` | `assets/sprites/props/prop_obelisk.png`, `assets/sprites/props/prop_turret.png`, `assets/sprites/props/prop_mine_cart.png`, `assets/sprites/props/prop_boulder.png`, `assets/sprites/props/prop_blast_shutter_side.png` |
| `L10` | `assets/textures/backgrounds/bg_l10_gunship_rig_arena.png`, `assets/sprites/ui/loading/loading_l10.jpg` | `assets/sprites/props/prop_blast_shutter_side.png`, `assets/sprites/props/prop_signal_relay.png`, `assets/sprites/props/prop_mine_cart.png`, `assets/sprites/props/prop_climb_chain.png`, `assets/sprites/props/boss_gunship_rig_wrecked.png` |
| `L11` | `assets/textures/backgrounds/bg_l11_nile_barge_day.png`, `assets/textures/backgrounds/bg_l12_barge_on_nile.png`, `assets/sprites/ui/loading/loading_l11.jpg` | `assets/sprites/props/prop_boulder.png`, `assets/sprites/props/prop_exit_zodiac_boat.png`, `assets/sprites/props/prop_mooring_bollard.png`, `assets/sprites/props/prop_stela.png` |
| `L12` | `assets/textures/backgrounds/bg_l14_granite_cage.png`, `assets/sprites/ui/loading/loading_l12.jpg` | `assets/sprites/props/prop_cell_switch.png`, `assets/sprites/props/prop_iron_gate_side.png`, `assets/sprites/props/prop_iron_gate.png`, `assets/sprites/props/prop_padlock.png` |
| `L13` | `assets/textures/backgrounds/bg_l16_forest_of_stones.png`, `assets/sprites/ui/loading/loading_l13.jpg` | `assets/sprites/props/prop_vision_golden_cup.png`, `assets/sprites/props/prop_brazier.png`, `assets/sprites/props/prop_stela.png`, `assets/sprites/props/prop_tomb_arch_exit.png` |
| `L14` | `assets/textures/backgrounds/bg_l17_first_alphabet.png`, `assets/textures/backgrounds/bg_l18_turquoise_cave.png`, `assets/sprites/ui/loading/loading_l14.jpg` | `assets/sprites/props/prop_shard_3.png`, `assets/sprites/props/prop_mine_cart.png`, `assets/sprites/props/prop_mine_timber_post.png`, `assets/sprites/props/prop_sarcophagus.png`, `assets/sprites/props/prop_wall_relief.png` |
| `L15` | `assets/textures/backgrounds/bg_l18_turquoise_cave.png`, `assets/textures/backgrounds/bg_l19_broken_seal.png`, `assets/sprites/ui/loading/loading_l15.jpg` | `assets/sprites/props/prop_shard_4.png`, `assets/sprites/props/prop_keycard.png`, `assets/sprites/props/prop_tomb_arch_exit.png`, `assets/sprites/props/prop_sarcophagus.png`, `assets/sprites/props/prop_stone_pillar.png` |
| `L16` | `assets/textures/backgrounds/bg_l20_oath_stone.png`, `assets/sprites/ui/loading/loading_l16.jpg` | `assets/sprites/props/prop_oath_stone.png`, `assets/sprites/props/prop_shard_1.png`, `assets/sprites/props/prop_shard_2.png`, `assets/sprites/props/prop_shard_3.png`, `assets/sprites/props/prop_shard_4.png`, `assets/sprites/props/prop_tomb_arch_exit.png` |

---

## 5. Mandatory Global Negative Constraints

Every shot entry across Parts 0–4 MUST enforce this baseline negative constraint block (adding unit-specific anti-spoiler bans where required):

> `Zero comic ink outlines, zero cel-shading, zero cartoon proportions, zero painterly brush strokes, zero text, zero captions, zero speech bubbles, zero UI bars, zero logos, zero watermarks, zero Gemini sparkles, zero lens flare stickers, zero premature spoilers.`

---

## 6. Canon & Spoiler Lock Matrix (`AI_BRIDGE/LOCKED_CANON.md`)

Every shot in Parts 0–4 MUST satisfy the exact progressive reveal rules below:

| Unit | Crate 09 Status & Knocks | Shard Color / State | Kareem & Tariq Reveal State | Mummy Escalation Lock | Special / Ending Rule |
|---|---|---|---|---|---|
| `P00` | Unmarked ancient dark iron box buried beneath Dahshur (NO `"CRATE 09"` stencil on ancient box); **3 slow knocks** after sealing. | Intact Heart Scarab (`P00-B04`), then shattered into 4 pieces (`P00-B07`). | ZERO modern cast (`Jashu`, `Nour`, `Tariq`, `Kareem`, `Khaled`) allowed. | ZERO mummies. | Flash-forward eclipse (`B01`), coronation (`B02`, 47 days prior), murder (`B05`). Modern transition (`B08-03`) shows sealed crate shadow only. |
| `L01` | Strictly sealed. **3 slow knocks** inside Crate 09 in hold (`L01-B03`/`B04`). Never opened. | None. | Tariq appears helpful/professional via radio; Kareem unseen offscreen barge owner. | ZERO mummies or wrapped hints. | End Q: *"Why is something knocking inside the box?"* |
| `L02` | Strictly sealed. **EXACTLY 1 isolated knock** during Nour's exterior scan (`L02-B08`). Never opened. | None. | Subtle hint only that Stone Recall can be incomplete (`L02-B05`/`B06`). **NO Kareem twist, NO Tariq betrayal.** | ZERO mummies, ghosts, or wrapped hints. | Erased faces on museum statues (`prop_museum_statue_erased.png`). End Q: *"Who wanted this king to be forgotten?"* |
| `L03` | Absent / stored safely at museum (`0` knocks). | None. | Manifest names Kareem's Nile barge; Tariq not implicated. | ZERO mummies. | Human Iron Wing guards only. End Q: *"Who is selling the king's secret tonight?"* |
| `L04` | Absent (`0` knocks). | **Shard 1:** Honey-amber translucent gemstone + gold-bronze winged scarab (`prop_shard_1.png`). | Kareem exhibits **genuine fear** of Nesu-Nakht's stone and flees; do not explain why yet. | ZERO mummies. | End Q: *"Why does Kareem fear this old stone?"* |
| `L05` | Absent (`0` knocks). | None. | Kareem's map leads to Bent Pyramid. | ZERO mummies. | Weight Shift mechanic on angled walls; hidden seal opened. End Q: *"What is hidden behind the stone wall?"* |
| `L06` | Absent (`0` knocks). | None. | N/A. | **Deep claw marks inside sealed rock ONLY** (`prop_claw_marks_wall_decal.png`). **ZERO mummies.** | Sand Warden stone/obsidian colossus boss. End Q: *"What is hiding deeper inside the tomb?"* |
| `L07` | Absent (`0` knocks). | None. | Khaled refuses bare Dahshur iron (personal fear unexplained). | ZERO mummies. | Cold-Weld at Red Dust Workbench; claw rubbings. End Q: *"Why is Khaled so afraid of the old iron?"* |
| `L08` | Absent (`0` knocks). | **Shard 2:** Luminous faceted cyan-turquoise crystal + gold-bronze (`prop_shard_2.png`), backwards Spell 30B. | Khaled silent on the room. | **Carved wrapped-figure mural ONLY** (`prop_wrapped_figure_mural.png`). **ZERO physical mummies.** | End Q: *"Why was this warning carved backwards?"* |
| `L09` | Absent (`0` knocks). | None. | Subtle Cairo funding clue; **DO NOT name Tariq as villain**. | ZERO mummies. | Controlled quarry turrets (`D06`). End Q: *"What are they building with this stone?"* |
| `L10` | Absent (`0` knocks). | None. | Subtle Cairo payment seal in gunship wreck (`D09`); **suspicion only, unproven**. | ZERO mummies. | Twin-ducted Gunship Rig boss + collapsing crane escape. End Q: *"Who sent this machine to guard the quarry?"* |
| `L11` | Absent (`0` knocks). | None. | **FULL false-memory reveal (`D05`):** Kareem saves Jashu from rockfall; 3-step Mind Room Lie Breaker proves echo altered to frame Kareem. | ZERO mummies. | Daylight Nile granite barge (`bg_l11_nile_barge_day.png`). End Q: *"Why did Kareem save the man he was chasing?"* |
| `L12` | Absent (`0` knocks). | None. | **Rashid SURVIVES (`D04`):** disarmed, captured alive by 3 freed workers. Confirms **Tariq funded gunship & signed kill orders (`D09`)**. | ZERO mummies. | End Q: *"How long has Tariq been lying to Jashu?"* |
| `L13` | Absent (`0` knocks). | None. | Rashid's warning hangs over Sinai camp; Khaled serves bitter tea. | **Vision ONLY:** golden banquet cup (`prop_vision_golden_cup.png`) + shadowy wrapped silhouettes in haze. **ZERO physical mummies.** | End Q: *"Why did Jashu see the golden cup?"* |
| `L14` | Absent (`0` knocks). | **Shard 3:** Cyan-turquoise crystal + gold-bronze (`prop_shard_3.png`) breaks ward. | N/A. | **FIRST PHYSICAL LINEN HUSK DEBUT** (`ref_linen_husk_master.png`) *only after* Shard 3 breaks ward. **NO Crawlers or Guardians yet.** | End Q: *"What else has woken up beneath the mine?"* |
| `L15` | Absent (`0` knocks). | **Shard 4:** Cyan-turquoise crystal + engraved bronze (`prop_shard_4.png`). | Dead cultists carry **Tariq's museum keycards** (`prop_keycard.png`). Kareem fights as guarded ally. | **Tomb Crawlers & Khopesh Guardians debut** alongside Linen Husks. | End Q: *"What will the Oath Stone show us?"* |
| `L16` | Absent (`0` knocks on Crate 09). **Oath Stone echoes exact 3-knock rhythm (`D02`).** | All **4 Shards** socketed in Oath Stone (`prop_oath_stone.png`). | Non-lethal Kareem duel; Kareem stands down. **Full 5-part Tariq betrayal truth** (drugged drink, altered memories, death order, framed Kareem, planted explosives); Tariq seals Jashu inside. | **Waking dead** close in around trapped Jashu inside summit cavern. | Nour & Kareem dig at west ridge (**rescue does NOT succeed yet**). **Exact ending question (`D07`):** `"Can Nour and Kareem save Jashu before the mountain closes?"` |

---

## 7. Master 14-Batch Execution Table (`Batch 01`–`Batch 14`)

Every numbered Google Flow batch contains `16–24` shots (strictly `<= 24` images per batch request under `1 shot = 1 primary generation slot`).

| Batch ID | Part File | Assigned Beats | Beat Count | Expansion Pattern | Target Shots (`<= 24`) |
|---|---|---|---|---|---|
| `Batch 01` | `CINEMATIC_STORYBOARD_PART0_PROLOGUE.md` | `P00-B01`..`P00-B08` | 8 | `3` shots/beat (`8 x 3`) | **24** |
| `Batch 02` | `CINEMATIC_STORYBOARD_PART1_ACT1_L01_L04.md` | `L01-B01`..`L01-B04`, `L02-B01`..`L02-B04` | 8 | `3` shots/beat (`8 x 3`) | **24** |
| `Batch 03` | `CINEMATIC_STORYBOARD_PART1_ACT1_L01_L04.md` | `L02-B05`..`L02-B09`, `L03-B01`..`L03-B03` | 8 | `3` shots/beat (`8 x 3`) | **24** |
| `Batch 04` | `CINEMATIC_STORYBOARD_PART1_ACT1_L01_L04.md` | `L03-B04`..`L03-B05`, `L04-B01`..`L04-B05` | 7 | `3` shots/beat, `4` on `L04-B04` (Shard 1 + Kareem flight) | **22** |
| `Batch 05` | `CINEMATIC_STORYBOARD_PART2_ACT2_L05_L08.md` | `L05-B01`..`L05-B05`, `L06-B01`..`L06-B02` | 7 | `3` shots/beat, `4` on `L06-B02` (Sand Warden fight) | **22** |
| `Batch 06` | `CINEMATIC_STORYBOARD_PART2_ACT2_L05_L08.md` | `L06-B03`..`L06-B04`, `L07-B01`..`L07-B05` | 7 | `3` shots/beat (`7 x 3`) | **21** |
| `Batch 07` | `CINEMATIC_STORYBOARD_PART2_ACT2_L05_L08.md` | `L08-B01`..`L08-B04` | 4 | `4` shots/beat (`4 x 4`: approach, Khaled silence, Shard 2 + backwards Spell 30B + mural, ending Q) | **16** |
| `Batch 08` | `CINEMATIC_STORYBOARD_PART3_ACT3_L09_L12.md` | `L09-B01`..`L09-B04`, `L10-B01`..`L10-B02` | 6 | `3` shots/beat, `4` on `L10-B02` (Gunship pit) | **19** |
| `Batch 09` | `CINEMATIC_STORYBOARD_PART3_ACT3_L09_L12.md` | `L10-B03`..`L10-B04`, `L11-B01`..`L11-B04` | 6 | `4` on `L10-B03`, `L11-B03`, `L11-B04` (Lie Breaker); `3` on others | **21** |
| `Batch 10` | `CINEMATIC_STORYBOARD_PART3_ACT3_L09_L12.md` | `L11-B05`, `L12-B01`..`L12-B04` | 5 | `5` on `L12-B03` (worker rescue + Rashid surrender + Tariq confirm); `3` on others | **17** |
| `Batch 11` | `CINEMATIC_STORYBOARD_PART4_ACT4_L13_L16.md` | `L13-B01`..`L13-B04`, `L14-B01`..`L14-B02` | 6 | `4` on `L13-B03` (golden cup vision); `3` on others | **19** |
| `Batch 12` | `CINEMATIC_STORYBOARD_PART4_ACT4_L13_L16.md` | `L14-B03`..`L14-B04`, `L15-B01`..`L15-B04` | 6 | `5` on `L14-B03` (Shard 3 + Linen Husk debut), `4` on `L15-B02` & `L15-B03`; `3` on others | **22** |
| `Batch 13` | `CINEMATIC_STORYBOARD_PART4_ACT4_L13_L16.md` | `L16-B01`..`L16-B04` | 4 | `4` shots/beat (`4 x 4`: summit 4-shard lock, Kareem duel, 3-knock Oath Stone, drugged cup truth) | **16** |
| `Batch 14` | `CINEMATIC_STORYBOARD_PART4_ACT4_L13_L16.md` | `L16-B05`..`L16-B08` | 4 | `4` on `L16-B05` & `L16-B06`; `5` on `L16-B07` (dead closing in + west ridge dig) & `L16-B08` (D07 finale) | **18** |
| **TOTAL** | **5 Part Files** | **`P00-B01`..`L16-B08`** | **86** | **2–5 shots/beat** | **285** |

---

## 8. Canonical 12-Field Shot Entry Schema

Every shot entry across Parts 0–4 MUST use this exact 12-field structure:

1. **Shot ID & Title:** `#### \`S1-<UNIT>-B<BB>-<SS>\` — \`[<SHOT_ROLE>]\` <Descriptive Title>`
2. **Parent Beat:** `<UNIT>-B<BB>` (`assets/comics/season_1/.../*.webp`) | **Role:** `<ESTABLISHING | TRAVEL_TRANSITION | BEAT_CORE | REACTION_REVERSE | TENSION_INSERT | GAMEPLAY_BRIDGE | CLIFFHANGER_FINAL>`
3. **Batch & Aspect:** `Batch <NN>` (`<slot>/<batch_total>`) | **Aspect Ratio:** `16:9` (`1` primary slot)
4. **Shot Type:** Cinematic framing label (`Wide Establishing`, `Medium Two-Shot`, `Over-the-Shoulder`, `Close-Up Reaction`, `Macro Insert`, `Low-Angle Action`, etc.)
5. **Camera / Lens:** Camera body, anamorphic focal length, aspect ratio, f-stop, camera angle & movement.
6. **Blocking & Action:** Exact spatial staging, eye-lines, body posture, and kinetic action.
7. **Lighting & Color Grade:** Key/fill/rim direction, practical light sources, color temperature contrast, atmospheric particulates.
8. **Mood:** Emotional register & pacing note.
9. **Destination Path:** `raw_art/cinematic_storyboard_16x9/<unit_folder>/<shot_id_lower>.png`
10. **Attached Scene/Prop Ref(s):** Verified `@panel_ref`, `@bg_ref`, and `@prop_ref` paths on disk.
11. **Attached Face-Lock Anchor(s) (`<= 4` char refs):** Verified Section 3 paths (`@jashu_face`, `@jashu_master`, etc., or `None — Ancient Cast anchored via @panel_ref` for `P00`).
12. **Immutable Character Consistency Block(s):** Verbatim fingerprint(s) from Section 3 + **Full Generation Prompt** (self-contained copy-paste prompt with `@` tags) + **Negative Constraints** (Section 5).
