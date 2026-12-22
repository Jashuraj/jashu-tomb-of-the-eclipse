shader_type canvas_item;
// gl_compatibility safe water reflection ripple strictly on UV.y > 0.80.

uniform float ripple_strength : hint_range(0.0, 0.015) = 0.0028;
uniform float shimmer_strength : hint_range(0.0, 0.35) = 0.14;
uniform float water_line_y : hint_range(0.65, 0.95) = 0.80;
uniform float speed : hint_range(0.2, 4.0) = 1.35;
uniform float exposure_boost : hint_range(0.0, 0.35) = 0.0;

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
	float center_glow = smoothstep(0.45, 0.0, abs(uv.x - 0.60));
	vec3 gold_spec = vec3(0.92, 0.76, 0.44) * glint * shimmer_strength * (0.35 + 1.15 * center_glow);

	col.rgb += gold_spec;
	col.rgb *= (1.0 + exposure_boost);
	COLOR = col;
}
