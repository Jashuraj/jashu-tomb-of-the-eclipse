# JASHU: TOMB OF THE ECLIPSE — Season 1 Audio Integration Brief

**Scope:** L03–L16 only. Preserve the current L01/L02 sound design unless a verified bug requires a separate fix. The pack is original procedural sound design, not ripped game audio.

## Pack contents
- 14 unique, seamless environment beds, one for every L03–L16 scene.
- 50 one-shot effects covering movement, traversal, mechanisms, powers, pickups, combat, enemy identity, environmental events, story beats and UI.
- 48 kHz, stereo OGG Vorbis q5. Import into Godot 4.7.2.
- Exact file paths, intended level, category, loop/spatial metadata are written to `assets/audio/generated_s1/AUDIO_MANIFEST.json`.

## Generate in the project

Run from the Godot project root:

```bash
python tools/generate_s1_audio_pack.py --out assets/audio/generated_s1 --ambience-seconds 22
```

Requires Python 3.10+, NumPy and FFmpeg with libvorbis. The generator is deterministic, original and safe to rerun; it only writes beneath the requested output folder. Do not regenerate or overwrite L01/L02 files.

## Godot integration requirements

1. Add dedicated `Ambience` and `SFX` buses; keep Music and Dialogue separated. Start ambience around -18 to -14 dB relative to dialogue and tune by ear; never mask dialogue, puzzle cues or combat warnings.
2. Use one looping `AudioStreamPlayer` per level for ambience. Crossfade between scenes over 1.0–1.8 seconds; do not restart a loop on every checkpoint/death/retry.
3. Use pooled `AudioStreamPlayer3D` nodes for positional world sounds (steps, chains, impacts, enemies, traps, mechanisms); use `AudioStreamPlayer` for UI/story. Avoid a new player node per footstep.
4. Footsteps must match actual floor material. Add small pitch/volume variation (about ±3–5%) and never play a footstep while airborne. Use animation/event markers or contact-confirmed transitions.
5. Hazard, boss and moving-prop warning cues must arrive before damage. Keep warning frequencies distinct from impact/explosion frequencies.
6. Duck music/ambience under dialogue and story reveals. Story stingers should not stack with full-volume combat cues. Never hard-cut a long ambience bed on a transition.
7. Verify resource paths in editor and exported builds. Check OGG import/loop behaviour in Godot 4.7.2 `gl_compatibility`; repeat on Android export.
8. Add an automated resource-load smoke test for every manifest entry. Verify the Oath Stone knock event is requested exactly once and only in L16.
9. Capture live runtime audio/event evidence for each level: exploration, signature interaction, combat/boss, story transition. Add the checklist and exact test output to `AI_BRIDGE/TEST_RESULTS.md`.

## Level-specific ambience / SFX plan

| Level | Environment bed | Signature events |
|---|---|---|
| L03 The Night Viaduct | `ambience/l03_metro_viaduct_night.ogg` | Metal/stone footsteps, chain swing, rope tension, ledge catch/mantle, signal lever, gate, rifle ricochet; train/chase transitions drive intensity. |
| L04 The Auction Ship | `ambience/l04_nile_auction_ship.ogg` | Wood footsteps, rigging chain, rope tension, glyph rotate/lock, cargo movement, Shard 1 pickup. |
| L05 The Bent Passage | `ambience/l05_bent_pyramid_passage.ogg` | Sand steps, stone drag, Weight Shift, steam vent, falling stone, scarab skitter, gate mechanism. |
| L06 The Sand Warden | `ambience/l06_sand_warden_arena.ogg` | Warden roar on boss reveal/telegraph, heavy impacts, sand gust, boss phase cues. No physical mummy vocal or spawn in L06. |
| L07 The Red Dust Workbench | `ambience/l07_red_dust_workbench.ogg` | Camp/workbench tool foley, Cold-Weld, metal lock click, low fire/wind; intentional breather/tutorial, not constant combat. |
| L08 Forty-Three Degrees | `ambience/l08_red_pyramid_degrees.ogg` | Sand gust, stone fall, trap warnings, scarab skitter, backwards-warning/vision cue; retain mural-only mummy hint. |
| L09 The Unfinished Obelisk | `ambience/l09_aswan_unfinished_obelisk.ogg` | Crane chain load, rope tension, turret servo lock, ricochet, lever and stone movement; every hazard telegraphs. |
| L10 Iron Wing Down | `ambience/l10_gunship_rig_arena.ogg` | Gunship engine pass, rotor/chain load, explosion, falling stone, heavy collapse; sync to authored boss phases and collapsing escape. |
| L11 Pink Stone Echo | `ambience/l11_pink_granite_barge.ogg` | Wood steps, Nile/hull knocks, rockfall/collapse, Kareem rescue, memory reveal stinger; thin the mix during the three-step Lie Breaker reveal. |
| L12 The Captain's Decree | `ambience/l12_granite_prison.ogg` | Lever, cell gate, prison chains, combat, weapon disarm/drop/surrender, worker capture and Tariq warning. Never use a death sting for Rashid. |
| L13 The Bitter Cup | `ambience/l13_sinai_forest_of_stones.ogg` | Tea pour/cup foley, restrained golden-cup vision shimmer, open-ridge wind, sand/brush and human combat cues. Vision is not a physical mummy encounter. |
| L14 The First Alphabet | `ambience/l14_turquoise_mines.ogg` | Glyph rotate/lock, mineral resonance, Shard 3 pickup, Linen Husk emergence and first physical mummy combat. |
| L15 The Broken Seal | `ambience/l15_inner_turquoise_shrine.ogg` | Crawler hiss, Khopesh sweep, Kareem's controlled ally swing, Shard 4 pickup and shrine gate/trap sounds. Make Kareem's cues distinguishable from enemies. |
| L16 The Oath Stone | `ambience/l16_oath_stone_summit.ogg` | Oath Stone three knocks, Kareem's controlled duel, surrender/disarm, explosives/cave collapse, cliffhanger stinger. Three-knock sample is L16 only. |

## Canon and mix locks

- `story_oath_stone_three_knocks.ogg` contains exactly three isolated knocks. Use it only for the Oath Stone echo in L16. Never attach it to Crate 09 or any L03–L15 beat.
- Do not add Crate 09 knocks in L03–L15. L01 has its own approved exact three knocks; L02 has its own isolated one knock. Do not replace either with this pack.
- L06 remains claw-marks-only; L08 is mural-only; L13 is vision-only. The first physical mummy debut remains L14.
- Rashid in L12 and Kareem in L16 survive. Their surrender cue is a weapon disarm/drop, not a death cue.
- Keep temporary VO and final VO separate. Do not synthesize character voice performances from these sound effects.

## Production note

This pack is an original procedural sound-design layer suitable for implementation and iteration. It is not a finished orchestral/adaptive score or a substitute for final recorded Foley and approved voice performances. Keep current explore/combat music references until separately audited and replaced with level-specific music approved for the campaign.
