# Audio Integration Brief — Generated Pack Decommissioned

**Status:** T-015 generated Season 1 ambience/SFX pack removed by user request in T-034.  
**Branch:** `ai/season1-production`  
**Do not restore or regenerate the pack unless the user explicitly requests a new audio-design pass.**

## What was removed

- All 102 files under `assets/audio/generated_s1/` (50 generated OGG effects, 50 Godot import sidecars, manifest and import README).
- The generator `tools/generate_s1_audio_pack.py`.
- All 50 `s1_*` entries from `AudioManager.SFX_PATHS`.
- Runtime generated-effect triggers from `scenes/levels/s1_reboot/s1r_level_base.gd`.
- Material-specific generated Jashu footsteps from `scenes/player/Jashu.gd`.

The generated ambience directory had already been removed before T-034; `S1RebootLevelBase.LEVEL_AMBIENCE_PATHS` remains empty and no generated ambience beds should be reintroduced.

## What remains intentionally enabled

- Original orchestral music under `assets/audio/music/`.
- Existing voice-over/dialogue assets and subtitle timing.
- The original core gameplay/UI SFX library under `assets/audio/sfx/` (pistol, dagger, dodge, parry, legacy footsteps, trap cues, etc.).
- The L01 three-knock Crate 09 cue.
- The L02 isolated Crate 09 knock cue.
- The L16 Oath Stone three-knock story event, now routed through the existing `crate_knock_three.wav` recording via the L16-gated `oath_stone_three_knocks` alias. This preserves the exact three-knock motif without retaining the generated pack.

## Dialogue priority / mix rule

When VO is active, `AudioManager` ducks Music and the remaining core SFX bus by 8 dB, then restores them smoothly when VO ends. Do not add overlapping story stingers or nonessential effects over spoken lines, comic narration, puzzle instructions or reveal beats.

## Required QA after T-034

1. Run `tests/test_s1_audio_pack.tscn` (now a removal/preservation regression test, not a pack-load test).
2. Run `tests/test_dialogue_and_audio.tscn` and verify that VO, subtitles, timing and music ducking still work.
3. Run the full nine-suite Godot campaign regression set.
4. Audition on PC and Android: music and dialogue remain clear; core combat feedback remains restrained; there are no generated ambience/SFX leftovers or missing-resource warnings.
5. Confirm the L16 Oath Stone knock event occurs once and only in L16. Do not add any additional Crate 09 knocks to L03–L15.

**Verification note:** Source/assets were changed and pushed. The post-removal Godot suite and live PC/Android audition are still pending; do not report them as passed until actually run.
