shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform sampler2D fabric_albedo_tex : source_color;
uniform sampler2D fabric_normal_tex : hint_normal;
uniform sampler2D fabric_arm_tex;
uniform sampler2D emblem_tex : source_color;
uniform bool use_emblem = true;
uniform bool is_windsock = false;
uniform vec4 fabric_tint : source_color = vec4(0.62, 0.08, 0.07, 1.0);
uniform float wind_seed = 0.0;
uniform float wind_strength = 1.0;
uniform float wind_speed = 1.0;
uniform float flag_length_m = 3.40;
uniform float flag_height_m = 1.85;

vec3 eval_flag_disp(vec2 uv, float t) {
	float u = clamp(uv.x, 0.0, 1.0);
	float v = clamp(uv.y, 0.0, 1.0);
	float pin = pow(u, 1.35);
	float tip_pin = pow(u, 2.45);
	float gust = 0.62 + 0.38 * sin(t * 0.72 + wind_seed) * cos(t * 0.31 + wind_seed * 1.9);

	float dz = (
		0.22 * pin * gust * sin(u * 7.2 - t * 4.2 + v * 1.6 + wind_seed) +
		0.09 * pin * cos(u * 12.6 - t * 6.4 - v * 2.8 + wind_seed * 1.4) +
		0.07 * tip_pin * gust * sin(t * 9.5 + v * 6.0 + wind_seed)
	) * wind_strength;

	// Lull gravity sag & cross-stream lift near trailing tip
	float dy = (
		-0.28 * pin * (1.0 - 0.55 * gust) +
		0.11 * pin * gust * sin(u * 5.0 - t * 3.4 + wind_seed * 0.7) +
		0.04 * tip_pin * cos(t * 7.8 + u * 8.0)
	) * wind_strength;

	// Subtle foreshortening along hoist->fly X when waves deepen
	float dx = -clamp(0.14 * dz * dz, 0.0, 0.16 * pin);
	return vec3(dx, dy, dz);
}

vec3 eval_windsock_disp(vec2 uv, vec3 base_vert, float t) {
	float u = clamp(uv.x, 0.0, 1.0);
	float pin = pow(u, 1.15);
	float tip = pow(u, 2.10);
	float gust = 0.60 + 0.40 * sin(t * 0.85 + wind_seed) * cos(t * 0.37 + wind_seed);

	// Radial gust inflation on open sleeve
	vec2 radial_dir = length(base_vert.yz) > 1e-4 ? normalize(base_vert.yz) : vec2(0.0, 1.0);
	float inflate = (0.045 * sin(t * 5.2 - u * 4.5 + wind_seed) + 0.03 * gust) * sin(u * 3.14159) * wind_strength;

	// Sleeve droop in calm + active wind lift & traveling transverse snake waves
	float dy = (-0.52 * pin * (1.0 - 0.65 * gust) + 0.14 * pin * gust * sin(u * 6.2 - t * 4.8 + wind_seed)) * wind_strength;
	float dz = (0.20 * pin * gust * sin(u * 5.4 - t * 3.9 + wind_seed * 1.5) + 0.06 * tip * cos(t * 8.8 - u * 9.0)) * wind_strength;
	float dx = 0.0;

	return vec3(dx, dy, dz) + vec3(0.0, radial_dir.y * inflate, radial_dir.x * inflate);
}

void vertex() {
	float t = TIME * wind_speed;
	if (is_windsock) {
		vec3 base_v = VERTEX;
		vec3 disp = eval_windsock_disp(UV, base_v, t);
		float eps = 0.02;
		float u_p = min(UV.x + eps, 1.0);
		float du = max(u_p - UV.x, 1e-4);
		vec3 d_u = eval_windsock_disp(vec2(u_p, UV.y), base_v, t) - disp;
		vec3 tan_x = normalize(vec3(du * flag_length_m, d_u.y, d_u.z));
		vec3 rad = length(base_v.yz) > 1e-4 ? normalize(vec3(0.0, base_v.y, base_v.z)) : vec3(0.0, 1.0, 0.0);
		vec3 circ = normalize(cross(tan_x, rad));
		VERTEX = base_v + disp;
		NORMAL = normalize(cross(circ, tan_x));
	} else {
		vec3 disp_c = eval_flag_disp(UV, t);
		float eps = 0.02;
		float u_p = min(UV.x + eps, 1.0);
		float v_p = min(UV.y + eps, 1.0);
		float du = max(u_p - UV.x, 1e-4);
		float dv = max(v_p - UV.y, 1e-4);

		vec3 d_u = eval_flag_disp(vec2(u_p, UV.y), t) - disp_c;
		vec3 d_v = eval_flag_disp(vec2(UV.x, v_p), t) - disp_c;
		vec3 dp_u = vec3(du * flag_length_m, 0.0, 0.0) + d_u;
		vec3 dp_v = vec3(0.0, -dv * flag_height_m, 0.0) + d_v;

		VERTEX += disp_c;
		NORMAL = normalize(cross(dp_v, dp_u));
	}
}

void fragment() {
	vec2 f_uv = is_windsock ? UV * vec2(4.5, 2.2) : UV * vec2(4.2, 2.4);
	vec3 tex_alb = texture(fabric_albedo_tex, f_uv).rgb;
	vec3 tex_nor = texture(fabric_normal_tex, f_uv).rgb;
	vec3 tex_arm = texture(fabric_arm_tex, f_uv).rgb;

	vec3 final_col = tex_alb * fabric_tint.rgb * 1.55;
	float rough = clamp(tex_arm.g * 0.92, 0.56, 0.95);
	float metal = 0.02;

	if (is_windsock) {
		// 5 alternating Soviet International Orange / Aged Cream radiation windsock bands
		float band = floor(clamp(UV.x, 0.0, 0.999) * 5.0);
		bool is_orange = mod(band, 2.0) < 0.5;
		vec3 band_tint = is_orange ? vec3(0.86, 0.25, 0.09) : vec3(0.88, 0.84, 0.72);
		final_col = tex_alb * band_tint * 1.35;
		float ndv = abs(dot(NORMAL, VIEW));
		final_col += vec3(0.18, 0.06, 0.03) * pow(1.0 - ndv, 2.8) * 0.20;
	} else if (use_emblem) {
		// Mirrored U on back face so Hammer & Sickle + Star read properly from both sides
		vec2 emb_uv = vec2(FRONT_FACING ? UV.x : (1.0 - UV.x), UV.y);
		vec4 emb = texture(emblem_tex, emb_uv);
		float emb_mask = emb.a * (FRONT_FACING ? 1.0 : 0.78);
		final_col = mix(final_col, emb.rgb, emb_mask);
		rough = mix(rough, 0.36, emb_mask);
		metal = mix(0.02, 0.68, emb_mask);
		float ndv = abs(dot(NORMAL, VIEW));
		final_col += vec3(0.45, 0.06, 0.05) * pow(1.0 - ndv, 3.0) * 0.16 * (1.0 - emb_mask);
	}

	ALBEDO = final_col;
	NORMAL_MAP = tex_nor;
	NORMAL_MAP_DEPTH = 0.85;
	AO = tex_arm.r;
	METALLIC = metal;
	ROUGHNESS = rough;
}
