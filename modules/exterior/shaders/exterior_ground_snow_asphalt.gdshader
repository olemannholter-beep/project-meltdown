shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D arm_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D snow_albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D snow_normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D snow_arm_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D noise_tex : hint_default_white, filter_linear_mipmap, repeat_enable;

uniform float tile_size_m : hint_range(1.0, 24.0) = 6.5;
uniform vec4 asphalt_tint : source_color = vec4(0.11, 0.12, 0.13, 1.0);
uniform vec4 snow_tint : source_color = vec4(0.68, 0.74, 0.82, 1.0);
uniform float snow_coverage : hint_range(0.0, 1.0) = 0.48;
uniform float road_wetness : hint_range(0.0, 1.0) = 0.65;
uniform float normal_strength : hint_range(0.1, 1.5) = 0.72;

varying vec3 v_world_pos;

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 uv_macro = v_world_pos.xz / tile_size_m;
	vec2 uv_micro = v_world_pos.xz / (tile_size_m * 0.34);

	vec4 n_lo = texture(noise_tex, v_world_pos.xz * 0.022 + vec2(0.11, -0.27));
	vec4 n_hi = texture(noise_tex, v_world_pos.xz * 0.14 + vec2(0.41, 0.19));

	// West approach road Z = -40.0 (+/- 5.0m) + Lobby plaza keep center plowed wet dark asphalt
	float dist_road = abs(v_world_pos.z + 40.0);
	float in_road_band = 1.0 - smoothstep(4.2, 6.2, dist_road);
	float tire_l = exp(-pow(abs(v_world_pos.z + 38.2) / 0.85, 2.0));
	float tire_r = exp(-pow(abs(v_world_pos.z + 41.8) / 0.85, 2.0));
	float tire_wear = clamp(tire_l + tire_r, 0.0, 1.0) * step(v_world_pos.x, -22.0);

	// Plaza concrete slab joints (-36.. -14, -52.. -28)
	float in_plaza = smoothstep(-38.0, -34.0, v_world_pos.x) * (1.0 - smoothstep(-15.5, -14.0, v_world_pos.x))
		* smoothstep(-54.0, -50.0, v_world_pos.z) * (1.0 - smoothstep(-30.0, -26.0, v_world_pos.z));
	vec2 plaza_rel = abs((fract(v_world_pos.xz / 3.0 + 0.5) - 0.5) * 3.0);
	float plaza_joint = (1.0 - smoothstep(0.012, 0.036, min(plaza_rel.x, plaza_rel.y))) * in_plaza;

	// Wind-drifted frost & snow accumulation outside plowed center lanes
	float drift_noise = n_lo.r * 0.60 + n_lo.g * 0.25 + n_hi.r * 0.15;
	float road_clear = max(in_road_band * 0.88, in_plaza * 0.52);
	float outer_snow_boost = smoothstep(145.0, 185.0, abs(v_world_pos.x)) * 0.35 + smoothstep(62.0, 82.0, abs(v_world_pos.z + 40.0)) * 0.28;
	float snow_val = drift_noise + outer_snow_boost - road_clear * 0.55;
	float snow_mask = smoothstep(1.0 - snow_coverage, 1.0 - snow_coverage + 0.22, snow_val);

	// Early-skip wet specular puddles on snow-covered ground
	float puddle_mask = 0.0;
	if (snow_mask < 0.72) {
		float wet_n = n_lo.b * 0.65 + n_hi.g * 0.35;
		puddle_mask = smoothstep(0.56, 0.74, wet_n + tire_wear * 0.14) * (1.0 - snow_mask) * road_wetness;
	}

	// Early-skip asphalt texture fetches on pure-snow pixels
	vec3 base_col = asphalt_tint.rgb;
	vec3 arm = vec3(1.0, 0.80, 0.0);
	vec3 dry_n = vec3(0.5, 0.5, 1.0);
	if (snow_mask < 0.995) {
		vec3 raw_alb = mix(texture(albedo_tex, uv_macro).rgb, texture(albedo_tex, uv_micro + vec2(0.37, 0.61)).rgb, 0.36);
		float luma = dot(raw_alb, vec3(0.299, 0.587, 0.114));
		arm = texture(arm_tex, uv_macro).rgb;
		vec3 nrm_a = texture(normal_tex, uv_macro).rgb;
		vec3 nrm_b = texture(normal_tex, uv_micro + vec2(0.37, 0.61)).rgb;

		base_col = vec3(clamp(luma * 2.4, 0.55, 1.40)) * asphalt_tint.rgb * mix(0.76, 1.18, arm.r);
		base_col *= mix(1.0, 0.68, tire_wear * 0.65);
		base_col = mix(base_col, base_col * 1.24, in_plaza * 0.55);
		base_col *= (1.0 - plaza_joint * 0.55);

		vec2 na = nrm_a.xy * 2.0 - 1.0;
		vec2 nb = nrm_b.xy * 2.0 - 1.0;
		float naz = sqrt(max(1.0 - dot(na, na), 0.001));
		dry_n = normalize(vec3(na * normal_strength + nb * 0.24 * normal_strength, naz)) * 0.5 + 0.5;
	}

	// Early-skip snow texture fetches on pure-asphalt pixels
	vec3 sn_alb = vec3(0.85);
	vec3 sn_arm = vec3(1.0, 0.72, 0.0);
	vec3 sn_n = vec3(0.5, 0.5, 1.0);
	if (snow_mask > 0.005) {
		mat2 rot37 = mat2(vec2(0.7986355, 0.6018150), vec2(-0.6018150, 0.7986355));
		mat2 inv_rot37 = mat2(vec2(0.7986355, -0.6018150), vec2(0.6018150, 0.7986355));
		mat2 rot71 = mat2(vec2(0.3255682, 0.9455186), vec2(-0.9455186, 0.3255682));
		mat2 inv_rot71 = mat2(vec2(0.3255682, -0.9455186), vec2(0.9455186, 0.3255682));
		mat2 rot_m19 = mat2(vec2(0.9455186, -0.3255682), vec2(0.3255682, 0.9455186));
		mat2 inv_rot_m19 = mat2(vec2(0.9455186, 0.3255682), vec2(-0.3255682, 0.9455186));
		vec4 sn_warp = texture(noise_tex, (rot37 * v_world_pos.xz) * 0.0052 + vec2(0.17, -0.31));
		vec2 sn_warp_v = (sn_warp.rg - 0.5) * 0.32 + (n_lo.ba - 0.5) * 0.14;
		vec2 uv_sn_mac = (rot37 * v_world_pos.xz) / 15.5 + sn_warp_v;
		vec2 uv_sn_ultra = (rot71 * v_world_pos.xz) / 37.975 - sn_warp_v * 0.65 + vec2(0.37, 0.19);
		vec2 uv_sn_mic = (rot_m19 * v_world_pos.xz) / 3.4 + (n_lo.rg - 0.5) * 0.12 + vec2(0.19, 0.43);
		float sn_mac_b = smoothstep(0.22, 0.78, sn_warp.b * 0.58 + n_lo.r * 0.42);
		float sn_mic_b = mix(0.30, 0.52, n_lo.g);
		vec3 sn_alb_mac = mix(texture(snow_albedo_tex, uv_sn_mac).rgb, texture(snow_albedo_tex, uv_sn_ultra).rgb, sn_mac_b * 0.55);
		sn_alb = mix(sn_alb_mac, texture(snow_albedo_tex, uv_sn_mic).rgb, sn_mic_b);
		vec3 sn_arm_mac = mix(texture(snow_arm_tex, uv_sn_mac).rgb, texture(snow_arm_tex, uv_sn_ultra).rgb, sn_mac_b * 0.55);
		sn_arm = mix(sn_arm_mac, texture(snow_arm_tex, uv_sn_mic).rgb, sn_mic_b);
		vec2 sna = mix(inv_rot37 * (texture(snow_normal_tex, uv_sn_mac).xy * 2.0 - 1.0), inv_rot71 * (texture(snow_normal_tex, uv_sn_ultra).xy * 2.0 - 1.0), sn_mac_b * 0.55);
		vec2 snb = inv_rot_m19 * (texture(snow_normal_tex, uv_sn_mic).xy * 2.0 - 1.0);
		vec2 sn_xy = sna * 0.90 + snb * 0.65;
		sn_n = normalize(vec3(sn_xy, sqrt(max(1.0 - dot(sn_xy, sn_xy), 0.02)))) * 0.5 + 0.5;
	}

	vec3 snow_col = sn_alb * snow_tint.rgb;
	vec3 wet_asphalt = base_col * 0.46;
	vec3 dry_or_wet = mix(base_col, wet_asphalt, puddle_mask);
	vec3 final_albedo = mix(dry_or_wet, snow_col, snow_mask);

	float rough_asphalt = clamp(mix(0.68, 0.90, arm.g), 0.64, 0.92);
	float rough_wet = mix(rough_asphalt, 0.08, puddle_mask);
	float final_roughness = mix(rough_wet, clamp(sn_arm.g, 0.58, 0.90), snow_mask);

	vec3 wet_or_dry_n = mix(dry_n, vec3(0.5, 0.5, 1.0), clamp(puddle_mask * 0.85, 0.0, 0.85));
	vec3 final_n = mix(wet_or_dry_n, sn_n, snow_mask);

	ALBEDO = final_albedo;
	NORMAL_MAP = final_n;
	NORMAL_MAP_DEPTH = mix(normal_strength, 1.15, snow_mask);
	ROUGHNESS = final_roughness;
	METALLIC = 0.0;
	SPECULAR = mix(0.42, 0.78, puddle_mask * (1.0 - snow_mask));
	AO = mix(arm.r, sn_arm.r, snow_mask * 0.80);
}
