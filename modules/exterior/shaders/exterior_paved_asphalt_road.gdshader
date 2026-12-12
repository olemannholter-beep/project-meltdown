shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

// Sector 84 Paved Soviet Approach Highway & Service Road Shader (Godot 4.7 Forward+)
// Combines Poly Haven 2K cracked asphalt (asphalt_02) + wind-blown snow_02 +
// weathered Soviet centerline/edge paint, twin tire-wear troughs, gravel join slush,
// and freezing meltwater puddles along the ruts.

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D arm_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

uniform sampler2D snow_albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D snow_normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D snow_arm_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

uniform sampler2D noise_tex : hint_default_white, filter_linear_mipmap, repeat_enable;

uniform float tile_macro_m : hint_range(1.5, 20.0) = 5.4;
uniform float tile_micro_m : hint_range(0.5, 8.0) = 1.85;
uniform vec4 asphalt_tint : source_color = vec4(0.30, 0.31, 0.33, 1.0);
uniform vec4 snow_tint : source_color = vec4(0.68, 0.75, 0.83, 1.0);
uniform float normal_strength : hint_range(0.1, 1.8) = 1.05;
uniform float puddle_wetness : hint_range(0.0, 1.0) = 0.72;

varying vec3 v_world_pos;

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 uv_macro = v_world_pos.xz / tile_macro_m;
	vec2 uv_micro = v_world_pos.xz / tile_micro_m + vec2(0.31, 0.57);

	vec3 alb_mac = texture(albedo_tex, uv_macro).rgb;
	vec3 alb_mic = texture(albedo_tex, uv_micro).rgb;
	vec3 raw_alb = mix(alb_mac, alb_mic, 0.42);
	float luma = dot(raw_alb, vec3(0.299, 0.587, 0.114));

	vec3 arm_mac = texture(arm_tex, uv_macro).rgb;
	vec3 arm_mic = texture(arm_tex, uv_micro).rgb;
	vec3 arm = mix(arm_mac, arm_mic, 0.38);

	vec3 nrm_a = texture(normal_tex, uv_macro).rgb;
	vec3 nrm_b = texture(normal_tex, uv_micro).rgb;

	vec4 n_lo = texture(noise_tex, v_world_pos.xz * 0.026 + vec2(0.14, -0.29));
	vec4 n_hi = texture(noise_tex, v_world_pos.xz * 0.18 + vec2(0.47, 0.13));

	// Road-axis detection: WestApproachHighway (Z = -40.0, half-width 5.0m) vs NorthServiceRoadAsphalt (X = -30.0, half-width 5.25m)
	float is_west_hwy = step(v_world_pos.z, -34.2) * step(-45.8, v_world_pos.z);
	float west_off = abs(v_world_pos.z + 40.0);
	float north_off = abs(v_world_pos.x + 30.0);
	float lat_dist = mix(north_off, west_off, is_west_hwy);
	float half_w = mix(5.25, 5.00, is_west_hwy);
	float edge_dist = clamp(lat_dist / half_w, 0.0, 1.0);

	// Twin compacted tire-wear lanes
	float w_tire_l = exp(-pow((v_world_pos.z + 38.1) / 0.62, 2.0));
	float w_tire_r = exp(-pow((v_world_pos.z + 41.9) / 0.62, 2.0));
	float n_tire_l = exp(-pow((v_world_pos.x + 31.9) / 0.62, 2.0));
	float n_tire_r = exp(-pow((v_world_pos.x + 28.1) / 0.62, 2.0));
	float tire_wear = clamp(mix(n_tire_l + n_tire_r, w_tire_l + w_tire_r, is_west_hwy), 0.0, 1.0);

	// Base cracked asphalt grain
	vec3 asphalt_col = raw_alb * asphalt_tint.rgb * mix(0.76, 1.24, arm.r);
	asphalt_col *= mix(1.0, 0.72, tire_wear * 0.65);

	// Weathered 1984 Soviet painted markings along West Approach Highway (Z = -40.0)
	float dash_cycle = mod(v_world_pos.x + 200.0, 7.0);
	float dash_on = step(0.0, dash_cycle) * step(dash_cycle, 3.4);
	float center_band = (1.0 - smoothstep(0.055, 0.085, west_off))
		* step(-196.0, v_world_pos.x) * step(v_world_pos.x, -38.0)
		* is_west_hwy * dash_on;
	float edge_line = (1.0 - smoothstep(0.04, 0.075, abs(west_off - 4.35)))
		* step(-197.0, v_world_pos.x) * step(v_world_pos.x, -38.0)
		* is_west_hwy;
	float paint_chip = smoothstep(0.28, 0.68, n_hi.r * 0.65 + n_lo.b * 0.35 - tire_wear * 0.25);
	float paint_mask = clamp((center_band + edge_line * 0.78) * paint_chip * 0.76, 0.0, 0.85);
	vec3 paint_col = vec3(0.56, 0.54, 0.48) * mix(0.72, 1.10, luma);
	asphalt_col = mix(asphalt_col, paint_col, paint_mask);

	// Gravel / slush feathering right at the KPP-1 West Highway handoff (X = -200.0 .. -194.5)
	float join_t = (1.0 - smoothstep(-200.2, -194.5, v_world_pos.x)) * is_west_hwy;
	float slush_noise = smoothstep(0.32, 0.76, n_lo.g * 0.52 + n_hi.g * 0.48);
	float join_slush = clamp(join_t * mix(0.45, 1.0, slush_noise), 0.0, 0.92);
	vec3 gravel_slush_col = vec3(0.145, 0.132, 0.118) * mix(0.80, 1.18, arm.r);
	asphalt_col = mix(asphalt_col, gravel_slush_col, join_slush * (1.0 - tire_wear * 0.35));

	// Wind-blown snow hugging the outer 1.4m next to curbs (perturbed by noise)
	float curb_t = smoothstep(half_w - 1.45, half_w - 0.12, lat_dist);
	float snow_perturb = (n_lo.r * 0.58 + n_hi.b * 0.42 - 0.5) * 0.48;
	float snow_mask = clamp(smoothstep(0.24, 0.76, curb_t + snow_perturb) * (1.0 - tire_wear * 0.75), 0.0, 1.0);

	// Freezing meltwater puddles biased along tire tracks (early-skipped on snow!)
	float puddle_mask = 0.0;
	if (snow_mask < 0.65) {
		float p_val = n_lo.b * 0.60 + n_hi.g * 0.40 + tire_wear * 0.24 + join_t * 0.14;
		puddle_mask = smoothstep(0.58, 0.78, p_val) * (1.0 - snow_mask) * puddle_wetness;
	}

	// Dual-scale Poly Haven snow_02 maps matching exterior terrain & forest road
	vec2 uv_sn_mac = v_world_pos.xz / 13.5;
	vec2 uv_sn_mic = v_world_pos.xz / 3.2 + vec2(0.19, 0.43);
	vec3 sn_alb = mix(texture(snow_albedo_tex, uv_sn_mac).rgb, texture(snow_albedo_tex, uv_sn_mic).rgb, 0.48);
	vec3 sn_arm = mix(texture(snow_arm_tex, uv_sn_mac).rgb, texture(snow_arm_tex, uv_sn_mic).rgb, 0.50);
	vec2 sna = texture(snow_normal_tex, uv_sn_mac).xy * 2.0 - 1.0;
	vec2 snb = texture(snow_normal_tex, uv_sn_mic).xy * 2.0 - 1.0;
	vec2 sn_xy = sna * 0.90 + snb * 0.65;
	vec3 sn_n = normalize(vec3(sn_xy, sqrt(max(1.0 - dot(sn_xy, sn_xy), 0.02)))) * 0.5 + 0.5;

	vec3 snow_col = sn_alb * snow_tint.rgb * mix(0.86, 1.05, edge_dist);
	vec3 wet_asphalt = asphalt_col * 0.48;
	vec3 dry_or_wet = mix(asphalt_col, wet_asphalt, puddle_mask);
	vec3 final_albedo = mix(dry_or_wet, snow_col, snow_mask);

	float rough_asphalt = clamp(mix(0.64, 0.92, arm.g), 0.58, 0.94);
	rough_asphalt = mix(rough_asphalt, 0.42, tire_wear * 0.45);
	float rough_wet = mix(rough_asphalt, 0.08, puddle_mask);
	float final_roughness = mix(rough_wet, clamp(sn_arm.g, 0.58, 0.90), snow_mask);

	vec2 na = nrm_a.xy * 2.0 - 1.0;
	vec2 nb = nrm_b.xy * 2.0 - 1.0;
	float naz = sqrt(max(1.0 - dot(na, na), 0.001));
	vec3 dry_n = normalize(vec3(na * normal_strength + nb * 0.34 * normal_strength, naz)) * 0.5 + 0.5;
	vec3 wet_or_dry_n = mix(dry_n, vec3(0.5, 0.5, 1.0), clamp(puddle_mask * 0.86, 0.0, 0.88));
	vec3 final_n = mix(wet_or_dry_n, sn_n, snow_mask);

	ALBEDO = final_albedo;
	NORMAL_MAP = final_n;
	NORMAL_MAP_DEPTH = mix(normal_strength, 1.15, snow_mask);
	ROUGHNESS = final_roughness;
	METALLIC = 0.0;
	SPECULAR = mix(0.44, 0.80, puddle_mask * (1.0 - snow_mask));
	AO = mix(arm.r, sn_arm.r, snow_mask * 0.80);
}
