shader_type canvas_item;
// Animated crimson liquid blood stream for HP bars (gl_compatibility safe).
// Keeps exact flat right edge matching the Egyptian gold trough bezel while depleting cleanly.

uniform sampler2D liquid_tex : repeat_enable, filter_linear;
uniform float flow_speed : hint_range(0.05, 1.5) = 0.24;
uniform float tile_x : hint_range(0.5, 8.0) = 1.8;
uniform float intensity : hint_range(0.5, 2.0) = 1.15;
uniform float is_boss : hint_range(0.0, 1.0) = 0.0;
uniform float fill_ratio : hint_range(0.0, 1.0) = 1.0;
uniform float bar_width_px : hint_range(16.0, 1024.0) = 276.0;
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
	// Discard past active HP fill ratio (flat right edge matches straight gold bezel frame).
	if (x_bar_px > fill_px) {
		discard;
	}
	float x_scaled = (x_bar_px / max(bar_width_px, 1.0)) * tile_x;
	float t = TIME * flow_speed;
	float wave = sin(x_scaled * 6.0 - t * 5.0) * 0.035 + cos(x_scaled * 11.0 + t * 3.4) * 0.018;
	vec2 uv1 = vec2(x_scaled - t, UV.y * 0.72 + 0.14 + wave);
	vec2 uv2 = vec2(x_scaled * 1.45 - t * 0.58 + 0.37, UV.y * 0.68 + 0.16 - wave * 0.8);
	vec3 c1 = texture(liquid_tex, uv1).rgb;
	vec3 c2 = texture(liquid_tex, uv2).rgb;
	vec3 base = mix(c1, c2, 0.42) * intensity;

	// Deepen bottom edge, glossy meniscus along top surface & subtle bright active drain tip.
	float depth_shade = mix(0.68, 1.08, 1.0 - UV.y);
	float top_gloss = smoothstep(0.32, 0.04, UV.y) * 0.28;
	float ripple_spec = smoothstep(0.76, 0.96, sin(x_scaled * 8.5 - t * 6.2 + UV.y * 4.0) * 0.5 + 0.5) * 0.18;
	float dist_to_tip = max(0.0, fill_px - x_bar_px);
	float edge_glow = (1.0 - smoothstep(0.0, 7.0, dist_to_tip)) * 0.34;
	vec3 col = base * depth_shade + vec3(0.98, 0.36, 0.28) * (top_gloss + ripple_spec * (0.65 + is_boss * 0.55) + edge_glow);
	float rim = smoothstep(0.0, 0.12, UV.y) * smoothstep(1.0, 0.86, UV.y);
	col *= mix(0.72, 1.0, rim);
	COLOR = vec4(clamp(col, 0.0, 1.0), smoothstep(0.25, 0.75, m));
}
