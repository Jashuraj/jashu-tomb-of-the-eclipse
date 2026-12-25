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
`prop_ancient_crate.png`, `prop_blast_shutter_side.png`, `prop_boulder.png`, `prop_brazier.png`, `prop_cell_switch.png`, `prop_checkpoint_lamp.png`, `prop_climb_chain.png`, `prop_coin.png`, `prop_crane_container_load.png`, `prop_crate_09.png`, `prop_crumbling_slab.png`, `prop_crusher_gate.png`, `prop_dock_lamp_wall.png`, `prop_escape_van.png`, `prop_exit_zodiac_boat.png`, `prop_grenade_bomb.png`, `prop_hanging_lantern.png`, `prop_iron_gate.png`, `prop_iron_gate_side.png`, `prop_keeper_flame_statue.png`, `prop_keycard.png`, `prop_lane_portal_arch.png`, `prop_lever.png`, `prop_lever_pulled.png`, `prop_loot_chest.png`, `prop_metro_train.png`, `prop_mine_cart.png`, `prop_mirror_plate.png`, `prop_mooring_bollard.png`, `prop_museum_statue.png`, `prop_oath_stone.png`, `prop_obelisk.png`, `prop_padlock.png`, `prop_pendulum_blade.png`, `prop_pressure_plate.png`, `prop_rolling_boulder.png`, `prop_sarcophagus.png`, `prop_shipping_barrels.png`, `prop_signal_relay.png`, `prop_spike_trap.png`, `prop_steam_vent_pipe.png`, `prop_stela.png`, `prop_stone_pillar.png`, `prop_tomb_arch_exit.png`, `prop_tomb_door.png`, `prop_tomb_door_side.png`, `prop_turret.png`, `prop_wall_relief.png`, `prop_wall_sconce.png`, `prop_wood_support.png`, `prop_workbench.png`.

---

## Locked Anchors & Hard Rules

1. Keep **D01–D10** exact (`data/levels/s1_l02.json` UNTOUCHED forever!).
2. Keep every gap `<= 3.8 m` (or bridge with `unstable_floors` / `wall_runs` / `chains`).
3. Keep every checkpoint `>= 2.0 m` horizontally away from every trap.
4. Keep existing automated test anchors intact unless updating the tests in the same commit:
   - `L05`: `l05_counterweight_puzzle` (`x=71.0`, `CounterweightGate`, `weight_shift` power gate).
   - `L08`: `l08_reversed_puzzle` (`x=96.0`, `MuralSealGate`, reversed `seal -> crown -> bird`).
   - `L10`: `l10_power_lever` (`x=20.5`), `boss_gunship_rig` (`x` in `25..90`), `CollapseStone_89`.
   - `L11`: `l11_false_memory` Mind Room (`EchoSealGate`, 3-step `D05` reveal).
   - `L12`: `l12_cell_lever` (`x=22.0`), 3 `prison_worker` NPCs, `CellGate`, `boss_rashid` (`x` in `25..90`, `non_lethal_defeat: true`).
   - `L15`: `l15_tariq_keycard` (`x=80.0`), `l15_shrine_lock` (`x=93.5`, `ShrineVaultGate`), ally Kareem.
   - `L16`: `boss_kareem` (`x` in `25..90`, `non_lethal_defeat: true`), `OathGate`, `oath_stone` (`x=112.0`), `CaveSealBlock` (`seal_x=96.0`), exact `D07` question.
5. Please return layouts one act at a time (Act 1: `L01–L04`, Act 2: `L05–L08`, Act 3: `L09–L12`, Act 4: `L13–L16`) or commit updated `s1r_l03..l16.json` drafts directly on `ai/season1-production` so Antigravity can import, test, and capture screenshots immediately.
