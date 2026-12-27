shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, unshaded;

// Realistic cinematic harbor/Nile reflective water shader (gl_compatibility safe).
// Computes analytic wave normals, Fresnel sky reflection, moon/lamp specular glints,
// raindrop ripples, and soft horizon atmospheric fade.
uniform vec4 deep_color : source_color = vec4(0.014, 0.028, 0.048, 1.0);
uniform vec4 sky_refl_color : source_color = vec4(0.14, 0.23, 0.34, 1.0);
uniform vec4 moon_color : source_color = vec4(0.76, 0.85, 0.96, 1.0);
uniform vec4 amber_color : source_color = vec4(0.96, 0.62, 0.22, 1.0);
uniform float time_speed = 0.85;

varying vec3 v_world_pos;

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.5);
	return fract(p.x * p.y);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float fbm_wave(vec2 p, float t) {
	float v = 0.0;
	v += vnoise(p * 0.42 + vec2(t * 0.36, -t * 0.22)) * 0.48;
	v += vnoise(p * 0.98 + vec2(-t * 0.48, t * 0.34)) * 0.30;
	v += vnoise(p * 2.15 + vec2(t * 0.72, t * 0.56)) * 0.14;
	v += vnoise(p * 4.40 + vec2(-t * 0.95, -t * 0.62)) * 0.08;
	return v;
}

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float t = TIME * time_speed;
	vec2 wp = v_world_pos.xz;
	// Finite-difference analytic water normal from layered FBM ripples.
	float eps = 0.16;
	float h0 = fbm_wave(wp, t);
	float hx = fbm_wave(wp + vec2(eps, 0.0), t);
	float hz = fbm_wave(wp + vec2(0.0, eps), t);
	vec3 n = normalize(vec3((h0 - hx) * 1.45, 1.0, (h0 - hz) * 2.65));

	vec3 view_dir = normalize(CAMERA_POSITION_WORLD - v_world_pos);
	float ndv = clamp(dot(n, view_dir), 0.0, 1.0);
	float fresnel = pow(1.0 - ndv, 3.6);
	fresnel = clamp(fresnel * 1.15 + 0.06, 0.06, 0.94);

	// Reflected ray sky gradient (dark indigo zenith -> misty horizon + moon glow).
	vec3 rdir = reflect(-view_dir, n);
	float sky_up = clamp(rdir.y * 1.6 + 0.18, 0.0, 1.0);
	vec3 refl = mix(sky_refl_color.rgb * 1.25, deep_color.rgb * 1.8, sky_up);

	// Rippled moonlight specular path aligned opposite viewing angle.
	vec3 moon_dir = normalize(vec3(-0.18, 0.24, -0.95));
	float m_spec = pow(max(dot(rdir, moon_dir), 0.0), 42.0);
	float m_broad = pow(max(dot(rdir, moon_dir), 0.0), 8.0) * 0.11;
	vec3 col = mix(deep_color.rgb, refl, fresnel * 0.78);
	col += moon_color.rgb * (m_spec * 0.48 + m_broad);

	// Broken realistic amber harbor/Cairo shore-light vertical reflections distorted by normal.x.
	float ref_x = wp.x + n.x * 2.4;
	float lamp_cell = floor(ref_x / 22.0);
	float lamp_h = hash21(vec2(lamp_cell, 3.7));
	float lamp_cx = (lamp_cell + 0.25 + lamp_h * 0.5) * 22.0;
	float dist_x = abs(ref_x - lamp_cx);
	float shimmer = (1.0 - smoothstep(0.0, 2.2, dist_x)) * (0.45 + 0.55 * smoothstep(0.32, 0.82, h0));
	float near_fade = smoothstep(-27.0, -3.0, wp.y);
	col += amber_color.rgb * shimmer * (0.20 + 0.55 * fresnel) * (0.35 + 0.65 * near_fade);

	// Delicate expanding raindrop rings across dark surface.
	vec2 cid = floor(wp * 0.55);
	vec2 cuv = fract(wp * 0.55) - 0.5;
	float ch = hash21(cid);
	float rt = fract(t * 0.52 + ch * 9.1);
	float rd = length(cuv - vec2((ch - 0.5) * 0.36, (fract(ch * 17.3) - 0.5) * 0.36));
	float ring = (1.0 - smoothstep(0.0, 0.04, abs(rd - rt * 0.38))) * (1.0 - rt) * 0.12;
	col += moon_color.rgb * ring * 0.55;

	// Soft horizon haze blending water seamlessly into distant night port / Nile banks.
	float mist = 1.0 - smoothstep(-25.8, -10.0, wp.y);
	col = mix(col, vec3(0.045, 0.068, 0.102), mist * 0.72);
	ALBEDO = col;
	ALPHA = 1.0;
}
