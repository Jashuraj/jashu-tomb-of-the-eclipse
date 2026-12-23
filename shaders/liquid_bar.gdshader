shader_type canvas_item;
// Animated crimson liquid blood stream for HP bars (gl_compatibility safe).
// Uses local UV scaled by bar_fill_width_ratio so fluid never squashes when HP drops.

uniform sampler2D liquid_tex : repeat_enable, filter_linear;
uniform float flow_speed : hint_range(0.05, 1.5) = 0.24;
uniform float tile_x : hint_range(0.5, 8.0) = 1.8;
uniform float intensity : hint_range(0.5, 2.0) = 1.15;
uniform float is_boss : hint_range(0.0, 1.0) = 0.0;
uniform float fill_ratio : hint_range(0.0, 1.0) = 1.0;
uniform float bar_width_px : hint_range(16.0, 1024.0) = 269.0;
uniform float bevel_px : hint_range(0.0, 32.0) = 0.0;

void fragment() {
	float x_bar_px = UV.x * bar_width_px * fill_ratio;
	if (bevel_px > 0.0 && x_bar_px > (bar_width_px - UV.y * bevel_px)) {
		discard;
	}
	float x_scaled = UV.x * max(fill_ratio, 0.001) * tile_x;
	float t = TIME * flow_speed;
	float wave = sin(x_scaled * 6.0 - t * 5.0) * 0.035 + cos(x_scaled * 11.0 + t * 3.4) * 0.018;
	vec2 uv1 = vec2(x_scaled - t, UV.y * 0.72 + 0.14 + wave);
	vec2 uv2 = vec2(x_scaled * 1.45 - t * 0.58 + 0.37, UV.y * 0.68 + 0.16 - wave * 0.8);
	vec3 c1 = texture(liquid_tex, uv1).rgb;
	vec3 c2 = texture(liquid_tex, uv2).rgb;
	vec3 base = mix(c1, c2, 0.42) * intensity;

	// Deepen bottom edge, add crisp glossy liquid meniscus along top surface & leading tip.
	float depth_shade = mix(0.68, 1.08, 1.0 - UV.y);
	float top_gloss = smoothstep(0.32, 0.04, UV.y) * 0.30;
	float ripple_spec = smoothstep(0.76, 0.96, sin(x_scaled * 8.5 - t * 6.2 + UV.y * 4.0) * 0.5 + 0.5) * 0.18;
	float edge_glow = smoothstep(0.92, 1.0, UV.x) * 0.28;
	vec3 col = base * depth_shade + vec3(0.98, 0.36, 0.28) * (top_gloss + ripple_spec * (0.65 + is_boss * 0.55) + edge_glow);
	// Slight dark vignette on extreme vertical rim so liquid sits inside engraved groove.
	float rim = smoothstep(0.0, 0.12, UV.y) * smoothstep(1.0, 0.86, UV.y);
	col *= mix(0.72, 1.0, rim);
	COLOR = vec4(clamp(col, 0.0, 1.0), 1.0);
}
