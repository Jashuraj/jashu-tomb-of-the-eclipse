shader_type canvas_item;
// gl_compatibility safe cursor relic-light reveal for Layer 3 Left Monolith.
// Gently lifts local exposure (+18%) within a soft radial cursor halo so hidden
// carved hieroglyphs and the chiseled-out face emerge as the cursor explores.

uniform vec2 cursor_uv = vec2(0.2, 0.5);
uniform vec2 layer_size_px = vec2(2112.0, 1188.0);
uniform float radius_px : hint_range(60.0, 500.0) = 260.0;
uniform float boost_amount : hint_range(0.0, 0.60) = 0.24;
uniform float settle_dim : hint_range(0.0, 0.40) = 0.0;

void fragment() {
	vec4 col = texture(TEXTURE, UV);
	vec2 diff_px = (UV - cursor_uv) * layer_size_px;
	float dist_px = length(diff_px);
	float halo = smoothstep(radius_px, 0.0, dist_px);
	halo = halo * halo;
	float lift = 1.0 - settle_dim + halo * boost_amount;
	vec3 warm_rim = vec3(0.86, 0.70, 0.40) * halo * 0.11 * col.a;
	vec3 rgb = col.rgb * lift + warm_rim;
	// Softly feather far right-top overhang so monolith blends organically into sanctuary mist.
	float top_right_soft = 1.0 - smoothstep(0.32, 0.56, UV.x) * (1.0 - smoothstep(0.04, 0.34, UV.y));
	COLOR = vec4(rgb, col.a * top_right_soft) * COLOR;
}
