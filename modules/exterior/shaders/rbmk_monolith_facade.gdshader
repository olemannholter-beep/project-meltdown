shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D arm_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D dirty_albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D dirty_normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D dirty_arm_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D noise_tex : hint_default_white, filter_linear_mipmap, repeat_enable;

uniform float tile_size_m : hint_range(1.0, 16.0) = 4.6;
uniform vec4 concrete_tint : source_color = vec4(0.48, 0.50, 0.48, 1.0);
uniform vec4 snow_tint : source_color = vec4(0.70, 0.76, 0.84, 1.0);
uniform float soot_streak_amount : hint_range(0.0, 1.0) = 0.72;
uniform float snow_ledge_amount : hint_range(0.0, 1.0) = 0.72;
uniform float normal_strength : hint_range(0.1, 1.5) = 0.85;

varying vec3 v_world_pos;
varying vec3 v_world_nrm;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 an = abs(v_world_nrm);
	vec2 tri_uv;
	vec2 panel_coord;
	if (an.y >= an.x && an.y >= an.z) {
		tri_uv = v_world_pos.xz / tile_size_m;
		panel_coord = v_world_pos.xz / vec2(4.6, 4.6);
	} else if (an.x >= an.z) {
		tri_uv = v_world_pos.zy / tile_size_m;
		panel_coord = vec2(v_world_pos.z / 4.6, (v_world_pos.y - 4.4) / 3.2);
	} else {
		tri_uv = v_world_pos.xy / tile_size_m;
		panel_coord = vec2(v_world_pos.x / 4.6, (v_world_pos.y - 4.4) / 3.2);
	}

	vec2 micro_uv = tri_uv * 2.65 + vec2(0.31, 0.57);
	vec3 raw_a = texture(albedo_tex, tri_uv).rgb;
	vec3 raw_b = texture(dirty_albedo_tex, micro_uv).rgb;
	vec3 arm_a = texture(arm_tex, tri_uv).rgb;
	vec3 arm_b = texture(dirty_arm_tex, micro_uv).rgb;
	vec3 nrm_a = texture(normal_tex, tri_uv).rgb;
	vec3 nrm_b = texture(dirty_normal_tex, micro_uv).rgb;

	float macro_n = texture(noise_tex, tri_uv * 0.22).r;
	float grime_n = texture(noise_tex, tri_uv * 0.65 + vec2(0.17, 0.43)).g;
	float blend_dirty = smoothstep(0.32, 0.72, macro_n * 0.6 + grime_n * 0.4);

	float luma = mix(dot(raw_a, vec3(0.299, 0.587, 0.114)), dot(raw_b, vec3(0.299, 0.587, 0.114)), blend_dirty * 0.65);
	vec3 arm = mix(arm_a, arm_b, blend_dirty * 0.60);

	// 4.6m x 3.2m precast Soviet concrete panel seams + per-panel variation + corner tie-rod dimples
	vec2 p_id = floor(panel_coord);
	float p_hash = hash21(p_id);
	vec2 p_frac = fract(panel_coord);
	vec2 edge_dist = min(p_frac, 1.0 - p_frac) * vec2(4.6, 3.2);
	float seam_v = 1.0 - smoothstep(0.015, 0.048, edge_dist.x);
	float seam_h = 1.0 - smoothstep(0.015, 0.048, edge_dist.y);
	float seam = max(seam_v, seam_h) * (1.0 - an.y * 0.65);

	// Vertical rain/soot drip streaks falling below horizontal panel joints
	float streak_x = texture(noise_tex, vec2((v_world_pos.x + v_world_pos.z) * 0.35, v_world_pos.y * 0.03)).r;
	float joint_drip = exp(-max(0.0, (1.0 - p_frac.y) * 3.2) * 1.45) * smoothstep(0.38, 0.75, streak_x) * (1.0 - an.y * 0.85);
	float grade_damp = (1.0 - smoothstep(4.40, 6.40, v_world_pos.y)) * 0.75;

	// Tie-rod bolt holes near panel corners
	vec2 corner_d = abs(edge_dist - vec2(0.32, 0.28));
	float tie_hole = (1.0 - smoothstep(0.025, 0.055, length(corner_d))) * (1.0 - an.y * 0.8);

	vec3 base_col = vec3(clamp(luma * 2.25, 0.56, 1.42)) * concrete_tint.rgb * mix(0.84, 1.16, p_hash);
	base_col *= mix(vec3(1.0), vec3(0.92, 0.86, 0.78), blend_dirty * 0.55);
	base_col *= mix(0.76, 1.14, arm.r);
	base_col *= (1.0 - seam * 0.52);
	base_col *= (1.0 - joint_drip * soot_streak_amount * 0.58);
	base_col *= (1.0 - grade_damp * 0.45);
	base_col *= (1.0 - tie_hole * 0.55);

	// Wind-dusted snow on upward-facing horizontal ledges
	float snow_ledge = smoothstep(0.62, 0.88, v_world_nrm.y) * snow_ledge_amount * smoothstep(0.25, 0.66, macro_n + 0.20);
	vec3 final_albedo = mix(base_col, snow_tint.rgb, snow_ledge);

	vec2 na = nrm_a.xy * 2.0 - 1.0;
	vec2 nb = nrm_b.xy * 2.0 - 1.0;
	vec2 n_mix = na * 0.75 + nb * 0.35;
	float nz = sqrt(max(1.0 - dot(n_mix, n_mix), 0.001));
	vec3 final_n = normalize(vec3(n_mix * normal_strength, nz)) * 0.5 + 0.5;

	float base_rough = clamp(mix(0.56, 0.92, arm.g) - grade_damp * 0.22, 0.44, 0.94);
	ALBEDO = final_albedo;
	NORMAL_MAP = mix(final_n, vec3(0.5, 0.5, 1.0), snow_ledge * 0.55);
	NORMAL_MAP_DEPTH = normal_strength;
	ROUGHNESS = mix(base_rough, 0.80, snow_ledge);
	METALLIC = 0.0;
	SPECULAR = mix(0.46, 0.26, snow_ledge);
	AO = clamp(arm.r * (1.0 - seam * 0.40 - tie_hole * 0.35), 0.25, 1.0);
}
