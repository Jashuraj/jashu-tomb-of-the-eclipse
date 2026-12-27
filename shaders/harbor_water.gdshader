shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, unshaded;

// Compatibility-safe animated night harbor water (pure procedural).
uniform vec4 deep_color : source_color = vec4(0.032, 0.058, 0.095, 1.0);
uniform vec4 crest_color : source_color = vec4(0.18, 0.28, 0.39, 1.0);
uniform vec4 amber_color : source_color = vec4(0.95, 0.62, 0.22, 1.0);
uniform float time_speed = 1.0;

varying vec3 v_world_pos;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float t = TIME * time_speed;
	vec2 wp = v_world_pos.xz;

	// Multi-layered choppy wave heightfield for normal-like shading shimmer.
	float w1 = sin(wp.x * 0.65 + t * 1.45 + cos(wp.y * 0.85 - t * 0.9) * 1.2);
	float w2 = sin(wp.x * 1.35 - t * 1.85 + wp.y * 1.15);
	float w3 = cos(wp.y * 2.40 + t * 2.10 - wp.x * 0.45);
	float wave = (w1 * 0.48 + w2 * 0.32 + w3 * 0.20) * 0.5 + 0.5;

	// Subtle horizontal moonlit specular crests.
	float crest = smoothstep(0.68, 0.96, wave);
	float glint = smoothstep(0.84, 0.99, sin(wp.x * 2.1 + wp.y * 4.5 + t * 2.8) * 0.5 + 0.5) * crest;

	// Shimmering vertical warm amber port-light reflection streaks across water.
	float lane = fract(wp.x * 0.055 + 0.15);
	float streak_mask = smoothstep(0.11, 0.0, abs(lane - 0.5));
	float streak_break = 0.55 + 0.45 * sin(wp.y * 2.6 + t * 3.1 + wp.x * 1.8);
	float depth_fade = smoothstep(-26.0, -3.5, wp.y);
	float amber = streak_mask * streak_break * (0.28 + 0.72 * crest) * (0.35 + 0.65 * depth_fade);

	// Subtle expanding raindrop ripples blended softly into harbor surface.
	vec2 cell_id = floor(wp * 0.65);
	vec2 cell_uv = fract(wp * 0.65) - 0.5;
	float h = hash21(cell_id);
	float ring_t = fract(t * 0.60 + h * 7.3);
	float dist = length(cell_uv - vec2((h - 0.5) * 0.30, (fract(h * 13.7) - 0.5) * 0.30));
	float ring = smoothstep(0.055, 0.0, abs(dist - ring_t * 0.36)) * (1.0 - ring_t) * 0.14;

	// Subtle dark moody harbor edge mist fading smoothly toward far horizon.
	vec3 col = mix(deep_color.rgb, crest_color.rgb, crest * 0.62);
	col += vec3(0.38, 0.50, 0.64) * glint * 0.35;
	col += amber_color.rgb * amber * 0.38;
	col += vec3(0.28, 0.42, 0.56) * ring;

	float horizon_mist = smoothstep(-9.0, -25.5, wp.y);
	col = mix(col, vec3(0.059, 0.090, 0.133), horizon_mist * 0.65);

	ALBEDO = col;
	ALPHA = 1.0;
}
