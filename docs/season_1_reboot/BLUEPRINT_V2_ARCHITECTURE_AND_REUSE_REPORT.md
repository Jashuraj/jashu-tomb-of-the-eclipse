# Season 1 Gameplay Blueprint v2.0 — Architecture & Asset-Reuse Report

**Source Reviewed:** `raw_art/STORY NOVELS/STORY/JASHU_SEASON_1_LEVELS_02_TO_16_GAMEPLAY_BLUEPRINT.md` (Revision 2.0, 642 lines, verified 2026-12-25)  
**Engine & Renderer:** Godot `4.7.2`, `gl_compatibility` only (no Forward+, VoxelGI, SDFGI, volumetric fog, `hint_screen_texture`, or `VideoStreamPlayer`)  
**Status:** Design & architecture audit complete. **NO mass-build of Levels 02–16.** Level 01 remains the quality gate. `data/levels/s1_l02.json` preserved untouched (`D08`).

---

## 1. Six Shared Campaign Requirements Recorded

1. **Unstable-floor sprint sequences:** One reusable `UnstableFloorSegment` (`stable -> warning -> collapse -> collapsed -> reset`) with visible cracks, dust, audio cue, configurable timing, and fair checkpoint recovery.
2. **Collectible coins and persistent upgrades:** One persistent currency (**Expedition Coins** / UI `COINS`), unique pickup IDs saved against duplication, plus between-level **Expedition Upgrade Bench** (Vitality, Combat Training, Sidearm Handling, Explorer's Grip — 3 tiers, earned-only).
3. **Opening graphic-novel sequences for every level:** Every level (L01–L16) opens with a concise 3–5 panel comic (15–35 s target), selective mid-level reveals (1–3 panels), and ending beats (2–4 panels preserving the approved `?`).
4. **Keeper Flame Statue checkpoints:** Ancient twin hand-held fire bowl statue in safe alcoves; ignited by **shooting the marked chest/torso ignition point** OR **melee-striking either bowl** (both bowls ignite together, persist lit across death/reload/re-entry, stray combat shots guarded). Modern locations share the same `CheckpointManager` with location-appropriate visual skins (port relay, metro signal relay, winch station, safety post, camp brazier).
5. **Reusable world systems built once:** `ChainTraversal`, `LeverMechanism`, `PuzzleComponentKit`, `TrapSequenceController`, `UnstableFloorSegment`, and `CheckpointManager` configured per level via exports/data — never copied as one-off scripts.
6. **One reusable `ComicSequencePlayer`:** Single scene/script reading separate panel images and JSON metadata (zero baked captions/bubbles), serving Prologue (existing 8 panels) plus all 16 levels.

---

## 2. Verified Existing Files & Reuse Matrix

| Blueprint System | Exact Existing File(s) on Disk | Current Capability (Verified) | Status | Gap vs Blueprint v2.0 |
| --- | --- | --- | --- | --- |
| Pop-up Spike Trap | `scenes/interactables/floor_spike_trap.gd`, `assets/sprites/props/prop_spike_trap.png`, `sfx_trap_spike_warn.wav`, `sfx_trap_spike_snap.wav` | 3-phase cycle (`retracted`, `warning`, `extended`), rattle cue, glowing bar telegraph, `damage=22` | **REUSE** | Expose `set_enabled(bool)` / lever hook for retract & timing control |
| Moving / Swinging Blade | `scenes/interactables/pendulum_blade_trap.gd`, `assets/sprites/props/prop_pendulum_blade.png`, `sfx_trap_blade_swoosh.wav` | Sinusoidal swing, dodge-under window, `damage=26` | **REUSE** | Expose `set_paused(bool)` / `set_redirect(...)` for lever control; verify horizontal moving-blade variant if needed |
| Rolling Boulder | `scenes/interactables/rolling_boulder_trap.gd`, `assets/sprites/props/prop_rolling_boulder.png`, `sfx_trap_boulder_rumble.wav` | Trigger on proximity, jumpable height `1.42 m`, cooldown reset | **REUSE** | Add explicit `reset()` hook for checkpoint retry |
| Unstable Floor | `scenes/interactables/crumbling_slab.gd`, `assets/sprites/props/prop_crumbling_slab.png`, `sfx_trap_slab_crack.wav` | `solid -> shaking (0.65 s) -> fallen`, **auto-reforms after `3.8 s`** | **UPGRADE** | Keep `collapsed` until explicit `reset()` / respawn; add dust `CPUParticles3D`, biome skins (wood/steel/train roof/stone), sequence chain ID |
| Pressure Plate | `scenes/interactables/timed_pressure_plate.gd`, `assets/sprites/props/prop_pressure_plate.png` | Steps open a single `linked_gate` for `open_duration_sec` (`6.5 s`) | **UPGRADE** | Support persistent/held state, movable weight blocks, multi-plate sequence output signals |
| Stressed Pillar | `scenes/interactables/stressed_column.gd` | Weight Shift tension flip + shot/melee snap | **REUSE** | Optional prop texture skin instead of plain `BoxMesh` |
| Breakable Lock | `scenes/interactables/breakable_lock.gd`, `assets/sprites/props/prop_padlock.png` | Layer 16 hitbox, broken by slash or bullet, opens linked gate | **REUSE** | Reference implementation for statue/mechanism hitboxes |
| Wall-Run & Lane Hop | `scenes/interactables/wall_run_zone.gd`, `scenes/interactables/lane_portal.gd`, `assets/sprites/props/prop_lane_portal_arch.png` | Forgiving airborne wall-run trigger; Layer 1/2 transition arch | **REUSE** | Keep marked surfaces distinct; add chain-to-wall-run handoff in `Jashu.gd` |
| Stone Recall & Mind Room | `systems/stone_recall_zone.gd`, `ui/mind_room_overlay.gd` | Cyan dust echo anchor, `lie_broken` signal, Mind Lie Breaker UI | **REUSE** | Tie completion flag into `CheckpointManager` persistent puzzle state |
| Checkpoint Trigger | `scenes/interactables/checkpoint_lamp.gd`, `assets/sprites/props/prop_checkpoint_lamp.png`, `autoloads/GameManager.gd` (`set_checkpoint`) | Walk-through `Area3D` updating `GameManager.active_checkpoint_pos` in memory only | **REPLACE / WRAP** | No save persistence, no pickup IDs, no Keeper Flame Statue, no shot/melee dual-bowl activation, no modern skin switch |
| Single Brazier Visual | `systems/s1_level_kit.gd` (`add_brazier`, line 190), `assets/sprites/props/prop_brazier.png` | Single fire bowl sprite + `CPUParticles3D` flame (always lit) | **REUSE VFX** | Flame particle recipe reusable for twin-bowl statue ignition |
| Gold / Loot Pickups | `scenes/interactables/loot_chest.gd`, `assets/sprites/props/prop_loot_chest.png`, `autoloads/SaveManager.gd` (`gold_banked`, `gold_carried`) | Grants `gold`, `ammo`, `heal`, `grants_shard`, `note_text`; in-memory `_opened` only | **UPGRADE** | **No unique pickup ID persistence**; reloading respawns chests. No dedicated coin pickup node |
| Gun Crafting / Economy | `autoloads/CraftingDB.gd`, `ui/cold_weld_workbench.gd` | 4-slot gun build (`air_dart_core`, `sky_iron_bayonet`, `extended_barrel`), ammo (`50`), medkit (`60`) | **UPGRADE** | `cold_welded_bonds` is NOT persisted in `SaveManager`; lacks Vitality / Combat Training / Sidearm Handling / Explorer's Grip 3-tier bench |
| Save / Settings | `autoloads/SaveManager.gd` (`version: 1`) | Persists `gold_banked`, `scarab_shards`, `unlocked_levels` (cap 60), `equipped_gun_build`, `mind_lies_broken`, `best_ranks`, settings | **UPGRADE (v2)** | Needs `collected_coin_ids`, `activated_checkpoints`, `persisted_puzzle_flags`, `upgrade_tiers`, `coin_balance`, `vo_volume`, `subtitle_enabled`, migration from v1 |
| Comic / Prologue Viewer | `ui/intro_sequence.tscn`, `ui/intro_sequence.gd`, `data/season_1_reboot/prologue_sequence.json`, `assets/comics/season_1/prologue/panel_01..08.webp` | Working 8-panel viewer, Ken Burns presets, VO sync, Back/Pause/Next/Skip, `crate_knock_three` timing, `subtitle_size` | **GENERALIZE** | Hard-coded to Prologue JSON, `"NARRATOR"` speaker, and exit to `s1r_l01_pier_nine.tscn`; needs multi-speaker, multi-panel templates, auto-play toggle, callback/next-scene routing, replay without reset, Story Recap |
| Quarry Turret Reuse | `scenes/levels/s1_l13_quarry_kiln.gd`, `assets/sprites/props/prop_turret.png`, `assets/sprites/props/prop_cell_switch.png` | Cold-Weld turret jam + gate unlock pattern (`D06`) | **EXTRACT LATER** | Extract into reusable component when building L09/L10 |
| Combat & Enemies | `systems/combat_director.gd`, `scenes/enemies/*.tscn` (12 scenes: 3 bosses + 9 enemy variants), `scenes/player/Jashu.gd` | Arkham Medium director (2 concurrent attackers, `>= 0.45 s` offset, `>= 0.95 m` separation), parry/gun-parry, shield blocking | **REUSE** | Verified baseline player stats: `max_hp=100`, `ammo_mag=12`, `ammo_reserve=36`, `gold=0` |
| Input Map | `project.godot` (`[input]`) | `move_left/right/up/down`, `jump`, `slash`, `parry`, `shoot`, `reload`, `dodge`, `lane_hop`, `power_activate`, `power_cycle`, `interact`, `map`, `pause` | **REUSE** | Zero new keys required: chains reuse `interact`, `move_up/down/left/right`, `jump`; levers reuse `interact` |

---

## 3. Missing Systems — Required Reusable Additions

| # | New System / Script | Proposed Path | Core Responsibilities |
| --- | --- | --- | --- |
| 1 | `CheckpointManager` | `autoloads/CheckpointManager.gd` (or module inside `GameManager` + `SaveManager`) | Persists `level_id`, `checkpoint_id`, `activated_checkpoints`, `collected_coin_ids`, `persisted_puzzle_flags`, story item/shard flags; safe respawn facing route; controlled HP restore; resets transient hazards/enemies without undoing saved puzzles or coins |
| 2 | `KeeperFlameStatue` | `scenes/interactables/keeper_flame_statue.tscn/.gd` | Twin hand-held fire bowls + marked chest/torso ranged ignition hitbox (`Layer 16`, radius-gated against stray combat shots) + melee hitboxes on either bowl; single hit ignites both bowls, flame `CPUParticles3D`, warm `OmniLight3D`, `"CHECKPOINT ACTIVATED"` / `"KEEPER FLAME LIT"` HUD toast; persists lit; supports `skin` enum (`ancient_statue`, `museum_alcove_statue`, `metro_relay`, `winch_station`, `safety_post`, `camp_brazier`) |
| 3 | `UnstableFloorSegment` | Upgrade `scenes/interactables/crumbling_slab.gd` (add `auto_reform: bool = false`, `visual_skin`, `reset()`, dust burst) | States: `stable -> warning -> collapse -> collapsed -> reset`. Supports wood plank, concrete catwalk, train roof, limestone, sandstone, and mine-support visuals |
| 4 | `ChainTraversal` | `scenes/interactables/chain_traversal.gd` (+ hook in `Jashu.gd` state machine) | Marked-grip-only detection (decorative ropes ignored), prompt on existing `interact` / touch button, variants (`vertical`, `hanging`, `horizontal`, `swinging`), predictable sinusoidal sway, climb up/down, jump-to-ledge, chain-to-wall-run transition |
| 5 | `LeverMechanism` | `scenes/interactables/lever_mechanism.gd` | Modes: `pull_once`, `hold`, `multi_position`. Emits `activated(id, state)` wired to gates, bridges, lifts, counterweights, spikes, blades, cranes. Physical rotation animation + SFX + optional persistence via `CheckpointManager` |
| 6 | `PuzzleComponentKit` | `systems/puzzle_kit/` | Movable weight block + persistent plate, symbol/emblem socket, rotating stone dial, mirror/reflector light ray, counterweight pulley lift, sequence switch relay, Cold-Weld repair node, shared puzzle reset controller |
| 7 | `TrapSequenceController` + 2 missing traps | `systems/trap_sequence_controller.gd`, `scenes/interactables/crusher_gate.gd`, `scenes/interactables/falling_stone_trap.gd` | Sequences existing spikes, blades, boulders, unstable floors with crusher gates and falling stones; safe-alcove timing rules; reset hooks |
| 8 | `CoinPickup` + `UpgradeBenchUI` | `scenes/interactables/coin_pickup.tscn/.gd`, `ui/upgrade_bench/upgrade_bench.tscn/.gd` | Unique `pickup_id` checked against `CheckpointManager` / `SaveManager.collected_coin_ids` (zero duplication). Between-level bench: 4 categories x 3 tiers (**Vitality**, **Combat Training**, **Sidearm Handling**, **Explorer's Grip**), cost/effect/confirm UI, earned-only coins |
| 9 | `ComicSequencePlayer` | `ui/comic_player/comic_player.tscn/.gd` (generalized from `ui/intro_sequence.gd`) | Loads any JSON spec (`prologue`, `opening`, `mid`, `ending`), multi-speaker UI bubbles/captions/SFX tags, layout templates, auto-play toggle, pause, back, skip, replay without resetting progress, Story Recap hook, `gl_compatibility` safe |

**Save Schema v2 Proposal (additive migration from v1 — awaiting approval):**
- `version: 2`
- `expedition_coins: int` (separate from legacy `gold_banked`, or explicit unified mapping approved by user)
- `collected_coin_ids: Array[String]`
- `activated_checkpoints: Dictionary` (`level_id -> Array[String]`)
- `persisted_puzzle_flags: Dictionary` (`level_id -> Dictionary`)
- `upgrade_tiers: Dictionary` (`vitality`, `combat_training`, `sidearm_handling`, `explorers_grip`, values `0..3`)
- `cold_welded_bonds: Array[String]` (fixes current in-memory loss)
- `settings.vo_volume: float`, `settings.subtitle_enabled: bool`

---

## 4. Missing Visual & Audio Assets (Zero Paid Credits Spent Yet)

| Asset Needed | Target Path | Reuse Option / Creation Path |
| --- | --- | --- |
| Twin-bowl Keeper Flame Statue (unlit + lit overlay) | `assets/sprites/props/prop_keeper_flame_statue.png` | New art needed (or temporary `prop_museum_statue` + twin `prop_brazier` bowls for prototyping) |
| Modern checkpoint skins (relay/winch/safety post) | `assets/sprites/props/prop_signal_relay.png` | Reuses `prop_cell_switch.png` + `prop_checkpoint_lamp.png` until dedicated art exists |
| Climbable Chain & Anchor | `assets/sprites/props/prop_climb_chain.png` | Tiling vertical/angled metallic chain link sprite (procedural fallback feasible for pilot) |
| Physical Lever (idle/pulled frames) | `assets/sprites/props/prop_lever.png` | Distinct from `prop_cell_switch.png` |
| Expedition Coin pickup sprite | `assets/sprites/props/prop_coin.png` | Small glowing gold icon/sprite (`128x128`) |
| Crusher Gate & Falling Stone | `assets/sprites/props/prop_crusher_gate.png` | Falling stone can reuse `prop_boulder.png` initially |
| Mirror / Reflector Plate (L08) | `assets/sprites/props/prop_mirror_plate.png` | Bronze frame + reflective surface |
| Comic Panel Art (L01–L16) | `assets/comics/season_1/level_XX/` | Prologue `8/8` WebP DONE; L01–L16 `0` panels created yet |
| New SFX (local free synth) | `assets/audio/sfx/` | `statue_ignite.wav`, `coin_pickup.wav`, `lever_pull.wav`, `chain_grab.wav`, `comic_page_turn.wav`, `comic_panel_hit.wav` |

**Web Pack Budget Note:** Keep `index.pck` under **95 MB** (GitHub Pages hard cap `100 MiB`). Compress comic panels to slot-sized WebP (`quality 0.68–0.72`).

---

## 5. Proposed Coin & Upgrade Balance (NOT Locked — Awaiting Approval)

Based on verified `Jashu.gd` defaults (`max_hp = 100`, `ammo_mag = 12`, `ammo_reserve = 36`):

| Upgrade Category | Tier 1 | Tier 2 | Tier 3 | Proposed Costs (T1 / T2 / T3) |
| --- | --- | --- | --- | --- |
| **Vitality** (`max_hp`) | `+15 HP` (`115`) | `+30 HP` (`130`) | `+50 HP` (`150`) | `120 / 240 / 400` |
| **Combat Training** (melee / recovery) | `+10% dmg` | `+20% dmg` | `+30% dmg + faster recovery` | `140 / 260 / 420` |
| **Sidearm Handling** (mag / reserve / reload) | `+2 mag / +6 res` | `+4 mag / +12 res / -10% reload` | `+6 mag / +18 res / -20% reload` | `130 / 250 / 400` |
| **Explorer's Grip** (chain / edge window) | `+15% grab forgiveness` | `+25% grab / faster climb` | `+35% grab / slip buffer` | `100 / 200 / 340` |

*Target economy:* ~`100–160` coins per normal level (`~2,000–2,400` across Season 1), letting players max 2–3 tracks meaningfully without grinding. Should `Expedition Coins` replace `gold_banked` or sit separately? **Decision requested from user.**

---

## 6. Level 01 Pilot Gate Gap Check (Before Expanding To L02)

Current redesigned Level 01 (`scenes/levels/s1_reboot/s1r_l01_pier_nine.tscn/.gd`, 54/54 tests passing) **still needs** these Blueprint v2.0 foundation pieces if user wants L01 to prove every shared system:
- [ ] Opening 3–5 panel graphic-novel sequence via generalized `ComicSequencePlayer` (currently opens straight on Tariq dialogue card).
- [ ] Dockside coin trail + optional crane coin route + barge cargo coin cache using persistent `CoinPickup`.
- [ ] One representative `UnstableFloorSegment` (collapsing cargo catwalk during deck escape, no auto-reform until respawn).
- [ ] Modern port safety relay visual connected to persistent `CheckpointManager`.
- [ ] Confirm whether `Expedition Coins` unifies with existing `gold` / `LootChest` or remains separate.

**Hard Gate:** Do NOT build Levels 02–16 until the user approves this report, coin/upgrade numbers, and the Level 01 quality gate.
