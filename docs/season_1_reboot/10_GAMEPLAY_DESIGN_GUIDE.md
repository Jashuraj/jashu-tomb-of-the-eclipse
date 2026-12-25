# 10 — Gameplay Design Guide (Reusing Existing Godot 4.7.2 Systems)

## Core Rules
- **Engine:** Godot `4.7.2`, `gl_compatibility` ONLY (zero Forward+, VoxelGI, SDFGI, volumetric fog, `hint_screen_texture`, or `VideoStreamPlayer`).
- **Max Active Lights:** `4` active dynamic lights via 10 Hz culling (`s1_l01..s1_l20` pattern).
- **Sprites:** `ALPHA_CUT_DISCARD`, `SHADOW_CASTING_SETTING_ON`, `pixel_size = 0.008`.
- **Player Sheet Locked:** `assets/sprites/player/jashu_sheet.png` (`2048x2048`, `8x8` grid, `256x256` cells). Do NOT rewrite working `wall_run` (`[0,3..5,3]`).
- **Controls:** PC keyboard/mouse (`A/D`, `Space`, `J/L-Click` slash, `I/R-Click` parry, `K/Shift` dodge, `F/L` shoot, `R` reload, `V` lane hop, `Q` power, `X/1-4` cycle, `E/C` interact, `Tab/M` map, `Esc` pause) + Android direct-action touch buttons (`LEFT/RIGHT`, `CYCLE`, single-tap `SHOOT`, zero virtual stick).
- **Difficulty Target:** Arkham Medium (`CombatDirector`: `2` concurrent attackers, `>= 0.45 s` launch offset, `>= 0.95 m` separation, chunk-damage parry finishers, `1.3x` pistol headshot).
- **Retry Safety:** Always call `GameManager.clear_level_run_state()` on Retry, Restart, New Game, Level Select, and Next Level.

## Easy-English Objectives & Tutorials
Always show short, clear objectives (4–7 words max):
- BAD: `"Investigate the subterranean archaeological chamber."`
- GOOD: `"Find the hidden door."`
- Progression-gated tutorials stay visible until the player performs the action. Auto-swap PC keys vs Touch buttons live (`F4` / mobile).

## Variety Rule — No 16 Copies of the Same Level
| Act | Level | Primary Gameplay Focus | Key Mechanics / Twist |
| --- | --- | --- | --- |
| I | L01 | Harbor action & tutorial | Move, jump, wall-run, slash, parry, gun-parry, sniper, **Crate 09**, timed alarm escape |
| I | L02 | Museum mystery | **Stone Recall** + 3-step Mind Room Lie Breaker, lane stealth |
| I | L03 | High-speed viaduct chase | Passing night train, shield guard flanking, chained wall-runs |
| I | L04 | Vertical ship raid | Dual-lane catwalk vs hold, Shard 1 vault lock, Kareem encounter |
| II | L05 | Steep traversal puzzle | **Weight Shift** walls, moving ledges, hidden seal discovery |
| II | L06 | Boss 1 arena | **Sand Warden** (2–3 phases, sand waves) + claw-mark reveal |
| II | L07 | Quiet camp & crafting | **Cold-Weld** workbench tutorial, Khaled iron scene, low combat |
| II | L08 | Trap-filled pyramid | PoP spikes, pendulum blades, rolling boulder, Shard 2 mural |
| III | L09 | Industrial quarry | Elevated cranes, heavy stone blocks, optional Cold-Weld turret jam |
| III | L10 | Boss 2 aerial battle | **Iron Wing Gunship Rig** searchlight, rotor weak-point, reinforcements |
| III | L11 | Moving barge & echo | Wet rock blocks Recall, dry-stone Mind Lie, falling-rock save |
| III | L12 | Prison rescue + Boss 3 | Two-switch cell gate, worker rescue, **Captain Rashid** duel |
| IV | L13 | Suspense & stealth | Standing-stone sniper hunt, Khaled tea vision, zero mummies |
| IV | L14 | First mummy shock | Trestle chasm, Shard 3 ward break, **Linen Husk** cinematic debut |
| IV | L15 | Shrine survival + ally | Poison fumes, crumbling bridge, Crawlers + Khopesh + Shard 4 |
| IV | L16 | Storm summit finale | All 4 shards, **Kareem** non-lethal duel, Oath Stone Recall, cave seal |

## Reusable Trap & Prop Suite (Already Built!)
- `FloorSpikeTrap` (`scenes/interactables/floor_spike_trap.gd`)
- `PendulumBladeTrap` (`scenes/interactables/pendulum_blade_trap.gd`)
- `CrumblingSlab` (`scenes/interactables/crumbling_slab.gd`)
- `RollingBoulderTrap` (`scenes/interactables/rolling_boulder_trap.gd`)
- `TimedPressurePlate` (`scenes/interactables/timed_pressure_plate.gd`)
- `StressedColumn` (`scenes/interactables/stressed_column.gd`)
- `WallRunZone` (`scenes/interactables/wall_run_zone.gd`)
- `LanePortal` (`scenes/interactables/lane_portal.gd`)
- `BreakableLock`, `CheckpointLamp`, `LootChest`, `LevelExitVan`
- Original copyright-free trap SFX WAVs already in `assets/audio/sfx/`.

## Blueprint v2.0 — Six Shared Campaign Requirements (Build Once, Configure Per Level)
See `BLUEPRINT_V2_ARCHITECTURE_AND_REUSE_REPORT.md` for full file audit and gaps.

1. **Unstable-Floor Sprint Sequences (`UnstableFloorSegment`):** Upgrade `crumbling_slab.gd` with explicit `stable -> warning -> collapse -> collapsed -> reset` states, dust burst, configurable delay, biome skins (stone, wood, train roof, steel, gravel), and NO auto-reform unless explicitly configured. Checkpoint retry restores segments cleanly.
2. **Expedition Coins & Persistent Upgrades:** Persistent `COINS` currency with unique saved pickup IDs (zero duplication on death/reload/replay). Between-level **Expedition Upgrade Bench** with earned-only tiers (**Vitality**, **Combat Training**, **Sidearm Handling**, **Explorer's Grip** — proposed 3 tiers each, exact costs pending approval). Never interrupt chases with a shop.
3. **Opening Graphic-Novel Sequences (Every Level):** Every level (L01–L16) opens with a concise 3–5 panel comic (15–35 s target), selective mid-level reveals (1–3 panels), and ending beats (2–4 panels keeping the approved `?`).
4. **Keeper Flame Statue Checkpoints:** Twin hand-held fire bowl statue in safe alcoves. Activated by **shooting the marked chest/torso ignition point** OR **melee-striking either bowl** (both bowls ignite together, remain lit permanently across deaths/reloads/re-entries, guarded against stray combat shots). Modern levels share `CheckpointManager` with believable skins (port relay, metro signal relay, winch station, safety post, camp brazier).
5. **Reusable Traversal, Mechanisms, Puzzles & Traps:**
   - `ChainTraversal`: marked grip points only (`vertical`, `hanging`, `horizontal`, `swinging`), existing `interact`/`jump`/`move` inputs, chain-to-wall-run handoffs.
   - `LeverMechanism`: `pull_once`, `hold`, `multi_position`; visible world response (doors, bridges, lifts, blades, spikes, counterweights, cranes).
   - `PuzzleComponentKit`: movable weights, symbol sockets, rotating dials, mirror/reflector light beams, pulley counterweights, sequence switches, Cold-Weld repair nodes, clue-first readable rules, safe reset.
   - `TrapSequenceController`: combines existing spikes, blades, boulders, unstable floors plus crusher gates and falling stones with readable telegraphs and safe alcoves.
6. **One Reusable `ComicSequencePlayer`:** Generalize `ui/intro_sequence.gd` into one data-driven player serving Prologue (8 existing panels) plus L01–L16 (separate images + JSON metadata, zero baked text).

## Blueprint v2.0 — Level 02–16 Integration Summary (Design Only — Do Not Mass-Build)
| Lvl | Unstable-Floor Use | Coin Opportunities | Checkpoint Skin / Site |
| --- | --- | --- | --- |
| 01 | Collapsing cargo catwalk during deck escape | Dock trail, crane route, barge cache | Port safety relay (modern) |
| 02 | Cracked archive tiles into lower passage | Exhibit alcove, archive shelf, chain route | Twin-flame Keeper Statue (lower archive) |
| 03 | Train-roof panels detach during pursuit | Roof trail, booth cache, risk/reward jump | Metro signal relay |
| 04 | Waterlogged deck planks break on escape | Rigging chain, cargo-lock reward, hidden store | Engine-room winch (relic statue only if cargo-fit) |
| 05 | Ancient slab run before chain-to-wall | Counterweight chamber, high chain, sealed cache | Twin-flame Keeper Statue (vent chamber) |
| 06 | Cracked boss arena ledges (safe loop kept) | Boss cache, upper ledge coins | Twin-flame Keeper Statue (antechamber) |
| 07 | Loose ravine gravel/stone bridge | Workbench reward, ravine side, tool cache | Campfire / workbench checkpoint |
| 08 | Crumbling inscription floor -> chain/wall | Mirror reward, high ledge, escape coins | Twin-flame Keeper Statue (pre-mirror & post-Shard 2) |
| 09 | Unstable stone trolley deck | Crane chain, trolley shortcut, guarded cache | Quarry worker safety post |
| 10 | Collapsing crane catwalk during escape | Turret routing reward, high crane, boss cache | Crane operator safety relay |
| 11 | Barge loading floor breaks in rockfall | Moving cargo, memory reward, upper deck | Barge winch checkpoint |
| 12 | Weak prison walkway during rescue | Freed-worker cache, cell route, boss reward | Worker cell block / stone yard Keeper Statue |
| 13 | Wind-worn sandstone shelf run | High rock chain, shadow reward, sheltered cache | Camp shelter fire brazier |
| 14 | Unstable mine-support floor after ward break | Mine lift, symbol cache, pre-ward chain | Twin-flame Keeper Statue (foreman refuge) |
| 15 | Broken shrine tiles on upper balcony | Four-symbol reward, champion cache, hidden shrine | Twin-flame Keeper Statue (Keeper's Rest & Shard 4) |
| 16 | Long collapsing mountain escape | Summit route, four-shard reward, final cache | Last twin-flame Keeper Statue (summit antechamber) |

## Difficulty & Pacing Target
- Target ~`8–12 min` active first playthrough per normal level (boss/finale longer).
- Escalate through combinations, route choices, arena shifts, and puzzle/trap interplay — never enemy spam or unfair one-hit surprise traps.
- Timers belong strictly to story-urgent chases/escapes, never ordinary exploration or puzzles.
