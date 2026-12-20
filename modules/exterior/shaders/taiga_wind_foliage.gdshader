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
uniform float backlight_strength : hint_range(0.0, 1.8) = 0.76;
uniform vec3 backlight_tint : source_color = vec3(0.28, 0.44, 0.25);
uniform vec3 backlight_moon_tint : source_color = vec3(0.32, 0.50, 0.72);
uniform vec3 backlight_warm_tint : source_color = vec3(0.58, 0.45, 0.28);
uniform vec3 foliage_tint : source_color = vec3(1.0, 1.0, 1.0);
uniform float snow_amount : hint_range(0.0, 1.0) = 0.65;
uniform vec3 snow_color : source_color = vec3(0.76, 0.82, 0.90);
uniform float frost_sparkle : hint_range(0.0, 1.0) = 0.14;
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

	// FRONT_FACING-safe upward-normal snow accumulation (normal.y > 0.35 catches snow cleanly)
	float drift_noise = 0.5 + 0.28 * sin(v_world_pos.x * 1.45 + v_world_pos.z * 1.15)
		+ 0.22 * cos(v_world_pos.y * 1.80 - v_world_pos.x * 0.95);
	float top_face_gate = FRONT_FACING ? 1.0 : 0.10;
	float up_catch = smoothstep(0.30, 0.78, v_world_up);
	float outer_exposure = smoothstep(0.32, 0.86, v_canopy_ao) * smoothstep(0.22, 0.76, arm.r);
	float raw_snow = up_catch * outer_exposure * top_face_gate * (0.58 + 0.60 * drift_noise);
	float snow_mask = clamp(smoothstep(1.0 - snow_amount * 1.18, 1.06 - snow_amount * 0.45, raw_snow) * snow_amount, 0.0, 0.92);

	// Distance-faded cool Siberian frost rim & glint on exposed needle/twig tips under moonlight & Lada headlights
	float frost_dist_fade = 1.0 - smoothstep(22.0, 95.0, view_dist);
	float rim_grazing = pow(1.0 - abs(dot(NORMAL, VIEW)), 2.2);
	float up_frost = smoothstep(0.36, 0.90, v_world_up) * smoothstep(0.45, 0.95, v_canopy_ao) * frost_sparkle * (0.40 + 0.60 * snow_amount);
	float tip_glint = rim_grazing * smoothstep(0.48, 0.94, v_canopy_ao) * frost_sparkle * frost_dist_fade * 0.85;
	vec3 base_tinted = tex_alb.rgb * foliage_tint;
	vec3 col = mix(base_tinted, max(base_tinted, vec3(0.58, 0.66, 0.76)), clamp(up_frost + tip_glint * 0.35, 0.0, 0.75));
	col = col * mix(0.72, 1.04, v_canopy_ao) * backface_tint * albedo_gain;
	col = mix(col, snow_color * mix(0.86, 1.05, v_canopy_ao), snow_mask);

	ALBEDO = col;
	ALPHA = tex_alb.a;
	ALPHA_SCISSOR_THRESHOLD = effective_scissor;

	NORMAL_MAP = texture(normal_tex, UV).rgb;
	NORMAL_MAP_DEPTH = mix(normal_strength, normal_strength * 0.45, snow_mask);
	AO = mix(combined_ao, clamp(combined_ao + 0.22, 0.0, 1.0), snow_mask * 0.65);
	AO_LIGHT_AFFECT = 0.52;
	ROUGHNESS = clamp(mix(mix(arm.g, 0.34, tip_glint), 0.76, snow_mask), 0.32, 0.96);
	METALLIC = 0.0;
	SPECULAR = mix(mix(0.24, 0.62, tip_glint), 0.36, snow_mask);
	// Cool forest-green + moonlit slate-blue subsurface BACKLIGHT transmission (zero orange hue!)
	vec3 bl_col = mix(backlight_tint, backlight_moon_tint, 0.54 + 0.26 * rim_grazing);
	float tip_exposure = smoothstep(0.30, 0.92, v_canopy_ao);
	BACKLIGHT = bl_col * (max(arm.b, 0.18) * backlight_strength * mix(0.65, 1.22, tip_exposure) * (1.0 - snow_mask * 0.42));
}
