# L03–L16 Design Parity Brief — L01/L02 Quality Gate

**Goal:** Bring every reboot level to the same authored, readable, polished gameplay presentation established by L01/L02, while respecting the approved 16-level campaign canon. This is an implementation directive, not approval to alter story canon.

## Current audit observations

The current bridge marks L03–L16 `playable_provisional`, `story_status: provisional`, `art_status: provisional_reused_backdrop`, and `user_approved: false`. The actual `data/season_1_reboot/levels/s1r_l03.json` through `s1r_l16.json` all set `meta.provisional_story: true`.

The data snapshot is a functional blockout rather than production parity:
- All 14 reboot JSONs use a checkpoint at x=18; most also start at [3, 0.5, 0]. Many use similar straight floor segments at y=0 and a simple exit gate.
- All 14 currently have six coin pickups and one chest; pickup placement/reward pacing is not sufficiently authored by level.
- L10 has only the boss, 3 floor segments, an exit gate and checkpoint in the level data; it has no crane/chain route, power-routing interaction, ledge/unstable floor/trap or authored collapse escape in that data snapshot.
- L11 contains one short story beat and a rockfall route but does not yet describe the full three-step Mind Room Lie Breaker sequence.
- L12 has a working lever/worker/Rashid flow in shared code, but the surrounding prison approach and capture staging still require a visual/gameplay pass.
- L14 contains the first physical Linen Husk and a glyph-sequence puzzle; L15 has crawlers/Khopesh plus Kareem ally; these must become authored encounters, not just enemy drops on a straight floor.
- Several levels still reuse music references from other levels (including L05/L08/L09/L13 combat paths), and L14/L15 each use the same explore/combat track. The new ambience bed is a separate layer and does not solve the score issue by itself.

## Required per-level production checklist

For every L03–L16, complete and document all of the following:

1. **Visual identity:** Unique location silhouette, foreground/midground/background depth, biome-specific material treatment, lighting and color grade, prop clusters with correct grounding/shadows, landmarks visible before arrival, and no empty/flat placeholder stretches. Match the clarity/readability of L01/L02; do not reuse the same backdrop for every chapter.
2. **Authored route:** At least one signature traversal or environmental interaction, a clear main path, one optional risk/reward path, safe landing/return logic, fair checkpoint placement, and distinct route geometry. Do not use the same checkpoint x=18 by default unless the level's pacing proves it.
3. **Encounter grammar:** Quiet discovery → mechanic teaching/foreshadow → escalation → signature encounter/set-piece → consequence/exit. Enemies support the level theme; do not pad duration with repeated waves or inflated HP.
4. **Hazard readability:** Warning shadow/light/sound precedes the hazard; active window, damage zone and recovery route are legible; test hitboxes and edge cases.
5. **Story staging:** Use the right scene-specific NPCs, authored dialogue/comic panel beats, camera framing and interaction animations. No placeholder capsule/nameplate where a character has an established sprite. Keep VO deferred/temporary until approved.
6. **Audio:** Unique L03–L16 ambience from `AI_BRIDGE/AUDIO_INTEGRATION_BRIEF.md`, event-driven SFX, distinct exploration/combat state, dialogue ducking, and silence/negative space for reveals.
7. **UI/accessibility:** Objective, checkpoint, interaction prompts, boss bar and dialogue never obscure each other; maintain readable contrast, controller and Android touch support.
8. **Evidence:** Capture at least four live runtime frames per level (start/readability, signature mechanic, encounter/set-piece, exit/story beat), plus a concise manual play checklist and automated regression results. A JSON parse or headless scene load alone is not visual/gameplay approval.

## Level-specific identity requirements

- **L03 — The Night Viaduct:** Fast pursuit over metro/viaduct structures; rail/manifest trail, train movement/roof traversal, shield/breacher encounter, signal gate, readable chase escalation. Preserve no-mummy rule.
- **L04 — The Auction Ship:** Ship decks at distinct heights, rigging/chain route, cargo manipulation or weight puzzle, auction discovery and Shard 1; water/ship motion sells location.
- **L05 — The Bent Passage:** Teach Weight Shift through an understandable before/after route; asymmetrical bent-pyramid corridors, pressure/weight puzzle, controlled sand/stone hazards; no physical mummy.
- **L06 — The Sand Warden:** Boss-first arena that teaches readable telegraphs, dodge windows, weak-point/phase changes and environmental response; aftermath reveals claw marks only, not a mummy.
- **L07 — The Red Dust Workbench:** Intentional camp breather with Nour/Khaled/Jashu agency; teach Cold-Weld as an actual usable traversal/metal interaction, distinct workbench composition and safe return route.
- **L08 — Forty-Three Degrees:** Red Pyramid exploration, backwards warning/mural reveal, a route/puzzle that makes the clue meaningful, heat/sand pressure, shard 2. Mummy remains mural-only.
- **L09 — The Unfinished Obelisk:** Quarry verticality, legacy turret mechanics only where selected, crane/stone logistics, telegraphed turret lanes and subtle Tariq funding evidence. No mummy.
- **L10 — Iron Wing Down:** Distinct multi-phase Gunship Rig boss; crane/chain traversal, power routing/weak-point disable, cover and spotlight telegraphs, moving hazards, post-boss collapsing escape. Boss must interact with the environment.
- **L11 — Pink Stone Echo:** Barge rockfall rescue plus full playable three-step Mind Room Lie Breaker. Make each false-memory clue interactive/readable; Kareem saves Jashu; no physical mummy.
- **L12 — The Captain's Decree:** Prison-cell approach, meaningful lever choice/release, freed workers have a clear route to the yard, Rashid duel resolves non-lethally, visible disarm/capture and Tariq warning. Workers need a real walk animation or convincing animation blend.
- **L13 — The Bitter Cup:** Sinai Forest of Stones route with Khaled's tea, bitter-cup story beat and golden-cup vision only; the vision should use camera/audio/light language without spawning a physical mummy.
- **L14 — The First Alphabet:** Turquoise mine descent, alphabet/glyph puzzle with learnable clue, ward break, first physical Linen Husk reveal at a controlled camera beat, then escape/combat.
- **L15 — The Broken Seal:** Multi-chamber inner shrine, distinct Tomb Crawler/Khopesh behaviour, Shard 4, Tariq keycards and Kareem ally encounter with clear companion staging and safe combat spacing.
- **L16 — The Oath Stone:** Summit ascent, Oath Stone interaction and non-lethal Kareem duel; full Tariq betrayal-memory sequence, explosive cave seal, Jashu trapped, Nour/Kareem rescue start; exact three-knock echo and exact D07 final question.

## Canon locks — do not change

- D01: Crate 09 remains sealed throughout Season 1; its contents are never revealed.
- D02: L01 exactly three Crate 09 knocks; L02 one isolated knock; no Crate 09 knocks L03–L15; L16 Oath Stone exactly three knocks.
- D03: Heart Scarab origin and four-shard history remain as locked.
- D04: Rashid survives L12 and is captured alive by freed quarry workers; he warns Jashu about Tariq.
- D05: L02 remains a subtle hint; full Kareem false-memory reveal only in L11.
- D06: Reuse selected legacy turret mechanics in L09 only; L10 remains the Gunship Rig boss; do not transplant old L13.
- D07: Exact final question: “Can Nour and Kareem save Jashu before the mountain closes?”
- D08: Never open, read, edit, format, restore, migrate, rename, stage or commit `data/levels/s1_l02.json`.
- D09: Tariq secretly funds L10 gunship; hints L09/L10; Rashid confirms in L12.
- D10: Temporary TTS only; final VO remains deferred, free/local only.

## Execution and acceptance

Work on `ai/season1-production` only. Preserve L01/L02 and any hand-edited level data. Do not run `tools/gen_s1_reboot_levels.py` over authored files without first reporting exact overwrite scope and receiving approval. Recheck every path against the runtime scenes, not legacy files under `data/levels/`.

Acceptance for this pass is per-level: visual/runtime screenshots, distinct level loop, audio resources loaded and triggered, no canon regressions, all campaign regression suites green except the explicitly tracked legacy sniper assertion, plus PC and Android smoke runs. Do not call the campaign AAA or production-ready solely because files import or headless tests pass. Keep `user_approved:false` until user playtesting.


---

## Superseding full production direction — 2026-12-25

Read and execute `AI_BRIDGE/CAMPAIGN_PRODUCTION_BLUEPRINT.md` alongside this file. The new blueprint contains the source-informed per-level review for L01–L16, specific prop placement anchors, progressive difficulty/time targets, animation coverage, dialogue VO, audio score requirements and acceptance gates. Where this older parity brief is less specific or conflicts with the new full-season blueprint, **the blueprint is the controlling design direction**. The old canon locks and D08 protection remain in force.

User playtest feedback: the current campaign can be cleared in roughly five minutes. This is a P0 pacing/content-depth failure, not a reason to inflate health. Antigravity must measure first-play times and deliver genuinely authored gameplay.


## D06 L10 Pylon Resolution (2026-12-30, commit `f34e965`)
- **Chosen effect:** Removing `ArenaTurret_1` keeps quarry turrets strictly L09-only (`D06`). Grounded `ArenaPylon_1` (`prop_signal_relay.png` + plinth, 0 added `OmniLight3D`) sits beside `l10_power_lever` (`CUT PYLON POWER`). Disabling it dims the pylon mast/beam, lights the red offline indicator, and calls `BossGunshipRig.set_pylon_support_active(false)`: dims searchlight (`alpha 0.30 -> 0.14`, red to amber), eases strafe tempo (`1.0x -> 0.85x`), slows attack cadence (`1.0x -> 0.78x`), and widens red-missile parry window (`1.25s -> 1.65s`). It never damages/kills the boss, skips phases, or disables the red-missile Gun-Parry counterplay. Verified by `tests/test_l10_pylon_d06.tscn` (`36/36`), `l10_pylon_powered.png`, and `l10_pylon_offline.png`.
