# Locked Canon & Hard Decisions (D01–D16)

Do NOT alter any rule below without explicit user approval following Problem -> Proposal -> Benefit -> Impact -> Approval.

## Approved Decisions (D01–D10)
- **D01 — Crate 09:** Sealed throughout Season 1. Recovered in L01, exterior scan in L02, stored safely in Cairo Museum. Nobody opens it. Contents hidden.
- **D02 — Knocking Motif:** L01: 3 knocks inside Crate 09. L02: EXACTLY 1 isolated knock during Nour's scan. L03–L15: zero knocks. L16: Oath Stone echoes exact same 3-knock rhythm (unexplained).
- **D03 — Heart Scarab Shards:** Created under King Nesu-Nakht with loyal keepers, broken and hidden into 4 pieces by royal court. Collected in L04 (Shard 1), L08 (Shard 2), L14 (Shard 3), L15 (Shard 4).
- **D04 — Captain Rashid:** Survives L12 boss encounter. Disarmed and captured alive by freed quarry workers. Delivers warning about Dr. Tariq. Do NOT kill him.
- **D05 — Kareem's False Memory:** Full reveal occurs in L11. L02 may show only a subtle hint that Stone Recall can be incomplete. Do NOT reveal Kareem's true intentions in L02.
- **D06 — Quarry Turrets:** Reuse selected turret mechanics/assets in L09 only. L10 retains Iron Wing Gunship Rig boss.
- **D07 — Level 16 Final Question:** Exact wording: `"Can Nour and Kareem save Jashu before the mountain closes?"` Second Crown stays unresolved entering Season 2.
- **D08 — Protected Legacy File:** `data/levels/s1_l02.json` MUST NEVER be opened, read, edited, formatted, restored, migrated, renamed, or staged. Keep local modified state untouched.
- **D09 — Gunship Sponsor:** Dr. Tariq secretly funded L10 Gunship Rig. Subtle clues in L10; Rashid confirms in L12.
- **D10 — Voice Production:** Existing TTS clips are dev placeholders only. Final VO requires phone-mic test (1 Narrator + 1 Jashu) before full cast. Zero paid credits without explicit approval.

## Shared System Directions (D11–D16)
- **D11:** Single currency `EXPEDITION COINS` (`expedition_coins` in SaveManager v2, zero duplicate balances).
- **D12:** Three-tier earned-only upgrades (Vitality, Combat Training, Sidearm Handling, Explorer's Grip). Skill-completable without grinding.
- **D13:** Opening graphic-novel comic sequence per level (3–5 panels, provisional art allowed during playable-first phase).
- **D14:** Twin-bowl `KeeperFlameStatue` checkpoints (shoot chest OR melee bowl; persists lit across retries/reloads). Modern relay/winch/brazier skins share `CheckpointManager`.
- **D15:** Reusable `ChainTraversal`, `LeverMechanism`, `PuzzleComponentKit`, `TrapSequenceController`, and `ClimbableLedge` kits.
- **D16:** One reusable `ComicSequencePlayer` serving Prologue + L01–L16.

## Mummy Escalation Lock
- **L01–L05, L07, L09–L12:** Zero physical mummies or hints.
- **L06:** Deep claw marks inside sealed rock only (no mummy).
- **L08:** Chained/wrapped mural only (no mummy).
- **L13:** Golden banquet cup + wrapped shadows vision only (no physical mummy).
- **L14:** First physical `linen_husk` (`MummyEnemy`) debut.
- **L15:** `tomb_crawler` and `khopesh_guardian`.
- **L16:** Waking dead surrounding Jashu at Oath Stone summit.

## Technical Hard Constraints
- Godot `4.7.2`, `gl_compatibility` ONLY (zero Forward+, VoxelGI, SDFGI, volumetric fog, `hint_screen_texture`, or `VideoStreamPlayer`).
- Max `4` active dynamic lights via 10 Hz culling.
- `ALPHA_CUT_DISCARD` on 3D character sprites.
- PC keyboard/mouse AND direct-action Android touch buttons (zero virtual stick).
- `jashu_sheet.png` remains `2048x2048` (`8x8` grid, `256x256` cells).
- Public UI remains strictly spoiler-free.
