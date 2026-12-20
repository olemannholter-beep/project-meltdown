shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D arm_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

uniform vec4 concrete_tint : source_color = vec4(0.145, 0.155, 0.148, 1.0);
uniform vec4 oil_grime_tint : source_color = vec4(0.042, 0.046, 0.044, 1.0);
uniform float desaturate_amount : hint_range(0.0, 1.0) = 0.92;
uniform float uv_scale : hint_range(0.05, 2.0) = 0.54;
uniform float normal_strength : hint_range(0.0, 2.5) = 1.65;

uniform float dry_roughness : hint_range(0.4, 1.0) = 0.84;
uniform float oil_roughness : hint_range(0.12, 0.8) = 0.26;

uniform float base_grime_height : hint_range(0.0, 2.0) = 0.72;
uniform float base_grime_strength : hint_range(0.0, 1.0) = 0.96;
uniform float top_oil_strength : hint_range(0.0, 1.0) = 0.0;
uniform float top_deck_y : hint_range(0.0, 14.0) = 1.35;
uniform float streak_strength : hint_range(0.0, 1.0) = 0.88;
uniform float sill_y : hint_range(0.0, 14.0) = 7.20;
uniform float ceiling_y : hint_range(4.0, 16.0) = 13.8;
uniform float luma_reference : hint_range(0.08, 0.60) = 0.44;
uniform float soot_max_mix : hint_range(0.0, 0.90) = 0.84;
uniform float tie_hole_strength : hint_range(0.0, 1.0) = 0.0;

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
	return grad_noise(p) * 0.64 + grad_noise(rot * p * 2.07 + vec2(13.7, 7.1)) * 0.36;
}

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 wn = normalize(v_world_nrm);
	vec3 awn = abs(wn);
	bool is_x = (awn.x >= awn.y && awn.x >= awn.z);
	bool is_y = (!is_x && awn.y >= awn.z);

	// Dominant-plane 2.8x fine aggregate detail + fast dominant-axis path on flat faces (11->5 taps!)
	vec2 dom_p = is_x ? v_world_pos.zy : (is_y ? v_world_pos.xz : v_world_pos.xy);
	vec2 dom_uv = dom_p * uv_scale;
	vec2 d_uv = dom_uv * 2.80 + vec2(0.41, 0.27);
	vec3 t_fine = (texture(normal_tex, d_uv).xyz * 2.0 - 1.0) * 0.32;
	float ns = normal_strength * 0.72;

	vec3 raw_base;
	vec3 arm;
	float spall_patch;
	vec3 world_n;

	if (max(awn.x, max(awn.y, awn.z)) > 0.96) {
		raw_base = texture(albedo_tex, dom_uv).rgb;
		arm = texture(arm_tex, dom_uv).rgb;
		spall_patch = smoothstep(0.68, 0.84, grad_noise(dom_p * 5.2 + vec2(4.4, -2.1)) * (1.0 - arm.r * 0.45));
		vec3 tn = (texture(normal_tex, dom_uv).xyz * 2.0 - 1.0) + t_fine;
		tn.xy *= ns;
		vec3 n_dom = is_x
			? vec3(wn.x, tn.y + wn.y, tn.x + wn.z)
			: (is_y ? vec3(tn.x + wn.x, wn.y, tn.y + wn.z)
			        : vec3(tn.x + wn.x, tn.y + wn.y, wn.z));
		world_n = normalize(n_dom + vec3(0.0, -spall_patch * 0.08, 0.0));
	} else {
		vec3 blend = pow(awn, vec3(4.0));
		blend /= max(blend.x + blend.y + blend.z, 0.0001);
		vec2 uv_x = v_world_pos.zy * uv_scale;
		vec2 uv_y = v_world_pos.xz * uv_scale;
		vec2 uv_z = v_world_pos.xy * uv_scale;

		raw_base = texture(albedo_tex, uv_x).rgb * blend.x
			+ texture(albedo_tex, uv_y).rgb * blend.y
			+ texture(albedo_tex, uv_z).rgb * blend.z;
		arm = texture(arm_tex, uv_x).rgb * blend.x
			+ texture(arm_tex, uv_y).rgb * blend.y
			+ texture(arm_tex, uv_z).rgb * blend.z;
		spall_patch = smoothstep(0.68, 0.84, grad_noise(dom_p * 5.2 + vec2(4.4, -2.1)) * (1.0 - arm.r * 0.45));

		vec3 tnormal_x = (texture(normal_tex, uv_x).xyz * 2.0 - 1.0) + t_fine;
		vec3 tnormal_y = (texture(normal_tex, uv_y).xyz * 2.0 - 1.0) + t_fine;
		vec3 tnormal_z = (texture(normal_tex, uv_z).xyz * 2.0 - 1.0) + t_fine;
		tnormal_x.xy *= ns;
		tnormal_y.xy *= ns;
		tnormal_z.xy *= ns;

		vec3 n_x = vec3(wn.x, tnormal_x.y + wn.y, tnormal_x.x + wn.z);
		vec3 n_y = vec3(tnormal_y.x + wn.x, wn.y, tnormal_y.y + wn.z);
		vec3 n_z = vec3(tnormal_z.x + wn.x, tnormal_z.y + wn.y, wn.z);
		world_n = normalize(n_x * blend.x + n_y * blend.y + n_z * blend.z + vec3(0.0, -spall_patch * 0.08, 0.0));
	}

	vec3 raw = mix(raw_base, texture(albedo_tex, d_uv).rgb, 0.34);
	float form_seam = (1.0 - smoothstep(0.008, 0.022, abs(fract(v_world_pos.y * 0.833 + 0.5) - 0.5) / 0.833)) * (1.0 - abs(wn.y));
	NORMAL = normalize((VIEW_MATRIX * vec4(world_n, 0.0)).xyz);

	float luma = dot(raw, vec3(0.299, 0.587, 0.114));
	vec3 neutral = mix(raw, vec3(clamp(luma / max(luma_reference, 0.08), 0.48, 1.42)), desaturate_amount);
	vec3 base_col = neutral * concrete_tint.rgb;

	float macro_blotch = grad_noise(dom_p * 0.32 + vec2(3.1, -1.7));
	base_col *= mix(0.84, 1.10, macro_blotch);
	base_col *= mix(1.0, 0.68, clamp(spall_patch * 0.26 + form_seam * 0.22, 0.0, 0.52));

	// Optional poured-concrete formwork tie-rod cone pockets (zero extra texture taps)
	float tie_ao = 0.0;
	if (tie_hole_strength > 0.001) {
		float wall_mask = 1.0 - smoothstep(0.25, 0.45, abs(wn.y));
		float horiz_m = is_x ? v_world_pos.z : v_world_pos.x;
		vec2 tie_cell = vec2(horiz_m / 1.20, (v_world_pos.y - 1.50) / 1.20);
		vec2 tie_rel = (fract(tie_cell) - 0.5) * 1.20;
		float tie_r = length(tie_rel);
		float tie_cone = (1.0 - smoothstep(0.016, 0.032, tie_r)) * wall_mask * step(1.65, v_world_pos.y);
		float tie_drip = (1.0 - smoothstep(0.008, 0.022, abs(tie_rel.x)))
			* smoothstep(-0.30, -0.02, tie_rel.y) * (1.0 - smoothstep(-0.02, 0.01, tie_rel.y))
			* wall_mask * step(1.65, v_world_pos.y);
		tie_ao = clamp(tie_cone * 0.62 + tie_drip * 0.26, 0.0, 0.72) * tie_hole_strength;
		base_col *= (1.0 - tie_ao * 0.58);
	}

	float grime_top = base_grime_height * mix(0.55, 1.30, macro_blotch);
	float base_grime = (1.0 - smoothstep(0.0, max(grime_top, 0.05), v_world_pos.y)) * base_grime_strength;

	float top_oil = 0.0;
	float plinth_runoff_oil = 0.0;
	float plinth_runoff_rust = 0.0;
	if (top_oil_strength > 0.001) {
		float up_mask = smoothstep(0.55, 0.82, wn.y);
		float oil_patch_raw = fbm2(v_world_pos.xz * 0.56 + vec2(-6.3, 4.2));
		float rx_n = clamp((abs(v_world_pos.x) - 1.55) / 1.25, -4.0, 4.0);
		float rail_proximity = exp(-(rx_n * rx_n)) * 0.22;
		float top_oil_patch = smoothstep(0.36, 0.56, oil_patch_raw + rail_proximity) * up_mask;

		float below_deck = (1.0 - up_mask) * (1.0 - smoothstep(top_deck_y - 0.02, top_deck_y + 0.06, v_world_pos.y));
		float horiz_coord = v_world_pos.x * 1.65 + v_world_pos.z * 1.45;
		float s_oil = grad_noise(vec2(horiz_coord * 3.4, v_world_pos.y * 0.35) + vec2(2.7, -9.1));
		float drip_gate = smoothstep(0.34, 0.62, oil_patch_raw + 0.14);
		plinth_runoff_oil = smoothstep(0.44, 0.70, s_oil) * drip_gate * below_deck * top_oil_strength;
		plinth_runoff_rust = smoothstep(0.48, 0.74, 1.0 - s_oil * 0.6 + macro_blotch * 0.4) * below_deck * top_oil_strength;
		top_oil = clamp(top_oil_patch + plinth_runoff_oil * 0.90, 0.0, 1.0) * top_oil_strength;
	}

	float vert_mask = 1.0 - smoothstep(0.25, 0.42, abs(wn.y));
	float streak_pattern = 0.0;
	if (vert_mask > 0.001 && streak_strength > 0.001) {
		vec2 streak_uv = vec2(v_world_pos.z * 1.1 + v_world_pos.x * 1.1, v_world_pos.y * 0.18);
		streak_pattern = smoothstep(0.42, 0.60, fbm2(streak_uv + vec2(3.7, -1.2)));
	}

	float under_sill = smoothstep(sill_y - 4.8, sill_y - 0.8, v_world_pos.y)
	                 * (1.0 - smoothstep(sill_y - 0.10, sill_y + 0.12, v_world_pos.y));
	float upper_soot = smoothstep(ceiling_y - max(ceiling_y * 0.22, 0.85), ceiling_y, v_world_pos.y);
	float runoff_zone = clamp(under_sill * 0.95 + upper_soot * 1.05 + 0.18, 0.0, 1.0);
	float runoff_mask = streak_pattern * vert_mask * runoff_zone * streak_strength;

	float oil_total = clamp(max(base_grime, top_oil), 0.0, 1.0);
	vec3 soot_col = mix(vec3(0.036, 0.038, 0.036), vec3(0.024, 0.025, 0.024), smoothstep(0.45, 0.80, soot_max_mix));
	vec3 rust_stain_col = vec3(0.185, 0.102, 0.062);
	vec3 final_albedo = mix(base_col, soot_col, clamp(runoff_mask * 0.72 + upper_soot * streak_strength * 0.34, 0.0, soot_max_mix));
	final_albedo = mix(final_albedo, rust_stain_col, clamp(plinth_runoff_rust * 0.56, 0.0, 0.60));
	final_albedo = mix(final_albedo, oil_grime_tint.rgb, oil_total * 0.90);

	float dry_r = clamp(mix(dry_roughness - 0.08, dry_roughness + 0.08, arm.g), 0.62, 0.94);
	float final_roughness = mix(dry_r, oil_roughness, oil_total);
	final_roughness = mix(final_roughness, clamp(dry_r * 0.84, 0.45, 0.88), runoff_mask * 0.40 + plinth_runoff_rust * 0.30);

	ALBEDO = final_albedo;
	ROUGHNESS = final_roughness;
	METALLIC = 0.0;
	SPECULAR = mix(0.38, 0.62, oil_total);
	AO = mix(arm.r, arm.r * 0.62, clamp(oil_total * 0.65 + runoff_mask * 0.45 + tie_ao * 0.50, 0.0, 1.0));
}
