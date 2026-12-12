shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

// Sector 84 Sculpted Siberian Winter Snow & Taiga Floor Shader (Godot 4.7 Forward+)
// Dual-scale Poly Haven 2K snow_02 (wind-carved sastrugi) + snow_03 (trampled/dirty roadside snow)
// with cold drift trough shading, dark earth/pine-needle hollows, and subtle ice-crystal glint.

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D arm_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

uniform sampler2D dirty_albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D dirty_normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D dirty_arm_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

uniform sampler2D noise_tex : hint_default_white, filter_linear_mipmap, repeat_enable;

uniform float tile_macro_m : hint_range(4.0, 48.0) = 13.5;
uniform float tile_micro_m : hint_range(1.0, 12.0) = 3.2;
uniform vec4 crest_tint : source_color = vec4(0.76, 0.83, 0.90, 1.0);
uniform vec4 hollow_tint : source_color = vec4(0.46, 0.56, 0.68, 1.0);
uniform float normal_strength : hint_range(0.2, 2.0) = 1.25;
uniform float sparkle_strength : hint_range(0.0, 0.8) = 0.32;

varying vec3 v_world_pos;
varying vec3 v_world_norm;

float hash21(vec2 p) {
	p = fract(p * vec2(234.34, 435.345));
	p += dot(p, p + 34.23);
	return fract(p.x * p.y);
}

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_norm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec2 uv_mac = v_world_pos.xz / tile_macro_m;
	vec2 uv_mic = v_world_pos.xz / tile_micro_m + vec2(0.19, 0.43);
	vec2 uv_dir = v_world_pos.xz / 5.4 + vec2(-0.31, 0.27);

	vec3 s_alb_mac = texture(albedo_tex, uv_mac).rgb;
	vec3 s_alb_mic = texture(albedo_tex, uv_mic).rgb;
	vec3 s_arm_mac = texture(arm_tex, uv_mac).rgb;
	vec3 s_arm_mic = texture(arm_tex, uv_mic).rgb;
	vec3 s_nrm_mac = texture(normal_tex, uv_mac).rgb;
	vec3 s_nrm_mic = texture(normal_tex, uv_mic).rgb;

	vec3 d_alb = texture(dirty_albedo_tex, uv_dir).rgb;
	vec3 d_arm = texture(dirty_arm_tex, uv_dir).rgb;
	vec3 d_nrm = texture(dirty_normal_tex, uv_dir).rgb;

	vec4 n_lo = texture(noise_tex, v_world_pos.xz * 0.018 + vec2(0.11, -0.23));
	vec4 n_hi = texture(noise_tex, v_world_pos.xz * 0.14 + vec2(0.41, 0.17));

	float border_in = smoothstep(-906.0, -860.0, v_world_pos.x) * (1.0 - smoothstep(-225.0, -184.0, v_world_pos.x))
		* smoothstep(-272.0, -238.0, v_world_pos.z) * (1.0 - smoothstep(144.0, 179.0, v_world_pos.z));

	// Height-based & slope-based wind-carved drift vs hollow shading (GRADE_Y = 4.40)
	float rel_h = clamp((v_world_pos.y - 4.35) / 1.4, 0.0, 1.0);
	float ridge_var = clamp(n_lo.r * 0.6 + rel_h * 0.55 - 0.15, 0.0, 1.0);
	vec3 snow_base = mix(s_alb_mac, s_alb_mic, 0.48) * mix(hollow_tint.rgb, crest_tint.rgb, ridge_var);

	// Blend dirty trampled snow & dark forest needle floor in sheltered hollows & steeper bank cuts
	float slope = clamp(1.0 - max(v_world_norm.y, 0.0), 0.0, 1.0);
	float patch_n = n_lo.g * 0.58 + n_hi.r * 0.42;
	float dirty_mask = smoothstep(0.60, 0.84, patch_n + slope * 0.45) * border_in;
	vec3 dirty_col = d_alb * vec3(0.48, 0.50, 0.52);

	vec3 col = mix(snow_base, dirty_col, dirty_mask * 0.72);

	// Combine dual-scale OpenGL snow normals (never flat!)
	vec2 na = s_nrm_mac.xy * 2.0 - 1.0;
	vec2 nb = s_nrm_mic.xy * 2.0 - 1.0;
	vec2 nd = d_nrm.xy * 2.0 - 1.0;
	vec2 n_snow = na * (normal_strength * 0.75) + nb * (normal_strength * 0.55);
	vec2 n_mix = mix(n_snow, nd * (normal_strength * 1.15), dirty_mask * 0.65);
	float nz = sqrt(max(1.0 - dot(n_mix, n_mix), 0.02));
	vec3 final_n = normalize(vec3(n_mix, nz)) * 0.5 + 0.5;

	float base_rough = mix(mix(s_arm_mac.g, s_arm_mic.g, 0.5), d_arm.g, dirty_mask * 0.65);
	float base_ao = mix(mix(s_arm_mac.r, s_arm_mic.r, 0.5), d_arm.r, dirty_mask * 0.65);

	// Subtle view-dependent frozen snow crystal sparkle (glint micro-facets under moonlight/lamps)
	vec2 cell = floor(v_world_pos.xz * 26.0);
	float spark_rand = hash21(cell + floor(VIEW.xz * 5.0));
	float spark = smoothstep(0.972, 0.999, spark_rand) * (1.0 - dirty_mask) * border_in * sparkle_strength;

	// Match OuterGround_W exact snow_02 dual-scale UVs, tint, and [0..1] normal encoding along perimeter
	if (border_in < 0.999) {
		vec3 out_alb = mix(s_alb_mac, s_alb_mic, 0.48) * vec3(0.68, 0.74, 0.82);
		vec2 out_xy = na * 0.90 + nb * 0.65;
		vec3 out_nrm = normalize(vec3(out_xy, sqrt(max(1.0 - dot(out_xy, out_xy), 0.02)))) * 0.5 + 0.5;
		float out_rough = clamp(mix(s_arm_mac.g, s_arm_mic.g, 0.5), 0.58, 0.90);
		float out_ao = mix(s_arm_mac.r, s_arm_mic.r, 0.5);
		col = mix(out_alb, col, border_in);
		final_n = mix(out_nrm, final_n, border_in);
		base_rough = mix(out_rough, base_rough, border_in);
		base_ao = mix(out_ao, base_ao, border_in);
	}

	ALBEDO = col + vec3(spark * 0.25);
	NORMAL_MAP = final_n;
	NORMAL_MAP_DEPTH = mix(1.15, normal_strength, border_in);
	AO = base_ao;
	ROUGHNESS = clamp(mix(base_rough, 0.14, spark), 0.12, 0.96);
	METALLIC = 0.0;
	SPECULAR = mix(0.42, mix(0.44, 0.85, spark), border_in);
}
