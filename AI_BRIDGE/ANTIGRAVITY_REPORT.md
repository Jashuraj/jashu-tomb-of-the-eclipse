# Antigravity Status Report

**Date:** 2026-12-25
**Task:** Silence All Continuous Background Noise Loops & Dialogue-Only Comics + Multi-Angle Prop Prompts

## Completed & Verified
1. **Background Noise Root Cause Found (Spectral Scan):**
   - `assets/audio/voice/**/*.ogg` clips measured `floor = 0.0000` (clean silence between words).
   - ALL 14 `assets/audio/generated_s1/ambience/*.ogg` beds measured `zcr = 0.08–0.18` (synthetic filtered white/pink noise hiss loops).
   - `rain_ambience_loop.wav` (`floor = 0.0343`, `zcr = 0.168`) and `harbor_alarm_loop.wav` were routed to `SFX` instead of `Ambience`, bypassing VO ducking.
   - Comic sequences played continuous music (`0.17–0.21` RMS drones) and panel SFX (`comic_panel_hit`, etc.) behind narration.
2. **Fixes Applied (`default_bus_layout.tres`, `autoloads/AudioManager.gd`, `ui/comic_player/comic_sequence_player.gd`):**
   - Added `AudioManager.background_noise_enabled: bool = false` so ambience beds, rain hiss, and harbor alarm loops never submit playback by default (preserving `current_ambience_path` tracking for test contracts).
   - Re-routed `_rain_player` and `_alarm_player` from `SFX` to `Ambience`.
   - Muted `Ambience` bus in `default_bus_layout.tres` and lowered `Music` bus to `-5.0 dB`.
   - Updated `ComicSequencePlayer` to call `stop_all_ambience()` + `stop_music(0.2)` on start and suppress panel `music` and `sfx`, leaving **pure dialogue VO only** during storytelling.
3. **Multi-Angle Prop Prompts & Parallax Guide (`AI_BRIDGE/PROP_MULTIVIEW_AND_PARALLAX_PROMPTS.md`):**
   - Added 8 copy-paste 2x2 multi-angle `#00FF00` prompts (iron gate, tomb door, bulkhead shutter, tomb arch, Crate 09, Keeper statue, vehicles, levers/switch/Oath Stone) plus recommended **Hybrid 3-Layer Biome Parallax** guide.

## Verification (`gl_compatibility` Headless)
- `test_s1_audio_pack.tscn`: **236 checks**, exit `0`.
- `test_dialogue_and_audio.tscn`: exit `0`.
- `test_s1_production_assets.tscn`: **1119 checks**, exit `0`.
- `test_s1_reboot_campaign.tscn`: **356 checks**, exit `0`.
- Note: headless Dummy audio driver skips speaker audibility; PC/Android listening check pending user playtest.

## D08 Verification
- `data/levels/s1_l02.json` untouched. `user_approved` remains `false`.
