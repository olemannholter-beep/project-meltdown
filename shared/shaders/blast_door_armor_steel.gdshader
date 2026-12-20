shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

// Sector 84 Hero Blast Door & Structural Doorframe Armor Steel Shader (Ultra-lean 5-tap 4K >= 60 FPS!).
// Uses dominant-axis object-space projection so swinging blast doors never swim across textures
// AND cuts fragment texture bandwidth by 55% (11 -> 5 taps) with razor-crisp rolled steel micro-grain.

uniform vec4 paint_color : source_color = vec4(0.155, 0.215, 0.178, 1.0);     // Muted Soviet armor olive-slate
uniform vec4 primer_color : source_color = vec4(0.320, 0.118, 0.082, 1.0);    // Dark red-oxide zinc primer
uniform vec4 rust_color : source_color = vec4(0.240, 0.105, 0.056, 1.0);      // Restrained dark ferric oxide (#542818 dark)
uniform vec4 bare_steel_color : source_color = vec4(0.460, 0.495, 0.525, 1.0);// Burnished rolled steel
uniform vec4 grease_color : source_color = vec4(0.028, 0.032, 0.031, 1.0);    // Hinge/latch oil & grime

uniform float uv_scale : hint_range(0.1, 6.0) = 1.25;
uniform float fine_scale_mult : hint_range(1.5, 5.0) = 2.85;
uniform float normal_strength : hint_range(0.0, 2.5) = 1.35;
uniform float base_roughness : hint_range(0.15, 0.95) = 0.52;
uniform float base_metallic : hint_range(0.0, 1.0) = 0.36;
uniform float paint_wear : hint_range(0.0, 1.0) = 0.52;
uniform float rust_amount : hint_range(0.0, 1.0) = 0.34;
uniform float scratch_amount : hint_range(0.0, 1.0) = 0.64;
uniform float grime_strength : hint_range(0.0, 1.0) = 0.68;
uniform float use_world_space : hint_range(0.0, 1.0) = 0.0; // 0 = object-space (doors!), 1 = world-space (static frames)

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D arm_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

varying vec3 v_sample_pos;
varying vec3 v_sample_nrm;
varying vec3 v_world_pos;
varying vec3 v_world_nrm;

vec2 hash22(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.xx + p3.yz) * p3.zy) * 2.0 - 1.0;
}

float grad_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	float a = dot(hash22(i), f);
	float b = dot(hash22(i + vec2(1.0, 0.0)), f - vec2(1.0, 0.0));
	float c = dot(hash22(i + vec2(0.0, 1.0)), f - vec2(0.0, 1.0));
	float d = dot(hash22(i + vec2(1.0, 1.0)), f - vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y) * 0.5 + 0.5;
}

float fbm2(vec2 p) {
	mat2 rot = mat2(vec2(0.80, 0.60), vec2(-0.60, 0.80));
	return grad_noise(p) * 0.64 + grad_noise(rot * p * 2.08 + vec2(11.3, 5.7)) * 0.36;
}

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec3 model_scale = vec3(
		length(MODEL_MATRIX[0].xyz),
		length(MODEL_MATRIX[1].xyz),
		length(MODEL_MATRIX[2].xyz)
	);
	vec3 local_metric = VERTEX * model_scale;
	vec3 local_nrm = normalize(NORMAL);
	v_sample_pos = mix(local_metric, v_world_pos, use_world_space);
	v_sample_nrm = normalize(mix(local_nrm, v_world_nrm, use_world_space));
}

void fragment() {
	vec3 sn = normalize(v_sample_nrm);
	vec3 asn = abs(sn);
	vec3 wn = normalize(v_world_nrm);

	// Ultra-lean dominant-axis planar projection (5 total texture taps instead of 11 -> huge 4K FPS win!)
	bool is_x = (asn.x >= asn.y && asn.x >= asn.z);
	bool is_y = (!is_x && asn.y >= asn.z);
	vec2 dom_p = is_x ? v_sample_pos.zy : (is_y ? v_sample_pos.xz : v_sample_pos.xy);
	vec2 base_uv = dom_p * uv_scale;
	vec2 d_uv = base_uv * fine_scale_mult + vec2(0.37, 0.63);

	vec3 diff_base = texture(albedo_tex, base_uv).rgb;
	vec3 diff_fine = texture(albedo_tex, d_uv).rgb;
	vec3 diff = mix(diff_base, diff_fine, 0.36);
	vec3 arm = texture(arm_tex, base_uv).rgb;

	vec3 t_base = texture(normal_tex, base_uv).xyz * 2.0 - 1.0;
	vec3 t_fine = (texture(normal_tex, d_uv).xyz * 2.0 - 1.0) * 0.38;
	vec3 tn = t_base + t_fine;
	tn.xy *= normal_strength * 0.78;

	vec3 bumped_s = is_x
		? normalize(vec3(sn.x, tn.y + sn.y, tn.x + sn.z))
		: (is_y ? normalize(vec3(tn.x + sn.x, sn.y, tn.y + sn.z))
		        : normalize(vec3(tn.x + sn.x, tn.y + sn.y, sn.z)));
	vec3 bumped_w = mix(normalize((MODEL_MATRIX * vec4(bumped_s, 0.0)).xyz), bumped_s, use_world_space);
	NORMAL = normalize((VIEW_MATRIX * vec4(bumped_w, 0.0)).xyz);

	// Perceptual grayscale grain extraction (immune to orange/terracotta source color bias!)
	vec3 diff_p = sqrt(max(diff, vec3(0.0)));
	vec3 fine_p = sqrt(max(diff_fine, vec3(0.0)));
	float luma_p = dot(diff_p, vec3(0.299, 0.587, 0.114));
	float fine_luma_p = dot(fine_p, vec3(0.299, 0.587, 0.114));

	float macro_n = fbm2(dom_p * 0.95 + vec2(2.1, -3.7));
	float micro_n = grad_noise(dom_p * 6.4 + vec2(-4.2, 1.9));
	float brush_n = grad_noise(vec2(dom_p.x * 2.8, dom_p.y * 16.0) + vec2(macro_n * 0.35, 0.0));
	float cam_dist = length(CAMERA_POSITION_WORLD - v_world_pos);
	float edge_dist_fade = 1.0 - smoothstep(4.5, 16.0, cam_dist);
	float curv = length(dFdx(wn)) + length(dFdy(wn));
	float edge_proxy = smoothstep(0.040, 0.160, curv) * edge_dist_fade;

	// Crisp rolled-plate steel base
	float grain_mod = clamp(luma_p / 0.42, 0.72, 1.26) * mix(0.90, 1.10, fine_luma_p * 1.32) * mix(0.95, 1.05, brush_n);
	vec3 col = paint_color.rgb * grain_mod * mix(0.86, 1.08, macro_n) * mix(0.80, 1.06, arm.r);
	float rough = clamp(base_roughness + (arm.g - 0.50) * 0.36 + (1.0 - brush_n) * 0.05, 0.24, 0.90);
	float metal = clamp(base_metallic + arm.b * 0.24, 0.05, 0.94);

	// Physically anchored corrosion & thin primer rims (eliminates wall-to-wall rust rash on flat panels!)
	float sample_y = mix(v_sample_pos.y + 1.15, v_world_pos.y, use_world_space);
	float tex_pit = clamp((diff_p.r - diff_p.b) * 1.9 + (1.0 - arm.r) * 0.42, 0.0, 1.0);
	float kick_rust_zone = (1.0 - smoothstep(0.0, 0.48, sample_y)) * 0.45;
	float macro_cluster = smoothstep(0.58, 0.80, macro_n) * 0.46;
	float pit_field = tex_pit * 0.34 + edge_proxy * 0.54 + kick_rust_zone + macro_cluster + micro_n * 0.14;
	float pit_thresh = mix(0.94, 0.46, rust_amount);
	float rust_mask = smoothstep(pit_thresh + 0.015, pit_thresh + 0.13, pit_field) * step(0.01, rust_amount);
	float primer_mask = smoothstep(pit_thresh - 0.035, pit_thresh + 0.015, pit_field) * (1.0 - rust_mask * 0.75) * step(0.01, rust_amount);

	col = mix(col, primer_color.rgb * mix(0.76, 1.12, fine_luma_p * 1.30), primer_mask * 0.76 * paint_wear);
	rough = mix(rough, 0.86, primer_mask * 0.72 * paint_wear);
	metal = mix(metal, 0.10, primer_mask * 0.72 * paint_wear);

	vec3 dark_oxide = rust_color.rgb * mix(0.72, 1.16, fine_luma_p * 1.35);
	col = mix(col, dark_oxide, rust_mask * 0.84);
	rough = mix(rough, 0.92, rust_mask * 0.86);
	metal = mix(metal, 0.12, rust_mask * 0.84);

	// Burnished bare-steel edges, fine scratches & handwheel/latch rubbing (locked to v_sample_pos when use_world_space == 0.0!)
	float hand_zone = exp(-pow((sample_y - 1.20) / 0.36, 2.0)) * 0.22;
	float scratch_field = edge_proxy * 0.76
		+ clamp((brush_n - 0.36) * 1.6, 0.0, 1.0) * 0.30
		+ clamp((micro_n - 0.36) * 1.4, 0.0, 1.0) * 0.22
		+ hand_zone * 1.45;
	float steel_mask = smoothstep(mix(0.88, 0.46, scratch_amount), mix(0.98, 0.60, scratch_amount), scratch_field)
		* (1.0 - rust_mask * 0.75) * step(0.01, scratch_amount);
	col = mix(col, bare_steel_color.rgb * mix(0.84, 1.12, fine_luma_p * 1.30), steel_mask * 0.84);
	rough = mix(rough, 0.24, steel_mask * 0.86);
	metal = mix(metal, 0.92, steel_mask * 0.88);

	// Anchored seam/kickplate grime & subtle handle rub (eliminates blurry glossy zebra curtains across doors!)
	float kick_grime = (1.0 - smoothstep(0.0, 0.44, sample_y)) * grime_strength;
	float handle_grime = exp(-pow((sample_y - 1.18) / 0.36, 2.0))
		* smoothstep(0.46, 0.64, macro_n * 0.6 + micro_n * 0.4) * grime_strength * 0.72;
	float drip_n = grad_noise(vec2(dom_p.x * 8.4 + macro_n * 0.35, dom_p.y * 0.56));
	float drip_anchor = clamp(edge_proxy * 1.4 + (1.0 - smoothstep(0.0, 0.65, sample_y)) * 0.75 + smoothstep(2.0, 2.55, sample_y) * 0.55, 0.0, 1.0);
	float drip_streak = smoothstep(0.54, 0.70, drip_n * 0.72 + micro_n * 0.28) * (1.0 - abs(wn.y)) * drip_anchor * grime_strength * 0.44;
	float grease_mask = clamp(max(max(kick_grime * 0.68, handle_grime * 0.82), drip_streak), 0.0, 0.62);

	vec3 oily_rust_soot = mix(grease_color.rgb, rust_color.rgb * 0.45, 0.28);
	col = mix(col, mix(grease_color.rgb, oily_rust_soot, clamp(drip_streak, 0.0, 1.0)), grease_mask * 0.64);
	rough = mix(rough, 0.44, max(drip_streak * 0.65, handle_grime * 0.50));
	rough = mix(rough, 0.76, kick_grime * 0.55);
	metal = mix(metal, 0.12, grease_mask * 0.56);

	// Geometric Specular AA: filter sub-pixel normal variance to eliminate specular stairstepping
	vec3 dndu = dFdx(bumped_w);
	vec3 dndv = dFdy(bumped_w);
	float spec_aa_var = clamp(0.18 * (dot(dndu, dndu) + dot(dndv, dndv)), 0.0, 0.24);
	rough = sqrt(clamp(rough * rough + spec_aa_var, 0.0, 1.0));

	ALBEDO = col;
	ROUGHNESS = clamp(rough, 0.18, 0.96);
	METALLIC = clamp(metal, 0.0, 0.94);
	SPECULAR = mix(0.46, 0.58, drip_streak);
	AO = clamp(mix(0.56, 1.0, arm.r) * (1.0 - kick_grime * 0.28), 0.42, 1.0);
}
