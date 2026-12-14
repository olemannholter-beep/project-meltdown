shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, diffuse_burley, specular_schlick_ggx, shadows_disabled;

// Phase 1 Isolated Lookdev Taiga LOD2 Crossed-Card Impostor Shader (Godot 4.7 Forward+)
// Uses pitch-invariant horizontal XZ grazing-angle culling so only the 1-2 cards facing the camera/light
// render (zero edge-on crossed fins) and shadows_disabled prevents intersecting-card vertical self-shadow seams
// while the mesh still casts a full alpha-scissored silhouette shadow onto the snow ground.

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D arm_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_disable;

uniform float alpha_scissor : hint_range(0.10, 0.85) = 0.40;
uniform float wind_speed : hint_range(0.0, 4.0) = 1.15;
uniform float trunk_sway_amp : hint_range(0.0, 0.60) = 0.14;
uniform float branch_flutter_amp : hint_range(0.0, 0.30) = 0.020;
uniform float normal_strength : hint_range(0.0, 2.0) = 1.05;
uniform float backlight_strength : hint_range(0.0, 1.5) = 0.30;
uniform vec3 backlight_tint : source_color = vec3(0.26, 0.40, 0.24);
uniform float albedo_gain : hint_range(0.4, 1.5) = 0.90;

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

	vec3 world_disp = vec3(gust_x + flutter, lift, gust_z + flutter * 0.55);
	VERTEX += inverse(mat3(MODEL_MATRIX)) * world_disp;

	v_plane_world_nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec4 tex_alb = texture(albedo_tex, UV);
	vec3 arm = texture(arm_tex, UV).rgb;

	// Pitch-invariant horizontal XZ card selection: closest of 4 crossed cards always has ndotv in [0.924, 1.0],
	// while 45-deg neighbor cards sit at 0.707 when facing straight-on -> cleanly culled!
	vec3 view_world = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz);
	vec2 vw_xz = normalize(view_world.xz + vec2(1e-5, 0.0));
	vec2 n_xz = normalize(v_plane_world_nrm.xz + vec2(1e-5, 0.0));
	float ndotv_xz = abs(dot(vw_xz, n_xz));
	float card_mask = smoothstep(0.75, 0.88, ndotv_xz);

	float combined_ao = clamp(arm.r * mix(0.55, 1.0, v_canopy_ao), 0.22, 1.0);

	ALBEDO = tex_alb.rgb * mix(0.76, 1.0, v_canopy_ao) * albedo_gain;
	ALPHA = tex_alb.a * card_mask;
	ALPHA_SCISSOR_THRESHOLD = alpha_scissor;

	NORMAL_MAP = texture(normal_tex, UV).rgb;
	NORMAL_MAP_DEPTH = normal_strength;
	AO = combined_ao;
	AO_LIGHT_AFFECT = 0.55;
	ROUGHNESS = clamp(arm.g, 0.68, 0.96);
	METALLIC = 0.0;
	SPECULAR = 0.18;
	BACKLIGHT = backlight_tint * (arm.b * backlight_strength);
}
