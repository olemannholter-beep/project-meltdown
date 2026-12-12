shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D noise_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform float power_scale : hint_range(0.0, 1.5) = 1.0;

varying vec3 v_world_pos;

float hash21(vec2 p) {
	p = fract(p * vec2(234.34, 435.345));
	p += dot(p, p + 34.23);
	return fract(p.x * p.y);
}

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	// Per-bay cell ID in world space so adjacent factory windows vary realistically!
	vec2 cell_id = floor(vec2((v_world_pos.x + v_world_pos.z) * 0.28, v_world_pos.y * 0.32));
	float cell_h = hash21(cell_id);

	// Fine steel-sash sub-pane grid + frosted edge grime
	vec2 pane_uv = fract(vec2((v_world_pos.x + v_world_pos.z) * 1.15, v_world_pos.y * 1.15));
	float edge_g = min(min(pane_uv.x, 1.0 - pane_uv.x), min(pane_uv.y, 1.0 - pane_uv.y));
	float frame_bar = 1.0 - smoothstep(0.03, 0.06, edge_g);

	float grime = texture(noise_tex, v_world_pos.zy * 0.28 + v_world_pos.xy * 0.14).r;
	float blind_stripes = 0.72 + 0.28 * sin(v_world_pos.y * 26.0 + cell_h * 6.0);

	vec3 lit_col;
	float em_power;
	if (cell_h < 0.34) {
		// Unlit dark interior industrial glass
		lit_col = vec3(0.04, 0.06, 0.08);
		em_power = 0.02;
	} else if (cell_h < 0.68) {
		// Warm Soviet tungsten shift office / hall glow
		lit_col = vec3(0.95, 0.56, 0.20);
		em_power = mix(0.45, 0.92, fract(cell_h * 7.3));
	} else if (cell_h < 0.86) {
		// Sickly mercury-green fluorescent shop bay
		lit_col = vec3(0.40, 0.68, 0.54);
		em_power = 0.62;
	} else {
		// Cool reactor-hall sodium/daylight reflection
		lit_col = vec3(0.32, 0.54, 0.72);
		em_power = 0.52;
	}

	float mask = (1.0 - frame_bar) * mix(0.42, 1.0, 1.0 - grime * 0.65) * blind_stripes;
	vec3 glass_alb = mix(vec3(0.035, 0.042, 0.048), lit_col * 0.28, mask);

	ALBEDO = glass_alb;
	ROUGHNESS = mix(0.48, 0.14, 1.0 - grime * 0.7);
	METALLIC = 0.18;
	SPECULAR = 0.78;
	EMISSION = lit_col * em_power * mask * power_scale;
}
