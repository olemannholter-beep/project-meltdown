shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

// Sector 84 Sculpted Siberian Winter Snow & Taiga Floor Shader (Godot 4.7 Forward+)
// Non-tiling 37-deg rotated + domain-warped Poly Haven 2K snow_02 (wind-carved sastrugi)
// + snow_03 (trampled/dirty roadside snow) with sheltered pine-needle/humus forest hollows
// and subtle ice-crystal glint.

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D arm_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

uniform sampler2D dirty_albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D dirty_normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D dirty_arm_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

uniform sampler2D noise_tex : hint_default_white, filter_linear_mipmap, repeat_enable;

uniform float tile_macro_m : hint_range(4.0, 48.0) = 15.5;
uniform float tile_micro_m : hint_range(1.0, 12.0) = 3.4;
uniform vec4 crest_tint : source_color = vec4(0.78, 0.85, 0.92, 1.0);
uniform vec4 hollow_tint : source_color = vec4(0.42, 0.52, 0.64, 1.0);
uniform vec4 needle_humus_tint : source_color = vec4(0.18, 0.20, 0.17, 1.0);
uniform float normal_strength : hint_range(0.2, 2.0) = 1.28;
uniform float sparkle_strength : hint_range(0.0, 0.8) = 0.34;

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
	// Non-orthogonal UV rotation matrices (37 deg, 71 deg, -19 deg, -23 deg) + domain-warped noise
	// completely break up aerial checkerboard grid artifacts across 1.5km valley vistas
	mat2 rot37 = mat2(vec2(0.7986355, 0.6018150), vec2(-0.6018150, 0.7986355));
	mat2 inv_rot37 = mat2(vec2(0.7986355, -0.6018150), vec2(0.6018150, 0.7986355));
	mat2 rot71 = mat2(vec2(0.3255682, 0.9455186), vec2(-0.9455186, 0.3255682));
	mat2 inv_rot71 = mat2(vec2(0.3255682, -0.9455186), vec2(0.9455186, 0.3255682));
	mat2 rot_m19 = mat2(vec2(0.9455186, -0.3255682), vec2(0.3255682, 0.9455186));
	mat2 inv_rot_m19 = mat2(vec2(0.9455186, 0.3255682), vec2(-0.3255682, 0.9455186));
	mat2 rot_m23 = mat2(vec2(0.9205049, -0.3907311), vec2(0.3907311, 0.9205049));
	mat2 inv_rot_m23 = mat2(vec2(0.9205049, 0.3907311), vec2(-0.3907311, 0.9205049));

	vec2 wp = v_world_pos.xz;
	vec4 n_warp = texture(noise_tex, (rot37 * wp) * 0.0052 + vec2(0.17, -0.31));
	vec4 n_lo = texture(noise_tex, (rot_m23 * wp) * 0.0155 + (n_warp.rg - 0.5) * 0.24 + vec2(0.11, -0.23));
	vec4 n_hi = texture(noise_tex, (rot71 * wp) * 0.092 + (n_lo.rg - 0.5) * 0.16 + vec2(0.41, 0.17));

	vec2 warp_vec = (n_warp.rg - 0.5) * 0.32 + (n_lo.ba - 0.5) * 0.14;
	vec2 uv_mac = (rot37 * wp) / tile_macro_m + warp_vec;
	vec2 uv_ultra = (rot71 * wp) / (tile_macro_m * 2.45) - warp_vec * 0.65 + vec2(0.37, 0.19);
	vec2 uv_mic = (rot_m19 * wp) / tile_micro_m + (n_lo.rg - 0.5) * 0.12 + vec2(0.19, 0.43);
	vec2 uv_dir = (rot_m23 * wp) / 6.2 + (n_warp.ba - 0.5) * 0.22 + vec2(-0.31, 0.27);

	float mac_blend = smoothstep(0.22, 0.78, n_warp.b * 0.58 + n_lo.r * 0.42);
	float mic_blend = mix(0.30, 0.52, n_lo.g);

	vec3 s_alb_mac = mix(texture(albedo_tex, uv_mac).rgb, texture(albedo_tex, uv_ultra).rgb, mac_blend * 0.55);
	vec3 s_alb_mic = texture(albedo_tex, uv_mic).rgb;
	vec3 s_arm_mac = mix(texture(arm_tex, uv_mac).rgb, texture(arm_tex, uv_ultra).rgb, mac_blend * 0.55);
	vec3 s_arm_mic = texture(arm_tex, uv_mic).rgb;

	vec2 na_a = inv_rot37 * (texture(normal_tex, uv_mac).xy * 2.0 - 1.0);
	vec2 na_b = inv_rot71 * (texture(normal_tex, uv_ultra).xy * 2.0 - 1.0);
	vec2 na = mix(na_a, na_b, mac_blend * 0.55);
	vec2 nb = inv_rot_m19 * (texture(normal_tex, uv_mic).xy * 2.0 - 1.0);

	vec3 d_alb = texture(dirty_albedo_tex, uv_dir).rgb;
	vec3 d_arm = texture(dirty_arm_tex, uv_dir).rgb;
	vec2 nd = inv_rot_m23 * (texture(dirty_normal_tex, uv_dir).xy * 2.0 - 1.0);

	float border_in = smoothstep(-1716.0, -1660.0, v_world_pos.x) * (1.0 - smoothstep(-225.0, -184.0, v_world_pos.x))
		* smoothstep(-876.0, -830.0, v_world_pos.z) * (1.0 - smoothstep(610.0, 656.0, v_world_pos.z));

	// Height-based & slope-based wind-carved drift vs sheltered hollow shading (GRADE_Y = 4.40)
	float rel_h = clamp((v_world_pos.y - 4.35) / 1.45, 0.0, 1.0);
	float ridge_var = clamp(n_lo.r * 0.46 + n_warp.r * 0.24 + rel_h * 0.48 - 0.08, 0.0, 1.0);
	vec3 snow_base = mix(s_alb_mac, s_alb_mic, mic_blend) * mix(hollow_tint.rgb, crest_tint.rgb, ridge_var);

	// Localized sheltered forest hollows pick up darker pine-needle/humus & trampled snow_03 tinting
	float slope = clamp(1.0 - max(v_world_norm.y, 0.0), 0.0, 1.0);
	float hollow_depth = 1.0 - smoothstep(0.08, 0.55, rel_h);
	float patch_n = n_lo.g * 0.52 + n_hi.r * 0.30 + n_warp.b * 0.18;
	float dirty_mask = smoothstep(0.62, 0.88, patch_n + slope * 0.38) * border_in;
	float needle_mask = smoothstep(0.66, 0.90, (1.0 - n_lo.r) * 0.55 + n_hi.g * 0.45) * hollow_depth * border_in;

	vec3 dirty_col = d_alb * vec3(0.50, 0.54, 0.58);
	vec3 needle_col = mix(d_alb * vec3(0.35, 0.37, 0.34), needle_humus_tint.rgb * (0.76 + 0.52 * d_arm.r), 0.54);

	vec3 col = mix(snow_base, dirty_col, dirty_mask * 0.58);
	col = mix(col, needle_col, needle_mask * 0.36);

	// Combine counter-rotated multi-scale OpenGL snow normals (never flat, never grid-aligned!)
	vec2 n_snow = na * (normal_strength * 0.72) + nb * (normal_strength * 0.54);
	vec2 n_mix = mix(n_snow, nd * (normal_strength * 1.12), clamp(dirty_mask * 0.62 + needle_mask * 0.38, 0.0, 0.85));
	float nz = sqrt(max(1.0 - dot(n_mix, n_mix), 0.02));
	vec3 final_n = normalize(vec3(n_mix, nz)) * 0.5 + 0.5;

	float grime_blend = clamp(dirty_mask * 0.65 + needle_mask * 0.45, 0.0, 0.85);
	float base_rough = mix(mix(s_arm_mac.g, s_arm_mic.g, mic_blend), d_arm.g, grime_blend);
	float base_ao = mix(mix(s_arm_mac.r, s_arm_mic.r, mic_blend), d_arm.r * 0.88, grime_blend);

	// Smooth distance-faded camera-view crystalline snow micro-glint (zero noisy shimmer at distance!)
	float view_dist = length(VERTEX);
	float spark_dist = 1.0 - smoothstep(10.0, 56.0, view_dist);
	vec2 cell = floor(v_world_pos.xz * 28.0);
	float r1 = hash21(cell);
	float r2 = hash21(cell + vec2(19.7, 7.3));
	float r3 = hash21(cell + vec2(-11.3, 29.1));
	vec3 crystal_n = normalize(vec3((r1 - 0.5) * 1.15, 0.85 + 0.30 * r2, (r3 - 0.5) * 1.15));
	vec3 v_world_dir = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz);
	float crystal_align = pow(clamp(dot(crystal_n, normalize(v_world_dir + vec3(0.0, 0.48, 0.0))), 0.0, 1.0), 36.0);
	float spark = crystal_align * step(0.86, r2) * spark_dist * (1.0 - grime_blend) * border_in * sparkle_strength;
	// Subtle crystalline micro-facet normal perturbation on active glints
	final_n = normalize(mix(final_n * 2.0 - 1.0, crystal_n, spark * 0.48)) * 0.5 + 0.5;

	// Match OuterGround_W exact rotated snow_02 UVs, tint, and [0..1] normal encoding along perimeter
	if (border_in < 0.999) {
		vec3 out_alb = mix(s_alb_mac, s_alb_mic, mic_blend) * vec3(0.68, 0.74, 0.82);
		vec2 out_xy = na * 0.90 + nb * 0.65;
		vec3 out_nrm = normalize(vec3(out_xy, sqrt(max(1.0 - dot(out_xy, out_xy), 0.02)))) * 0.5 + 0.5;
		float out_rough = clamp(mix(s_arm_mac.g, s_arm_mic.g, mic_blend), 0.58, 0.90);
		float out_ao = mix(s_arm_mac.r, s_arm_mic.r, mic_blend);
		col = mix(out_alb, col, border_in);
		final_n = mix(out_nrm, final_n, border_in);
		base_rough = mix(out_rough, base_rough, border_in);
		base_ao = mix(out_ao, base_ao, border_in);
	}

	ALBEDO = col + vec3(spark * 0.22);
	NORMAL_MAP = final_n;
	NORMAL_MAP_DEPTH = mix(1.15, normal_strength, border_in);
	AO = base_ao;
	ROUGHNESS = clamp(mix(base_rough, 0.09, spark), 0.08, 0.96);
	METALLIC = 0.0;
	SPECULAR = mix(0.42, mix(0.46, 0.92, spark), border_in);
}
