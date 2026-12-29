---
name: godot-jashu-rules
description: Hard rules for Jashu: Tomb of the Eclipse in Godot 4.7.2 (Compatibility renderer, Sprite3D alpha cut, SafeArea HUD, spoiler-free UI).
---

# Jashu: Tomb of the Eclipse Rules

- Engine: Godot 4.7.2 (`D:\tools\godot-4.7.2\Godot_v4.7.2-stable_win64_console.exe`).
- Renderer: `gl_compatibility` only (OpenGL 3.3 / GLES3 / WebGL2). Never enable Forward+, VoxelGI, SDFGI, SSAO, volumetric fog, or `AreaLight3D` textures.
- Textures: Keep `rendering/textures/vram_compression/import_etc2_astc = true`.
- Characters: All gameplay `Sprite3D` / `AnimatedSprite3D` nodes must set `alpha_cut = ALPHA_CUT_DISCARD`, `cast_shadow = SHADOW_CASTING_SETTING_ON`, and `pixel_size = 0.008`.
- 2.5D lanes: Lock player to `Z = 0.0` (Layer 1) or `Z = -4.0` (Layer 2).
- HUD: Root `SafeAreaHUD` uses `DisplayServer.get_display_safe_area()`. Non-interactive containers/labels/bars/spacers must use `MOUSE_FILTER_IGNORE`. Update HUD via signals only, never polling player state in `_process()`.
- Touch: Direct-action `TouchDirectionPad` + multi-touch `TouchActionButton` controls >= 56x56 dp (zero virtual joystick). `F4` toggles touch HUD on PC for inspection.
- Hit-stop: Always use `ignore_time_scale = true` on `SceneTree.create_timer(...)` and restore `Engine.time_scale = 1.0` on exit.
- Public titles (spoiler-free): Game = `JASHU: TOMB OF THE ECLIPSE`, S1 = `The Second Crown`, S2 = `Forty-Seven Days` (never expose private dev arc name in UI), S3 = `Twelve Hours of Silence`.
- Hygiene: Never edit `.godot/` or `*.uid` files manually. Commit `*.uid` files to Git.
