shader_type canvas_item;
// gl_compatibility safe atmospheric rim lighting, subtle hunting eye cursor tracking,
// and quit-jumpscare flare for Eclipse parallax characters. Zero hint_screen_texture.

uniform vec3 tint_mul : source_color = vec3(0.95, 0.88, 0.78);
uniform vec3 rim_color : source_color = vec3(1.0, 0.68, 0.24);
uniform float rim_strength : hint_range(0.0, 0.85) = 0.22;
uniform float exposure_boost : hint_range(-0.4, 0.6) = 0.0;
uniform float eye_glow_pulse : hint_range(0.0, 1.5) = 0.0;
uniform float scare_flare : hint_range(0.0, 1.0) = 0.0;
uniform vec2 eye_track_offset = vec2(0.0, 0.0);
uniform float bottom_mist_fade : hint_range(0.0, 0.35) = 0.0;
uniform float shadow_edge_dark : hint_range(0.0, 0.5) = 0.0;

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	vec3 rgb = tex.rgb * tint_mul * (1.0 + exposure_boost);
	// Deepen shadows slightly during scare for menacing contrast.
	rgb *= mix(1.0, 0.72, scare_flare * 0.6);

	float top_glow = smoothstep(0.65, 0.05, UV.y);
	float rim = rim_strength * top_glow * 0.45;
	rgb += mix(rim_color, vec3(1.0, 0.22, 0.04), scare_flare) * rim * tex.a;

	// Predatory hunting eyes inside Mummy's socket region with subtle cursor pupil glint.
	if (eye_glow_pulse > 0.01 || scare_flare > 0.01) {
		float in_head = smoothstep(0.14, 0.19, UV.y) * smoothstep(0.35, 0.29, UV.y)
			* smoothstep(0.32, 0.39, UV.x) * smoothstep(0.72, 0.64, UV.x);
		float warm_bright = clamp((tex.r - tex.b * 0.85) * 1.65, 0.0, 1.0)
			* smoothstep(0.38, 0.78, max(tex.r, tex.g));
		// Tiny sharp tracking iris glints for left & right sockets (UV approximations on mummy portrait).
		vec2 l_eye = vec2(0.495, 0.238) + eye_track_offset * vec2(0.008, 0.005);
		vec2 r_eye = vec2(0.605, 0.232) + eye_track_offset * vec2(0.008, 0.005);
		float d_l = length((UV - l_eye) * vec2(1.0, 1.45));
		float d_r = length((UV - r_eye) * vec2(1.0, 1.45));
		float pinpoint = smoothstep(0.022, 0.0, min(d_l, d_r));
		float intensity = eye_glow_pulse * 0.95 + scare_flare * 1.1;
		vec3 fire_col = mix(vec3(1.0, 0.48, 0.08), vec3(1.0, 0.14, 0.02), scare_flare * 0.65);
		rgb += fire_col * in_head * warm_bright * intensity * 0.90;
		rgb += vec3(1.0, 0.90, 0.42) * pinpoint * (0.55 + scare_flare * 1.1) * tex.a;
	}

	float haze_alpha = 1.0;
	if (bottom_mist_fade > 0.001) {
		haze_alpha = smoothstep(1.0, 1.0 - bottom_mist_fade, UV.y);
	}
	float edge_shade = 1.0 - shadow_edge_dark * abs(UV.x - 0.5) * 2.0;
	COLOR = vec4(rgb * edge_shade, tex.a * haze_alpha) * COLOR;
}
