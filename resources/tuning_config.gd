class_name TuningConfig
extends Resource
## Exported movement, combat, parry, and power tuning numbers (GDD Section 11).

@export_group("Movement")
@export var walk_speed: float = 4.5
@export var sprint_speed: float = 7.0
@export var ground_accel: float = 58.0
@export var ground_decel: float = 68.0
@export var air_accel: float = 40.0
@export var air_decel: float = 16.0
@export var wall_run_speed: float = 8.0
@export var wall_run_duration_base: float = 1.8
@export var wall_run_duration_weight_shift: float = 4.5
@export var wall_run_gravity_scale: float = 0.15
@export var wall_kick_up_speed: float = 9.2
@export var wall_kick_away_speed: float = 8.2
@export var gravity: float = 27.5
@export var jump_height: float = 1.68
@export var release_gravity_scale: float = 3.2
@export var apex_gravity_scale: float = 0.65
@export var apex_velocity_threshold: float = 1.5
@export var max_fall_speed: float = 22.0
@export var coyote_time: float = 0.11
@export var jump_buffer: float = 0.12
@export var corner_nudge_distance: float = 0.15
@export var dodge_duration: float = 0.35
@export var dodge_iframes: float = 0.22
@export var dodge_cooldown: float = 0.40
@export var dodge_speed: float = 9.0
@export var lane_hop_duration: float = 0.28
@export var lane_front_z: float = 0.0
@export var lane_back_z: float = -4.0

@export_group("Camera")
@export var camera_fov: float = 42.0
@export var camera_z_offset: float = 11.5
@export var camera_wall_run_z_offset: float = 11.5
@export var camera_y_offset: float = 2.55
@export var camera_pitch_degrees: float = -9.5
@export var camera_look_ahead_x: float = 1.5
@export var camera_damp_weight: float = 6.8
@export var shake_decay_duration: float = 0.25
@export var shake_max_offset: float = 0.45

@export_group("Combat & Vitality")
@export var max_hp: int = 100
@export var max_lucidity: int = 100
@export var checkpoint_lucidity: int = 70
@export var slash_damage_1: int = 14
@export var slash_damage_2: int = 17
@export var slash_damage_3: int = 24
@export var slash_posture_1: int = 14
@export var slash_posture_2: int = 17
@export var slash_posture_3: int = 26
@export var slash_combo_reset: float = 0.65
@export var slash_duration: float = 0.20
@export var slash_reach: float = 2.1
@export var parry_window: float = 0.20
@export var parry_cooldown: float = 0.18
@export var parry_stone_recall_refill: float = 12.0
@export var parry_lucidity_finisher: int = 4
@export var gun_parry_window: float = 0.25
@export var gun_parry_stun_duration: float = 1.8
@export var pistol_damage_body: int = 20
@export var pistol_damage_headshot: int = 26
@export var pistol_mag_size: int = 8
@export var pistol_max_reserve: int = 36
@export var pistol_fire_interval: float = 0.38
@export var pistol_reload_duration: float = 1.1
@export var pistol_range: float = 26.0
@export var hit_stop_heavy: float = 0.04
@export var hit_stop_finisher: float = 0.08
@export var hit_flash_duration: float = 0.08

@export_group("Powers")
@export var stone_recall_cooldown: float = 2.5
@export var stone_recall_noise_radius: float = 12.0
@export var stone_recall_pulse_range: float = 14.0
@export var stone_recall_pulse_duration: float = 4.0
@export var stone_recall_lucidity_cost: int = 6
@export var mind_lie_shatter_lucidity: int = 12
@export var mind_lie_wrong_lucidity: int = 10
@export var mind_low_lucidity_glitch: int = 25
@export var weight_stamina_max: float = 100.0
@export var weight_stamina_drain_per_sec: float = 22.0
@export var weight_stamina_regen_per_sec: float = 30.0
@export var weight_shift_cooldown: float = 0.5
@export var weight_shift_range: float = 10.0
@export var self_blind_lucidity_cost: int = 18
@export var self_blind_cooldown: float = 6.0
@export var self_blind_range: float = 9.0
@export var self_blind_duration: float = 2.5
@export var cold_weld_cooldown: float = 4.0
@export var cold_weld_range: float = 2.0
@export var cold_weld_pin_duration: float = 3.0
