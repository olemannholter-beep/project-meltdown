shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform sampler2D velvet_albedo_tex : source_color;
uniform sampler2D velvet_normal_tex : hint_normal;
uniform sampler2D velvet_arm_tex;
uniform sampler2D emblem_tex : source_color;
uniform vec4 velvet_tint : source_color = vec4(0.56, 0.08, 0.07, 1.0);
uniform float banner_seed = 0.0;
uniform float wind_strength = 1.0;
uniform float wind_speed = 1.0;
uniform float banner_width_m = 1.34;
uniform float banner_height_m = 5.20;

vec3 eval_banner_disp(vec2 uv, float t) {
	float v = clamp(uv.y, 0.0, 1.0);
	float u = clamp(uv.x, 0.0, 1.0);
	float pin = pow(v, 1.45);
	float hem_pin = pow(v, 2.70);

	float gust = 0.58 + 0.42 * sin(t * 0.62 + banner_seed) * cos(t * 0.29 + banner_seed * 1.7);

	// Outward (+Z) Siberian wind billow + traveling downward waves, clamped >= -0.09 to stay clear of spandrels
	float belly = 0.18 * pin * gust;
	float primary_wave = 0.11 * pin * gust * sin(v * 5.2 - t * 2.45 + u * 2.4 + banner_seed);
	float secondary_ripple = 0.045 * pin * sin(v * 10.5 - t * 4.10 - u * 4.5 + banner_seed * 2.3);
	float hem_flutter = 0.055 * hem_pin * gust * sin(t * 6.8 + u * 7.0 + banner_seed);
	float dz = (belly + primary_wave + secondary_ripple + hem_flutter) * wind_strength;
	dz = max(dz, -0.09 * pin);

	// Subtle horizontal crosswind sway & flutter
	float dx = (0.14 * pin * gust * sin(t * 0.85 + v * 1.9 + banner_seed) + 0.04 * pow(v, 2.2) * cos(t * 3.8 + banner_seed)) * wind_strength;

	// Vertical foreshortening lift when cloth bows outward
	float dy = clamp(0.18 * (dz * dz + dx * dx * 0.5), 0.0, 0.22);

	return vec3(dx, dy, dz);
}

vec3 eval_local_pos(vec2 uv, vec3 base_vert, float t) {
	return base_vert + eval_banner_disp(uv, t);
}

void vertex() {
	float t = TIME * wind_speed;
	vec3 disp_c = eval_banner_disp(UV, t);

	// Analytical finite-difference normal aligned with deformed swallowtail strip
	float eps = 0.02;
	float u_p = min(UV.x + eps, 1.0);
	float v_p = min(UV.y + eps, 1.0);
	float du = max(u_p - UV.x, 1e-4);
	float dv = max(v_p - UV.y, 1e-4);

	vec3 d_u = eval_banner_disp(vec2(u_p, UV.y), t) - disp_c;
	vec3 d_v = eval_banner_disp(vec2(UV.x, v_p), t) - disp_c;
	vec3 dp_u = vec3(du * banner_width_m, 0.0, 0.0) + d_u;
	vec3 dp_v = vec3(0.0, -dv * banner_height_m, 0.0) + d_v;

	VERTEX += disp_c;
	NORMAL = normalize(cross(dp_v, dp_u));
}

void fragment() {
	vec2 v_uv = UV * vec2(2.2, 7.2);
	vec3 vel_tex = texture(velvet_albedo_tex, v_uv).rgb;
	vec3 vel_nor = texture(velvet_normal_tex, v_uv).rgb;
	vec3 vel_arm = texture(velvet_arm_tex, v_uv).rgb;
	vec4 emb = texture(emblem_tex, UV);

	vec3 velvet_col = vel_tex * velvet_tint.rgb * 1.65;
	float velvet_rough = clamp(vel_arm.g * 0.92, 0.55, 0.96);

	// Gold embroidery only shows strongly on front face; muted weave hint on back face
	float emb_mask = FRONT_FACING ? emb.a : emb.a * 0.22;
	vec3 final_col = mix(velvet_col, emb.rgb, emb_mask);

	// Subtle crimson velvet sheen at grazing view angles
	float ndv = abs(dot(NORMAL, VIEW));
	float fres = pow(1.0 - ndv, 3.0) * 0.14;
	final_col += vec3(0.45, 0.06, 0.05) * fres * (1.0 - emb_mask);

	ALBEDO = final_col;
	NORMAL_MAP = vel_nor;
	NORMAL_MAP_DEPTH = 0.85;
	AO = vel_arm.r;
	METALLIC = mix(0.02, 0.72, emb_mask);
	ROUGHNESS = mix(velvet_rough, 0.34, emb_mask);
}
