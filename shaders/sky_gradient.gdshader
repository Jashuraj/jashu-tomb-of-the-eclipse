shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_opaque;
// Lightweight GL Compatibility sky gradient with pale moon behind storm clouds (zero extra lights).

uniform vec4 top_color : source_color = vec4(0.03, 0.05, 0.11, 1.0);
uniform vec4 mid_color : source_color = vec4(0.07, 0.11, 0.19, 1.0);
uniform vec4 horizon_color : source_color = vec4(0.24, 0.18, 0.15, 1.0);
uniform vec4 moon_color : source_color = vec4(0.84, 0.90, 0.98, 1.0);
uniform vec2 moon_uv = vec2(0.68, 0.72);
uniform float moon_radius = 0.055;
uniform float show_moon = 1.0;

void fragment() {
	float y = clamp(UV.y, 0.0, 1.0);
	vec3 col = mix(horizon_color.rgb, mid_color.rgb, smoothstep(0.0, 0.45, y));
	col = mix(col, top_color.rgb, smoothstep(0.40, 1.0, y));

	// Subtle horizontal storm cloud bands
	float cloud = sin(UV.x * 16.0 + y * 5.0) * 0.5 + 0.5;
	float band = smoothstep(0.25, 0.85, y) * (0.045 * cloud);
	col += vec3(band * 0.5, band * 0.6, band * 0.8);

	if (show_moon > 0.5) {
		vec2 d = (UV - moon_uv) * vec2(1.85, 1.0);
		float dist = length(d);
		float halo = exp(-(dist * dist) / (moon_radius * moon_radius * 5.5)) * 0.28;
		float disk = 1.0 - smoothstep(moon_radius * 0.82, moon_radius, dist);
		// Slight cloud veil over lower moon
		float veil = 1.0 - 0.35 * smoothstep(0.2, 0.9, sin(UV.x * 26.0 + UV.y * 12.0));
		col = mix(col, moon_color.rgb, clamp((disk * 0.90 + halo) * veil, 0.0, 0.95));
	}

	ALBEDO = col;
}
