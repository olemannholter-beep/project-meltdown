shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

// Forward+ 4K-lean shader for RBMK-1000 Schema E ("Elena" / Пятак) channel shield caps.
// Supports both MultiMesh INSTANCE_CUSTOM and single-instance hero sockets via uniform overrides.
// Single texture pair fetch per pixel using smooth 2K Poly Haven rusty_metal_sheet nor_gl + arm maps.

uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D arm_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform float normal_scale : hint_range(0.0, 1.5) = 0.42;
uniform float uv_scale : hint_range(0.2, 6.0) = 1.45;
uniform float redline_chatter : hint_range(0.0, 1.0) = 0.0;
uniform float thermal_patina : hint_range(0.0, 1.0) = 0.45;
uniform bool use_instance_custom = true;
uniform float single_category_code : hint_range(0.0, 1.0) = 0.2;
uniform float single_wear_seed : hint_range(0.0, 1.0) = 0.42;
uniform float single_chatter_phase : hint_range(0.0, 1.0) = 0.25;
uniform float single_chatter_weight : hint_range(0.0, 1.0) = 0.5;

varying vec4 v_custom;
varying vec3 v_local_pos;
varying vec3 v_local_nrm;

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.53);
	return fract(p.x * p.y);
}

float value_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

void vertex() {
	vec4 cust = use_instance_custom ? INSTANCE_CUSTOM : vec4(single_category_code, single_wear_seed, single_chatter_phase, single_chatter_weight);
	v_custom = cust;
	v_local_pos = VERTEX;
	v_local_nrm = NORMAL;
	if (redline_chatter > 0.001 && cust.a > 0.001) {
		VERTEX.y += abs(sin(cust.b * 6.283185 + TIME * 42.0)) * 0.0030 * redline_chatter * cust.a;
	}
}

void fragment() {
	float cat = v_custom.r;
	float wear_seed = v_custom.g;

	// Decode category linear RGB (converted from Sector 84 sRGB hex) + painted enamel flag
	vec3 cat_color;
	float is_painted = 0.0;
	if (cat < 0.10) {
		// Reflector Outer 3 Rings (Отражатель) -> #25292b
		cat_color = vec3(0.01850, 0.02217, 0.02416);
		is_painted = 0.0;
	} else if (cat < 0.30) {
		// Active Core Fuel Channel (ТК) -> #6e7578
		cat_color = vec3(0.15593, 0.17789, 0.18782);
		is_painted = 0.0;
	} else if (cat < 0.50) {
		// AZ-5 Scram Control Rod (АЗ) -> #a82822
		cat_color = vec3(0.39157, 0.02122, 0.01600);
		is_painted = 1.0;
	} else if (cat < 0.70) {
		// Manual Control Rod (РР/УСП) -> #c98a1e
		cat_color = vec3(0.58408, 0.25415, 0.01298);
		is_painted = 1.0;
	} else if (cat < 0.90) {
		// Automatic Control Rod (АР/ЛАР) -> #2d5e78
		cat_color = vec3(0.02624, 0.11193, 0.18782);
		is_painted = 1.0;
	} else {
		// Neutron Flux Sensor (ДКЭ) -> #b8b5a8
		cat_color = vec3(0.47932, 0.46208, 0.39157);
		is_painted = 1.0;
	}

	// Subtle per-tile heat/wear tint variation
	float tone_var = mix(0.86, 1.12, wear_seed);
	vec3 heat_tint = mix(vec3(0.95, 0.97, 1.02), vec3(1.06, 0.99, 0.92), fract(wear_seed * 3.7));
	cat_color *= tone_var * mix(vec3(1.0), heat_tint, 1.0 - is_painted);

	// Per-tile 90-degree rotated & offset UV so neighboring caps never repeat identical grain
	vec2 base_uv = UV * uv_scale;
	float rot_step = floor(fract(wear_seed * 4.0) * 4.0);
	vec2 uv_offset = vec2(fract(wear_seed * 7.13), fract(wear_seed * 13.37));
	vec2 rot_uv = base_uv;
	if (rot_step > 2.5) {
		rot_uv = vec2(base_uv.y, -base_uv.x);
	} else if (rot_step > 1.5) {
		rot_uv = -base_uv;
	} else if (rot_step > 0.5) {
		rot_uv = vec2(-base_uv.y, base_uv.x);
	}
	vec2 tile_uv = rot_uv + uv_offset;

	// Single texture pair fetch per fragment (4K 60 FPS Forward+ budget)
	vec3 nrm_sample = texture(normal_tex, tile_uv).xyz;
	vec3 arm = texture(arm_tex, tile_uv).rgb;

	// Inverse-rotate tangent-space normal XY to match the 90-degree UV step
	vec2 n_xy = nrm_sample.xy * 2.0 - 1.0;
	if (rot_step > 2.5) {
		n_xy = vec2(-n_xy.y, n_xy.x);
	} else if (rot_step > 1.5) {
		n_xy = -n_xy;
	} else if (rot_step > 0.5) {
		n_xy = vec2(n_xy.y, -n_xy.x);
	}
	nrm_sample.xy = n_xy * 0.5 + 0.5;
	NORMAL_MAP = nrm_sample;
	NORMAL_MAP_DEPTH = normal_scale;

	// Bare-steel edge & socket-rim scuff wear + subtle radial core thermal patina
	float edge_dist = max(abs(v_local_pos.x), abs(v_local_pos.z));
	float radial_dist = length(v_local_pos.xz);
	float outer_chamfer = smoothstep(0.109, 0.122, edge_dist);
	float keyhole_rim = smoothstep(0.050, 0.030, radial_dist);
	float top_mask = smoothstep(-0.001, 0.004, v_local_pos.y);

	vec3 cap_world_pos = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float core_r = length(cap_world_pos.xz - vec2(0.0, -72.5));
	float heat_core = (1.0 - smoothstep(1.2, 5.8, core_r)) * thermal_patina * (1.0 - is_painted * 0.55);

	float scratch_noise = value_noise(v_local_pos.xz * 52.0 + vec2(wear_seed * 19.3, wear_seed * 37.7));
	float wear_mod = clamp(0.48 + 0.65 * scratch_noise + (0.55 - arm.g) * 0.72, 0.0, 1.0);
	float scuff_mask = clamp((outer_chamfer + keyhole_rim * 0.94) * top_mask * wear_mod, 0.0, 1.0);

	// 4mm seam thermal grease & deep keyhole walls
	float seam_mask = smoothstep(0.004, -0.008, v_local_pos.y);

	vec3 base_albedo = cat_color * mix(0.84, 1.06, arm.r);
	base_albedo = mix(base_albedo, base_albedo * vec3(1.10, 0.96, 0.82), heat_core * 0.55);
	vec3 bare_steel = vec3(0.28, 0.30, 0.32);
	vec3 grease_color = vec3(0.010, 0.012, 0.013);

	vec3 final_albedo = mix(base_albedo, bare_steel, scuff_mask);
	final_albedo = mix(final_albedo, grease_color, seam_mask);

	// Machined steel top roughness clamped in 0.32..0.52; painted enamel 0.40..0.54; scuffed steel 0.32..0.38
	float arm_norm_r = clamp((arm.g - 0.25) / 0.55, 0.0, 1.0);
	float steel_rough = clamp(mix(0.32, 0.52, arm_norm_r), 0.32, 0.52);
	float paint_rough = clamp(mix(0.40, 0.54, arm_norm_r), 0.40, 0.54);
	float base_rough = mix(steel_rough, paint_rough, is_painted);
	float scuff_rough = clamp(mix(0.32, 0.38, arm_norm_r), 0.32, 0.38);
	float final_rough = mix(base_rough, scuff_rough, scuff_mask);
	final_rough = mix(final_rough, 0.24, seam_mask);

	float unpainted_metal = (cat < 0.10) ? 0.65 : 0.78;
	float base_metal = mix(unpainted_metal, 0.10, is_painted);
	float final_metal = mix(base_metal, 0.88, scuff_mask);
	final_metal = mix(final_metal, 0.14, seam_mask);

	ALBEDO = final_albedo;
	ROUGHNESS = final_rough;
	METALLIC = final_metal;
	SPECULAR = 0.45;
	AO = clamp(mix(arm.r, 0.24, seam_mask * 0.78), 0.22, 1.0);
}
