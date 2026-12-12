shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

// Sector 84 Winding Taiga Gravel Approach Road Shader (Godot 4.7 Forward+)
// Uses spline-aligned UV.x (0..1 across 12.4m road profile) and UV.y (distance in meters):
//   - Center gravel crown + twin compacted muddy wheel ruts (UV.x ~ 0.355 & 0.645)
//   - Freezing rainwater puddles inside ruts catching moonlight & dim sodium lamps
//   - Wind-drift & gravel-pebble alpha dissolve directly onto real TaigaSculptedSnowMesh

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D arm_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D snow_albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D snow_normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D snow_arm_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D noise_tex : hint_default_white, filter_linear_mipmap, repeat_enable;

uniform float tile_size_m : hint_range(1.5, 16.0) = 4.2;
uniform vec4 gravel_tint : source_color = vec4(0.30, 0.28, 0.25, 1.0);
uniform vec4 mud_rut_tint : source_color = vec4(0.11, 0.095, 0.082, 1.0);
uniform vec4 snow_tint : source_color = vec4(0.60, 0.68, 0.77, 1.0);
uniform float normal_strength : hint_range(0.1, 1.8) = 1.05;
uniform float puddle_wetness : hint_range(0.0, 1.0) = 0.78;

varying vec3 v_world_pos;

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 uv_macro = vec2(UV.x * 12.4 / tile_size_m, UV.y / tile_size_m);
	vec2 uv_micro = vec2(UV.x * 12.4 / (tile_size_m * 0.42), UV.y / (tile_size_m * 0.42)) + vec2(0.29, 0.53);

	vec3 raw_alb = mix(texture(albedo_tex, uv_macro).rgb, texture(albedo_tex, uv_micro).rgb, 0.38);
	float luma = dot(raw_alb, vec3(0.299, 0.587, 0.114));
	vec3 arm = texture(arm_tex, uv_macro).rgb;
	vec3 nrm_a = texture(normal_tex, uv_macro).rgb;
	vec3 nrm_b = texture(normal_tex, uv_micro).rgb;

	vec4 n_lo = texture(noise_tex, v_world_pos.xz * 0.028 + vec2(0.17, -0.31));
	vec4 n_hi = texture(noise_tex, v_world_pos.xz * 0.19 + vec2(0.43, 0.11));

	// Base wet dark Siberian gravel & forest earth
	vec3 base_gravel = vec3(clamp(luma * 2.1, 0.45, 1.45)) * gravel_tint.rgb * mix(0.75, 1.18, arm.r);

	// Twin compacted muddy wheel tracks at UV.x ~ 0.355 and 0.645 (+/- ~1.80m from centerline)
	float rut_wiggle = (n_lo.r - 0.5) * 0.015;
	float rut_l = exp(-pow((UV.x - (0.355 + rut_wiggle)) / 0.060, 2.0));
	float rut_r = exp(-pow((UV.x - (0.645 + rut_wiggle)) / 0.060, 2.0));
	float rut_mask = clamp(rut_l + rut_r, 0.0, 1.0);
	// Darken mud tracks & add standing freezing rainwater puddles along rut hollows
	vec3 track_col = mix(base_gravel, mud_rut_tint.rgb * mix(0.78, 1.12, n_hi.r), rut_mask * 0.82);

	float kpp_t = smoothstep(-210.0, -200.2, v_world_pos.x);

	// Subtle frost/wind-dusted coating near shoulders (no fake opaque snow strip)
	float edge_dist = abs(UV.x - 0.5) * 2.0; // 0 at center, 1 at outer skirt (+/- 6.2m)
	float drift_jitter = (n_lo.g * 0.55 + n_lo.r * 0.25 + n_hi.g * 0.20 - 0.5) * 0.26;
	float shoulder_frost = smoothstep(0.46, 0.86, edge_dist + drift_jitter) * 0.24 * (1.0 - kpp_t * 0.90);
	float center_frost = smoothstep(0.76, 0.90, n_lo.b * 0.65 + n_hi.b * 0.35) * (1.0 - rut_mask) * 0.24 * (1.0 - kpp_t);
	float snow_mask = clamp(max(shoulder_frost, center_frost), 0.0, 0.55);

	// Rain/snowmelt puddles mainly inside ruts
	float puddle_mask = 0.0;
	if (snow_mask < 0.62) {
		float p_val = n_lo.g * 0.62 + n_hi.b * 0.38 + rut_mask * 0.32;
		puddle_mask = smoothstep(0.62, 0.80, p_val) * (1.0 - snow_mask) * puddle_wetness;
	}

	// Subtle frost tinting on gravel grains using snow_02
	vec2 uv_snow_mac = v_world_pos.xz / 13.5;
	vec2 uv_snow_mic = v_world_pos.xz / 3.2 + vec2(0.19, 0.43);
	vec3 sn_alb = mix(texture(snow_albedo_tex, uv_snow_mac).rgb, texture(snow_albedo_tex, uv_snow_mic).rgb, 0.48);
	vec3 sn_arm = mix(texture(snow_arm_tex, uv_snow_mac).rgb, texture(snow_arm_tex, uv_snow_mic).rgb, 0.5);
	vec2 sna = texture(snow_normal_tex, uv_snow_mac).xy * 2.0 - 1.0;
	vec2 snb = texture(snow_normal_tex, uv_snow_mic).xy * 2.0 - 1.0;
	vec2 sn_xy = sna * 0.90 + snb * 0.65;
	vec3 sn_n = normalize(vec3(sn_xy, sqrt(max(1.0 - dot(sn_xy, sn_xy), 0.02)))) * 0.5 + 0.5;

	vec3 snow_col = sn_alb * snow_tint.rgb;
	vec3 road_surface = mix(track_col, track_col * 0.44, puddle_mask);
	vec3 final_albedo = mix(road_surface, snow_col, snow_mask);

	// Blend cleanly into wet dark asphalt_02 tone at KPP-1 paved transition (-210 -> -200.2)
	vec3 kpp_asphalt = vec3(0.088, 0.094, 0.102) * mix(0.80, 1.14, n_hi.r);
	final_albedo = mix(final_albedo, kpp_asphalt, kpp_t * 0.82);

	float rough_gravel = clamp(mix(0.72, 0.94, arm.g), 0.66, 0.96);
	float rough_rut = mix(rough_gravel, 0.34, rut_mask * 0.55);
	float rough_wet = mix(rough_rut, 0.08, puddle_mask);
	float final_roughness = mix(rough_wet, clamp(sn_arm.g, 0.58, 0.90), snow_mask);

	vec2 na = nrm_a.xy * 2.0 - 1.0;
	vec2 nb = nrm_b.xy * 2.0 - 1.0;
	float naz = sqrt(max(1.0 - dot(na, na), 0.001));
	vec3 dry_n = normalize(vec3(na * normal_strength + nb * 0.28 * normal_strength, naz)) * 0.5 + 0.5;
	vec3 wet_or_dry_n = mix(dry_n, vec3(0.5, 0.5, 1.0), clamp(puddle_mask * 0.88 + kpp_t * 0.35, 0.0, 0.92));
	vec3 final_n = mix(wet_or_dry_n, sn_n, snow_mask);

	// Dissolve gravel directly onto TaigaSculptedSnowMesh with wind-drift + pebble breakup alpha
	float drift_n = (n_lo.r * 0.48 + n_lo.g * 0.26 + n_hi.r * 0.26 - 0.5) * 0.36;
	float pebble_n = (luma - 0.45) * 0.16;
	float outer_guard = 1.0 - smoothstep(0.82, 0.96, edge_dist);
	float gravel_alpha = (1.0 - smoothstep(0.38, 0.82, edge_dist + drift_n - pebble_n)) * outer_guard;
	float kpp_solid = kpp_t * (1.0 - smoothstep(0.74, 0.86, edge_dist));

	ALBEDO = final_albedo;
	ALPHA = clamp(max(gravel_alpha, kpp_solid), 0.0, 1.0);
	NORMAL_MAP = final_n;
	NORMAL_MAP_DEPTH = mix(normal_strength, 1.15, snow_mask);
	ROUGHNESS = final_roughness;
	METALLIC = 0.0;
	SPECULAR = mix(0.38, 0.80, puddle_mask * (1.0 - snow_mask));
	AO = mix(arm.r, sn_arm.r, snow_mask * 0.80);
}
