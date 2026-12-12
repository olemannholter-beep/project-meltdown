shader_type spatial;
render_mode blend_add, depth_draw_never, cull_disabled, unshaded;

// Sector 84 Exterior Volumetric Light Beam Cone Shader (Godot 4.7 Forward+ Reverse-Z)
// Applied to open-ended tapered CylinderMesh cones for Watchtower sweeping searchlights,
// Sodium floodlight mast pools, and ZIL-131 halogen headlights.
//   - Smooth Fresnel edge fade prevents hard silhouette edges at any angle
//   - Early discard before scene depth texture read to protect 4K 60 FPS budget

uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;

uniform vec4 beam_color : source_color = vec4(0.78, 0.89, 1.00, 1.0);
uniform vec4 beam_core_color : source_color = vec4(0.92, 0.96, 1.00, 1.0);
uniform float beam_intensity : hint_range(0.0, 0.60) = 0.105;
uniform float edge_falloff : hint_range(0.8, 4.0) = 2.15;
uniform float entry_fade_end : hint_range(0.02, 0.45) = 0.08;
uniform float length_falloff : hint_range(0.5, 3.0) = 1.35;
uniform float depth_fade_distance : hint_range(0.2, 6.0) = 2.4;
uniform float near_fade_start : hint_range(0.4, 5.0) = 1.0;
uniform float near_fade_end : hint_range(1.2, 10.0) = 3.8;
uniform float haze_drift_speed : hint_range(0.0, 0.40) = 0.06;
uniform float beam_seed : hint_range(0.0, 100.0) = 1.0;

varying vec3 v_world_pos;

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	// CylinderMesh UV.y runs 0.0 at narrow apex lens -> 1.0 at wide far mouth
	float along = clamp(UV.y, 0.0, 1.0);

	// Smooth Fresnel edge softness with grazing silhouette clamp
	float ndotv = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float grazing = smoothstep(0.08, 0.40, ndotv);
	float edge_soft = pow(clamp(ndotv, 0.0, 1.0), edge_falloff) * grazing;

	// Gradual emergence near lamp lens & smooth distance dissipation
	float entry_fade = smoothstep(0.0, entry_fade_end, along);
	float tail_fade = pow(clamp(1.0 - along, 0.0, 1.0), length_falloff);
	float env_norm = 1.0 / max(pow(clamp(1.0 - entry_fade_end * 0.72, 0.15, 1.0), length_falloff), 0.25);
	float long_env = clamp(entry_fade * tail_fade * env_norm, 0.0, 1.0);

	// Camera near fade + early-out before depth_tex lookup
	float near_fade = smoothstep(near_fade_start, near_fade_end, -VERTEX.z);
	if (edge_soft * long_env * beam_intensity * near_fade <= 0.0028) {
		discard;
	}

	// Drifting winter mist & snowfall streaks passing through beam cone
	float t_drift = TIME * haze_drift_speed * 4.0;
	float mist_a = 0.5 + 0.5 * sin(v_world_pos.x * 0.24 + v_world_pos.z * 0.19 + t_drift + beam_seed);
	float mist_b = 0.5 + 0.5 * cos(v_world_pos.y * 0.36 - v_world_pos.x * 0.16 + t_drift * 1.15 + beam_seed * 1.7);
	float mist_mod = mix(0.76, 1.22, mist_a * 0.55 + mist_b * 0.45);

	// Forward+ Reverse-Z scene depth fade against walls, roofs, and ground
	float scene_depth_raw = texture(depth_tex, SCREEN_UV).r;
	vec4 scene_ndc = vec4(SCREEN_UV * 2.0 - 1.0, scene_depth_raw, 1.0);
	vec4 scene_view = INV_PROJECTION_MATRIX * scene_ndc;
	scene_view.xyz /= max(abs(scene_view.w), 0.0001);
	float depth_diff = VERTEX.z - scene_view.z;
	float soft_depth = smoothstep(0.0, depth_fade_distance, depth_diff);

	float strength = 0.5 * beam_intensity * edge_soft * long_env * mist_mod * soft_depth * near_fade;
	if (strength <= 0.001) {
		discard;
	}

	float core_env = smoothstep(0.0, entry_fade_end * 1.3, along) * (1.0 - along);
	vec3 col = mix(beam_color.rgb, beam_core_color.rgb, core_env * 0.36 * edge_soft);
	ALBEDO = col;
	ALPHA = clamp(strength, 0.0, 0.36);
}
