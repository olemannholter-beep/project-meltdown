shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform vec4 tile_tint : source_color = vec4(0.18, 0.21, 0.20, 1.0);
uniform vec4 seam_color : source_color = vec4(0.055, 0.068, 0.062, 1.0);
uniform vec4 traffic_tint : source_color = vec4(0.24, 0.27, 0.26, 1.0);
uniform float uv_tiles_per_m = 0.85;
uniform float panel_pitch_m = 0.60;
uniform float aisle_center_z = -40.00;
uniform vec2 core_center_xz = vec2(-16.60, -40.00);

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D arm_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

varying vec3 v_world_pos;

float hash21(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(hash21(i), hash21(i + vec2(1.0, 0.0)), u.x),
		mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), u.x),
		u.y
	);
}

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 uv = v_world_pos.xz * uv_tiles_per_m;
	vec3 raw_alb = texture(albedo_tex, uv).rgb;
	vec3 nor = texture(normal_tex, uv).rgb;
	vec3 arm = texture(arm_tex, uv).rgb;

	// 0.60m x 0.60m raised anti-static server room floor panel seams + corner screw dimples
	vec2 panel_cell = floor(v_world_pos.xz / panel_pitch_m);
	vec2 panel_uv = fract(v_world_pos.xz / panel_pitch_m);
	vec2 edge_d = min(panel_uv, 1.0 - panel_uv);
	float seam_line = 1.0 - smoothstep(0.008, 0.022, min(edge_d.x, edge_d.y));

	vec2 corner_d = min(panel_uv, 1.0 - panel_uv) - vec2(0.045, 0.045);
	float screw_r = length(max(abs(corner_d), vec2(0.0)));
	float screw_dot = 1.0 - smoothstep(0.008, 0.016, screw_r);

	// Per-tile subtle batch variation (Soviet mismatched replacement tiles)
	float tile_var = hash21(panel_cell) * 0.16 - 0.08;
	float macro_n = vnoise(v_world_pos.xz * 0.42);
	float detail_n = vnoise(v_world_pos.xz * 2.10);

	// Central walkway polish + Core maintenance ring scuff
	float aisle_dist = abs(v_world_pos.z - aisle_center_z);
	float aisle_wear = exp(-pow(aisle_dist / 1.35, 2.0)) * smoothstep(0.25, 0.80, macro_n * 0.65 + detail_n * 0.35);
	float core_r = length(v_world_pos.xz - core_center_xz);
	float ring_scuff = exp(-pow((core_r - 3.2) / 1.1, 2.0)) * 0.45;

	float alb_luma = clamp(dot(raw_alb, vec3(0.299, 0.587, 0.114)) * 2.2, 0.55, 1.35);
	vec3 base_col = (tile_tint.rgb + vec3(tile_var * 0.14)) * alb_luma;
	base_col = mix(base_col, traffic_tint.rgb * alb_luma, clamp(aisle_wear * 0.45 + ring_scuff * 0.35, 0.0, 0.65));
	base_col = mix(base_col, seam_color.rgb, clamp(seam_line * 0.78 + screw_dot * 0.45, 0.0, 0.88));

	ALBEDO = base_col;
	NORMAL_MAP = nor;
	NORMAL_MAP_DEPTH = 0.85;
	float base_rough = clamp(arm.g * 0.86 + 0.06, 0.24, 0.88);
	ROUGHNESS = clamp(mix(base_rough, base_rough - 0.16, aisle_wear * 0.55 + ring_scuff * 0.40) + seam_line * 0.20, 0.18, 0.94);
	METALLIC = clamp(arm.b * 0.25 + screw_dot * 0.55, 0.0, 0.75);
	SPECULAR = mix(0.46, 0.64, aisle_wear * 0.5);
	AO = clamp(arm.r * (1.0 - seam_line * 0.42), 0.38, 1.0);
}
