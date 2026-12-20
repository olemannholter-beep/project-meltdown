shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform sampler2D tarp_albedo_tex : source_color;
uniform sampler2D tarp_normal_tex : hint_normal;
uniform sampler2D tarp_arm_tex;
uniform vec4 tarp_tint : source_color = vec4(0.32, 0.36, 0.26, 1.0);
uniform float tarp_seed = 0.0;
uniform float wind_strength = 1.0;
uniform float wind_speed = 1.0;
uniform bool mode_curtain = false;
uniform float curtain_sign_z = 1.0;
uniform float mesh_width_m = 2.50;
uniform float mesh_height_m = 1.90;

vec3 eval_draped_tarp_disp(vec2 uv, float pin_wt, vec3 base_normal, float t) {
	float gust = 0.58 + 0.42 * sin(t * 0.75 + tarp_seed) * cos(t * 0.33 + tarp_seed * 1.4);
	// pin_wt packed in COLOR.r: 0.0 at strapped tie-downs, 1.0 along billowing span & loose skirt edges
	float ripple = 0.032 * sin(uv.x * 11.0 - t * 3.8 + uv.y * 5.0 + tarp_seed)
		+ 0.018 * cos(uv.y * 14.0 - t * 5.6 + tarp_seed * 2.1);
	// Strict >= -0.004 normal offset so billowing canvas lifts cleanly over crates without clipping inside!
	float lift = (0.022 * gust + max(ripple, -0.004)) * pin_wt * wind_strength;
	float skirt_flap = (0.048 * gust * sin(t * 6.2 + uv.x * 9.0 + tarp_seed)) * pow(pin_wt, 1.6) * wind_strength;
	vec3 dir = length(base_normal) > 1e-4 ? normalize(base_normal) : vec3(0.0, 1.0, 0.0);
	return dir * max(lift + skirt_flap * 0.45, -0.004 * pin_wt) + vec3(skirt_flap * 0.35, 0.0, skirt_flap * 0.25);
}

vec3 eval_curtain_disp(vec2 uv, float t) {
	// ZIL-131 Rear Canvas Curtain: UV.y=0 top hoop pinned, outer edge (u_outer=0) pinned at bow stanchion
	float u_free = clamp(uv.x, 0.0, 1.0);
	float v = clamp(uv.y, 0.0, 1.0);
	float pin = pow(v, 1.25) * (0.28 + 0.72 * pow(u_free, 0.90));
	float gust = 0.62 + 0.38 * sin(t * 0.95 + tarp_seed) * cos(t * 0.41 + tarp_seed * 1.7);

	// Blow backward (-X out of truck rear) and billow sideways slightly
	float dx = -(0.08 * pin * gust + 0.09 * pin * sin(v * 6.0 - t * 4.4 + u_free * 3.0 + tarp_seed) + 0.045 * pow(v, 2.2) * sin(t * 7.8 + tarp_seed)) * wind_strength;
	dx = min(dx, 0.02 * pin);
	float dz = (0.055 * pin * sin(t * 3.2 + v * 4.2 + tarp_seed) * curtain_sign_z) * wind_strength;
	float dy = clamp(0.14 * dx * dx, 0.0, 0.08);
	return vec3(dx, dy, dz);
}

void vertex() {
	float t = TIME * wind_speed;
	if (mode_curtain) {
		vec3 disp = eval_curtain_disp(UV, t);
		float eps = 0.02;
		float u_p = min(UV.x + eps, 1.0);
		float v_p = min(UV.y + eps, 1.0);
		float du = max(u_p - UV.x, 1e-4);
		float dv = max(v_p - UV.y, 1e-4);
		vec3 d_u = eval_curtain_disp(vec2(u_p, UV.y), t) - disp;
		vec3 d_v = eval_curtain_disp(vec2(UV.x, v_p), t) - disp;
		vec3 dp_u = vec3(0.0, 0.0, du * mesh_width_m * curtain_sign_z) + d_u;
		vec3 dp_v = vec3(0.0, -dv * mesh_height_m, 0.0) + d_v;
		VERTEX += disp;
		NORMAL = normalize(cross(dp_v, dp_u));
	} else {
		float pin_wt = COLOR.r;
		vec3 n0 = NORMAL;
		vec3 disp = eval_draped_tarp_disp(UV, pin_wt, n0, t);
		VERTEX += disp;
		// Subtle analytical normal ripple tilt for dynamic sodium glare across canvas folds
		float slope = 0.28 * pin_wt * cos(UV.x * 11.0 - t * 3.8 + UV.y * 5.0 + tarp_seed);
		NORMAL = normalize(n0 + vec3(slope, 0.0, -slope * 0.65));
	}
}

void fragment() {
	vec2 t_uv = UV * (mode_curtain ? vec2(2.4, 3.2) : vec2(3.6, 3.6));
	vec3 tex_alb = texture(tarp_albedo_tex, t_uv).rgb;
	vec3 tex_nor = texture(tarp_normal_tex, t_uv).rgb;
	vec3 tex_arm = texture(tarp_arm_tex, t_uv).rgb;

	// Weathering grime gradient toward bottom skirts / hem
	float hem_grime = mix(1.04, 0.72, smoothstep(0.55, 1.0, UV.y));
	ALBEDO = tex_alb * tarp_tint.rgb * 1.48 * hem_grime;
	NORMAL_MAP = tex_nor;
	NORMAL_MAP_DEPTH = 0.90;
	AO = tex_arm.r;
	METALLIC = 0.02;
	ROUGHNESS = clamp(tex_arm.g * 0.94, 0.68, 0.96);
}
