shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, diffuse_burley, specular_schlick_ggx;

// Phase 1 Isolated Lookdev Taiga Foliage & Impostor Shader (Godot 4.7 Forward+)
// Reads linear FLOAT_COLOR COLOR_0 from Blender 5.3 GLB:
//   COLOR.r = trunk sway (y/h)^1.4
//   COLOR.g = radial branch distance (0.0 welded at trunk -> 1.0 outer tip)
//   COLOR.b = per-branch random wind phase
//   COLOR.a = interior canopy AO (0.32 -> 1.0)

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D arm_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_disable;

uniform float alpha_scissor : hint_range(0.10, 0.85) = 0.42;
uniform float wind_speed : hint_range(0.0, 4.0) = 1.15;
uniform float trunk_sway_amp : hint_range(0.0, 0.60) = 0.14;
uniform float branch_flutter_amp : hint_range(0.0, 0.30) = 0.055;
uniform float normal_strength : hint_range(0.0, 2.0) = 1.05;
uniform float backlight_strength : hint_range(0.0, 1.5) = 0.48;
uniform vec3 backlight_tint : source_color = vec3(0.28, 0.44, 0.25);
uniform float frost_sparkle : hint_range(0.0, 1.0) = 0.06;
uniform float impostor_grazing_fade : hint_range(0.0, 1.0) = 0.0;
uniform float albedo_gain : hint_range(0.4, 1.5) = 1.0;

varying float v_canopy_ao;
varying float v_world_up;
varying vec3 v_unflipped_view_nrm;

void vertex() {
	vec3 world_origin = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float trunk_w = COLOR.r;
	float radial_w = COLOR.g;
	float branch_phase = COLOR.b * 6.2831853;
	v_canopy_ao = clamp(COLOR.a, 0.25, 1.0);

	// World-space coherent Siberian wind sway transformed into model space (identical in bark shader!)
	// Ensures rotated trees sway in the same wind direction and woody limbs stay 100% welded to bough cards.
	float t_macro = TIME * wind_speed + world_origin.x * 0.19 + world_origin.z * 0.23;
	float gust_x = (sin(t_macro) * 0.65 + sin(t_macro * 2.13 + 1.1) * 0.35) * trunk_sway_amp * trunk_w;
	float gust_z = (cos(t_macro * 0.83 + 0.7) * 0.65 + cos(t_macro * 1.77) * 0.35) * (trunk_sway_amp * 0.65) * trunk_w;

	float t_branch = TIME * (wind_speed * 2.15) + branch_phase + world_origin.x * 0.31;
	float flutter = sin(t_branch) * branch_flutter_amp * radial_w * (0.35 + 0.65 * trunk_w);
	float lift = cos(t_branch * 1.27) * (branch_flutter_amp * 0.42) * radial_w;

	vec3 world_disp = vec3(gust_x + flutter, lift, gust_z + flutter * 0.55);
	VERTEX += inverse(mat3(MODEL_MATRIX)) * world_disp;

	vec3 world_nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	v_world_up = clamp(world_nrm.y, 0.0, 1.0);
	v_unflipped_view_nrm = normalize((MODELVIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec4 tex_alb = texture(albedo_tex, UV);
	vec3 arm = texture(arm_tex, UV).rgb; // R=Cavity AO, G=Roughness, B=Backlight Thickness

	float alpha_out = tex_alb.a;
	float backface_tint = 1.0;

	if (impostor_grazing_fade > 0.5) {
		// Smoothly cull near-edge-on crossed impostor cards so the 90-deg plane never slices a vertical dark seam
		float ndotv = abs(dot(normalize(VIEW), normalize(v_unflipped_view_nrm)));
		float grazing_mask = smoothstep(0.20, 0.50, ndotv);
		alpha_out *= grazing_mask;
	} else if (!FRONT_FACING) {
		// Preserve outward crown spherized normal on undersides/backfaces of 3D needle sprays
		// (prevents Godot's automatic cull_disabled flip from pointing crown normals into the ground)
		NORMAL = normalize(mix(v_unflipped_view_nrm, NORMAL, 0.18));
		backface_tint = 0.84;
	}

	// Combine atlas cavity AO with baked 3D interior canopy AO (COLOR_0.a)
	float combined_ao = clamp(arm.r * mix(0.45, 1.0, v_canopy_ao), 0.18, 1.0);

	// Subtle cool Siberian frost highlight on upward-facing outer needles
	float up_frost = smoothstep(0.48, 0.92, v_world_up) * smoothstep(0.50, 0.95, v_canopy_ao) * frost_sparkle;
	vec3 col = mix(tex_alb.rgb, max(tex_alb.rgb, vec3(0.56, 0.64, 0.73)), up_frost);

	ALBEDO = col * mix(0.70, 1.02, v_canopy_ao) * backface_tint * albedo_gain;
	ALPHA = alpha_out;
	ALPHA_SCISSOR_THRESHOLD = alpha_scissor;

	NORMAL_MAP = texture(normal_tex, UV).rgb;
	NORMAL_MAP_DEPTH = normal_strength;
	AO = combined_ao;
	AO_LIGHT_AFFECT = 0.55;
	ROUGHNESS = clamp(arm.g, 0.64, 0.96);
	METALLIC = 0.0;
	SPECULAR = 0.20;
	BACKLIGHT = backlight_tint * (arm.b * backlight_strength);
}
