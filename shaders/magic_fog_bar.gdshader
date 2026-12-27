shader_type canvas_item;
// Animated dual-layer swirling cyan arcane magic fog for Lucidity bar (gl_compatibility safe).
// Matches full recessed trough cleanly with zero clipped corner wedge.

uniform sampler2D fog_tex : repeat_enable, filter_linear;
uniform float flow_speed : hint_range(0.02, 1.0) = 0.14;
uniform float tile_x : hint_range(0.5, 6.0) = 1.65;
uniform float fill_ratio : hint_range(0.0, 1.0) = 1.0;
uniform float bar_width_px : hint_range(16.0, 1024.0) = 252.0;
uniform float bevel_px : hint_range(0.0, 32.0) = 0.0;
uniform sampler2D mask_tex : filter_linear;
uniform float use_mask : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	float m = 1.0;
	if (use_mask > 0.5) {
		m = texture(mask_tex, UV).r;
		if (m < 0.25) {
			discard;
		}
	}
	float x_bar_px = UV.x * bar_width_px;
	float fill_px = clamp(fill_ratio, 0.0, 1.0) * bar_width_px;
	if (x_bar_px > fill_px) {
		discard;
	}
	float x_scaled = (x_bar_px / max(bar_width_px, 1.0)) * tile_x;
	float t = TIME * flow_speed;
	float drift = sin(x_scaled * 4.5 + t * 3.8) * 0.06;
	vec2 uv1 = vec2(x_scaled - t, UV.y * 0.78 + 0.11 + drift);
	vec2 uv2 = vec2(x_scaled * 1.35 + t * 0.62 + 0.41, UV.y * 0.72 + 0.14 - drift * 0.7);
	vec3 f1 = texture(fog_tex, uv1).rgb;
	vec3 f2 = texture(fog_tex, uv2).rgb;
	vec3 mist = mix(f1, f2, 0.48) * 1.24;

	float pulse = 0.88 + 0.22 * sin(x_scaled * 5.2 - t * 6.5);
	float top_wisp = smoothstep(0.40, 0.0, UV.y) * 0.16;
	float dist_to_tip = max(0.0, fill_px - x_bar_px);
	float lead_glow = (1.0 - smoothstep(0.0, 8.0, dist_to_tip)) * 0.42;
	vec3 col = mist * pulse + vec3(0.48, 0.94, 1.0) * (top_wisp + lead_glow);
	float rim = smoothstep(0.0, 0.14, UV.y) * smoothstep(1.0, 0.84, UV.y);
	col *= mix(0.66, 1.0, rim);
	COLOR = vec4(clamp(col, 0.0, 1.0), smoothstep(0.25, 0.75, m));
}
