shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

// Sector 84 Production Taiga Bark, Deadwood & Granite Shader (Godot 4.7 Forward+)
// Uses 100% Poly Haven 2K CC0 PBR textures (pine_bark, japanese_sycamore, tiger_rock)
// Features:
//   - Synchronized COLOR.r / COLOR.g world-space wind sway (exact 1:1 weld with taiga_wind_foliage.gdshader)
//   - Height-blended snow-damp base collar
//   - Optional upper_bark_tint for Scots pine flaky cinnamon upper crown
//   - Dead-snag bleaching toward weathered pale silver-grey wood
//   - Upward-normal snow accumulation controlled by snow_amount (roots, limbs, logs, stumps, granite ledges)

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2D arm_tex : hint_default_white, filter_linear_mipmap_anisotropic;

uniform vec2 uv_scale = vec2(1.0, 1.0);
uniform vec3 albedo_tint : source_color = vec3(0.86, 0.82, 0.78);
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
uniform float normal_strength : hint_range(0.0, 2.0) = 1.25;

#include "res://modules/exterior/shaders/taiga_wind_common.gdshaderinc"

// Damp snow-melt / duff base collar & drifted trunk-to-snow grounding collar
uniform float collar_height : hint_range(0.0, 3.0) = 0.90;
uniform float collar_strength : hint_range(0.0, 1.0) = 0.62;
uniform vec3 collar_tint : source_color = vec3(0.08, 0.075, 0.068);
uniform float base_snow_collar_height : hint_range(0.0, 1.5) = 0.72;
uniform float base_snow_collar_strength : hint_range(0.0, 1.0) = 0.96;
uniform float base_ao_strength : hint_range(0.0, 1.0) = 0.55;

// Optional upper-trunk reddish/cinnamon bark (Scots pine)
uniform float upper_bark_start_y : hint_range(0.0, 20.0) = 5.0;
uniform float upper_bark_end_y : hint_range(0.5, 22.0) = 9.5;
uniform float upper_bark_strength : hint_range(0.0, 1.0) = 0.0;
uniform vec3 upper_bark_tint : source_color = vec3(0.46, 0.23, 0.12);

// Dead-snag weathering / bleaching
uniform float deadwood_bleach : hint_range(0.0, 1.0) = 0.0;
uniform vec3 deadwood_color : source_color = vec3(0.38, 0.39, 0.41);

// Snow accumulation
uniform float snow_amount : hint_range(0.0, 1.0) = 0.65;
uniform float snow_slope_min : hint_range(0.1, 0.95) = 0.56;
uniform float snow_slope_max : hint_range(0.2, 1.0) = 0.88;
uniform float snow_low_boost : hint_range(0.0, 1.0) = 0.35;
uniform vec3 snow_dust_color : source_color = vec3(0.75, 0.81, 0.89);

varying float v_local_y;
varying float v_vert_ao;
varying vec3 v_world_nrm;
varying vec3 v_world_pos;

void vertex() {
	vec3 world_origin = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	v_vert_ao = clamp(COLOR.a, 0.22, 1.0);
	v_local_y = VERTEX.y;

	mat3 inv_model = inverse(mat3(MODEL_MATRIX));
	vec3 world_disp = eval_taiga_wind_disp(
		world_origin, COLOR, TIME, wind_dir, wind_gust_strength,
		gust_travel_speed, wind_speed, trunk_sway_amp, branch_flutter_amp
	);
	world_disp += eval_taiga_brush_contact_disp(world_origin, VERTEX, COLOR, brush_contact_0, brush_contact_dir_0);
	world_disp += eval_taiga_brush_contact_disp(world_origin, VERTEX, COLOR, brush_contact_1, brush_contact_dir_1);
	VERTEX += inv_model * world_disp;

	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_nrm = normalize(transpose(inv_model) * NORMAL);
}

void fragment() {
	vec2 tiled_uv = UV * uv_scale;
	vec3 raw_tex = texture(albedo_tex, tiled_uv).rgb;
	vec3 arm = texture(arm_tex, tiled_uv).rgb; // R=AO, G=Roughness, B=Metallic

	vec3 col = raw_tex * albedo_tint;

	// Optional Scots pine warm reddish/cinnamon flaky upper crown bark
	if (upper_bark_strength > 0.001) {
		float upper_w = smoothstep(upper_bark_start_y, upper_bark_end_y, v_local_y) * upper_bark_strength;
		vec3 upper_col = mix(raw_tex * vec3(1.22, 0.78, 0.52), upper_bark_tint * (0.65 + 0.70 * arm.r), 0.55);
		col = mix(col, upper_col, upper_w);
	}

	// Optional dead-snag bleaching (silvered weathered timber)
	if (deadwood_bleach > 0.001) {
		float luma = dot(col, vec3(0.299, 0.587, 0.114));
		vec3 bleached = mix(vec3(luma), deadwood_color * (0.62 + 0.76 * arm.r), 0.68);
		col = mix(col, bleached, deadwood_bleach);
	}

	// Dark damp snow-melt / needle-duff collar near ground (kept crisp above drifted snow rim!)
	float collar_mask = smoothstep(collar_height, 0.22, v_local_y) * collar_strength;
	col = mix(col, collar_tint, collar_mask);

	// Crisp drifted trunk-to-snow collar compensating for -0.18m ground sink (wind sway ~ 0.0 at base)
	float collar_noise = 0.55 + 0.25 * sin(v_world_pos.x * 3.1 + v_world_pos.z * 2.7)
		+ 0.20 * cos(v_world_pos.x * 5.3 - v_world_pos.z * 4.1 + arm.r * 2.2);
	float windward = clamp(dot(normalize(v_world_nrm.xz + vec2(1e-4, 0.0)), -normalize(wind_dir + vec2(1e-4, 0.0))), -1.0, 1.0);
	float drift_h = base_snow_collar_height * clamp(0.88 + 0.24 * windward + (collar_noise - 0.55) * 0.55, 0.68, 1.28);
	float base_snow_mask = (1.0 - smoothstep(drift_h * 0.16, max(drift_h, 0.12), v_local_y)) * base_snow_collar_strength * clamp(snow_amount * 1.48, 0.0, 1.0);
	base_snow_mask = clamp(base_snow_mask * (0.76 + 0.24 * collar_noise), 0.0, 0.96);

	// Damp bark-moisture & contact AO strictly ABOVE the drifted snow rim so collar_tint never muddies white snow
	float rim_moisture = smoothstep(drift_h * 0.72, drift_h * 1.08, v_local_y) * (1.0 - smoothstep(drift_h * 1.08, max(collar_height, drift_h + 0.35), v_local_y));
	float base_ao_mask = clamp(rim_moisture * 0.85, 0.0, 1.0);
	col = mix(col, collar_tint * 0.78, rim_moisture * collar_strength * 0.56);

	// Upward-normal snow accumulation on root buttresses, limb tops, fallen logs, stumps & granite ledges
	float drift_var = 0.62 + 0.38 * sin(v_world_pos.x * 1.7 + v_world_pos.z * 1.3) * cos(v_world_pos.y * 1.5);
	float up_snow = smoothstep(snow_slope_min, snow_slope_max, v_world_nrm.y) * smoothstep(0.16, 0.62, arm.r);
	float low_env = snow_low_boost * smoothstep(2.0, 0.15, v_local_y) + 0.65;
	float up_snow_mask = clamp(up_snow * low_env * drift_var * snow_amount * 1.45, 0.0, 0.90);
	float snow_mask = max(up_snow_mask, base_snow_mask);
	vec3 target_snow = mix(snow_dust_color, snow_dust_color * 0.94, base_snow_mask);
	col = mix(col, target_snow, snow_mask);

	ALBEDO = col;
	NORMAL_MAP = texture(normal_tex, tiled_uv).rgb;
	NORMAL_MAP_DEPTH = mix(normal_strength, normal_strength * 0.28, snow_mask);
	float ao_base = clamp(mix(arm.r * v_vert_ao, 0.88, up_snow_mask * 0.45), 0.20, 1.0);
	ao_base = clamp(ao_base * (1.0 - base_ao_mask * base_ao_strength), 0.16, 1.0);
	AO = clamp(mix(ao_base, 0.88, base_snow_mask * 0.72), 0.16, 1.0);
	AO_LIGHT_AFFECT = 0.58;
	ROUGHNESS = clamp(mix(arm.g, 0.78, snow_mask), 0.55, 0.96);
	METALLIC = 0.0;
	SPECULAR = mix(0.22, 0.34, snow_mask);
}
