shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

// Sector 84 Winding Taiga Gravel Approach Road Shader (Godot 4.7 Forward+)
// Uses spline-aligned UV.x (0..1 across 12.4m road profile) and UV.y (distance in meters):
//   - Lighter packed-snow center crown (UV.x ~ 0.50) + outer shoulder snow berms framing twin tire tracks
//   - Compacted dark gravel/frozen-slush wheel ruts (UV.x ~ 0.355 & 0.645) with grazing ice specular sheen
//   - Wind-drift & gravel-pebble alpha dissolve directly onto real TaigaSculptedSnowMesh & plowed snowbanks

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D arm_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D snow_albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D snow_normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D snow_arm_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D noise_tex : hint_default_white, filter_linear_mipmap, repeat_enable;

uniform float tile_size_m : hint_range(1.5, 16.0) = 4.2;
uniform vec4 gravel_tint : source_color = vec4(0.32, 0.30, 0.28, 1.0);
uniform vec4 mud_rut_tint : source_color = vec4(0.175, 0.172, 0.168, 1.0);
uniform vec4 snow_tint : source_color = vec4(0.72, 0.79, 0.87, 1.0);
uniform float normal_strength : hint_range(0.1, 1.8) = 1.08;
uniform float puddle_wetness : hint_range(0.0, 1.0) = 0.72;
uniform float sparkle_strength : hint_range(0.0, 0.8) = 0.36;
uniform float pad_mode : hint_range(0.0, 1.0) = 0.0;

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
	vec2 uv_macro = mix(vec2(UV.x * 12.4 / tile_size_m, UV.y / tile_size_m), v_world_pos.xz / tile_size_m, pad_mode);
	vec2 uv_micro = mix(
		vec2(UV.x * 12.4 / (tile_size_m * 0.42), UV.y / (tile_size_m * 0.42)),
		v_world_pos.xz / (tile_size_m * 0.42),
		pad_mode
	) + vec2(0.29, 0.53);

	vec3 raw_alb = mix(texture(albedo_tex, uv_macro).rgb, texture(albedo_tex, uv_micro).rgb, 0.38);
	float luma = dot(raw_alb, vec3(0.299, 0.587, 0.114));
	vec3 arm = texture(arm_tex, uv_macro).rgb;
	vec3 nrm_a = texture(normal_tex, uv_macro).rgb;
	vec3 nrm_b = texture(normal_tex, uv_micro).rgb;

	vec4 n_lo = texture(noise_tex, v_world_pos.xz * 0.028 + vec2(0.17, -0.31));
	vec4 n_hi = texture(noise_tex, v_world_pos.xz * 0.19 + vec2(0.43, 0.11));

	// Base frosted Siberian gravel & compacted roadbed
	vec3 base_gravel = vec3(clamp(luma * 2.15, 0.50, 1.48)) * gravel_tint.rgb * mix(0.80, 1.18, arm.r);

	// Twin compacted wheel tracks at UV.x ~ 0.355 and 0.645 (+/- ~1.80m from centerline); disabled on open gravel pads
	float rut_wiggle = (n_lo.r - 0.5) * 0.015;
	float rut_l = exp(-pow((UV.x - (0.355 + rut_wiggle)) / 0.058, 2.0));
	float rut_r = exp(-pow((UV.x - (0.645 + rut_wiggle)) / 0.058, 2.0));
	float rut_mask = clamp(rut_l + rut_r, 0.0, 1.0) * (1.0 - pad_mode);

	// Lifted frosted-slush wheel tracks with subtle grazing ice sheen (no pitch-black stripes!)
	float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	float ice_glaze = rut_mask * (0.45 + 0.55 * n_lo.b) * (1.0 - 0.5 * n_hi.r);
	vec3 rut_col = mud_rut_tint.rgb * mix(0.86, 1.18, n_hi.r) + vec3(0.055, 0.072, 0.095) * fresnel * ice_glaze;
	vec3 track_col = mix(base_gravel, rut_col, rut_mask * 0.72);

	float kpp_t = smoothstep(-210.0, -200.2, v_world_pos.x) * (1.0 - pad_mode);

	// Lighter packed-snow center crown (UV.x ~ 0.50) + outer plowed shoulder berms framing the twin ruts
	float pad_edge = length(UV - vec2(0.5)) * 2.0;
	float edge_dist = mix(abs(UV.x - 0.5) * 2.0, pad_edge, pad_mode);
	float drift_jitter = (n_lo.g * 0.52 + n_lo.r * 0.28 + n_hi.g * 0.20 - 0.5) * 0.22;
	float center_ridge = exp(-pow((UV.x - (0.50 + rut_wiggle * 0.85)) / 0.088, 2.0)) * (1.0 - pad_mode);
	float center_snow = center_ridge * (1.0 - rut_mask * 0.88) * mix(0.42, 0.76, clamp(n_lo.b * 0.62 + n_hi.b * 0.38, 0.0, 1.0)) * (1.0 - kpp_t * 0.94);
	float pad_snow_dust = pad_mode * clamp(smoothstep(0.56, 0.92, edge_dist + drift_jitter * 0.9) * 0.82 + smoothstep(0.58, 0.86, n_lo.b * 0.6 + n_hi.g * 0.4) * 0.38, 0.0, 0.88);
	float shoulder_berm_snow = smoothstep(0.42, 0.70, edge_dist + drift_jitter) * (1.0 - rut_mask * 0.85) * 0.86 * (1.0 - kpp_t * 0.92) * (1.0 - pad_mode);
	float snow_mask = clamp(max(max(shoulder_berm_snow, center_snow), pad_snow_dust), 0.0, 0.90);

	// Frozen glaze & meltwater puddles inside ruts (restrained on open gravel pads)
	float p_val = n_lo.g * 0.58 + n_hi.b * 0.42 + rut_mask * 0.34;
	float puddle_mask = smoothstep(0.60, 0.80, p_val) * smoothstep(0.72, 0.28, snow_mask) * puddle_wetness * mix(1.0, 0.32, pad_mode);

	// 37-deg rotated snow_02 matching TaigaSculptedSnowMesh seamlessly
	mat2 rot37 = mat2(vec2(0.7986355, 0.6018150), vec2(-0.6018150, 0.7986355));
	mat2 inv_rot37 = mat2(vec2(0.7986355, -0.6018150), vec2(0.6018150, 0.7986355));
	mat2 rot_m19 = mat2(vec2(0.9455186, -0.3255682), vec2(0.3255682, 0.9455186));
	mat2 inv_rot_m19 = mat2(vec2(0.9455186, 0.3255682), vec2(-0.3255682, 0.9455186));
	vec2 uv_snow_mac = (rot37 * v_world_pos.xz) / 15.5;
	vec2 uv_snow_mic = (rot_m19 * v_world_pos.xz) / 3.4 + vec2(0.19, 0.43);
	vec3 sn_alb = mix(texture(snow_albedo_tex, uv_snow_mac).rgb, texture(snow_albedo_tex, uv_snow_mic).rgb, 0.44);
	vec3 sn_arm = mix(texture(snow_arm_tex, uv_snow_mac).rgb, texture(snow_arm_tex, uv_snow_mic).rgb, 0.48);
	vec2 sna = inv_rot37 * (texture(snow_normal_tex, uv_snow_mac).xy * 2.0 - 1.0);
	vec2 snb = inv_rot_m19 * (texture(snow_normal_tex, uv_snow_mic).xy * 2.0 - 1.0);
	vec2 sn_xy = sna * 0.85 + snb * 0.62;
	vec3 sn_n = normalize(vec3(sn_xy, sqrt(max(1.0 - dot(sn_xy, sn_xy), 0.02)))) * 0.5 + 0.5;

	// Packed-snow center crown slightly cooler/trampled vs bright crisp outer shoulder berms
	vec3 crown_tint = mix(snow_tint.rgb * 0.90, snow_tint.rgb * 1.05, smoothstep(0.46, 0.76, edge_dist));
	vec3 snow_col = sn_alb * crown_tint;
	vec3 road_surface = mix(track_col, track_col * 0.68 + vec3(0.025, 0.035, 0.048) * fresnel, puddle_mask);
	vec3 final_albedo = mix(road_surface, snow_col, snow_mask);

	// Blend cleanly into wet dark asphalt_02 tone at KPP-1 paved transition (-210 -> -200.2)
	vec3 kpp_asphalt = vec3(0.095, 0.102, 0.112) * mix(0.80, 1.14, n_hi.r);
	final_albedo = mix(final_albedo, kpp_asphalt, kpp_t * 0.84);

	float rough_gravel = clamp(mix(0.70, 0.92, arm.g), 0.64, 0.95);
	float rough_rut = mix(rough_gravel, 0.22, clamp(rut_mask * 0.58 + ice_glaze * 0.38, 0.0, 0.84));
	float rough_wet = mix(rough_rut, 0.11, puddle_mask);
	float final_roughness = mix(rough_wet, clamp(sn_arm.g, 0.56, 0.88), snow_mask);

	// Distance-faded icy crystalline sparkle on snow crown & shoulder berms under headlights
	float view_dist = length(VERTEX);
	float spark_dist = 1.0 - smoothstep(10.0, 52.0, view_dist);
	vec2 sp_cell = floor(v_world_pos.xz * 28.0);
	float sr1 = hash21(sp_cell);
	float sr2 = hash21(sp_cell + vec2(19.7, 7.3));
	float sr3 = hash21(sp_cell + vec2(-11.3, 29.1));
	vec3 crystal_n = normalize(vec3((sr1 - 0.5) * 1.15, 0.85 + 0.30 * sr2, (sr3 - 0.5) * 1.15));
	vec3 v_world_dir = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz);
	float c_align = pow(clamp(dot(crystal_n, normalize(v_world_dir + vec3(0.0, 0.45, 0.0))), 0.0, 1.0), 34.0);
	float spark = c_align * step(0.85, sr2) * spark_dist * snow_mask * sparkle_strength;

	// Subtle compacted tire-rut sidewall relief catching low headlight angles
	float rut_lip_l = (UV.x - (0.355 + rut_wiggle)) * exp(-pow((UV.x - (0.355 + rut_wiggle)) / 0.068, 2.0));
	float rut_lip_r = (UV.x - (0.645 + rut_wiggle)) * exp(-pow((UV.x - (0.645 + rut_wiggle)) / 0.068, 2.0));
	float rut_slope = (rut_lip_l + rut_lip_r) * 18.0 * (1.0 - pad_mode) * (1.0 - kpp_t);

	vec2 na = nrm_a.xy * 2.0 - 1.0;
	vec2 nb = nrm_b.xy * 2.0 - 1.0;
	float naz = sqrt(max(1.0 - dot(na, na), 0.001));
	vec3 dry_n = normalize(vec3(na * normal_strength + nb * 0.28 * normal_strength + vec2(rut_slope * 0.35, 0.0), naz)) * 0.5 + 0.5;
	vec3 wet_or_dry_n = mix(dry_n, vec3(0.5, 0.5, 1.0), clamp(puddle_mask * 0.82 + ice_glaze * 0.25 + kpp_t * 0.35, 0.0, 0.90));
	vec3 final_n = mix(wet_or_dry_n, sn_n, snow_mask);
	final_n = normalize(mix(final_n * 2.0 - 1.0, crystal_n, spark * 0.45)) * 0.5 + 0.5;
	final_roughness = clamp(mix(final_roughness, 0.09, spark), 0.08, 0.95);

	// Dissolve outer shoulder cleanly onto TaigaSculptedSnowMesh & plowed snowbank berms
	float drift_n = (n_lo.r * 0.46 + n_lo.g * 0.28 + n_hi.r * 0.26 - 0.5) * 0.32;
	float pebble_n = (luma - 0.45) * 0.14;
	float outer_guard = 1.0 - smoothstep(mix(0.82, 0.84, pad_mode), mix(0.96, 0.99, pad_mode), edge_dist);
	float gravel_alpha = (1.0 - smoothstep(mix(0.46, 0.68, pad_mode), mix(0.84, 0.96, pad_mode), edge_dist + drift_n - pebble_n)) * outer_guard;
	float kpp_solid = kpp_t * (1.0 - smoothstep(0.74, 0.86, edge_dist));

	ALBEDO = final_albedo + vec3(spark * 0.22);
	ALPHA = clamp(max(gravel_alpha, kpp_solid), 0.0, 1.0);
	NORMAL_MAP = final_n;
	NORMAL_MAP_DEPTH = mix(normal_strength, 1.15, snow_mask);
	ROUGHNESS = final_roughness;
	METALLIC = 0.0;
	SPECULAR = mix(mix(0.40, 0.72, clamp(ice_glaze * 0.65 + fresnel * rut_mask * 0.45, 0.0, 1.0)), 0.84, puddle_mask * (1.0 - snow_mask));
	SPECULAR = mix(SPECULAR, mix(0.46, 0.92, spark), snow_mask);
	AO = mix(arm.r, sn_arm.r, snow_mask * 0.80);
}
