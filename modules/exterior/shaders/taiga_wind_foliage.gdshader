shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, diffuse_burley, specular_schlick_ggx;

// Sector 84 Production Taiga Foliage Shader (Godot 4.7 Forward+)
// Reads linear FLOAT_COLOR COLOR_0 from Blender 5.3 GLB:
//   COLOR.r = trunk sway (y/h)^1.4
//   COLOR.g = radial branch distance (0.0 welded at trunk -> 1.0 outer tip)
//   COLOR.b = per-branch random wind phase
//   COLOR.a = interior canopy AO (0.32 -> 1.0)
// Features:
//   - Rotation- & non-uniform-scale-safe world-space wind via inverse(mat3(MODEL_MATRIX))
//   - Distance-compensated alpha scissor preventing distant mip-erosion
//   - Interior canopy AO from COLOR.a * arm.r
//   - Headlight/lamp BACKLIGHT SSS from arm.b
//   - FRONT_FACING-safe upward-normal snow accumulation controlled by snow_amount

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D arm_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_disable;

uniform float alpha_scissor : hint_range(0.10, 0.85) = 0.42;
uniform float distance_alpha_compensation : hint_range(0.0, 0.30) = 0.16;
uniform vec2 wind_dir = vec2(-0.93, 0.37);
uniform float wind_gust_strength : hint_range(0.0, 2.5) = 1.0;
uniform float gust_travel_speed : hint_range(0.0, 4.0) = 0.52;
uniform float wind_speed : hint_range(0.0, 4.0) = 1.15;
uniform float trunk_sway_amp : hint_range(0.0, 1.50) = 0.58;
uniform float branch_flutter_amp : hint_range(0.0, 0.60) = 0.20;
uniform vec4 brush_contact_0 = vec4(0.0, 0.0, 0.0, 0.0);
uniform vec4 brush_contact_dir_0 = vec4(0.0, 2.8, 0.0, 5.2);
uniform vec4 brush_contact_1 = vec4(0.0, 0.0, 0.0, 0.0);
uniform vec4 brush_contact_dir_1 = vec4(0.0, 2.8, 0.0, 5.2);

#include "res://modules/exterior/shaders/taiga_wind_common.gdshaderinc"
uniform float normal_strength : hint_range(0.0, 2.0) = 1.05;
uniform float backlight_strength : hint_range(0.0, 1.5) = 0.56;
uniform vec3 backlight_tint : source_color = vec3(0.28, 0.44, 0.25);
uniform float snow_amount : hint_range(0.0, 1.0) = 0.65;
uniform vec3 snow_color : source_color = vec3(0.76, 0.82, 0.90);
uniform float frost_sparkle : hint_range(0.0, 1.0) = 0.06;
uniform float albedo_gain : hint_range(0.4, 1.5) = 1.0;

varying float v_canopy_ao;
varying float v_world_up;
varying vec3 v_world_pos;
varying vec3 v_unflipped_view_nrm;

void vertex() {
	vec3 world_origin = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	v_canopy_ao = clamp(COLOR.a, 0.25, 1.0);

	// Coherent Siberian world-space wind transformed into model space (1:1 identical to bark & impostor shaders!)
	mat3 inv_model = inverse(mat3(MODEL_MATRIX));
	vec3 world_disp = eval_taiga_wind_disp(
		world_origin, COLOR, TIME, wind_dir, wind_gust_strength,
		gust_travel_speed, wind_speed, trunk_sway_amp, branch_flutter_amp
	);
	world_disp += eval_taiga_brush_contact_disp(world_origin, VERTEX, COLOR, brush_contact_0, brush_contact_dir_0);
	world_disp += eval_taiga_brush_contact_disp(world_origin, VERTEX, COLOR, brush_contact_1, brush_contact_dir_1);
	VERTEX += inv_model * world_disp;

	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 world_nrm = normalize(transpose(inv_model) * NORMAL);
	v_world_up = clamp(world_nrm.y, -1.0, 1.0);
	v_unflipped_view_nrm = normalize((MODELVIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec4 tex_alb = texture(albedo_tex, UV);
	vec3 arm = texture(arm_tex, UV).rgb; // R=Cavity AO, G=Roughness, B=Backlight Thickness

	float backface_tint = 1.0;
	if (!FRONT_FACING) {
		// Preserve outward spherized crown normal on undersides/backfaces of 3D needle sprays
		NORMAL = normalize(mix(v_unflipped_view_nrm, NORMAL, 0.18));
		backface_tint = 0.84;
	}

	// Distance-compensated alpha scissor prevents distant conifer crowns from eroding via mip averaging
	float view_dist = length(VERTEX);
	float dist_comp = smoothstep(18.0, 185.0, view_dist) * distance_alpha_compensation;
	float effective_scissor = clamp(alpha_scissor - dist_comp, 0.16, 0.85);

	// Combine atlas cavity AO with baked 3D interior canopy AO (COLOR_0.a)
	float combined_ao = clamp(arm.r * mix(0.46, 1.0, v_canopy_ao), 0.18, 1.0);

	// FRONT_FACING-safe upward-normal snow accumulation with organic wind-drift breakup
	float drift_noise = 0.5 + 0.28 * sin(v_world_pos.x * 1.45 + v_world_pos.z * 1.15)
		+ 0.22 * cos(v_world_pos.y * 1.80 - v_world_pos.x * 0.95);
	float top_face_gate = FRONT_FACING ? 1.0 : 0.08;
	float up_catch = smoothstep(0.18, 0.78, v_world_up);
	float outer_exposure = smoothstep(0.36, 0.88, v_canopy_ao) * smoothstep(0.24, 0.78, arm.r);
	float raw_snow = up_catch * outer_exposure * top_face_gate * (0.55 + 0.60 * drift_noise);
	float snow_mask = clamp(smoothstep(1.0 - snow_amount * 1.15, 1.08 - snow_amount * 0.45, raw_snow) * snow_amount, 0.0, 0.92);

	// Subtle cool Siberian frost glint on exposed tips even at low snow
	float up_frost = smoothstep(0.45, 0.92, v_world_up) * smoothstep(0.50, 0.95, v_canopy_ao) * frost_sparkle * (0.35 + 0.65 * snow_amount);
	vec3 col = mix(tex_alb.rgb, max(tex_alb.rgb, vec3(0.56, 0.64, 0.73)), up_frost);
	col = col * mix(0.70, 1.02, v_canopy_ao) * backface_tint * albedo_gain;
	col = mix(col, snow_color * mix(0.84, 1.04, v_canopy_ao), snow_mask);

	ALBEDO = col;
	ALPHA = tex_alb.a;
	ALPHA_SCISSOR_THRESHOLD = effective_scissor;

	NORMAL_MAP = texture(normal_tex, UV).rgb;
	NORMAL_MAP_DEPTH = mix(normal_strength, normal_strength * 0.45, snow_mask);
	AO = mix(combined_ao, clamp(combined_ao + 0.22, 0.0, 1.0), snow_mask * 0.65);
	AO_LIGHT_AFFECT = 0.55;
	ROUGHNESS = clamp(mix(arm.g, 0.80, snow_mask), 0.62, 0.96);
	METALLIC = 0.0;
	SPECULAR = mix(0.20, 0.28, snow_mask);
	BACKLIGHT = backlight_tint * (arm.b * backlight_strength * (1.0 - snow_mask * 0.72));
}
