shader_type canvas_item;
// Lightweight GL Compatibility obsidian-indigo color-grade + cyan vignette + low-Lucidity glitch.
// Avoids hint_screen_texture so low-end WebGL2 and Android GPUs stay locked at 60 FPS.

uniform vec4 tint_color : source_color = vec4(0.03, 0.06, 0.14, 0.56);
uniform vec4 rim_color : source_color = vec4(0.14, 0.85, 0.96, 0.28);
uniform float vignette_strength : hint_range(0.0, 1.5) = 0.85;
uniform float glitch_amount : hint_range(0.0, 1.0) = 0.0;
uniform float time_sec = 0.0;

void fragment() {
	vec2 uv = UV;
	vec2 centered = uv * 2.0 - 1.0;
	float dist = length(centered * vec2(1.0, 1.08));
	float vig = smoothstep(0.42, 1.18, dist) * vignette_strength;

	// Subtle horizontal scanlines (stronger when Lucidity <= 25).
	float scan = sin(uv.y * 420.0 + time_sec * 4.0) * 0.5 + 0.5;
	float scan_alpha = mix(0.03, 0.13, glitch_amount) * scan;

	vec3 col = mix(tint_color.rgb, rim_color.rgb, vig * 0.45);
	float alpha = clamp(tint_color.a + vig * 0.34 + scan_alpha, 0.0, 0.90);

	// Low-Lucidity unreliable glitch bands (crimson/cyan flicker).
	if (glitch_amount > 0.01) {
		float band = step(0.92, sin(uv.y * 28.0 + floor(time_sec * 12.0) * 3.7));
		float side = step(0.5, fract(sin(floor(time_sec * 18.0) * 12.9898) * 43758.5453));
		vec3 gcol = mix(vec3(0.98, 0.16, 0.22), vec3(0.18, 0.95, 1.0), side);
		col = mix(col, gcol, band * glitch_amount * 0.55);
		alpha = max(alpha, band * glitch_amount * 0.42);
	}

	COLOR = vec4(col, alpha);
}
