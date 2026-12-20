shader_type spatial;
render_mode blend_add, depth_draw_never, cull_disabled, unshaded;

// Architectural Clerestory Volumetric Godray Shaft Shader (Godot 4.7 Forward+ Reverse-Z)
// Applied to smooth elliptical tapered beam frustums anchored flush inside East/West
// clerestory windows.
//   - cull_disabled + 0.5 per-wall weighting: seamless immersion when walking INTO or
//     looking UP inside a sunbeam (zero pop-in/out at frustum boundary!)
//   - True linear blend_add output (ALBEDO = col, ALPHA = strength) without squaring strength
//   - Early discard before depth_tex/noise for 4K 60 FPS performance

uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;

uniform vec4 ray_color : source_color = vec4(0.435, 0.620, 0.769, 1.0); // #6f9ec4 overcast twilight blue
uniform vec4 ray_core_color : source_color = vec4(0.66, 0.80, 0.90, 1.0);
uniform float ray_intensity : hint_range(0.0, 0.60) = 0.024;
uniform float edge_falloff : hint_range(0.8, 4.0) = 2.55;
uniform float entry_fade_end : hint_range(0.05, 0.45) = 0.22;
uniform float length_falloff : hint_range(0.6, 3.0) = 1.45;
uniform float depth_fade_distance : hint_range(0.2, 5.0) = 2.0;
uniform float near_fade_start : hint_range(0.4, 4.0) = 1.2;
uniform float near_fade_end : hint_range(1.2, 8.0) = 4.2;
uniform float mullion_count : hint_range(1.0, 10.0) = 5.0;
uniform float mullion_contrast : hint_range(0.0, 0.90) = 0.62;
uniform float haze_drift_speed : hint_range(0.0, 0.25) = 0.032;
uniform float shaft_seed : hint_range(0.0, 100.0) = 1.0;

varying vec3 v_world_pos;

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	// UV.y = 0.0 at clerestory window pane, UV.y = 1.0 at far dissipated tip
	float along = clamp(UV.y, 0.0, 1.0);

	// Smooth Fresnel edge softness with wide grazing silhouette clamp so edges NEVER show hard lines!
	float ndotv = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float grazing = smoothstep(0.06, 0.36, ndotv);
	float edge_soft = pow(clamp(ndotv, 0.0, 1.0), edge_falloff) * grazing;

	// Gradual emergence from clerestory glass mullions (no hard cyan blob at window exit!) + smooth tail fade
	float entry_fade = smoothstep(0.0, entry_fade_end, along);
	float tail_fade = pow(clamp(1.0 - along, 0.0, 1.0), length_falloff);
	// Normalize envelope peak slightly so widening entry_fade_end doesn't crush mid-shaft brightness
	float env_norm = 1.0 / max(pow(clamp(1.0 - entry_fade_end * 0.72, 0.15, 1.0), length_falloff), 0.25);
	float long_env = clamp(entry_fade * tail_fade * env_norm, 0.0, 1.0);

	// Smooth camera near fade + fast early-out before depth_tex on grazing/tail/near edges (4K 60 FPS!)
	float near_fade = smoothstep(near_fade_start, near_fade_end, -VERTEX.z);
	if (edge_soft * long_env * ray_intensity * near_fade <= 0.0040) {
		discard;
	}

	// Crepuscular window-mullion striations (UV.x wraps 0..1 around the elliptical beam)
	float band_primary = 0.5 + 0.5 * cos(UV.x * 6.2831853 * mullion_count + shaft_seed * 1.7);
	float band_sub = 0.5 + 0.5 * cos(UV.x * 6.2831853 * (mullion_count * 2.0) - shaft_seed * 0.9);
	float crep_raw = smoothstep(0.16, 0.86, band_primary * 0.78 + band_sub * 0.22);
	float crepuscular = mix(1.0 - mullion_contrast, 1.0, crep_raw);
	// Gently diffuse mullion crispness further down the shaft
	crepuscular = mix(crepuscular, 1.0, along * 0.38);

	// Ultra-lean drifting atmospheric haze curtain in world-space coordinates (analytic dual-wave, zero hash ALU!)
	float t_drift = TIME * haze_drift_speed * 3.2;
	float haze_a = 0.5 + 0.5 * sin(v_world_pos.z * 0.34 + v_world_pos.x * 0.22 + t_drift + shaft_seed);
	float haze_b = 0.5 + 0.5 * cos(v_world_pos.y * 0.46 - v_world_pos.z * 0.26 - t_drift * 0.72 + shaft_seed * 1.9);
	float haze_mod = mix(0.78, 1.16, haze_a * 0.58 + haze_b * 0.42);

	// True Forward+ Reverse-Z scene depth fade
	float scene_depth_raw = texture(depth_tex, SCREEN_UV).r;
	vec4 scene_ndc = vec4(SCREEN_UV * 2.0 - 1.0, scene_depth_raw, 1.0);
	vec4 scene_view = INV_PROJECTION_MATRIX * scene_ndc;
	scene_view.xyz /= max(abs(scene_view.w), 0.0001);
	float depth_diff = VERTEX.z - scene_view.z;
	float soft_depth = smoothstep(0.0, depth_fade_distance, depth_diff);

	// 0.5x per-wall weighting under cull_disabled -> front+back sums to 1.0x outside, 0.5x seamless inside!
	float strength = 0.5 * ray_intensity * edge_soft * long_env * crepuscular * haze_mod * soft_depth * near_fade;
	if (strength <= 0.001) {
		discard;
	}

	// Peak gentle core highlight in upper-mid shaft rather than slamming bright cyan at the window pane
	float core_env = smoothstep(0.0, entry_fade_end * 1.15, along) * (1.0 - along);
	vec3 col = mix(ray_color.rgb, ray_core_color.rgb, core_env * 0.34 * edge_soft);
	// Linear blend_add: GPU computes DEST + ALBEDO * ALPHA (never square strength!)
	ALBEDO = col;
	ALPHA = clamp(strength, 0.0, 0.38);
}
