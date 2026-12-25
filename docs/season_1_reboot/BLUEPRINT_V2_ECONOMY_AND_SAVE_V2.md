# Season 1 — Complete Economy Proposal & SaveManager v2 Migration Spec

**Status:** Proposal ready for numerical sign-off (`D11` single-currency approved; `D12` tier structure approved; numerical costs below proposed for review).  
**Base Verified Player Stats (`resources/tuning_config.tres`):**
- `max_hp = 100`
- `slash_damage_1/2/3 = 14 / 17 / 24`
- `pistol_mag_size = 8`, `pistol_max_reserve = 36`, `pistol_reload_duration = 1.10 s`
- `coyote_time = 0.11 s`, `jump_buffer = 0.12 s`, `wall_run_speed = 8.0 m/s`

---

## 1. D11 — Single Currency Audit & SaveManager v2 Migration

### Consumers Found on Disk
- `autoloads/SaveManager.gd`: stored `gold_banked`, `gold_carried`, `scrap_count`, `version: 1`.
- `autoloads/CraftingDB.gd`: deducts `player.gold` for gun welds (`100–150`) and supplies (`50/60`); `cold_welded_bonds` is in-memory only.
- `autoloads/GameManager.gd`: passes `gold_earned` into `SaveManager.record_level_complete(...)`.
- `scenes/interactables/loot_chest.gd`: grants `gold_reward` without persistent pickup ID.
- `scenes/player/Jashu.gd`: `add_gold(amount)` emits `gold_changed`.
- `ui/hud_main.gd`: displays `"GOLD: %d"` (kept for legacy `test_step1.gd`; Reboot levels set `use_coins_label = true` to display `"COINS: %d"`).
- `tests/test_step1.gd:153`: tests raw save/load dict round-trip with `gold_banked = 350`.

### Safe v1 -> v2 Migration Rules (Zero Duplicate Balances)
1. Save file schema bumps to `"version": 2`.
2. Canonical balance key: **`expedition_coins: int`** (single source of truth).
3. When loading a v1 save that contains `gold_banked` and lacks `expedition_coins`:
   - Set `expedition_coins = maxi(0, int(loaded["gold_banked"])) + maxi(0, int(loaded.get("gold_carried", 0)))`.
   - Remove legacy `gold_banked` and `gold_carried` from `current_data` so **no duplicate balance exists** in runtime or newly saved v2 files.
   - `SaveManager.load_game()` continues returning the parsed file dict for legacy `test_step1.gd` compatibility while migrating `current_data`.
4. Add additive persistent fields:
   - `collected_coin_ids: Array[String]` (prevents re-collecting coins/caches after death/reload/replay)
   - `activated_checkpoints: Dictionary` (`"<level_id>" -> Array[String]`)
   - `active_checkpoint_id: Dictionary` (`"<level_id>" -> String`)
   - `persisted_puzzle_flags: Dictionary` (`"<level_id>" -> Dictionary`)
   - `upgrade_tiers: Dictionary` (`vitality`, `combat_training`, `sidearm_handling`, `explorers_grip`, `0..3`)
   - `cold_welded_bonds: Array[String]` (fixes in-memory loss)
   - `settings.vo_volume: float` (default `1.0`), `settings.subtitle_enabled: bool` (default `true`)
5. Always preserve existing `unlocked_levels`, `scarab_shards`, `mind_lies_broken`, `best_ranks`, `equipped_gun_build`, and `settings`.

---

## 2. D12 — Complete Upgrade Proposal (3 Tiers × 4 Categories)

All upgrades are **optional** and **earned through play only** (zero paid currency, zero grinding). Base-stat players can complete Season 1 with skill.

| Category | Tier 1 (Benefit / Cost) | Tier 2 (Benefit / Cost) | Tier 3 (Benefit / Cost) | Total Cost |
| --- | --- | --- | --- | ---: |
| **Vitality** (`max_hp`, base `100`) | `+15 HP` (`115`) / **`110`** | `+30 HP` (`130`) / **`220`** | `+50 HP` (`150`) / **`360`** | **`690`** |
| **Combat Training** (slash dmg, base `14/17/24`) | `+2` dmg (`+12%`, `16/19/26`) / **`120`** | `+4` dmg (`+22%`, `18/21/28`) / **`240`** | `+6` dmg (`+32%`, `20/23/30`, `-12%` slash lock) / **`380`** | **`740`** |
| **Sidearm Handling** (mag `8`, res `36`, reload `1.10s`) | `+2` mag (`10`), `+6` res (`42`) / **`110`** | `+4` mag (`12`), `+12` res (`48`), `-0.15s` reload / **`230`** | `+6` mag (`14`), `+18` res (`54`), `-0.28s` reload / **`360`** | **`700`** |
| **Explorer's Grip** (base coyote `0.11s`, chain/wall forgiveness) | `+0.03s` coyote, `+15%` chain grab radius / **`90`** | `+0.05s` coyote, `+25%` chain grab, `+10%` climb speed / **`190`** | `+0.07s` coyote, `+35%` chain grab, `+18%` climb speed / **`310`** | **`590`** |
| **Full Max All 4 Tracks** | `430` | `880` | `1,410` | **`2,720`** |

*Note on CraftingDB welds:* Existing `CraftingDB` gun welds (`100–150` coins) stay optional specialist tools using the exact same `EXPEDITION COINS` balance.

---

## 3. Expected Coin Earnings Per Level (Season 1 — 16 Levels)

| Lvl | Main Route Coins | Optional / Risky Route | One-Time Cache / Boss | Level Total |
| --- | ---: | ---: | ---: | ---: |
| L01 — Rain on Pier Nine | `60` (`6 × 10`) | `50` (crane catwalk risk line) | `40` (barge cargo cache) | **`150`** |
| L02 — Hall of Erased Faces | `50` | `60` (archive shelf + chain) | `30` (erasure puzzle) | **`140`** |
| L03 — The Night Viaduct | `60` | `60` (roof jump + booth) | `40` (relay puzzle) | **`160`** |
| L04 — The Auction Ship | `50` | `70` (rigging chain + store) | `60` (Shard 1 / enforcer) | **`180`** |
| L05 — The Bent Passage | `50` | `70` (high chain + sealed) | `40` (counterweight) | **`160`** |
| L06 — The Sand Warden | `30` | `50` (upper arena ledges) | `120` (Boss 1 cache) | **`200`** |
| L07 — The Red Dust Workbench | `40` | `60` (ravine + tool cache) | `40` (workbench repair) | **`140`** |
| L08 — Forty-Three Degrees | `60` | `70` (high ledge + escape) | `50` (mirror puzzle) | **`180`** |
| L09 — The Unfinished Obelisk | `60` | `70` (crane chain + trolley) | `40` (guarded cache) | **`170`** |
| L10 — Iron Wing Down | `40` | `60` (high crane route) | `130` (Boss 2 cache) | **`230`** |
| L11 — Pink Stone Echo | `50` | `60` (moving cargo + upper) | `40` (memory anchor) | **`150`** |
| L12 — The Captain's Decree | `50` | `60` (cell block route) | `120` (Rashid reward) | **`230`** |
| L13 — The Bitter Cup | `50` | `70` (rock chain + shelter) | `40` (shadow puzzle) | **`160`** |
| L14 — The First Alphabet | `60` | `70` (pre-ward chain) | `50` (alphabet puzzle) | **`180`** |
| L15 — The Broken Seal | `60` | `80` (hidden shrine + upper) | `80` (four-symbol + champ) | **`220`** |
| L16 — The Oath Stone | `60` | `70` (summit detour) | `120` (four-shard + final) | **`250`** |
| **Season 1 Total** | **`830`** | **`1,030`** | **`1,040`** | **`2,900`** |

### Expected First-Time Player Progression (No Grinding)
- **Ordinary player** (~60% collection + main caches = **`~1,740 coins`**):
  - After L01 (`~100–130`): Buys **first Tier 1** (`Vitality`, `Sidearm`, or `Explorer's Grip`).
  - By L04 (`~400`): Reaches **3× Tier 1** upgrades across preferred style.
  - By L08 (`~820`): Holds **2× Tier 2 + 2× Tier 1** (feels tangible before pyramid gauntlet).
  - By L12 (`~1,280`): Holds **3× Tier 2 + 1× Tier 1** entering Act IV.
  - By L16 (`~1,740`): Maxes **1–2 favorite Tier 3 tracks** plus **Tier 2** in remaining tracks.
- **Completionist / risk-taker** (`~2,500–2,900 coins`):
  - Reaches **all 4 tracks Tier 3** (`2,720`) OR mixes Tier 3 upgrades with Cold-Weld gun recipes without farming.
- **Meaningful optional rewards:** Optional risky lines yield **~35% of campaign coins (`1,030 / 2,900`)**, noticeably accelerating Tier 2/3 power while never blocking completion.
- **Zero grind:** Because `collected_coin_ids` locks every pickup, replaying checkpoints never inflates coin balance.
