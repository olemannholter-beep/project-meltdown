shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

// Sector 84 Control Room A ("БЩУ-4") Tired-Not-Rusty Industrial Enamel & Metal Shader.
// Ultra-lean 4-tap object-space dominant-axis planar projection (4K >= 60 FPS).
// Gives control consoles, CCTV cabinets, mimic panels & doors subtle fluorescent-faded patina,
// palm/elbow polish variation, light bevel steel edge wear & fine dust — ZERO rust lesions or oil drips.

uniform vec4 paint_color : source_color = vec4(0.148, 0.200, 0.170, 1.0);
uniform vec4 bare_steel_color : source_color = vec4(0.420, 0.450, 0.470, 1.0);
uniform vec4 dust_color : source_color = vec4(0.220, 0.230, 0.210, 1.0);

uniform float uv_scale : hint_range(0.1, 6.0) = 1.15;
uniform float normal_strength : hint_range(0.0, 2.0) = 0.55;
uniform float base_roughness : hint_range(0.15, 0.95) = 0.48;
uniform float base_metallic : hint_range(0.0, 1.0) = 0.22;
uniform float edge_wear : hint_range(0.0, 1.0) = 0.24;
uniform float dust_strength : hint_range(0.0, 1.0) = 0.22;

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
	v_sample_pos = VERTEX * model_scale;
	v_sample_nrm = normalize(NORMAL);
}

void fragment() {
	vec3 sn = normalize(v_sample_nrm);
	vec3 asn = abs(sn);
	vec3 wn = normalize(v_world_nrm);

	bool is_x = (asn.x >= asn.y && asn.x >= asn.z);
	bool is_y = (!is_x && asn.y >= asn.z);
	vec2 dom_p = is_x ? v_sample_pos.zy : (is_y ? v_sample_pos.xz : v_sample_pos.xy);
	vec2 base_uv = dom_p * uv_scale;
	vec2 d_uv = base_uv * 2.85 + vec2(0.37, 0.63);

	// 4 total texture taps: crisp hammertone / rolled-steel plate micro-grain
	vec3 diff = texture(albedo_tex, base_uv).rgb;
	vec3 arm = texture(arm_tex, base_uv).rgb;
	vec3 t_base = texture(normal_tex, base_uv).xyz * 2.0 - 1.0;
	vec3 t_fine = (texture(normal_tex, d_uv).xyz * 2.0 - 1.0) * 0.32;
	vec3 tn = t_base + t_fine;
	tn.xy *= normal_strength * 0.72;

	vec3 bumped_s = is_x
		? normalize(vec3(sn.x, tn.y + sn.y, tn.x + sn.z))
		: (is_y ? normalize(vec3(tn.x + sn.x, sn.y, tn.y + sn.z))
		        : normalize(vec3(tn.x + sn.x, tn.y + sn.y, sn.z)));
	vec3 bumped_w = normalize((MODEL_MATRIX * vec4(bumped_s, 0.0)).xyz);
	NORMAL = normalize((VIEW_MATRIX * vec4(bumped_w, 0.0)).xyz);

	// Grayscale grain + soft sun/fluorescent age fade (zero orange/terracotta bias)
	vec3 diff_p = sqrt(max(diff, vec3(0.0)));
	float luma_p = dot(diff_p, vec3(0.299, 0.587, 0.114));
	float macro_n = fbm2(dom_p * 0.85 + vec2(2.3, -4.1));
	float micro_n = grad_noise(dom_p * 7.2 + vec2(-3.7, 2.5));
	float palm_wear = fbm2(dom_p * 1.9 + vec2(6.4, -1.2));

	float grain_mod = clamp(luma_p / 0.48, 0.88, 1.10);
	vec3 col = paint_color.rgb * grain_mod * mix(0.91, 1.07, macro_n) * mix(0.90, 1.05, arm.r);

	// Subtle palm/elbow polish variation on satin institutional enamel
	float rough = clamp(
		base_roughness + (arm.g - 0.50) * 0.22 + (palm_wear - 0.50) * 0.16,
		0.24,
		0.84
	);
	float metal = clamp(base_metallic + arm.b * 0.14, 0.04, 0.90);

	// Restrained bevel edge wear exposing light burnished steel along worn cabinet/desk edges
	float cam_dist = length(CAMERA_POSITION_WORLD - v_world_pos);
	float edge_fade = 1.0 - smoothstep(4.5, 16.0, cam_dist);
	float curv = length(dFdx(wn)) + length(dFdy(wn));
	float edge_proxy = smoothstep(0.045, 0.165, curv) * edge_fade;
	float edge_mask = clamp(edge_proxy * mix(0.45, 1.0, micro_n) * edge_wear * 2.2, 0.0, 0.72);

	col = mix(col, bare_steel_color.rgb * mix(0.90, 1.08, micro_n), edge_mask);
	rough = mix(rough, 0.34, edge_mask);
	metal = mix(metal, 0.82, edge_mask);

	// Subtle upward-facing settled dust & faint seam darkening (tired, never gritty mud)
	float up_dust = smoothstep(0.35, 0.92, wn.y) * mix(0.55, 1.0, macro_n);
	float crevice_dust = clamp(1.0 - arm.r, 0.0, 1.0) * 0.55;
	float dust_mask = clamp(max(up_dust * 0.65, crevice_dust) * dust_strength, 0.0, 0.42);
	col = mix(col, dust_color.rgb, dust_mask);
	rough = mix(rough, 0.78, dust_mask * 0.85);
	metal = mix(metal, 0.05, dust_mask);

	// Geometric Specular AA
	vec3 dndu = dFdx(bumped_w);
	vec3 dndv = dFdy(bumped_w);
	float spec_aa_var = clamp(0.16 * (dot(dndu, dndu) + dot(dndv, dndv)), 0.0, 0.22);
	rough = sqrt(clamp(rough * rough + spec_aa_var, 0.0, 1.0));

	ALBEDO = col;
	ROUGHNESS = clamp(rough, 0.18, 0.92);
	METALLIC = clamp(metal, 0.0, 0.92);
	SPECULAR = 0.48;
	AO = clamp(mix(0.76, 1.0, arm.r), 0.62, 1.0);
}
