shader_type canvas_item;
// gl_compatibility safe breathing + subtle cyan Stone Recall pillar pulse for Layer 2.
// Soft top-edge feather blends pillar cleanly into the sanctuary ceiling shadow.

uniform float cyan_pulse : hint_range(0.0, 1.0) = 0.0;
uniform float exposure_boost : hint_range(0.0, 0.35) = 0.0;

void fragment() {
	vec4 col = texture(TEXTURE, UV);
	float top_fade = smoothstep(0.0, 0.075, UV.y);
	// Highlight pale-cyan fracture veins and pillar zone when CHAPTERS is hovered.
	float cool_mask = clamp((col.b - col.r * 0.65) * 2.2, 0.0, 1.0);
	float pillar_band = smoothstep(0.28, 0.50, UV.x) * smoothstep(0.85, 0.58, UV.x);
	vec3 cyan_glow = vec3(0.22, 0.88, 1.0) * cyan_pulse * (0.14 * pillar_band + 0.55 * cool_mask) * col.a;
	vec3 rgb = col.rgb * (1.0 + exposure_boost) + cyan_glow;
	COLOR = vec4(rgb, col.a * top_fade) * COLOR;
}
