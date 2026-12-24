shader_type canvas_item;
// gl_compatibility safe atmospheric rim lighting and soft grounding blend
// for Eclipse parallax characters and foreground ruins. Zero hint_screen_texture.

uniform vec3 tint_mul : source_color = vec3(0.95, 0.88, 0.78);
uniform vec3 rim_color : source_color = vec3(1.0, 0.68, 0.24);
uniform float rim_strength : hint_range(0.0, 0.65) = 0.22;
uniform float exposure_boost : hint_range(-0.4, 0.4) = 0.0;
uniform float eye_glow_pulse : hint_range(0.0, 1.0) = 0.0;
uniform float bottom_mist_fade : hint_range(0.0, 0.35) = 0.0;
uniform float shadow_edge_dark : hint_range(0.0, 0.5) = 0.0;

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	// Warm eclipse top-left / top backlight approximation along silhouette edge.
	vec3 rgb = tex.rgb * tint_mul * (1.0 + exposure_boost);
	float top_glow = smoothstep(0.65, 0.05, UV.y);
	float rim = rim_strength * top_glow * 0.45;
	rgb += rim_color * rim * tex.a;

	// Subtle amber eye boost for Pharaoh Mummy (bright warm-orange pixels in upper head band).
	if (eye_glow_pulse > 0.01) {
		float in_head = step(0.16, UV.y) * step(UV.y, 0.30) * step(0.35, UV.x) * step(UV.x, 0.66);
		float warm_bright = clamp((tex.r - tex.b * 0.9) * 1.4, 0.0, 1.0) * smoothstep(0.45, 0.85, max(tex.r, tex.g));
		rgb += vec3(1.0, 0.58, 0.14) * in_head * warm_bright * eye_glow_pulse * 0.85;
	}

	// Optional soft base haze fade so towering figures emerge naturally from temple fog.
	float haze_alpha = 1.0;
	if (bottom_mist_fade > 0.001) {
		haze_alpha = smoothstep(1.0, 1.0 - bottom_mist_fade, UV.y);
	}
	float edge_shade = 1.0 - shadow_edge_dark * abs(UV.x - 0.5) * 2.0;
	COLOR = vec4(rgb * edge_shade, tex.a * haze_alpha) * COLOR;
}
