shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;

uniform sampler2D strip_tex : source_color, filter_linear, repeat_disable;
uniform float tiles_x = 3.0;
uniform float uv_x_offset = 0.0;
uniform float uv_y_scale = 0.992;
uniform float uv_y_offset = 0.004;
uniform float blend_width = 0.14;
uniform vec4 tint_color : source_color = vec4(1.0);

void fragment() {
	float p = fract(UV.x * tiles_x + uv_x_offset);
	float v = clamp(UV.y * uv_y_scale + uv_y_offset, 0.002, 0.998);
	float bw = clamp(blend_width, 0.01, 0.45);
	float span = 1.0 - bw;
	vec4 c_main = texture(strip_tex, vec2(clamp(p * span, 0.002, 0.998), v));
	vec4 col = c_main;
	if (p < bw) {
		float w = smoothstep(0.0, bw, p);
		vec4 c_tail = texture(strip_tex, vec2(clamp(span + p, 0.002, 0.998), v));
		col = mix(c_tail, c_main, w);
	}
	col *= tint_color;
	ALBEDO = col.rgb;
	ALPHA = col.a;
}
