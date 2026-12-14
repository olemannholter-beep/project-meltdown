shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

// Phase 1 Isolated Lookdev Taiga Bark Shader (Godot 4.7 Forward+)
// Uses Poly Haven 2K CC0 pine_bark (diff, nor_gl, arm) + matched COLOR_0 wind sway so 3D limbs
// stay 100% welded to cambered spruce bough cards, plus dark damp snow/needle root ground collar.

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2D arm_tex : hint_default_white, filter_linear_mipmap_anisotropic;

uniform float wind_speed : hint_range(0.0, 4.0) = 1.15;
uniform float trunk_sway_amp : hint_range(0.0, 0.60) = 0.14;
uniform float branch_flutter_amp : hint_range(0.0, 0.30) = 0.055;
uniform float normal_strength : hint_range(0.0, 2.0) = 1.25;
uniform vec3 collar_tint : source_color = vec3(0.09, 0.08, 0.07);
uniform vec3 snow_dust_color : source_color = vec3(0.68, 0.75, 0.84);

varying float v_local_y;
varying float v_vert_ao;
varying vec3 v_world_nrm;

void vertex() {
	vec3 world_origin = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float trunk_w = COLOR.r;
	float radial_w = COLOR.g;
	float branch_phase = COLOR.b * 6.2831853;
	v_vert_ao = clamp(COLOR.a, 0.25, 1.0);
	v_local_y = VERTEX.y;

	float t_macro = TIME * wind_speed + world_origin.x * 0.19 + world_origin.z * 0.23;
	float gust_x = (sin(t_macro) * 0.65 + sin(t_macro * 2.13 + 1.1) * 0.35) * trunk_sway_amp * trunk_w;
	float gust_z = (cos(t_macro * 0.83 + 0.7) * 0.65 + cos(t_macro * 1.77) * 0.35) * (trunk_sway_amp * 0.65) * trunk_w;

	float t_branch = TIME * (wind_speed * 2.15) + branch_phase + world_origin.x * 0.31;
	float flutter = sin(t_branch) * branch_flutter_amp * radial_w * (0.35 + 0.65 * trunk_w);
	float lift = cos(t_branch * 1.27) * (branch_flutter_amp * 0.42) * radial_w;

	vec3 world_disp = vec3(gust_x + flutter, lift, gust_z + flutter * 0.55);
	VERTEX += inverse(mat3(MODEL_MATRIX)) * world_disp;

	v_world_nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 base_col = texture(albedo_tex, UV).rgb * vec3(0.84, 0.80, 0.76);
	vec3 arm = texture(arm_tex, UV).rgb; // R=AO, G=Roughness, B=Metallic

	// Dark damp needle-duff / snow-melt root collar at base (0.0m -> 0.85m)
	float collar_mask = smoothstep(0.85, 0.05, v_local_y);
	vec3 col = mix(base_col, collar_tint, collar_mask * 0.62);

	// Light wind-packed snow dusting on upper root buttress shelves and top faces of limbs
	float up_snow = smoothstep(0.62, 0.94, v_world_nrm.y) * smoothstep(0.18, 0.65, arm.r);
	float snow_mask = up_snow * (0.42 * smoothstep(1.8, 0.2, v_local_y) + 0.22);
	col = mix(col, snow_dust_color, clamp(snow_mask, 0.0, 0.65));

	ALBEDO = col;
	NORMAL_MAP = texture(normal_tex, UV).rgb;
	NORMAL_MAP_DEPTH = normal_strength;
	AO = clamp(arm.r * v_vert_ao, 0.22, 1.0);
	AO_LIGHT_AFFECT = 0.55;
	ROUGHNESS = clamp(mix(arm.g, 0.78, snow_mask), 0.55, 0.96);
	METALLIC = 0.0;
}
