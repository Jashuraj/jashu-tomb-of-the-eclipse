shader_type canvas_item;
// Smooth anti-aliased circular portrait clip (gl_compatibility safe).

void fragment() {
	vec4 col = texture(TEXTURE, UV);
	float dist = length(UV - vec2(0.5));
	float mask = 1.0 - smoothstep(0.47, 0.495, dist);
	COLOR = vec4(col.rgb, col.a * mask) * COLOR;
}
