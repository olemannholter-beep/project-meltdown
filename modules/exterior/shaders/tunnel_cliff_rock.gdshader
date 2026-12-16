shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

// Sector 84 Collapsed Tunnel No. 4 World-Space Triplanar Granite Cliff & Boulder Shader (Godot 4.7 Forward+)
// Blends 2K Poly Haven CC0 rock maps (cliff_side / rock_boulder_cracked + nor_gl + arm) with wind-packed snow_02
// along upward shelves, matching SiberianMountainRing3D's nocturnal blue-slate granite & snow palette cleanly.

uniform sampler2D rock_albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rock_normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rock_arm_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

uniform sampler2D snow_albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D snow_normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D snow_arm_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

uniform sampler2D noise_tex : hint_default_white, filter_linear_mipmap, repeat_enable;

uniform float rock_tile_m : hint_range(1.5, 32.0) = 6.5;
uniform float snow_tile_m : hint_range(2.0, 32.0) = 8.5;
uniform float snow_coverage : hint_range(0.0, 1.0) = 0.45;
uniform vec4 rock_tint : source_color = vec4(0.32, 0.36, 0.42, 1.0);
uniform vec4 snow_tint : source_color = vec4(0.80, 0.87, 0.96, 1.0);

varying vec3 v_world_pos;
varying vec3 v_world_norm;

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_norm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	mat2 rot37 = mat2(vec2(0.7986355, 0.6018150), vec2(-0.6018150, 0.7986355));
	vec3 bw = pow(abs(v_world_norm), vec3(4.0));
	bw /= max(bw.x + bw.y + bw.z, 0.0001);

	vec3 wp = v_world_pos;
	vec4 n_mac = texture(noise_tex, (rot37 * wp.xz) * 0.045 + vec2(0.17, -0.29));
	vec2 warp = (n_mac.rg - 0.5) * 0.14;

	vec2 uv_rx = vec2(wp.z, wp.y * 1.15) / rock_tile_m + warp;
	vec2 uv_ry = (rot37 * wp.xz) / rock_tile_m - warp * 0.6;
	vec2 uv_rz = vec2(wp.x, wp.y * 1.15) / rock_tile_m + warp.yx;

	vec3 r_alb_raw = texture(rock_albedo_tex, uv_rx).rgb * bw.x
		+ texture(rock_albedo_tex, uv_ry).rgb * bw.y
		+ texture(rock_albedo_tex, uv_rz).rgb * bw.z;
	vec3 r_nrm_v = normalize(
		(texture(rock_normal_tex, uv_rx).rgb * 2.0 - 1.0) * bw.x
		+ (texture(rock_normal_tex, uv_ry).rgb * 2.0 - 1.0) * bw.y
		+ (texture(rock_normal_tex, uv_rz).rgb * 2.0 - 1.0) * bw.z
	);
	vec3 r_arm = texture(rock_arm_tex, uv_rx).rgb * bw.x
		+ texture(rock_arm_tex, uv_ry).rgb * bw.y
		+ texture(rock_arm_tex, uv_rz).rgb * bw.z;

	float r_luma = dot(r_alb_raw, vec3(0.299, 0.587, 0.114));
	vec3 rock_col = mix(vec3(r_luma), r_alb_raw, 0.42) * rock_tint.rgb * mix(0.68, 1.32, r_arm.r);

	// Subsurface winter rock crack moisture darkening near road grade (Y ~ 4.4..6.0)
	float damp_grade = 1.0 - smoothstep(4.3, 6.2, wp.y);
	rock_col *= mix(1.0, 0.72, damp_grade);

	// Snow dusting along upward rock shelves & crevices
	vec2 uv_s = (rot37 * wp.xz) / snow_tile_m + warp * 0.45;
	vec3 s_alb = texture(snow_albedo_tex, uv_s).rgb * snow_tint.rgb;
	vec3 s_nrm_v = texture(snow_normal_tex, uv_s).rgb * 2.0 - 1.0;
	vec3 s_arm = texture(snow_arm_tex, uv_s).rgb;

	float ny = clamp(v_world_norm.y, 0.0, 1.0);
	float upper_slope_snow = smoothstep(0.56, 0.84, ny) * smoothstep(8.5, 14.5, wp.y);
	float snow_score = ny + (n_mac.b - 0.5) * 0.22 + (r_arm.r - 0.5) * 0.14 - (1.0 - snow_coverage) * 0.72 + upper_slope_snow * 0.38;
	float snow_mask = smoothstep(0.30, 0.72, snow_score) * step(0.01, snow_coverage);

	vec3 final_nrm_v = normalize(mix(r_nrm_v, s_nrm_v, snow_mask * 0.72));
	ALBEDO = mix(rock_col, s_alb, snow_mask);
	NORMAL_MAP = final_nrm_v * 0.5 + 0.5;
	NORMAL_MAP_DEPTH = mix(1.22, 0.75, snow_mask);
	ROUGHNESS = clamp(mix(mix(0.92, 0.68, damp_grade), s_arm.g * 0.92, snow_mask), 0.36, 0.98);
	AO = clamp(mix(r_arm.r, s_arm.r, snow_mask), 0.25, 1.0);
	METALLIC = 0.02 * (1.0 - snow_mask);
	SPECULAR = mix(0.32, 0.48, max(snow_mask, damp_grade * 0.6));
}
