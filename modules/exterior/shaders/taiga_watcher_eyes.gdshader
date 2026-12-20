shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, fog_disabled;

// Retro-reflective tapetum lucidum eye glint shader for Sector 84 Forest Watchers.
// Soft radial halo prevents 1px sub-pixel aliasing/strobing at 4K (25m-75m),
// fog_disabled lets real retro-reflective glints pierce night mist,
// and vertical scale blink_scale_y (1.0 -> 0.05) delivers crisp living eyelid blinks.

uniform vec3 core_color : source_color = vec3(1.0, 0.72, 0.19);
uniform vec3 halo_color : source_color = vec3(0.72, 0.42, 0.06);
uniform float intensity : hint_range(0.0, 4.0) = 0.0;
uniform float flare_boost : hint_range(0.0, 4.0) = 1.0;
uniform float blink_scale_y : hint_range(0.04, 1.0) = 1.0;
uniform float eye_scale : hint_range(0.5, 10.0) = 1.0;

void vertex() {
	vec3 eye_world = MODEL_MATRIX[3].xyz;
	vec3 cam_world = INV_VIEW_MATRIX[3].xyz;
	float dist = length(eye_world - cam_world);
	// Distance-adaptive floor so deep-forest eyes (40-85m) remain bold and unmistakable at 4K
	float dist_boost = clamp(max(1.0, dist * 0.062), 1.0, 5.2) * eye_scale;

	vec3 v = VERTEX;
	v.x *= dist_boost;
	v.y *= dist_boost * max(blink_scale_y, 0.05);
	VERTEX = v;
}

void fragment() {
	if (intensity <= 0.005) {
		discard;
	}
	// Slight horizontal almond oval aspect
	vec2 p = (UV - vec2(0.5)) * vec2(1.55, 2.05);
	float r = length(p);
	float core = smoothstep(0.58, 0.20, r);
	float halo = exp(-r * r * 2.5) * 0.80;
	float alpha = clamp((halo + core * 0.96) * clamp(intensity, 0.0, 1.0), 0.0, 1.0);
	if (alpha < 0.01) {
		discard;
	}
	// Crisp HDR spark on the pupil core so ACES tone mapping reads as gleaming eyes deep in the woods
	vec3 col = mix(halo_color * 1.25, core_color * 2.90, core);
	ALBEDO = col * (intensity * flare_boost);
	ALPHA = alpha;
}
