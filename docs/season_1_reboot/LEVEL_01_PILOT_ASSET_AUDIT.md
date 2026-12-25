# Level 01 Pilot Build — Asset Audit Checklist

*Audit performed against actual files on disk at HEAD `3fd30c5` before modifying code.*

| Asset Group | Actual Path | Decision | Notes |
| --- | --- | --- | --- |
| **Jashu Player & Animations** | `scenes/player/Jashu.tscn/.gd`, `assets/sprites/player/jashu_sheet.png` | **REUSE** | `2048x2048`, 8x8 atlas, full idle/run/jump/wall_run/dodge/interact. Zero changes. |
| **HUD, Controls & SafeArea** | `ui/hud_main.tscn/.gd`, `ui/components/direction_pad.gd`, `dialogue_overlay.tscn/.gd` | **REUSE** | PC keyboard + Android direct-action touch buttons, zero virtual stick. |
| **Alexandria Waterfront Backdrop** | `assets/textures/backgrounds/bg_l1_pier_nine.png` + `systems/backdrop_layer.gd` | **REUSE** | Full `120x68 m` parallax vista at `Z=-28` + rain/mist. |
| **Water Shader** | `shaders/harbor_water.gdshader` | **REUSE** | Animated choppy night water, amber port reflections, raindrop rings. |
| **Pier Nine Ground / Wood / Brick** | `assets/textures/pier_nine/{tex_dock_concrete,tex_barge_wood,tex_warehouse_brick,tex_container_rust}.png` | **REUSE** | Modular 3D slabs, barge hull/deck, cargo-hold interior beams/walls. |
| **Harbor Props** | `assets/sprites/props/{prop_mooring_bollard,prop_shipping_barrels,prop_dock_lamp_wall,prop_hanging_lantern,prop_iron_gate,prop_wood_support,prop_ancient_crate}.png` | **REUSE** | Grounded dock dressing, barge railings/lamps, cargo-hold stacks. |
| **Recovery Van / Exit Prop** | `assets/sprites/props/prop_escape_van.png` + `scenes/interactables/level_exit_van.gd` | **REUSE** | Locked Cairo Museum transport vehicle at Zone 4 exit. |
| **Dr. Tariq Portrait** | `assets/sprites/ui/tariq_portrait.png` (`128x128`) | **REUSE** | Used for phone-call beats only (calm mentor, zero evil hints). |
| **Checkpoint & Save** | `scenes/interactables/checkpoint_lamp.gd`, `autoloads/SaveManager.gd` | **REUSE** | Saves Zone 2 barge boarding checkpoint cleanly. |
| **Harbor Music & Rain SFX** | `assets/audio/music/l1_harbor_explore.ogg`, `assets/audio/sfx/rain_ambience_loop.wav` | **REUSE** | Rain loops continuously; music ducks during VO & drops silent for 3 knocks. |
| **Crate 09 Knock SFX** | `assets/audio/sfx/crate_knock_three.wav` | **REUSE** | Synthesized locally for Prologue Scene 8; reused for exact L01 3-knock beat. |
| **Transition / Loading Ring** | `autoloads/TransitionManager.gd` | **ADAPT** | Upgraded from tiny static corner ring to dynamic centered eclipse loader + threaded loading. |
| **Crate 09 Hero Prop** | `assets/sprites/props/prop_crate_09.png` (`512x512` sealed iron, zero text) + Godot `Label3D` `"CRATE 09"` | **CREATE (FREE LOCAL)** | Procedural aged dark iron + bronze seal corners + blank steel plate; text added in Godot. |
| **Dock / Barge / Hold Workers (3 unnamed)** | `assets/sprites/enemies/smuggler_sheet.png` (`idle` row only, calm `4.0 FPS`, raincoat tints) | **TEMP PLACEHOLDER** | Zero weapons/combat AI; visually tinted yellow/slate/olive raincoats. Replace with dedicated unarmed dock-worker sheets later. |
| **Reboot L01 Temp VO (10 clips)** | `assets/audio/voice/s1/l01/S1_L01_*.ogg` | **TEMP PLACEHOLDER** | Local Windows SAPI per `D10` (separate from legacy `assets/audio/vo/`). Replace via phone-mic test later. |
| **Kareem Sprite / Portrait** | Not required in L01 | **SKIP** | Mentioned via barge ownership only per brief §2.2. |
| **Mummies / Combat Enemies / Bosses** | Excluded from L01 Pilot | **SKIP** | Zero mummies, zero combat arenas, zero bosses per brief §1. |
