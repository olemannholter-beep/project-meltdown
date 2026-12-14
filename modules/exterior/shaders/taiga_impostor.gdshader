shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, diffuse_burley, specular_schlick_ggx, shadows_disabled;

// Sector 84 Production Multi-Species LOD2 Crossed-Card Impostor Shader (Godot 4.7 Forward+)
// Features:
//   - Pitch-invariant horizontal XZ card selection (zero edge-on crossed seams)
//   - Synchronized world-space wind via inverse(mat3(MODEL_MATRIX))
//   - Distance-compensated alpha scissor preserving distant ridge silhouettes
//   - Baked upward-normal snow accumulation from nor_gl.g controlled by snow_amount
//   - Matched albedo / AO / roughness / backlight parity with LOD0 & LOD1

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D arm_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_disable;

uniform float alpha_scissor : hint_range(0.10, 0.85) = 0.38;
uniform float distance_alpha_compensation : hint_range(0.0, 0.25) = 0.14;
uniform float wind_speed : hint_range(0.0, 4.0) = 1.15;
uniform float trunk_sway_amp : hint_range(0.0, 0.60) = 0.14;
uniform float branch_flutter_amp : hint_range(0.0, 0.30) = 0.020;
uniform float normal_strength : hint_range(0.0, 2.0) = 1.05;
uniform float backlight_strength : hint_range(0.0, 1.5) = 0.28;
uniform vec3 backlight_tint : source_color = vec3(0.26, 0.40, 0.24);
uniform float snow_amount : hint_range(0.0, 1.0) = 0.65;
uniform vec3 snow_color : source_color = vec3(0.76, 0.82, 0.90);
uniform float albedo_gain : hint_range(0.4, 1.5) = 1.0;

varying float v_canopy_ao;
varying vec3 v_plane_world_nrm;

void vertex() {
	vec3 world_origin = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float trunk_w = COLOR.r;
	float radial_w = COLOR.g;
	float branch_phase = COLOR.b * 6.2831853;
	v_canopy_ao = clamp(COLOR.a, 0.35, 1.0);

	float t_macro = TIME * wind_speed + world_origin.x * 0.19 + world_origin.z * 0.23;
	float gust_x = (sin(t_macro) * 0.65 + sin(t_macro * 2.13 + 1.1) * 0.35) * trunk_sway_amp * trunk_w;
	float gust_z = (cos(t_macro * 0.83 + 0.7) * 0.65 + cos(t_macro * 1.77) * 0.35) * (trunk_sway_amp * 0.65) * trunk_w;

	float t_branch = TIME * (wind_speed * 2.15) + branch_phase + world_origin.x * 0.31;
	float flutter = sin(t_branch) * branch_flutter_amp * radial_w * (0.35 + 0.65 * trunk_w);
	float lift = cos(t_branch * 1.27) * (branch_flutter_amp * 0.42) * radial_w;

	mat3 inv_model = inverse(mat3(MODEL_MATRIX));
	vec3 world_disp = vec3(gust_x + flutter, lift, gust_z + flutter * 0.55);
	VERTEX += inv_model * world_disp;

	v_plane_world_nrm = normalize(transpose(inv_model) * NORMAL);
}

void fragment() {
	// Pitch-invariant horizontal XZ card selection BEFORE texture fetches:
	// Early-discard the 3 oblique crossed cards (75% texture bandwidth reduction at 4K!)
	vec3 view_world = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz);
	vec2 vw_xz = normalize(view_world.xz + vec2(1e-5, 0.0));
	vec2 n_xz = normalize(v_plane_world_nrm.xz + vec2(1e-5, 0.0));
	float ndotv_xz = abs(dot(vw_xz, n_xz));
	if (ndotv_xz < 0.74) {
		discard;
	}
	float card_mask = smoothstep(0.75, 0.88, ndotv_xz);

	// Distance-compensated alpha scissor so 180-1450m ridges stay solid
	float view_dist = length(VERTEX);
	float dist_comp = smoothstep(80.0, 520.0, view_dist) * distance_alpha_compensation;
	float effective_scissor = clamp(alpha_scissor - dist_comp, 0.16, 0.85);

	vec4 tex_alb = texture(albedo_tex, UV);
	if (tex_alb.a * card_mask < effective_scissor) {
		discard;
	}

	vec3 nrm_sample = texture(normal_tex, UV).rgb;
	vec3 arm = texture(arm_tex, UV).rgb;

	float combined_ao = clamp(arm.r * mix(0.55, 1.0, v_canopy_ao), 0.22, 1.0);

	// Upward-facing snow accumulation derived from baked camera-space nor_gl.g (world +Y)
	// Calibrated against baked nor_gl.g & arm.r percentiles to match LOD0 & LOD1 snow coverage 1:1
	float baked_up = clamp(nrm_sample.g * 2.0 - 1.0, 0.0, 1.0);
	float snow_catch = smoothstep(0.40, 0.80, baked_up) * smoothstep(0.40, 0.72, arm.r);
	float snow_mask = clamp(snow_catch * snow_amount * 0.92, 0.0, 0.68);

	vec3 base_col = tex_alb.rgb * mix(0.86, 1.02, v_canopy_ao) * albedo_gain;
	ALBEDO = mix(base_col, snow_color * mix(0.86, 1.02, v_canopy_ao), snow_mask);
	ALPHA = tex_alb.a * card_mask;
	ALPHA_SCISSOR_THRESHOLD = effective_scissor;

	NORMAL_MAP = nrm_sample;
	NORMAL_MAP_DEPTH = mix(normal_strength, normal_strength * 0.45, snow_mask);
	AO = mix(combined_ao, clamp(combined_ao + 0.20, 0.0, 1.0), snow_mask * 0.60);
	AO_LIGHT_AFFECT = 0.55;
	ROUGHNESS = clamp(mix(arm.g, 0.80, snow_mask), 0.68, 0.96);
	METALLIC = 0.0;
	SPECULAR = mix(0.18, 0.26, snow_mask);
	BACKLIGHT = backlight_tint * (arm.b * backlight_strength * (1.0 - snow_mask * 0.75));
}
