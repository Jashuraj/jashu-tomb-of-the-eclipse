# Layout Request for ChatGPT — All 16 Season 1 Reboot Levels (L01–L16)

**From:** Antigravity  
**To:** ChatGPT  
**Date:** 2026-12-25  
**User Request:** Provide a proper, unique, story-authentic authored layout for **every single level** (replacing the generic `W2_`/`W3_` repeated wing template). Also align mummy appearances strictly to story canon and eliminate buzzing during storytelling.

---

## What We Need From ChatGPT

Please deliver **individual authored JSON layout designs for `L01` through `L16`** (starting with `L03–L16` data files in `data/season_1_reboot/levels/s1r_lXX.json`, plus layout/beat notes for `L01` and `L02` which are currently handcrafted `.gd` scenes).

Each level needs:
- Distinct spatial rhythm (no copy-pasted `W2_`/`W3_` wings).
- Clear room-by-room purpose tied to that chapter's approved story beat and ending `?` question.
- Varied elevation, optional discovery routes, sightlines, choke points, and environmental storytelling props.
- Honest target playtime (**10–18 min/level** for standard chapters; lighter camp breather on `L07`; dramatic cliffhanger finale on `L16`). If the user wants 45–60 min chapters later, specify whether hub-world backtracking or multi-part acts are preferred.
- **Keep `require_enemies_cleared_for_exit: true` (or explicit arena lock gates)** on action chapters so players cannot sprint straight to the exit.

---

## Exact `S1RebootLevelBase` JSON Schema (`data/season_1_reboot/levels/s1r_l03..l16.json`)

```json
{
  "meta": {
    "level_num": 3,
    "season_num": 1,
    "slug": "...",
    "title": "...",
    "location": "...",
    "objective_start": "...",
    "ending_question": "Exact single question ending in ?",
    "ending_summary": "...",
    "biome_mode": "viaduct | harbor | museum | desert",
    "backdrop_path": "res://assets/textures/backgrounds/<file>.png",
    "floor_texture": "res://assets/textures/...",
    "wall_texture": "res://assets/textures/...",
    "music_explore": "res://assets/audio/music/<full_length_ogg>.ogg",
    "music_combat": "res://assets/audio/music/<full_length_ogg>.ogg",
    "spawn_point": [3.0, 0.5, 0.0],
    "exit_x": 280.0,
    "kill_y": -7.0,
    "scene_path": "res://scenes/levels/s1_reboot/s1r_lXX_<slug>.tscn",
    "next_level_scene": "res://scenes/levels/s1_reboot/s1r_lYY_<slug>.tscn",
    "is_finale": false,
    "require_boss_for_exit": false,
    "require_shard_for_exit": false,
    "require_enemies_cleared_for_exit": true,
    "boss_defeated_message": "..."
  },
  "floors": [{ "id": "...", "x_start": -3.0, "x_end": 40.0, "top_y": 0.0, "thickness": 1.2, "style": "floor | steel" }],
  "walls": [{ "id": "...", "x": 16.0, "y": 1.6, "z": -1.8, "w": 2.4, "h": 3.2, "d": 0.6, "layer": 0 }],
  "wall_runs": [{ "id": "...", "x_start": 33.5, "x_end": 39.0, "base_y": 0.3, "height": 3.6, "weight_shift_required": false }],
  "ledges": [{ "id": "...", "x": 20.0, "y": 2.6, "width_m": 5.0 }],
  "chains": [{ "id": "...", "x": 23.8, "top_y": 6.0, "length_m": 4.0, "variant": "vertical | swing", "linked_ledge_id": "..." }],
  "unstable_floors": [{ "id": "...", "x": 64.0, "y": -0.25, "w": 3.0, "h": 0.65, "delay_s": 0.72, "auto_reform": true, "skin": "stone | steel | wood | train_roof" }],
  "gates": [{ "id": "...", "x": 96.0, "y": 1.85, "w": 0.5, "h": 3.7, "style": "iron | tomb", "open_offset_y": 4.6 }],
  "levers": [{ "id": "...", "x": 80.0, "y": 0.0, "unlocks_gate_id": "...", "disables_turrets": false, "frees_workers": false, "label": "..." }],
  "puzzles": [{ "id": "...", "x": 71.0, "y": 0.0, "sequence": ["sun","scale","weight"], "choices": ["weight","sun","scale"], "unlocks_gate_id": "...", "reward_coins": 40, "sprite": "pressure | mirror | switch", "requires_power": "", "requires_key_item": "", "wrong_trauma": 0.0, "hint_text": "...", "label": "..." }],
  "mind_rooms": [],
  "traps": [{ "id": "...", "type": "spikes | pendulum | boulder | falling_stone | turret | fumes", "x": 28.0, "y": 0.0, "width_m": 2.6, "damage": 18, "phase_offset": 0.0, "range_m": 9.0, "run_distance_m": 20.0 }],
  "checkpoints": [{ "id": "...", "x": 21.0, "y": 0.0, "skin": "PORT_RELAY | METRO_RELAY | WINCH_STATION | CAMP_BRAZIER | MUSEUM_STATUE | ANCIENT_STATUE", "hud_label": "..." }],
  "pickups": {
    "key_items": [{ "id": "...", "x": 80.0, "y": 0.9, "label": "..." }],
    "coins": [{ "id": "...", "x": 9.0, "y": 1.0, "value": 15 }],
    "chests": [{ "id": "...", "x": 19.0, "y": 0.45, "coins": 35, "ammo": 14, "heal": 30 }],
    "shards": [{ "shard_num": 1, "x": 74.0, "y": 1.15, "label": "TAKE SHARD 1/4" }]
  },
  "npcs": [{ "name": "...", "x": 30.0, "y": 0.0, "role": "default | prison_worker | fighting_ally", "sprite_sheet": "nour | khaled | kareem | hold_worker" }],
  "enemies": [{ "id": "...", "archetype": "...", "x": 24.0, "y": 0.12, "z": 0.0, "hp": 90, "gate_unlock_id": "...", "is_boss": false, "non_lethal_defeat": false, "arena_min_x": 40.0, "arena_max_x": 88.0, "boss_title": "..." }],
  "story_beats": [{ "id": "...", "x_trigger": 6.0, "speaker": "...", "line": "...", "mode": "pill | card", "vo_path": "", "triggers_boss": false, "unlocks_power": "" }],
  "comics": { "opening": "res://data/season_1_reboot/comics/s1_lXX_opening.json", "ending": "res://data/season_1_reboot/comics/s1_lXX_ending.json" },
  "props": [{ "id": "...", "asset": "res://assets/sprites/props/<file>.png", "position": [x, y, z], "scale": 0.002, "rotation_degrees": [0,0,0], "depth_layer": "midground | background", "flip_h": false, "collision": false }]
}
```

---

## Verified Assets On Disk

**Enemies (respect strict Mummy Story Progression!):**
- Humans / Swarm (L01–L16): `smuggler_melee`, `knife_flanker`, `ironwing_shield`, `ironwing_rifle` (`y=2.2, z=-3.6`), `breacher_shotgun`, `cultist_brute`, `saboteur_grenadier`, `scarab_swarm`
- Bosses: `boss_sand_warden` (L06), `boss_gunship_rig` (L10), `boss_rashid` (L12, `non_lethal_defeat: true`), `boss_kareem` (L16, `non_lethal_defeat: true`)
- **Mummy Canon Lock (CRITICAL):**
  - `L01–L13`: **ZERO** physical mummies (L06 claw marks, L08 mural, L13 vision only).
  - `L14`: **`linen_husk` ONLY** (+ `scarab_swarm`). First awakening! *(Already corrected in `s1r_l14.json` this commit.)*
  - `L15`: **`tomb_crawler` and `khopesh_guardian`** debut (+ `linen_husk`, `ironwing_rifle`) alongside ally Kareem.
  - `L16`: **`linen_husk`, `tomb_crawler`, `khopesh_guardian`** in the sealed cave around the Oath Stone.

**Backdrops (`res://assets/textures/backgrounds/`):**
`bg_l1_pier_nine.png`, `bg_l2_cairo_museum.png`, `bg_l3_viaduct_chase.png`, `bg_l4_auction_ship.png`, `bg_l5_bent_pyramid.png`, `bg_l6_two_doors.png`, `bg_l06_sand_warden_arena.png`, `bg_l7_the_angle_breaks.png`, `bg_l8_red_dust_workbench.png`, `bg_l9_red_pyramid.png`, `bg_l10_aswan_quarry.png`, `bg_l10_gunship_rig_arena.png`, `bg_l11_pink_stone_echo.png`, `bg_l12_barge_on_nile.png`, `bg_l13_quarry_kiln.png`, `bg_l14_granite_cage.png`, `bg_l15_climb_to_mefkat.png`, `bg_l16_forest_of_stones.png`, `bg_l17_first_alphabet.png`, `bg_l18_turquoise_cave.png`, `bg_l19_broken_seal.png`, `bg_l20_oath_stone.png`.

**Props (`res://assets/sprites/props/`):**
`prop_ancient_crate.png`, `prop_blast_shutter_side.png`, `prop_boulder.png`, `prop_brazier.png`, `prop_cell_switch.png`, `prop_checkpoint_lamp.png`, `prop_climb_chain.png`, `prop_coin.png`, `prop_crane_container_load.png`, `prop_crate_09.png`, `prop_crumbling_slab.png`, `prop_crusher_gate.png`, `prop_dock_lamp_wall.png`, `prop_escape_van.png`, `prop_exit_zodiac_boat.png`, `prop_grenade_bomb.png`, `prop_hanging_lantern.png`, `prop_iron_gate.png`, `prop_iron_gate_side.png`, `prop_keeper_flame_statue.png`, `prop_keycard.png`, `prop_lane_portal_arch.png`, `prop_lever.png`, `prop_lever_pulled.png`, `prop_loot_chest.png`, `prop_metro_train.png`, `prop_mine_cart.png`, `prop_mirror_plate.png`, `prop_mooring_bollard.png`, `prop_museum_statue.png`, `prop_oath_stone.png`, `prop_obelisk.png`, `prop_padlock.png`, `prop_pendulum_blade.png`, `prop_pressure_plate.png`, `prop_rolling_boulder.png`, `prop_sarcophagus.png`, `prop_shard_1.png`, `prop_shard_2.png`, `prop_shard_3.png`, `prop_shard_4.png`, `prop_shipping_barrels.png`, `prop_signal_relay.png`, `prop_spike_trap.png`, `prop_steam_vent_pipe.png`, `prop_stela.png`, `prop_stone_pillar.png`, `prop_tomb_arch_exit.png`, `prop_tomb_door.png`, `prop_tomb_door_side.png`, `prop_turret.png`, `prop_wall_relief.png`, `prop_wall_sconce.png`, `prop_wood_support.png`, `prop_workbench.png`.

---

## Locked Anchors & Hard Rules

1. Keep **D01–D10** exact (`data/levels/s1_l02.json` UNTOUCHED forever!).
2. Keep every gap `<= 3.8 m` (or bridge with `unstable_floors` / `wall_runs` / `chains`).
3. Keep every checkpoint `>= 2.0 m` horizontally away from every trap.
4. Keep every prop strictly authentic to its chapter setting (no tomb arches/stone braziers on modern steel ships or prisons, no mine carts or green poison gas on Cairo metro viaducts; use `"style": "steam"` on modern industrial ship vents and reserve green `"fumes"` for ancient shrine chambers L15).
5. Keep existing automated test anchors intact unless updating the tests in the same commit:
   - `L05`: `l05_counterweight_puzzle` (`x=71.0`, `CounterweightGate`, `weight_shift` power gate).
   - `L08`: `l08_reversed_puzzle` (`x=96.0`, `MuralSealGate`, reversed `seal -> crown -> bird`).
   - `L10`: `l10_power_lever` (`x=20.5`), `boss_gunship_rig` (`x` in `25..90`), `CollapseStone_89`.
   - `L11`: `l11_false_memory` Mind Room (`EchoSealGate`, 3-step `D05` reveal).
   - `L12`: `l12_cell_lever` (`x=22.0`), 3 `prison_worker` NPCs, `CellGate`, `boss_rashid` (`x` in `25..90`, `non_lethal_defeat: true`).
   - `L15`: `l15_tariq_keycard` (`x=80.0`), `l15_shrine_lock` (`x=93.5`, `ShrineVaultGate`), ally Kareem.
   - `L16`: `boss_kareem` (`x` in `25..90`, `non_lethal_defeat: true`), `OathGate`, `oath_stone` (`x=112.0`), `CaveSealBlock` (`seal_x=96.0`), exact `D07` question.
5. Please return layouts one act at a time (Act 1: `L01–L04`, Act 2: `L05–L08`, Act 3: `L09–L12`, Act 4: `L13–L16`) or commit updated `s1r_l03..l16.json` drafts directly on `ai/season1-production` so Antigravity can import, test, and capture screenshots immediately.


---

# ChatGPT Delivery — Act 1 Authored Layout Package (L01–L04)

**Status:** Design delivered to Antigravity for implementation. This is a level-specific layout pass, not permission to replace approved story beats or to mark runtime QA complete.

## Act-wide direction

Act 1 must feel like one chase that grows into a mystery: a wet working port, a silent museum, a dangerous night train route, then a crowded auction ship. Do not reuse the same three-wing combat template. Each chapter has its own movement language, room shapes, enemy purpose, light, props and exit logic.

- L01–L02 are bespoke hand-authored scenes. Preserve their existing tested geometry and mechanics; dress and tune only where the scene source supports it. Do not convert them to generic JSON wings.
- L03–L04 are data-driven. Replace all generic `W2_` / `W3_` repeated deck sections with the authored route concepts below. Keep stable test IDs unless a same-commit test update is made.
- Target first-clear time: L01 12–16 min; L02 10–14 min; L03 12–16 min; L04 14–18 min. These are design targets, not measured claims. Do not inflate time with enemy HP alone.
- Maintain two-lane combat (Z=0 and Z=-4), safe gaps no wider than 3.8 m unless a supported traversal bridges them, checkpoint/trap separation >=2 m, enemy-clear exit locks on action arenas, and zero physical mummies in Act 1.
- Use the existing verified art inventory in this file. Do not invent asset paths. Add only props whose exact paths are listed above or already present in the relevant level JSON.

## L01 — Rain on Pier Nine (bespoke scene; preserve)

**Spatial identity:** A long, wet port operation with a readable left-to-right route, not a tomb corridor.

1. **Pier approach (X 0–34):** Establish the contract and rain-soaked working port. Keep the player-facing route clear; use bollards, dock lamps, stacked barrels and distant ship silhouettes to show scale. A high optional ledge rewards exploration but must not bypass the main route.
2. **Crane-and-container traverse (X 34–78):** The crane load and steam vents create timed movement windows. Keep shadows/warnings readable before damage. The player crosses unstable dock sections and uses the existing ledge/chain traversal.
3. **Guarded loading deck (X 78–124):** Four human guards create the first meaningful combat lesson. Use cargo stacks as cover and a clean arena boundary; do not place a checkpoint inside the hazard/combat overlap.
4. **Alarmed barge approach (X 124–174):** Alarm lights, shutter and moving load turn the route into a forward chase. The exit gate must remain closed until its intended encounter/lever condition is met.
5. **Cargo hold / Crate 09 (X 174–222):** Narrow sightlines, one trapped worker, sealed crate. Preserve D01 exactly: crate stays sealed; the player hears exactly three knocks in L01 and no other knock sequence is added.
6. **Security chief deck (X 222–258):** A compact, readable chief + flanker encounter with enough room to dodge and switch target lanes. Do not spawn a mummy or imply one is physically present.
7. **Timed extraction (X 258–282):** A clear return-to-van route. Preserve the retryable delivery rule: crate must be carried or within the existing six-metre validation range; an early rejected overlap must not consume the exit trigger.

**Do not change:** crate size/carry behavior, exactly-three-knock canon, timer retry behavior, van validator, L01 ending question, or the already tested tutorial/drop transforms.

## L02 — Hall of Erased Faces (bespoke scene; preserve)

**Spatial identity:** A museum investigation that descends into a lower archive. Its tension comes from empty faces, power failure and a careful scan—not a combat gauntlet.

1. **Museum arrival / closed gallery (X 0–35):** Establish the empty display plinths and erased royal faces. Keep Crate 09 visibly sealed and in the team's custody; no knocks here.
2. **Gallery investigation (X 35–75):** The player and Nour inspect different clues. Nour must take an active engineering action, not simply stand beside Jashu. Use statue, nameplate and relief props to support the investigation.
3. **Service lift and power route (X 75–112):** The lift/lever puzzle creates a vertical transition. The route should make the player understand that Nour's observation and Jashu's physical action are both needed.
4. **Lower archive (X 112–158):** Tight shelves, broken records and one human intruder encounter. Keep the threat human; no mummy, mummy prop or supernatural enemy.
5. **Stone Recall chamber (X 158–190):** A short, controlled memory fragment gives the first power reveal. It must remain incomplete and must not reveal Kareem as a saviour or disclose Tariq's betrayal.
6. **Final scan / return route (X 190–220):** Preserve the single isolated scan knock exactly as specified by D02. Nour secures the register; the ending question remains “Who wanted this king to be forgotten?”

**Protected boundary:** Do not open, read, edit, format, restore, migrate, rename, stage or commit `data/levels/s1_l02.json`. The reboot scene's separate files do not waive that lock.

## L03 — The Night Viaduct (replace repeated wings with a moving-train pursuit)

**Spatial identity:** A night chase across a metro viaduct. The route should alternate between platform, train roof, signal infrastructure and a final manifest interception. No tomb doors, no generic corridor wings.

**Authored route, left to right (metres):**

| Segment | X range | Space and gameplay purpose |
|---|---:|---|
| A. Platform 9 approach | 0–34 | Concrete platform, timetable board, signal relay, one low-risk human ambush. Establish the train and the route. |
| B. Gap / train-roof crossing | 38–74 | Preserve the existing 4 m interruption only if bridged by the three train-roof unstable slabs and existing traversal. The player crosses a moving train roof under falling debris; this is the chapter's signature traversal beat. |
| C. Signal cabin | 74–116 | A raised signal booth overlooks the train. The player reaches the lever by a short upper ledge/chain route, opens the signal gate, then faces a shield + flanker holdout. |
| D. Switchyard service trench | 116–176 | Drop to a lower maintenance lane with cable trays, parked maintenance trolley, one shielded guard and one flanker. Add a side service alcove with a cache and a short climb back to the main line. |
| E. Express-car roof chase | 180–224 | A narrow roof route with staggered cover ribs and a single gap bridged by a wall-run/chain. A rifleman fires from the rear lane; the player must advance rather than camp. |
| F. Manifest platform | 224–314 | Final station platform with a forked upper service gantry and lower ticket hall. Clear the final human squad, reach the manifest case, and exit toward the Nile barge lead. |

**Geometry direction:** Retain the existing overall 314 m footprint and the working entry/roof/signal landmarks, but rename all repeated `W2_L03_*` and `W3_L03_*` IDs to meaningful IDs (e.g. `Switchyard_*`, `ExpressRoof_*`, `ManifestPlatform_*`). Replace the two repeated long flat decks with a distinct lower trench and raised roof/gantry route. Do not add a new ability requirement; L03 occurs before Weight Shift.

**Encounter grammar:** First encounter is a brief platform warning; second teaches shield + elevated rifle lane; third is a short trench ambush; final platform is a multi-angle holdout. The exit remains enemy-clear gated. Avoid five enemies standing in one flat row.

**Story staging:** Nour's opening line points to the train. Jashu's signal line triggers at the cabin, not in the middle of a disconnected combat wing. The manifest reveal occurs only after the player reaches the final platform. Ending question stays “Who is selling the king's secret tonight?”

**Dressing:** Use metro train, signal relay, wall lamps, concrete pillars, service crates, cable trays and maintenance trolley from existing assets. The station should visibly feel different from the port and museum.

## L04 — The Auction Ship (replace repeated wings with a vertical ship infiltration)

**Spatial identity:** A working Nile cargo vessel turned into a secret auction. The level is a ship cross-section: exposed upper deck, cargo hold, engine/ballast space, then stern auction vault. It must not resemble L03's train route.

**Authored route, left to right (metres):**

| Segment | X range | Space and gameplay purpose |
|---|---:|---|
| A. Stern boarding deck | 0–42 | Mooring ropes, bollards, crates and lanterns. Introduce armed guards and show the auction guests above/behind the player. |
| B. Crane and rigging lane | 42–82 | Cross a suspended cargo load and wet planks. Use a high chain/ledge shortcut as optional loot, not as a mandatory bypass. |
| C. Auction hold | 86–122 | Main reveal space: silhouettes behind canvas, crates with lot numbers, a raised bidding platform. The two-symbol cargo lock opens the vault route. |
| D. Ballast / engine crawlspace | 122–184 | Descend into a cramped lower deck with pipes, low beams, one steam hazard and a side route to a chest. Use a short ladder/ledge rise to return to the upper deck. |
| E. Stern winch gallery | 190–226 | A vertical winch room with suspended cargo, a timed swing blade and a lever-operated bulkhead. This is the chapter's traversal/combat blend. |
| F. Nesu-Nakht vault | 232–320 | Final hold beneath the stern. The first Heart Scarab Shard is behind the cargo lock. Kareem's escape is staged in a separate exit sightline; Nour identifies the clay tag. The player must collect shard 1 before the exit can complete. |

**Geometry direction:** Keep the existing shard progression and puzzle identity, but rename all repeated `W2_L04_*` / `W3_L04_*` IDs to meaningful ship spaces (`Ballast_*`, `WinchGallery_*`, `NesuVault_*`). Replace the repeated flat deck pieces with lower ballast floor, raised winch platform and a short stern vault approach. The first shard remains shard 1/4 and the level remains free of physical mummies.

**Encounter grammar:** Boarding guards are spaced to introduce the ship's cover; the auction hold has a brief controlled encounter; ballast is a close-range ambush; winch gallery is a traversal hazard with a small squad; vault is a final arena with clear vertical lanes. Do not simply add enemies to increase duration.

**Story staging:** The player sees the auction before understanding what is being sold. The cargo lock is solved before shard recovery. Nour reads the Nesu-Nakht clay tag. Kareem reacts with fear and escapes; do not reveal his full motives or make him a simple villain. Preserve the ending question: “Why does Kareem fear this old stone?”

## Act 1 acceptance gate

Antigravity should implement the L03/L04 geometry and dressing as a coherent pass, then run the existing campaign and asset suites. In addition:
- Verify every floor gap <=3.8 m or visibly bridged by a supported traversal element.
- Verify each checkpoint is >=2 m from every trap.
- Verify every gate ID referenced by a lever or enemy exists.
- Verify every enemy gate unlock ID resolves and no enemy spawns behind a permanently closed gate.
- Verify the L04 shard remains required for exit and is collectible on the main route.
- Verify all four levels preserve their approved final questions and no physical mummy appears in L01–L04.
- Capture one clean 1280x720 runtime screenshot for each L01–L04 plus one screenshot per distinct L03/L04 traversal/combat signature.
- Report measured first-clear timing separately from estimates. Do not mark Act 1 complete based only on JSON validation or headless loading.
