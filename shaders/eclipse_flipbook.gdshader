shader_type canvas_item;
// gl_compatibility + WebGL2 + Android safe flipbook shader.
// Interpolates adjacent frames smoothly with cell inset padding to hide seams.
// Zero hint_screen_texture or screen-copy passes.

uniform int cols = 4;
uniform int rows = 4;
uniform int frame_count = 16;
uniform float play_time = 0.0;
uniform float fps = 12.0;
uniform bool loop_anim = true;
uniform bool ping_pong = false;
uniform float opacity : hint_range(0.0, 1.0) = 1.0;
uniform vec3 tint_color : source_color = vec3(1.0, 1.0, 1.0);
uniform float brightness : hint_range(0.0, 3.0) = 1.0;
uniform float cell_pad : hint_range(0.0, 0.04) = 0.004;
uniform float edge_soft : hint_range(0.0, 0.45) = 0.0;
uniform float fade_top_start : hint_range(0.0, 1.0) = 0.0;
uniform float fade_top_end : hint_range(0.0, 1.0) = 0.0;
uniform float fade_bottom_start : hint_range(0.0, 1.0) = 1.0;
uniform float fade_bottom_end : hint_range(0.0, 1.0) = 1.0;
uniform bool alpha_from_luma = false;
uniform float luma_floor : hint_range(0.0, 0.3) = 0.04;
uniform float luma_ceil : hint_range(0.1, 1.0) = 0.45;

vec2 frame_uv(int idx, vec2 local_uv) {
	int safe_cols = max(1, cols);
	int safe_rows = max(1, rows);
	int safe_fc = max(1, frame_count);
	int clamped = clamp(idx, 0, safe_fc - 1);
	int r = clamped / safe_cols;
	int c = clamped - r * safe_cols;
	vec2 padded = mix(vec2(cell_pad), vec2(1.0 - cell_pad), local_uv);
	return (vec2(float(c), float(r)) + padded) / vec2(float(safe_cols), float(safe_rows));
}

int wrap_ping_pong(int raw_idx, int fc) {
	if (fc <= 1) {
		return 0;
	}
	int period = (fc - 1) * 2;
	int m = raw_idx % period;
	if (m < 0) {
		m += period;
	}
	return (m < fc) ? m : (period - m);
}

void fragment() {
	int fc = max(1, frame_count);
	float t = max(0.0, play_time) * max(0.01, fps);
	int idx_a = 0;
	int idx_b = 0;
	float frac = 0.0;

	if (ping_pong && fc > 1) {
		int period = (fc - 1) * 2;
		float pm = mod(t, float(period));
		int raw_a = int(floor(pm));
		frac = fract(pm);
		idx_a = wrap_ping_pong(raw_a, fc);
		idx_b = wrap_ping_pong(raw_a + 1, fc);
	} else if (loop_anim && fc > 1) {
		float lm = mod(t, float(fc));
		idx_a = int(floor(lm));
		idx_b = (idx_a + 1) % fc;
		frac = fract(lm);
	} else {
		float cm = clamp(t, 0.0, float(fc - 1));
		idx_a = int(floor(cm));
		idx_b = min(idx_a + 1, fc - 1);
		frac = fract(cm);
	}

	vec4 col_a = texture(TEXTURE, frame_uv(idx_a, UV));
	vec4 col_b = texture(TEXTURE, frame_uv(idx_b, UV));
	vec4 col = mix(col_a, col_b, frac);

	float mask = 1.0;
	if (edge_soft > 0.001) {
		float mx = smoothstep(0.0, edge_soft, UV.x) * smoothstep(0.0, edge_soft, 1.0 - UV.x);
		float my = smoothstep(0.0, edge_soft, UV.y) * smoothstep(0.0, edge_soft, 1.0 - UV.y);
		mask *= mx * my;
	}
	if (fade_top_end > fade_top_start + 0.001) {
		mask *= smoothstep(fade_top_start, fade_top_end, UV.y);
	}
	if (fade_bottom_end > fade_bottom_start + 0.001) {
		mask *= 1.0 - smoothstep(fade_bottom_start, fade_bottom_end, UV.y);
	}

	float alpha_out = col.a;
	if (alpha_from_luma) {
		float peak = max(col.r, max(col.g, col.b));
		alpha_out *= smoothstep(luma_floor, max(luma_floor + 0.02, luma_ceil), peak);
	}

	COLOR = vec4(col.rgb * tint_color * brightness, alpha_out * mask * opacity) * COLOR;
}
