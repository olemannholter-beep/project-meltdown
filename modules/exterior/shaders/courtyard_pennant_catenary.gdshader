shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform sampler2D cloth_albedo_tex : source_color;
uniform sampler2D cloth_normal_tex : hint_normal;
uniform sampler2D cloth_arm_tex;
uniform float wind_seed = 0.0;
uniform float wind_strength = 1.0;
uniform float wind_speed = 1.0;

void vertex() {
	float t = TIME * wind_speed;
	// UV.x runs 0..1 along span (0 and 1 strictly pinned at masts/anchors!)
	float span_pin = sin(clamp(UV.x, 0.0, 1.0) * 3.14159);
	float gust = 0.58 + 0.42 * sin(t * 0.68 + wind_seed) * cos(t * 0.31 + wind_seed * 1.4);

	// Pendulum cable catenary sway lateral + vertical bounce
	float sway = (0.24 * span_pin * gust * sin(t * 1.45 + wind_seed) + 0.07 * span_pin * sin(UV.x * 9.4 - t * 3.4 + wind_seed)) * wind_strength;
	float vert_bob = -0.05 * abs(sway) * span_pin;

	// Extra flutter on hanging caution pennants (marked via COLOR.r > 0.5)
	float is_pennant = step(0.5, COLOR.r);
	float pen_tip = clamp(COLOR.g, 0.0, 1.0);
	float pen_flutter = is_pennant * pow(pen_tip, 1.4) * (
		0.14 * gust * sin(t * 5.8 + UV.x * 22.0 + wind_seed) +
		0.05 * cos(t * 9.4 - UV.x * 16.0)
	) * wind_strength;

	// Use local radial sway perpendicular to cable axis (cable runs along local X; pennant drops along -Y)
	VERTEX.z += sway + pen_flutter;
	VERTEX.y += vert_bob + abs(pen_flutter) * 0.25;
}

void fragment() {
	vec2 p_uv = UV * vec2(8.0, 2.0);
	vec3 tex_alb = texture(cloth_albedo_tex, p_uv).rgb;
	vec3 tex_nor = texture(cloth_normal_tex, p_uv).rgb;
	vec3 tex_arm = texture(cloth_arm_tex, p_uv).rgb;

	// COLOR.r = 0 -> dark steel/jacketed cable; COLOR.r = 1 -> alternating crimson / hazard yellow pennant (COLOR.b selects tint)
	float is_pennant = step(0.5, COLOR.r);
	vec3 cable_col = tex_alb * vec3(0.14, 0.16, 0.17);
	vec3 pen_red = tex_alb * vec3(0.82, 0.14, 0.12) * 1.45;
	vec3 pen_amber = tex_alb * vec3(0.95, 0.62, 0.10) * 1.35;
	vec3 pen_col = mix(pen_red, pen_amber, step(0.5, COLOR.b));

	ALBEDO = mix(cable_col, pen_col, is_pennant);
	NORMAL_MAP = tex_nor;
	NORMAL_MAP_DEPTH = 0.75;
	AO = tex_arm.r;
	METALLIC = mix(0.45, 0.04, is_pennant);
	ROUGHNESS = mix(0.52, clamp(tex_arm.g * 0.90, 0.55, 0.94), is_pennant);
}
