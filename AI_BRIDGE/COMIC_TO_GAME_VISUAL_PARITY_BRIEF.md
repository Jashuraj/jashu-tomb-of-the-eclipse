# Comic-to-Gameplay Visual Parity Brief
**Project:** JASHU: TOMB OF THE ECLIPSE — Season 1: THE SECOND CROWN  
**Target branch:** `ai/season1-production`  
**Task:** T-033 — Match playable locations, props, characters and enemies to the approved novel/comic visual canon.  
**Status:** Phases A–C + Phase B reuse/retune **complete** (`user_approved: false`). See `COMIC_GAME_ASSET_CROSSWALK.md`, `COMIC_GAME_VISUAL_GAP_LIST.md`, and `VISUAL_REVIEW/t033_*.png`.

## 1. Non-negotiable goal

A player must never feel that a comic panel depicts one place and the playable level depicts a different place. The comic/novel and the game must read as the same production, the same geography, the same materials, the same props and the same character designs.

Treat the user's accepted novel manuscripts and accepted comic images as the **visual/story source of truth**. Existing runtime scenes must be brought into alignment with those references; do not redesign the comic images to fit generic placeholder levels.

This is a visual-parity task, not permission to rewrite story canon, level progression, combat rules or approved character designs.

## 2. First action: local inventory and reference audit

Before generating or replacing anything:

1. Inspect the local working tree and current branch. Work only on `ai/season1-production`.
2. Inspect whether the user's generated comic images have arrived in:
   - `assets/comics/season_1/level_02/` through `assets/comics/season_1/level_16/`
   - Use the existing scene IDs and filenames from the comic JSON/prompt pack (for example `opening_01.webp`, `stone_recall_mid_01.webp`, `ending_01.webp`).
3. Inspect the actual pixel content of every available comic panel and compare it with:
   - the matching reboot level scene and level data,
   - the current runtime background,
   - decorative/gameplay prop placements,
   - player/NPC/enemy sprite sheets and their metadata,
   - existing environment textures and parallax layers.
4. If the generated comic files are not yet present locally, record them as **not yet available for visual comparison**. Do not invent what they look like, and do not ask the user to re-upload assets they already placed in the project.
5. Create an evidence-based crosswalk for each level: `Comic panel ID → exact location/landmark → background layer(s) → prop asset(s) → character/enemy sprite(s) → runtime scene/node/data IDs`.

Do not mark a row visually matched just because the filenames sound similar. Compare the actual images and the game capture.

## 3. Existing asset inventory — reuse before asking for new art

The current GitHub branch already contains:

- **20 level/environment background images** in `assets/textures/backgrounds/`, including the L06 Sand Warden arena and L10 Gunship Rig arena backdrops.
- **A substantial prop library** in `assets/sprites/props/`: Crate 09, shards 1–4, Oath Stone, workbench, lever, cell switch, obelisk, stela, wall relief, sarcophagus, tomb doors, iron gates, chain, mine cart, metro train, shipping barrels, crane load, mooring bollard, brazier, lantern, signal relay, turret, traps, rubble and other story/gameplay objects.
- **Enemy/boss sheets** in `assets/sprites/enemies/`: Sand Warden, Gunship Rig, Rashid, Kareem, Linen Husk, Tomb Crawler, Khopesh Guardian, Scarab Swarm, smugglers, cultists, Iron Wing rifle/shield, breacher, flanker and grenadier.
- **NPC sheets** in `assets/sprites/npcs/`: Nour, Tariq/Khaled, hold workers and worker walk strip.
- **Jashu** uses the established player atlas in `assets/sprites/player/jashu_sheet.png` plus the separate ledge addon.

The runtime already has a data-driven decorative `props` loader and authored decorative placements from previous production passes. Do not create a second prop system or duplicate the existing 210 placements. Inspect current files first.

The inventory above is not proof that every item matches the final comic art. It is a reuse-first list; verify appearance, proportions, material, sprite key, state coverage and runtime use.

## 4. Visual continuity rules

### 4.1 Locations and backgrounds

- Match the architecture, silhouette, landmarks, stone/metal/wood materials, weather, lighting direction, palette and depth seen in the corresponding comic panels.
- The player must see a recognisable version of the same landmark in both the comic and gameplay: the same pyramid entrance, metro viaduct/train, auction barge deck, quarry cranes/obelisk blocks, Sinai standing stones, turquoise mine chamber, shrine doorway or Oath Stone summit.
- Where one level contains multiple spaces, use deliberate transition/variant plates for those spaces. Do not stretch one unrelated image across the entire route.
- Preserve the side-scrolling 2.5D composition and playable lane. Background landmarks must not contradict platform heights or route direction.
- Use layered parallax where appropriate: distant skyline/mountain/pyramid, midground architecture/large landmarks, and a restrained near layer. Keep gameplay-bearing props and collision geometry separate from decorative background pixels.
- Do not bake Jashu, Nour, enemies, HUD, text, subtitles, puzzle solutions, collectibles or gameplay hazards into a reusable level background.
- The full comic panel may be used as the matching comic/cutscene image. Do **not** simply stretch the panel into the gameplay background. Build/reuse the background layers and standalone props that make gameplay look like the same place.
- Reuse the existing environment textures when they genuinely match. If the comic reveals a mismatch, generate a replacement/extension rather than retaining a wrong image solely because it already exists.

### 4.2 Props and landmarks

- Each important comic prop must have a matching in-game asset or a documented substitute approved by the visual audit.
- Match silhouette, scale relationships, material, wear, colour, orientation and placement. A wooden crate in a comic must not become a metal sci-fi box in gameplay; the Oath Stone, shards, keycard, cup, workbench, obelisk, winch/cable and prison lever must be recognisable.
- Prefer the existing `assets/sprites/props/` source. Reuse the same texture/resource across all matching views; do not create near-duplicates for the same object.
- Keep decorative props non-colliding unless they are explicitly gameplay-bearing. Never change collision dimensions simply to make a screenshot look right.
- Do not add text/labels to artwork. Runtime UI handles readable text.

### 4.3 Characters, enemies and animation

- Jashu's primary face authority remains `JASHU EXACT.png`; outfit/body authority remains `Asset 04 — Jashu, the explorer.png`. Reuse the current player sprite atlas and its approved mappings. Do not replace the atlas, remove or remap wall-run, or generate a new random Jashu.
- Nour, Tariq, Khaled, Kareem, Rashid, workers and enemies must use their existing approved visual references and sheets whenever they match.
- Match silhouette, costume, face/hair/beard, body proportions, weapon/prop, colours and animation stance to the novel/comic reference. No redesign or generic stand-ins.
- Check actual frame usage in runtime, not only metadata. Idle, locomotion, attack, telegraph, hit, death, talk, surrender/stand-down and ally animations must not silently fall back to an unrelated pose.
- Keep the enemy debut lock exact: L06 claw marks only; L08 wrapped mural only; L13 wrapped shadows in Jashu's vision only; L14 first physical Linen Husk; L15 Tomb Crawler and Khopesh Guardian; L16 waking dead. Never add a physical mummy early.
- Keep Rashid alive and empty-handed after his L12 capture. Keep Kareem alive and empty-handed after his L16 stand-down. Never use their death frames for these beats.

### 4.4 Chroma/green-screen assets

Green-screen sheets are for **isolated characters, enemy sprites or standalone props**, not for background panoramas.

- Prefer clean transparent RGBA PNG when the generator can produce reliable alpha.
- Otherwise use a perfectly flat `#00FF00` background; no green reflections, shadows, floor planes, text, glow spill or watermark. Keep a clear gap between the silhouette and image edge.
- Use the exact grid, cell size, baseline, facing direction, padding and animation order specified by the existing runtime metadata. Do not invent a grid or baseline.
- Every cell must contain one complete subject with consistent scale and locked identity. No contact-sheet labels, borders, frame numbers, captions or multi-subject collages.
- Background plates are generated as actual environments in the project's cinematic painted style, with no green screen.

## 5. Canonical level/location checklist

Use these story locations and panel details as the comparison checklist. The actual approved panels decide exact framing and colour:

| Level | Canonical place | Visual landmarks / must-match objects |
|---|---|---|
| L01 | Alexandria Harbor — Pier Nine | rain-wet docks, barge, cargo, sealed Crate 09, crane loads, extraction van |
| L02 | Cairo Museum — Hall of Erased Faces | museum stone, archive/storage wing, erased-face statues, sealed Crate 09 |
| L03 | Cairo Metro — Night Viaduct | elevated rails, moving train/train roof, signal cabin, service platforms, switchyard |
| L04 | Nile — Auction Ship | ship decks at different heights, rigging, cargo hold, winch gallery, Shard 1 |
| L05 | Bent Pyramid — Bent Passage | bent limestone corridors, slanted stone ribs, weighted blocks/counterweight route, pressure plates |
| L06 | Bent Pyramid — Sand Warden arena | twin-door threshold, sand-choked columns, broken statues, arena perches, claw marks only |
| L07 | Desert Camp — Red Dust Workbench | canvas tent, brazier, kettle/tea, bedroll, tool rack, workbench, wrapped old iron |
| L08 | Red Pyramid — Forty-Three Degrees | red limestone, backwards warning wall, wrapped-figure mural only, heat/sand, Shard 2 |
| L09 | Aswan Quarry — Unfinished Obelisk | unfinished obelisk, cut granite blocks, cranes/pulleys, quarry carts, turret lanes, funding clue |
| L10 | Aswan Quarry — Iron Wing Down | Gunship Rig, rotor/spotlight, crane/chain, power cabinet, granite cover, wreckage and collapse route |
| L11 | Pink Granite Nile Barge — Pink Stone Echo | pink granite cargo, wet deck, winch cable, river rail, rockfall rescue, Mind Room memory fragments |
| L12 | Granite Prison — Captain's Decree | worker cells, iron gates, cell lever, guard/captain platform, dropped sabre, freed workers |
| L13 | Sinai Forest of Stones — Bitter Cup | standing stones/stelae, campfire, kettle, ordinary cup; golden banquet cup and wrapped shadows in vision only |
| L14 | Turquoise Mines — First Alphabet | mineral veins, timber supports, ore/cart, glyph chamber, ward lock, Shard 3, first Linen Husk |
| L15 | Inner Turquoise Shrine — Broken Seal | cracked shrine doorway, turquoise floor seals, ritual basins, Tomb Crawlers, Khopesh Guardians, Shard 4, Kareem ally |
| L16 | Oath Stone Summit — The Oath Stone | storm/eclipsed summit, four shard sockets, Oath Stone, cave mouth, collapse rock, west-ridge rescue, waking-dead silhouettes |

## 6. Recommended visual pipeline — avoid waste and visual drift

**Phase A — Reference lock:** inventory and visually inspect all available generated comic panels; freeze the approved panel IDs/versions as references. Build the level-by-level crosswalk.

**Phase B — Reuse and retune:** for each level, first test the existing background/prop/enemy art in the runtime camera. Retune layout, scale, material/lighting overlays and parallax. Reuse assets when they genuinely match.

**Phase C — Gap list:** output a prioritised missing-asset list with exact filenames, dimensions, grid/baseline (for sprites), reference panel IDs, intended runtime consumer and why the current asset fails. Classify each as:
- A: must generate to achieve visual identity,
- B: can be solved by reusing/retuning existing art,
- C: optional polish.

**Phase D — User-generated art:** only after the gap list is approved, prepare exact Google Flow/Nano Banana prompts for the A-priority gaps. For each prompt specify which existing character/prop references to attach, what controls identity, output dimensions, grid, green/transparent background requirement and exact local destination path. Do not ask the user to generate assets already present in the repository.

**Phase E — Godot integration:** Antigravity imports/optimizes approved art, updates resource metadata, wires assets to the current reboot scenes and data, and checks camera/depth/parallax/collision. Never replace gameplay collision with artwork pixels.

**Phase F — validation:** produce before/after captures for every level showing the matching comic panel and in-game frame together. Run resource/scene tests and PC/Android smoke checks. Record real runtime evidence, not just import success.

## 7. Deliverables and acceptance gate

Antigravity must:
1. Create/update an evidence-based `AI_BRIDGE/COMIC_GAME_ASSET_CROSSWALK.md` with one section per level and panel IDs.
2. Create/update `AI_BRIDGE/COMIC_GAME_VISUAL_GAP_LIST.md` with only genuine missing/mismatched assets.
3. Update this brief and `TASK_QUEUE.md` with task status, commit and evidence.
4. Keep all current working mechanics and campaign progression intact. No changes to story canon.
5. Provide 4 runtime captures per level where possible: opening/location identity, signature prop/mechanic, encounter, ending/story location. Include a paired comic reference when available.
6. Document missing reference images honestly. Do not claim a visual match when the panel file is unavailable.
7. Keep `user_approved:false` until the user reviews the visual result.

## 8. Protected boundaries

- Work only on `ai/season1-production`.
- Preserve `gl_compatibility`, Android/Web constraints and existing working 2.5D controller/combat.
- Do not replace or regenerate Jashu's established player atlas; preserve wall-run exactly.
- Do not regenerate existing enemy/prop/NPC sheets unless the crosswalk proves a specific visual or animation gap.
- Do not run a broad asset generator over hand-authored data.
- **D08 remains absolute:** never open, read, edit, format, restore, migrate, rename, stage or commit `data/levels/s1_l02.json`. Do not confuse it with reboot level data.
