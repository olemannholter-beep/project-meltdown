shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform vec4 carpet_tint : source_color = vec4(0.42, 0.11, 0.10, 1.0);
uniform vec4 border_gold_color : source_color = vec4(0.68, 0.50, 0.18, 1.0);
uniform vec4 traffic_wear_color : source_color = vec4(0.18, 0.08, 0.07, 1.0);
uniform float runner_half_width = 0.925;
uniform float runner_center_z = -40.00;
uniform float uv_tiles_per_m = 1.65;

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
	vec3 arm = texture(arm_tex, uv).rgb;
	vec3 nor = texture(normal_tex, uv).rgb;

	float luma = dot(raw_alb, vec3(0.299, 0.587, 0.114));
	float weave_mod = clamp(luma / 0.34, 0.72, 1.24);

	// Distance from carpet edge in meters (0 at edge, runner_half_width at center)
	float dist_center = abs(v_world_pos.z - runner_center_z);
	float edge_dist = max(0.0, runner_half_width - dist_center);

	// Woven Soviet gold-ochre double border bands (7cm..11cm and 13cm..15cm from outer edge)
	float stripe_outer = smoothstep(0.055, 0.062, edge_dist) * (1.0 - smoothstep(0.102, 0.109, edge_dist));
	float stripe_inner = smoothstep(0.125, 0.132, edge_dist) * (1.0 - smoothstep(0.148, 0.155, edge_dist));
	float gold_mask = clamp(stripe_outer + stripe_inner * 0.82, 0.0, 1.0);

	// Foot-traffic wear down the center lane + winter damp slush near West entrance (X < -11.5)
	float n_var = vnoise(v_world_pos.xz * 1.45);
	float n_fine = vnoise(v_world_pos.xz * 6.2);
	float lane_mask = exp(-pow(dist_center / 0.44, 2.0)) * smoothstep(0.28, 0.78, n_var * 0.7 + n_fine * 0.3);
	float entry_damp = (1.0 - smoothstep(-14.2, -11.2, v_world_pos.x)) * (0.45 + 0.55 * n_var);

	vec3 col = carpet_tint.rgb * weave_mod;
	col = mix(col, border_gold_color.rgb * weave_mod, gold_mask * 0.88);
	col = mix(col, traffic_wear_color.rgb * weave_mod, lane_mask * 0.38);
	col = mix(col, vec3(0.11, 0.045, 0.045), entry_damp * 0.52);

	ALBEDO = col;
	NORMAL_MAP = nor;
	NORMAL_MAP_DEPTH = 1.15;
	ROUGHNESS = clamp(mix(0.92, 0.76, lane_mask * 0.5 + entry_damp * 0.6) + (arm.g - 0.5) * 0.14, 0.62, 0.98);
	METALLIC = 0.0;
	SPECULAR = mix(0.24, 0.38, entry_damp);
	AO = clamp(arm.r * (1.0 - entry_damp * 0.25), 0.55, 1.0);
}
