shader_type canvas_item;
// Animated dual-layer swirling cyan arcane magic fog for Lucidity bar (gl_compatibility safe).
// Uses fill_ratio scaling so mist wisps never compress as Lucidity drops.

uniform sampler2D fog_tex : repeat_enable, filter_linear;
uniform float flow_speed : hint_range(0.02, 1.0) = 0.14;
uniform float tile_x : hint_range(0.5, 6.0) = 1.65;
uniform float fill_ratio : hint_range(0.0, 1.0) = 1.0;
uniform float bar_width_px : hint_range(16.0, 1024.0) = 217.0;
uniform float bevel_px : hint_range(0.0, 32.0) = 0.0;

void fragment() {
	float x_bar_px = UV.x * bar_width_px * fill_ratio;
	if (bevel_px > 0.0 && x_bar_px > (bar_width_px - UV.y * bevel_px)) {
		discard;
	}
	float x_scaled = UV.x * max(fill_ratio, 0.001) * tile_x;
	float t = TIME * flow_speed;
	float drift = sin(x_scaled * 4.5 + t * 3.8) * 0.06;
	vec2 uv1 = vec2(x_scaled - t, UV.y * 0.78 + 0.11 + drift);
	vec2 uv2 = vec2(x_scaled * 1.35 + t * 0.62 + 0.41, UV.y * 0.72 + 0.14 - drift * 0.7);
	vec3 f1 = texture(fog_tex, uv1).rgb;
	vec3 f2 = texture(fog_tex, uv2).rgb;
	vec3 mist = mix(f1, f2, 0.48) * 1.24;

	// Luminous arcane pulse travelling slowly rightwards + glowing aqua leading vapor edge.
	float pulse = 0.88 + 0.22 * sin(x_scaled * 5.2 - t * 6.5);
	float top_wisp = smoothstep(0.40, 0.0, UV.y) * 0.16;
	float lead_glow = smoothstep(0.84, 1.0, UV.x) * 0.44;
	vec3 col = mist * pulse + vec3(0.48, 0.94, 1.0) * (top_wisp + lead_glow);
	float rim = smoothstep(0.0, 0.14, UV.y) * smoothstep(1.0, 0.84, UV.y);
	col *= mix(0.66, 1.0, rim);
	COLOR = vec4(clamp(col, 0.0, 1.0), 1.0);
}
