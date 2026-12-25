# Season 1 Campaign Production Blueprint
**JASHU: TOMB OF THE ECLIPSE — THE SECOND CROWN**  
**Target:** `ai/season1-production`  
**Status:** User-authorized production direction; chapters remain provisional until full runtime and user playtests.

## 1. Production goal and problem statement

The user has played through the campaign and reports being able to clear all levels in roughly five minutes. Treat this as a critical pacing, encounter-depth and progression failure—not as a request to inflate enemy health. The reboot JSONs and `LEVEL_STATUS.json` still describe L03–L16 as provisional. The current 2.5D campaign has many useful mechanic hooks, but several chapters still feel like short linear blockouts, with generic box geometry, sparse enemy grammar, repeated reward templates, no authored decorative-prop layer, absent L03–L16 VO, and reused explore/combat music.

**Desired outcome:** a properly paced action-adventure campaign with purposeful location dressing, memorable routes, rising challenge, optional discoveries, varied combat, boss/set-piece mechanics, responsive animation, story dialogue with temporary VO, distinct soundscapes and clear progression.

**First-play time targets (measure and tune; do not pad):**
- L01–L02 onboarding chapters: approximately 8–12 minutes each after controls are understood.
- Standard chapters L03–L05, L08–L09 and L11–L15: approximately 10–15 minutes each on a first clear.
- Boss/set-piece chapters L06, L10 and finale L16: approximately 12–18 minutes each.
- L07 and L13 are intentional recovery/story chapters: approximately 7–10 minutes, with a real mechanic or optional discovery rather than filler.
- Skilled repeat runs can be faster. A first-time player must not clear the entire 16-level campaign in five minutes. Do not force players to wait for timers; add meaningful decisions and authored content.

Measure first-clear time, repeat time, deaths, damage, enemy time-to-kill, optional content completion, checkpoints used, time spent in combat/traversal/puzzles, and reasons for death. Run normal first-play and expert speedrun passes.

## 2. Difficulty curve — overall rising, fair, with planned breathers

Use a 1–5 internal design rating, not a player-facing badge.

| Chapter | Target | Design pressure | Skill purpose |
|---|---:|---|---|
| L01 Rain on Pier Nine | 1.0 | Onboarding action set-piece | Movement, first combat, hazards, carry/drop crate conflict and timed extraction |
| L02 Hall of Erased Faces | 1.3 | Exploration/puzzle | Observation, Stone Recall, museum route, one isolated knock |
| L03 The Night Viaduct | 1.7 | Chase/traversal | Train roof timing, ledges/chains, signal control |
| L04 The Auction Ship | 2.0 | Combat/cargo puzzle | Vertical ship traversal, moving rigging, shard pressure |
| L05 The Bent Passage | 2.4 | Weight Shift/hazard puzzle | Use the new power in an understandable route, then combine with hazards/combat |
| L06 The Sand Warden | 2.9 | Boss skill check | Telegraphs, punish windows, phases; no mummy |
| L07 The Red Dust Workbench | 1.9 | Recovery/crafting | Cold-Weld tutorial, Nour/Khaled/Jashu story; controlled breather |
| L08 Forty-Three Degrees | 3.0 | Clue/hazard/ambush | Reversed warning, route puzzle, pressure without physical mummy |
| L09 The Unfinished Obelisk | 3.3 | Vertical quarry/turret lanes | Traversal, lever routing, telegraphed turret lanes |
| L10 Iron Wing Down | 3.8 | Multi-phase environmental boss | Crane, chain, power, cover, gunship patterns and collapse escape |
| L11 Pink Stone Echo | 3.5 | Memory puzzle/rescue | Three-step Lie Breaker; combat audio and action recede during reveal |
| L12 The Captain's Decree | 3.7 | Prison breakout/non-lethal duel | Lever, worker route, Rashid duel and living capture |
| L13 The Bitter Cup | 2.8 | Atmospheric traversal/vision | Recovery after L12, meaningful Sinai route, golden-cup vision only |
| L14 The First Alphabet | 4.0 | First supernatural encounter | Glyph logic, staged first Linen Husk reveal, mine escape |
| L15 The Broken Seal | 4.4 | Multi-chamber combat/companion | Combine learned traversal and powers; Kareem assists safely |
| L16 The Oath Stone | 4.8 | Non-lethal duel/betrayal/collapse | Hardest fair Kareem duel, exact three knocks, five truths, seal and cliffhanger |

### How difficulty must grow

- Teach each new mechanic on a safe surface, test it in a low-risk encounter, then remix it with a previously learned mechanic.
- Increase enemy combinations, attack patterns, recovery windows, verticality, traversal precision, route choices, hazard sequencing and resource pressure—not just HP.
- Introduce enemy roles separately before combinations. For example: melee alone, then shield + flanker, then sniper + cover, then grenadier forcing movement.
- Do not create overlapping unavoidable sniper lines, spawn-kills, invisible floor damage, one-frame parries, surprise damage behind dialogue UI or untelegraphed moving hazards.
- Every hazard gets a visual warning, distinct audio warning, active window, damage zone, recovery gap, safe route and regression test.
- Bosses need readable phase changes, active patterns, punish windows, environmental response and a clear defeat/surrender condition. Avoid health sponges.
- Place ammo/healing before difficult fights when players can reasonably reach it. Make optional caches useful but not mandatory.
- Place checkpoints before a long challenge or after meaningful progress, never inside an active hazard or immediately before an untelegraphed ambush.
- Add one optional risk/reward route per action chapter: upper catwalk, hidden cache, inscription, treasure room, alternate safer path or shortcut. Reward with coins, ammo/healing, journal evidence or upgrade material.
- L07 and L13 are intentional lower-combat chapters; retain route/puzzle/story engagement so they do not become empty corridors.
- Do not use timers as the primary means of extending gameplay. Timers are set-piece pressure, not a substitute for content.

## 3. Required shared systems

### 3.1 Data-driven decorative prop placement

Current `S1RebootLevelBase` loads floors/walls, traversals, gates/levers/puzzles, mind rooms, traps, checkpoints, pickups, NPCs, enemies and exit markers. It does not expose a general decorative `props` list. Add an additive, validated prop builder before authoring dozens of placements.

Suggested schema (adapt to established project conventions):
```json
"props": [
  {
    "id": "MetroSignalCabinet_A",
    "asset": "res://assets/sprites/props/prop_signal_relay.png",
    "position": [80.0, 0.9, -1.2],
    "scale": 0.006,
    "rotation_degrees": [0.0, 0.0, 0.0],
    "depth_layer": "midground",
    "flip_h": false,
    "collision": false
  }
]
```
Requirements:
- Only load validated `res://` resources. Warn on missing assets and duplicate IDs.
- Default decorative items to no physics/collision. Gameplay-bearing objects remain explicit interactables/hazards; never give a decorative sprite an accidental collider.
- Support transform, scale, optional flip, render/depth layer, visibility/shadow settings and stable ID. Keep `gl_compatibility` support.
- Ground props naturally, maintain the authored 2.5D plane and correct depth. Prevent floating sprites, Z-fighting and wrong baseline.
- Do not obscure player/boss/NPC silhouettes, target reticles, prompts, puzzle runes, hazard telegraphs, platform edges or exit landmarks.
- Add parse/resource tests and runtime screenshot evidence. A JSON declaration alone is not acceptance.

Reuse the existing art inventory first: `prop_metro_train.png`, `prop_signal_relay.png`, `prop_climb_chain.png`, `prop_crane_container_load.png`, `prop_shipping_barrels.png`, `prop_mooring_bollard.png`, `prop_hanging_lantern.png`, `prop_workbench.png`, `prop_brazier.png`, `prop_mine_cart.png`, `prop_obelisk.png`, `prop_stela.png`, `prop_wall_relief.png`, `prop_pressure_plate.png`, `prop_mirror_plate.png`, `prop_sarcophagus.png`, `prop_tomb_door.png`, `prop_tomb_arch_exit.png`, `prop_turret.png`, `prop_boulder.png`, `prop_rolling_boulder.png`, `prop_wood_support.png`, `prop_cell_switch.png`, `prop_lever.png`, `prop_iron_gate_side.png`, `prop_oath_stone.png`, `prop_keeper_flame_statue.png`, `prop_loot_chest.png`, `prop_ancient_crate.png`, `prop_crumbling_slab.png`, `prop_pendulum_blade.png`, `prop_spike_trap.png`, `prop_steam_vent_pipe.png`. Inspect each asset's real proportions before setting scale.

### 3.2 Animation completeness and actual runtime coverage

Build a matrix for every player state and NPC/enemy/boss animation used in every chapter. For each action, record requested state, actual sprite animation, frame count, FPS, facing, loop/one-shot, end-state and sound cue. Test keyboard and Android touch.

- The shared Jashu atlas already includes idle, run/walk, jump, fall, lane_hop, wall_run, shoot_aim, parry, slash_1/2/3, dodge, death, stone_recall_kneel, mind_cast and hurt. Do not request duplicates. Preserve the existing wall_run art/mapping/FPS exactly.
- The ledge controller can load a separate companion atlas for ledge_grab, ledge_hang, shimmy_left/right, pull_up, drop and corner-transfer. Without it the code falls back to reused single poses. Check local `raw_art/user_generated_s1/jashu_ledge_addon_sheet.png` first; import with its matching metadata if present. If absent, leave this as an exact asset dependency rather than claiming finished animation.
- `hold_worker_sheet_meta.json` has idle/warn but no walk. Check `hold_worker_walk_sheet.png` in the local drop folder. Import if present; otherwise keep a clear missing-art item. Do not let workers slide while the game implies they walk.
- Rashid/Kareem surrender: inspect the local `boss_rashid_surrender_strip.png` and `boss_kareem_surrender_strip.png`. Import if present. They must release weapons, remain alive and never play death frames.
- Speaker NPCs Nour, Tariq, Khaled, Kareem, Hold Worker and Quarry Workers need talk animations bound to dialogue start/end and the matching speaker; restore idle after the line and on scene teardown.
- Enemy sheets need appropriate idle, locomotion, attack anticipation/active/recovery, hurt/stagger and death/non-lethal surrender states.
- Fix state transitions that set `current_state` but fail to play an animation because the SpriteFrames key is missing. Do not leave the previous pose displayed without a test failure or warning.
- Add animation tests and real runtime captures. Do not treat an animation existing in metadata as proof it plays at the correct moment.

### 3.3 Dialogue, VO, ambience, SFX and music

The existing 14 unique L03–L16 ambience loops and 50 one-shot SFX were already generated and headless resource-tested in T-015. Do not regenerate duplicates or call the ambience pack a finished score. Live PC/Android audition remains open.

**Confirmed dialogue gap:** `S1RebootLevelBase._update_story_beats()` currently calls `DialogueManager.show_line(speaker, line, "", mode)` for data-driven beats. Subtitles appear, but the story beat supplies no voice file. L03–L16 VO is recorded as not started.

Implement:
- One `data/season_1_reboot/dialogue/voice_manifest.json` (or equivalent) mapping every story beat ID to exact speaker, exact subtitle, temporary VO path, locale/voice profile, duration and status.
- Use free/local TTS tools only (D10). Generate separate temporary files with consistent distinct speaker profiles for Jashu, Nour, Tariq, Khaled, Kareem, Rashid, workers, narrator and Oath Stone. No paid API/credits.
- Preserve exact subtitles and canonical wording. Do not rewrite lore lines silently. Label generated audio as TEMP VO, not final cast performance.
- Normalize loudness, remove leading/trailing silence, check clipping, pronunciation, duration and subtitles/voice alignment. Use `show_line(..., vo_path, mode)` or the DialogueManager clip system so VO actually plays.
- Bind the correct NPC talk animation to dialogue_started/dialogue_ended; duck music/ambience under important lines and restore smoothly. Prevent overlapping VO, double-triggered beats and premature scene transitions.
- If local TTS for a voice is unavailable, use the subtitle and authored vocal reaction/foley and list the exact line as missing. Do not use one generic voice for every character and call it complete.
- Use T-015 event SFX exactly at real interactions: metal/wood/stone footsteps only on grounded contact, ledge catch/mantle/chain, lever/gate start-stop, puzzle rotate/lock, shard, hazard warning before hit, boss telegraph/phase/stagger, surrender/disarm, collapse and reveal.
- Audit music IDs. Known problems: L05/L08/L09/L13 combat reuse L01 harbor combat; L11 combat reuses L04 auction combat; L12 exploration uses Sinai cliff score; L03/L07/L10/L14/L15/L16 need better exploration/combat contrast. Create distinct original temporary explore/combat/boss stems for missing slots using free/local tools, or deliberately map a fitting existing track with a documented reason. Ambience is not score.
- Preserve knock rules: L01 exactly three Crate 09 knocks; L02 one isolated knock; no Crate 09 knocks L03–L15; L16 Oath Stone exactly three knocks. The dedicated L16 three-knock sound is L16-only.

## 4. Level-by-level production and prop plan

Coordinates below are visual anchor suggestions based on current reboot JSON feature positions. They are not collision instructions. Adjust for actual camera and geometry; props must be grounded and must not block gameplay.

### L01 — Rain on Pier Nine
Preserve the seven-zone authored route: dock traversal, first four-guard combat, barge alarm chase, cargo hold/Crate 09, chief + flanker encounter, crate carry/drop and van extraction. Keep the rainy Alexandria dock mood.
- Dress pier edges with mooring bollards, shipping barrels, rust containers, rope posts and dock lamps. Crane loads overhead must cast readable warning shadows. Use blast shutter/cargo gate at hold transition, one warm lamp around Crate 09, stern cover/railings and extraction van lamps.
- Verify all player animations used: run, jump/fall, shoot, slash combo, parry, dodge, carry, drop, hurt, death and gun target lock. Crate carry pose should show a believable grip and clear silhouette.
- **Critical bug:** `scenes/interactables/level_exit_van.gd` sets its one-shot `_done=true` before the L01 callback verifies the crate. If the player enters the van area too early, delivery is rejected but the trigger is permanently consumed. Fix it so the trigger stays retryable and checks readiness while the player remains inside. Regression order: kill all final enemies → enter van without Crate 09 (reject) → retrieve/pick up crate → deliver while overlap remains (must complete L01, persist save and transition to reboot L02). Also test crate carried on entry, crate within 6m, crate more than 6m away, and exactly-once completion/save. Never teleport Crate 09; preserve single-instance and safe-drop rules.
- Add assertions for final enemy count, crate state, six-metre check, van overlap, save/resume and L02 transition. Do not let the 2:15 extract timer replace real chase/action.

### L02 — Hall of Erased Faces
Keep the Cairo Museum archive, Nour's scan of the *outside* of sealed Crate 09, erased-face statues, damaged lift/power line, WallRun, Stone Recall Mind Room, Keeper Flame and exit to L03.
- Dress with marble flooring, pillars, sconces, erased-face statue plinths, empty name plates, brass rope barriers, evidence tables and the existing museum assets/textures. Keep erased faces visible.
- Fix known dialogue/hang prompt overlap. Keep exactly one isolated knock, subtle Kareem clue and zero physical mummy presence. Do not open Crate 09 or imply knowledge of its contents.
- Add temporary VO and Nour/Jashu/Tariq talk animation without altering story meaning. Preserve current wall-run mechanic/art.

### L03 — The Night Viaduct (Cairo Metro)
Current anchors: ledge x20, chain x23.8, sparks x28, enemies x24/48/54/89, unstable roof/falling hazard around x64–71.5, signal lever x80, gate x96, checkpoints x21/72.
- Props: train cars/roof silhouette mid-route; concrete pier columns; overhead cables; signal relay at lever x80; utility cabinets, warning strobes, rail debris, maintenance ladder and broken station sign.
- Gameplay: calm approach teaches moving train/roof timing; isolate first enemy; combine shield + raised rifle with cover mid-route; final section becomes a moving-train/viaduct chase under timed hazards. Make lever access require traversal, and add optional upper maintenance catwalk cache/lore.
- Audio: train rumble/whoosh increases during chase, rail footsteps, chain tension, lever clunk, warning beacon before sparks/falling stone, ricochets; transition from exploration to chase/combat score. Current explore/combat ID is the same; fix.
- Difficulty 1.7. No mummies; no Crate 09 knocks.

### L04 — The Auction Ship (Nile)
Current anchors: rigging ledge x28 and chain x31.6; unstable planks x45.8/x83.8; pendulum x64; cargo lock x88.5; vault gate x92; Kareem x108; Shard 1 x102; guards around x30/58/70.
- Props: ship wheel, hanging lanterns, ropes/rigging, mooring bollards, barrels, auction carpet, cargo nets, crane load and locked vault shrine pedestal. Frame Shard 1 and Nesu-Nakht tag as a lit reveal; stage Kareem's escape path.
- Gameplay: three real deck elevations; cargo weight/pulley interaction changes a lift/bridge/counterweight route; puzzle clues sit beside their mechanism. Combat: breacher under cover, flanker on upper deck, shield at vault. Add readable wet-plank hazards and optional rigging route.
- Audio: hull creak, wood steps, rope/chain, cargo, glyph lock, shard stinger, water/wind; distinct combat/explore tracks. Difficulty 2.0.

### L05 — The Bent Passage (Dahshur)
Current anchors: ledge x38, chain x62, spikes x30, pendulum x66, unstable slabs x80/83.2/86, lever x98, seal gate x108; enemies x22/58/94. Existing file has no actual puzzle despite this being the Weight Shift chapter.
- Props: corbelled limestone ribs, slanted beams, weighted blocks, scale pans, pressure plates, wall sconces, dust panels and sealed chamber door. Cluster blocks around power mechanic.
- Gameplay: create a real Weight Shift puzzle: demonstrate normal state, activate Weight Shift to alter a block/counterweight/platform, use the result to make a safe route, then use lever as a confirmation/override—not as the whole puzzle. Only after a safe teach should spikes and pendulum be combined. Add optional upper passage and inscription.
- Audio: stone grind, weight-shift resonance, sand steps, pressure plate, spike warning, pendulum, slab fall, seal opening. Replace L01 harbor combat reuse. Difficulty 2.4. No physical mummy.

### L06 — The Sand Warden (boss arena)
Current: boss x54; perches x35/x70; entry spikes x14; two checkpoints x22/82.5; three walls; only one boss and one entry hazard.
- Props: twin-door threshold, sand-choked columns, broken statues, visible arena perches, brazier/relief and claw-mark wall. No mummy/sarcophagus-opening reveal.
- Gameplay: three phases: shield slam telegraph/dodge-deflect learning; sweeping/thrust/ground wave using arena width; stagger/weak-point vulnerability with readable recovery. Boss impacts affect dust/loose blocks/sand gust. Recovery checkpoint outside arena. Do not inflate HP.
- Audio: arrival breath/roar, armor drag, telegraph, heavy slam, stagger, sand burst, phase transition. No mummy sounds. Difficulty 2.9; aftermath is only claw marks in sealed rock.

### L07 — The Red Dust Workbench (camp)
Current: Nour x22, workbench puzzle x42, Khaled x58, enemies x66/84, checkpoints x20/62. Same explore/combat track and mostly one flat floor.
- Props: canvas tent, brazier, bedroll, pot/kettle, repair workbench, tool rack, lantern, supply crates, wrapped iron fragment and map board. Compose a hub triangle between Nour, bench and Khaled.
- Gameplay: walk-and-talk stakes; Cold-Weld visibly repairs a broken bridge/lever/weapon component to open a safe optional cache/traversal. One safe optional combat trial at most, only if it supports the tutorial. Keep L07 a breather after L06, not a random gauntlet.
- Dialogue: distinct Nour/Khaled/Jashu temp VO, with talk animations. Audio: wind, canvas, fire, tools, metal cooling, Cold-Weld hum, kettle. Use reflective camp score. Difficulty 1.9.

### L08 — Forty-Three Degrees (Red Pyramid)
Current: ledge x32, spikes x25, blades x68/x82, shard 2, enemies x45/85/96, checkpoints x20/88. No puzzle; combat reuses L01 harbor track.
- Props: red stone reliefs, backwards mural wall, sand drifts, sealed vents, hanging chain, pyramid frames, dust plumes and glyph plates. Clue landmark must be visible before puzzle.
- Gameplay: make the reversed warning useful to decode a safe path/disable trap. Add readable heat/sand pressure cycles and sheltered recovery nook. Escalate brute → grenadier forcing movement → visible high-perch sniper. Keep mummy mural-only.
- Audio: heat/wind, sand slide, reversed-glyph whisper/stinger, trap warnings, stone lock and shard. Bespoke red-pyramid combat track. Difficulty 3.0.

### L09 — The Unfinished Obelisk (Aswan Quarry)
Current: lever x28 controls turret x52/x86, ledge x36, chain x40.5, boulder x74, enemy breacher x68/shield x92/rifle x98, checkpoint x20/64, funding clue around x62.
- Props: obelisk segments, cut-block stacks, crane rail, chain winch, pulleys, quarry carts, scaffolds, turret housings, stone dust and subtle Cairo funding seal integrated into freight label/metal plate.
- Gameplay: teach single turret lock warning; later introduce second offset lane plus vertical option. Lever disables first turret; use cover/chain/ledge to cross remaining lane. Add a quarry-cart/counterweight interaction opening an upper reward route. Enemies should exploit cover/turret lanes, not stand in unavoidable fire.
- Audio: chain load, crane creak, turret servo, warning beep before shots, stone cut, boulder roll, radio interference. New Aswan quarry combat score. Difficulty 3.3. No physical mummy.

### L10 — Iron Wing Down (Gunship Rig)
Current: boss x52, lever x20.5, ledge x30.5, chain x35, cover walls x36/58, turret x47, pylon x76, five unstable slabs and collapse hazards x89/96.5/103.5; checkpoints x17/81. Explore/combat use same quarry track.
- Props: gunship/rotor silhouette from existing boss asset, support cables, crane winch, power cabinet/cable path, granite cover, quarry chain, wreckage and warning lamps. Let player see the gunship before entering arena.
- Gameplay phases: rotor pass/spotlight telegraph; exposed weak-point window; disable support turret/power node; boss changes altitude/attack lane; damage window depends on using cover/traversal, not standing still. Defeat begins authored collapsing escape using existing falling-X route with readable warnings and chain/ledge route. Reposition checkpoint before boss or before escape, never inside active attack.
- Audio: distant engine approach, rotor Doppler, chain tension, target lock, cannon bursts, ricochet, boss hit/phase, explosion, collapse. Dedicated Gunship Rig score and transition. Difficulty 3.8. Keep Gunship Rig, don't transplant legacy L13.

### L11 — Pink Stone Echo (Pink Granite Barge)
Current: ledge x24.5, chain x31.5, falling blocks x38/x70, Kareem x74, Mind Room x84 with EchoSealGate, checkpoints x16/77, enemies across x29/48/66/102. Combat reuses L04 auction score.
- Props: pink granite slabs, barge rail, ropes, winch, cargo, timber braces, fractured bulkheads, broken crane and distinct memory-echo stone. Kareem rescue staging must read clearly.
- Gameplay: evidence and traversal opening; Kareem actively protects Jashu during rockfall; each of three Mind Room clues is interactive with a visible consequence. Thin combat/ambience under Lie Breaker; gate opens only after the lie is broken. Enemy pack cannot interrupt reveal.
- Dialogue/animation: Kareem rescue/talk, Jashu mind-cast, exact subtitles + temp VO for each clue. Audio: Nile hull, falling rock, granite scrape, rescue cue, memory stinger. Barge combat score. Difficulty 3.5.

### L12 — The Captain's Decree (Granite Prison)
Current: lever x22, spikes x14.5, two gates, checkpoints x18/38, workers x26/29/31.5, Rashid boss x64; three floors, 3 walls, no authored chain/ledge/wall-run. Explore track is Sinai cliff; combat uses generic finale duel.
- Props: prison bars/cell doors, chain anchors, guard post, weapon rack, workbench/tools, rubble, yard cover, switch lever and captain platform. Clearly show route from lever to workers' cell and yard.
- Gameplay: lever releases workers; workers form up and follow waypoints using real walk frames (no frozen-sprite tween). Player uses cover/traversal to open prison approach, then has a non-lethal Rashid duel; workers visibly disarm/capture him alive in a framed beat. Preserve Rashid's survival and Tariq warning.
- Audio: chain release, gate, cell chatter, worker rally, sabre/pistol disarm/drop, surrender, Tariq warning; distinct prison exploration and Rashid duel score. Difficulty 3.7.

### L13 — The Bitter Cup (Sinai Forest of Stones)
Current: Khaled x14, stelae x22/46/74, ledge x36, falling stone x62, pendulum x86, sniper/scarab/grenadier x38/66/86, checkpoints x16/68. No puzzle/lever. Combat reuses L01 harbor score.
- Props: standing stones/stelae, weathered cup, small fire/tea kettle and cloth wraps. Golden banquet cup is a vision effect/light layer—not a physical mummy or enemy. Use stelae as navigation landmarks.
- Gameplay: breath after L12 but no dead corridor. Add a route involving line-of-sight between stones, wind shelter and a readable timing hazard; optional inscription cache; human enemies support tension without interrupting vision.
- Audio: kettle/tea, cup contact, forest wind, sand/brush steps, low dream shimmer, return-to-reality cue. No mummy vocals. New Sinai combat score only if encounter requires it. Difficulty 2.8.

### L14 — The First Alphabet (Turquoise Mines)
Current: puzzle BIRD→CROWN→SEAL x34, gate x40, shard3 x74, first physical Linen Husk reveal x76, enemies x86/108, boulder x96, checkpoints x20/66.
- Props: timber braces, mine-cart tracks/cart, ore baskets, turquoise mineral veins, glyph plaques/tablet, ward locks and rope supports. Frame the first Husk chamber clearly.
- Gameplay: teach alphabet clue before puzzle; ward break triggers controlled camera beat and first physical Husk. Give a short reaction window before first attack. Escalate one-on-one, then two-threat combat and escape hazard. Introduce supernatural attacks before combining with boulder timing.
- Audio: mine creaks, cart, glyph resonance, ward snap, reveal silence → Husk emergence, linen drag and warning. Distinct L14 combat score. Difficulty 4.0. First mummy only here.

### L15 — The Broken Seal (Inner Turquoise Shrine)
Current: crawler x42, Khopesh x86, crawler x96, Kareem ally x14, chain x63/ledge x68, fumes x30/x76, spikes x46, shard4 x104, checkpoints x18/61. No puzzle/lever/gate; same explore/combat track.
- Props: shrine pillars, reliefs, sarcophagus niches, ritual basins, turquoise floor seals, offering tables, broken gate, sconces and prominent shard altar. Optional chambers need a safe return path.
- Gameplay: three chambers—crawler pressure/low route, Khopesh spacing challenge, then coordinated encounter with Kareem assisting. Add a genuine shrine lock/keycard/glyph interaction linked to museum keycards; not a random press prompt. Kareem must not block Jashu, hurt him or steal enemy target lock. Stage Shard 4 and pickup.
- Audio: crawler movement, Khopesh windup/sweep, Kareem ally cue, fumes warning, gate unlock, shard pickup; separate explore/combat score. Difficulty 4.4.

### L16 — The Oath Stone (Season 1 finale)
Current: summit stela x12, overlook ledge x16, trap x24, unstable floor run x32/35.5, Kareem non-lethal boss x64, gate x92, CaveSealBlock x96, enemies x98.5/104.5/110, Oath Stone x112, Nour x115; five betrayal beats, three knocks and six-panel ending.
- Props: summit stelae, mountain fractures, offering bowls, Oath Stone focal structure, wind-torn banners, broken statues, explosive cable route and rescue landmarks. Light Oath Stone separately from combat arena.
- Gameplay: final traversal combines established moves; Kareem duel is hardest fair non-lethal multi-phase test with readable stand-down. Quiet approach to Oath Stone follows. Trigger exact three isolated knocks, then stage five Tariq truths individually with camera/light/audio—not one wall of text. Explosive seal traps Jashu; Nour/Kareem rescue begins but does not resolve Season 2. Preserve exact final question.
- Audio: summit wind, restrained exploration cue, distinct Kareem duel score, disarm, quiet mix before three knocks, five truth pulses, explosives, cave seal/collapse, rescue sting and cliffhanger tail. Difficulty 4.8.

## 5. Acceptance gates

1. **Progression:** fresh save P00 → reboot L01 → L02 → L03…L16; Continue, Next, Chapter Select, Retry, checkpoint and resume always route to the reboot scenes. Preserve legacy mapping for compatibility.
2. **L01 delivery bug regression:** test early van entry/no crate, later pickup while still overlapping, delivery with carried crate, crate within six metres, crate farther than six metres, crate dropped, duplicate body entry and exactly-once save/transition. Rejected attempts must not consume the trigger.
3. **Difficulty / time:** capture measured first-clear and repeat times, encounter count and type, optional-route uptake, death/damage data. A first-time campaign must not be clearable in five minutes. If a level is short, add gameplay decisions/objectives rather than empty distance or inflated enemy HP.
4. **Visual evidence:** at least four real 1280×720 runtime captures for every L01–L16: opening/readability, signature traversal/puzzle, encounter/boss, story/exit. Each capture shows actual prop placements.
5. **Animation evidence:** runtime matrix for Jashu/NPC/enemy/boss states, especially ledge/mantle, worker walk, surrender, talk and combat. Prove the current sprite actually plays the expected action.
6. **Audio evidence:** dialogue manifest and all story beats with exact subtitle-speaker-VO mapping; no cut-off lines; music ducks/restores; correct event cues; live PC and Android playback. Headless resource loading alone is not enough.
7. **Gameplay QA:** telegraphs, hitboxes, collisions, softlocks, objectives, shard/puzzle/lever save state, boss defeat/surrender, target-lock exclusions and exit gates.
8. **Regression:** L01 pilot, L01→L02 progression, L02 reboot, ledge, audio pack, reboot campaign, legacy tests and new pacing/animation/VO/route tests. Diagnose the legacy sniper damage assertion before changing damage. Remove both freed-lambda errors at their source.
9. **Platforms:** PC and Android build smoke tests with inputs, touch controls, frame stability, UI overlap and audio audition.
10. **Canon:** all D01–D10 checks pass. Keep `user_approved:false`. Do not call campaign complete/AAA/user-approved until user has played the revised campaign.

## 6. Antigravity execution protocol

- Start by inspecting the local working tree and checking whether files have arrived in `raw_art/user_generated_s1/`. Reuse the existing asset manifest `AI_BRIDGE/USER_ASSET_REQUESTS.md`; do not ask the user to re-upload already supplied assets.
- Implement tasks from `TASK_QUEUE.md` in dependency order, without waiting for the user to relay instructions. Commit after each coherent milestone.
- Use current reboot paths only; do not confuse them with legacy lookalike scenes/data. Add changes to authored JSONs without running a generator that overwrites hand edits.
- Keep D08 protected: never open, read, edit, format, restore, migrate, rename, stage or commit `data/levels/s1_l02.json`.
- Update `LEVEL_STATUS.json`, `TEST_RESULTS.md`, `KNOWN_BUGS.md` and `CHATGPT_REVIEW.md` with evidence, not status-only claims.
- Clearly mark missing, not imported, not voiced or not runtime-tested work. Never set `user_approved:true`.
