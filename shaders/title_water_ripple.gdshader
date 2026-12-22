shader_type canvas_item;
// gl_compatibility safe flooded floor water ripple (UV.y > 0.80),
// subtle cursor relic-light over shadowed left stone wall, and pulsing cyan fracture veins.

uniform float ripple_strength : hint_range(0.0, 0.015) = 0.0028;
uniform float shimmer_strength : hint_range(0.0, 0.35) = 0.14;
uniform float water_line_y : hint_range(0.65, 0.95) = 0.80;
uniform float speed : hint_range(0.2, 4.0) = 1.35;
uniform float exposure_boost : hint_range(0.0, 0.35) = 0.0;
uniform float cyan_pulse : hint_range(0.0, 1.0) = 0.0;
uniform float settle_dim : hint_range(0.0, 0.40) = 0.0;
uniform vec2 cursor_uv = vec2(0.2, 0.5);
uniform vec2 layer_size_px = vec2(2112.0, 1188.0);
uniform float light_radius_px : hint_range(60.0, 500.0) = 260.0;
uniform float relic_light_enabled : hint_range(0.0, 1.0) = 1.0;

void fragment() {
	vec2 uv = UV;
	float mask = smoothstep(water_line_y, water_line_y + 0.05, uv.y);
	float depth_t = clamp((uv.y - water_line_y) / max(0.001, 1.0 - water_line_y), 0.0, 1.0);
	float wave_a = sin(uv.y * 125.0 - TIME * speed * 2.1 + uv.x * 18.0);
	float wave_b = cos(uv.y * 74.0 + TIME * speed * 1.45 - uv.x * 29.0);
	float ripple_x = (wave_a * 0.65 + wave_b * 0.35) * ripple_strength * mask * (0.45 + 0.85 * depth_t);
	vec2 sample_uv = vec2(clamp(uv.x + ripple_x, 0.002, 0.998), uv.y);
	vec4 col = texture(TEXTURE, sample_uv);

	// Faint golden specular twinkle bands across flooded sanctuary floor.
	float band = sin(uv.y * 190.0 - TIME * speed * 2.6 + uv.x * 42.0);
	float glint = pow(max(0.0, band * 0.5 + 0.5), 14.0) * mask;
	float center_glow = smoothstep(0.45, 0.0, abs(uv.x - 0.66));
	vec3 gold_spec = vec3(0.92, 0.76, 0.44) * glint * shimmer_strength * (0.35 + 1.15 * center_glow);

	// Subtle cursor warm relic-light over shadowed left stone wall.
	float dist_px = length((uv - cursor_uv) * layer_size_px);
	float halo = smoothstep(light_radius_px, 0.0, dist_px);
	halo = halo * halo * smoothstep(0.55, 0.25, uv.x) * relic_light_enabled;
	vec3 relic_lift = col.rgb * (halo * 0.26) + vec3(0.86, 0.70, 0.40) * halo * 0.09;

	// Subtle ambient + hover-triggered cyan fracture pulse on the carved central pillar.
	float cyan_vein = clamp((col.b - col.r * 0.72) * 2.6, 0.0, 1.0);
	float ambient_vein = 0.08 + 0.06 * sin(TIME * 2.0);
	vec3 cyan_glow = vec3(0.22, 0.88, 1.0) * cyan_vein * (ambient_vein + cyan_pulse * 0.75);

	col.rgb = col.rgb * (1.0 + exposure_boost - settle_dim) + gold_spec + relic_lift + cyan_glow;
	COLOR = col;
}
