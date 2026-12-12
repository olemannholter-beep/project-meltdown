shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D arm_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D noise_tex : hint_default_white, filter_linear_mipmap, repeat_enable;

uniform float tile_size_m : hint_range(1.0, 16.0) = 4.2;
uniform vec4 concrete_tint : source_color = vec4(0.32, 0.34, 0.33, 1.0);
uniform vec4 snow_tint : source_color = vec4(0.66, 0.73, 0.81, 1.0);
uniform float snow_ledge_amount : hint_range(0.0, 1.0) = 0.62;
uniform float soot_streak_amount : hint_range(0.0, 1.0) = 0.58;
uniform float normal_strength : hint_range(0.1, 1.5) = 0.68;

varying vec3 v_world_pos;
varying vec3 v_world_nrm;

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 an = abs(v_world_nrm);
	vec2 tri_uv;
	if (an.y >= an.x && an.y >= an.z) {
		tri_uv = v_world_pos.xz / tile_size_m;
	} else if (an.x >= an.z) {
		tri_uv = v_world_pos.zy / tile_size_m;
	} else {
		tri_uv = v_world_pos.xy / tile_size_m;
	}

	vec3 raw_alb = texture(albedo_tex, tri_uv).rgb;
	vec3 arm = texture(arm_tex, tri_uv).rgb;
	vec3 nrm = texture(normal_tex, tri_uv).rgb;
	float luma = dot(raw_alb, vec3(0.299, 0.587, 0.114));

	// Vertical rain/soot drip streaks & base moisture band near Y=4.40m grade
	float streak_n = texture(noise_tex, vec2(v_world_pos.x * 0.18 + v_world_pos.z * 0.18, v_world_pos.y * 0.04)).r;
	float macro_n = texture(noise_tex, tri_uv * 0.25).g;
	float grade_damp = 1.0 - smoothstep(4.40, 5.85, v_world_pos.y);

	vec3 base_col = vec3(clamp(luma * 2.1, 0.60, 1.38)) * concrete_tint.rgb * mix(0.75, 1.15, arm.r);
	base_col *= mix(1.0, 0.62, smoothstep(0.45, 0.78, streak_n) * soot_streak_amount * (1.0 - an.y * 0.7));
	base_col *= mix(1.0, 0.66, grade_damp * 0.75);
	base_col *= mix(0.86, 1.10, macro_n);

	// Snow & frost settling on upward-facing concrete ledges
	float snow_ledge = smoothstep(0.62, 0.88, v_world_nrm.y) * snow_ledge_amount * smoothstep(0.28, 0.65, macro_n + 0.18);
	vec3 final_albedo = mix(base_col, snow_tint.rgb, snow_ledge);

	vec2 n_xy = nrm.xy * 2.0 - 1.0;
	float nz = sqrt(max(1.0 - dot(n_xy, n_xy), 0.001));
	vec3 final_n = normalize(vec3(n_xy * normal_strength, nz)) * 0.5 + 0.5;

	ALBEDO = final_albedo;
	NORMAL_MAP = mix(final_n, vec3(0.5, 0.5, 1.0), snow_ledge * 0.5);
	NORMAL_MAP_DEPTH = normal_strength;
	ROUGHNESS = mix(clamp(mix(0.72, 0.94, arm.g) - grade_damp * 0.20, 0.48, 0.94), 0.80, snow_ledge);
	METALLIC = 0.0;
	SPECULAR = mix(0.38, 0.25, snow_ledge);
	AO = arm.r;
}
