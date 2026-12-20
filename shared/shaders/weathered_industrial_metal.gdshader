shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

// wear_mode: 0 = hazard_yellow_railing, 1 = oily_tread_plate, 2 = heat_soot_thermal_foil, 3 = pitted_greasy_cast_iron
uniform int wear_mode : hint_range(0, 3) = 0;

uniform vec4 base_color : source_color = vec4(0.745, 0.518, 0.086, 1.0);
uniform vec4 secondary_color : source_color = vec4(0.235, 0.118, 0.082, 1.0);
uniform float uv_scale : hint_range(0.05, 5.0) = 0.85;
uniform float triplanar_sharpness : hint_range(1.0, 16.0) = 8.0;
uniform float normal_strength : hint_range(0.0, 3.0) = 1.25;
uniform float base_roughness : hint_range(0.05, 1.0) = 0.52;
uniform float base_metallic : hint_range(0.0, 1.0) = 0.16;
uniform float wear_amount : hint_range(0.0, 1.0) = 0.72;
uniform float kickplate_y_max : hint_range(0.0, 12.0) = 1.62;
uniform float soot_period_m : hint_range(1.0, 16.0) = 4.0;
uniform float vertex_wear_strength : hint_range(0.0, 1.0) = 0.0;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D arm_tex : hint_default_white, filter_linear_mipmap, repeat_enable;

varying vec3 v_world_pos;
varying vec3 v_world_nrm;
varying vec3 v_vcol;

float hash21(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float grad_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float fbm2(vec2 p) {
	mat2 rot = mat2(vec2(0.80, 0.60), vec2(-0.60, 0.80));
	return grad_noise(p) * 0.64 + grad_noise(rot * p * 2.06 + vec2(9.7, 4.3)) * 0.36;
}

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	v_vcol = COLOR.rgb;
}

void fragment() {
	vec3 wn = normalize(v_world_nrm);
	vec3 awn = abs(wn);
	bool is_x = (awn.x >= awn.y && awn.x >= awn.z);
	bool is_y = (!is_x && awn.y >= awn.z);

	float scale_boost = (wear_mode == 2) ? 1.65 : 1.30;
	float eff_uv = uv_scale * scale_boost;
	vec2 dom_p = is_x ? v_world_pos.zy : (is_y ? v_world_pos.xz : v_world_pos.xy);
	vec2 dom_uv = dom_p * eff_uv;
	vec2 d_uv = dom_uv * 2.75 + vec2(0.31, 0.67);

	vec3 diff_fine = texture(albedo_tex, d_uv).rgb;
	float nrm_mul = (wear_mode == 2) ? (normal_strength * 0.62) : (normal_strength * 0.90);

	vec3 w;
	vec3 diff_base;
	vec3 arm;
	vec3 bumped_world_nrm;

	if (max(awn.x, max(awn.y, awn.z)) > 0.58) {
		w = is_x ? vec3(1.0, 0.0, 0.0) : (is_y ? vec3(0.0, 1.0, 0.0) : vec3(0.0, 0.0, 1.0));
		diff_base = texture(albedo_tex, dom_uv).rgb;
		arm = texture(arm_tex, dom_uv).rgb;
		vec3 tn = texture(normal_tex, dom_uv).xyz * 2.0 - 1.0;
		tn.xy *= nrm_mul;
		bumped_world_nrm = is_x
			? normalize(vec3(wn.x, tn.y + wn.y, tn.x + wn.z))
			: (is_y ? normalize(vec3(tn.x + wn.x, wn.y, tn.y + wn.z))
			        : normalize(vec3(tn.x + wn.x, tn.y + wn.y, wn.z)));
	} else {
		w = pow(awn, vec3(triplanar_sharpness));
		w *= step(vec3(0.08), w);
		w /= max(w.x + w.y + w.z, 1e-5);
		vec2 uv_x = v_world_pos.zy * eff_uv;
		vec2 uv_y = v_world_pos.xz * eff_uv;
		vec2 uv_z = v_world_pos.xy * eff_uv;

		diff_base = vec3(0.0);
		arm = vec3(0.0);
		vec3 accum_n = vec3(0.0);
		if (w.x > 0.0) {
			diff_base += texture(albedo_tex, uv_x).rgb * w.x;
			arm += texture(arm_tex, uv_x).rgb * w.x;
			vec3 tx = texture(normal_tex, uv_x).xyz * 2.0 - 1.0;
			tx.xy *= nrm_mul;
			accum_n += vec3(wn.x, tx.y + wn.y, tx.x + wn.z) * w.x;
		}
		if (w.y > 0.0) {
			diff_base += texture(albedo_tex, uv_y).rgb * w.y;
			arm += texture(arm_tex, uv_y).rgb * w.y;
			vec3 ty = texture(normal_tex, uv_y).xyz * 2.0 - 1.0;
			ty.xy *= nrm_mul;
			accum_n += vec3(ty.x + wn.x, wn.y, ty.y + wn.z) * w.y;
		}
		if (w.z > 0.0) {
			diff_base += texture(albedo_tex, uv_z).rgb * w.z;
			arm += texture(arm_tex, uv_z).rgb * w.z;
			vec3 tz = texture(normal_tex, uv_z).xyz * 2.0 - 1.0;
			tz.xy *= nrm_mul;
			accum_n += vec3(tz.x + wn.x, tz.y + wn.y, wn.z) * w.z;
		}
		bumped_world_nrm = normalize(accum_n);
	}

	vec3 diff = mix(diff_base, diff_fine, 0.34);
	NORMAL = normalize((VIEW_MATRIX * vec4(bumped_world_nrm, 0.0)).xyz);

	float luma = dot(diff, vec3(0.299, 0.587, 0.114));
	float fine_luma = dot(diff_fine, vec3(0.299, 0.587, 0.114));
	float cam_dist = length(CAMERA_POSITION_WORLD - v_world_pos);
	float edge_dist_fade = 1.0 - smoothstep(4.5, 16.0, cam_dist);
	float v_edge = clamp(v_vcol.r, 0.0, 1.0) * vertex_wear_strength;
	float v_ao = mix(1.0, clamp(v_vcol.g, 0.0, 1.0), vertex_wear_strength);
	float v_drip = clamp(v_vcol.b, 0.0, 1.0) * vertex_wear_strength;

	float edge = 0.0;
	if (cam_dist < 14.0) {
		float curv = length(dFdx(wn)) + length(dFdy(wn));
		edge = smoothstep(0.025, 0.140, curv) * edge_dist_fade;
	}
	edge = max(edge, v_edge);
	float noise_a = fbm2(dom_p * 1.35);
	float noise_b = grad_noise(dom_p * 5.6 + vec2(3.1, -1.9));

	vec3 col = base_color.rgb;
	float rough = base_roughness;
	float metal = base_metallic;
	float spec = 0.50;
	float ao = arm.r;

	if (wear_mode == 0) {
		float tex_mod = clamp(luma / 0.30, 0.74, 1.24) * mix(0.90, 1.10, clamp(fine_luma * 2.2, 0.0, 1.0));
		col = base_color.rgb * tex_mod * mix(0.86, 1.08, noise_a);
		rough = clamp(base_roughness + (arm.g - 0.5) * 0.28, 0.34, 0.84);

		float top_grip = smoothstep(0.35, 0.82, wn.y) * smoothstep(0.34, 0.68, noise_a * 0.65 + noise_b * 0.35);
		float edge_chip = smoothstep(0.46, 0.72, edge * 0.75 + noise_b * 0.45 + (1.0 - arm.r) * 0.32) * wear_amount;
		float boot_zone = 1.0 - smoothstep(kickplate_y_max - 0.25, kickplate_y_max + 0.15, v_world_pos.y);
		float boot_scuff = smoothstep(0.40, 0.70, noise_b * 0.55 + noise_a * 0.45) * boot_zone * wear_amount;

		vec3 scuff_col = mix(vec3(0.098, 0.106, 0.114), secondary_color.rgb * 0.82, noise_a);
		col = mix(col, scuff_col, clamp(boot_scuff * 0.78, 0.0, 0.86));
		rough = mix(rough, 0.86, boot_scuff * 0.85);
		metal = mix(metal, 0.22, boot_scuff * 0.70);

		float steel_wear = clamp(max(top_grip * wear_amount * 0.82, edge_chip * 0.80), 0.0, 1.0);
		col = mix(col, vec3(0.553, 0.580, 0.604), steel_wear);
		rough = mix(rough, 0.26, steel_wear);
		metal = mix(metal, 0.88, steel_wear);
	} else if (wear_mode == 1) {
		float grain = clamp(luma / 0.36, 0.66, 1.28);
		col = base_color.rgb * grain;
		rough = clamp(base_roughness + (arm.g - 0.45) * 0.38, 0.24, 0.78);
		metal = base_metallic;

		float scuff_mask = smoothstep(0.44, 0.74, noise_a * 0.55 + noise_b * 0.45 + edge * 0.30) * wear_amount;
		col = mix(col, vec3(0.56, 0.60, 0.63), scuff_mask * 0.52);
		rough = mix(rough, 0.26, scuff_mask * 0.70);
		metal = mix(metal, 0.90, scuff_mask * 0.60);

		float rust_dust = smoothstep(0.60, 0.84, (1.0 - arm.r) * 0.55 + noise_b * 0.45) * wear_amount;
		col = mix(col, secondary_color.rgb * 0.75, rust_dust * 0.50);
		rough = mix(rough, 0.88, rust_dust * 0.75);
		metal = mix(metal, 0.16, rust_dust * 0.65);

		float oil_pool = smoothstep(0.48, 0.76, noise_a * 0.68 + noise_b * 0.32) * wear_amount;
		col = mix(col, vec3(0.051, 0.059, 0.055), oil_pool * 0.80);
		rough = mix(rough, 0.12, oil_pool * 0.88);
		metal = mix(metal, 0.08, oil_pool * 0.75);
		spec = mix(0.52, 0.78, oil_pool);
	} else if (wear_mode == 2) {
		// Smooth sheet-aluminum thermal pipe cladding with crisp lap seams & heat discoloration (zero lengthwise roofing flutes!)
		float foil_luma = clamp(luma / 0.34, 0.78, 1.22);
		float micro_brush = mix(0.92, 1.08, noise_b);
		// Crisp sheet-metal jacketing bands every ~1.2m along world axis + fine dimple variation
		float seam_x = abs(fract(v_world_pos.x * 0.85 + 0.5) - 0.5) / 0.85;
		float seam_y = abs(fract(v_world_pos.y * 0.85 + 0.5) - 0.5) / 0.85;
		float seam_z = abs(fract(v_world_pos.z * 0.85 + 0.5) - 0.5) / 0.85;
		float lap_seam = (1.0 - smoothstep(0.008, 0.022, min(min(seam_x, seam_y), seam_z))) * 0.36;
		vec3 heat_tint = mix(vec3(0.80, 0.72, 0.60), vec3(0.58, 0.64, 0.70), smoothstep(0.35, 0.72, noise_a));
		col = mix(base_color.rgb, base_color.rgb * heat_tint * 1.15, 0.38 * wear_amount) * foil_luma * micro_brush * (1.0 - lap_seam);

		float z_joint = abs(fract(v_world_pos.z / max(soot_period_m, 0.5) + 0.5) - 0.5) * soot_period_m;
		float joint_soot = (1.0 - smoothstep(0.06, 0.52, z_joint)) * smoothstep(0.32, 0.76, noise_a * 0.62 + noise_b * 0.38);
		float underside_soot = (1.0 - smoothstep(-0.35, 0.55, wn.y)) * smoothstep(0.44, 0.78, noise_b);
		float soot_mask = clamp((joint_soot * 0.78 + underside_soot * 0.40) * wear_amount, 0.0, 0.78);

		float dented_r = clamp(mix(0.30, 0.58, arm.g * 0.52 + noise_b * 0.28 + (1.0 - foil_luma) * 0.22), 0.26, 0.68);
		rough = mix(dented_r, 0.88, soot_mask);
		col = mix(col, vec3(0.086, 0.090, 0.094), soot_mask);
		metal = mix(base_metallic * 0.88, 0.14, soot_mask);
		spec = 0.48;
		ao = mix(0.68, 1.0, foil_luma) * (1.0 - lap_seam * 0.55);
	} else {
		// Perceptual gamma-space chroma extraction so 2K rusty_metal_sheet pitting reads crisply on cast iron & dark steel
		vec3 diff_p = sqrt(max(diff, vec3(0.0)));
		vec3 fine_p = sqrt(max(diff_fine, vec3(0.0)));
		float fine_p_luma = dot(fine_p, vec3(0.299, 0.587, 0.114));

		float cast_grain = clamp(luma / 0.32, 0.66, 1.28) * mix(0.86, 1.12, clamp(fine_p_luma * 1.45, 0.0, 1.0));
		col = base_color.rgb * cast_grain * mix(0.86, 1.10, noise_a);
		rough = clamp(base_roughness + (arm.g - 0.45) * 0.38, 0.34, 0.86);
		metal = base_metallic;

		float rust_chrom = clamp((diff_p.r - diff_p.b) * 2.8, 0.0, 1.0);
		float rust_fine_chrom = clamp((fine_p.r - fine_p.b) * 3.2, 0.0, 1.0);
		float rust_crust = smoothstep(0.46, 0.74, noise_a * 0.34 + (1.0 - arm.r) * 0.28 + rust_chrom * 0.38 + rust_fine_chrom * 0.24) * wear_amount;
		vec3 rust_col = mix(secondary_color.rgb * 0.62, diff * vec3(0.72, 0.42, 0.26), 0.55) * mix(0.80, 1.16, fine_p_luma * 1.45);
		col = mix(col, rust_col, clamp(rust_crust * 0.82, 0.0, 0.84));
		rough = mix(rough, 0.90, rust_crust * 0.85);
		metal = mix(metal, 0.14, rust_crust * 0.82);

		float edge_scrape = smoothstep(0.24, 0.58, edge * 0.85 + noise_b * 0.26) * wear_amount;
		col = mix(col, vec3(0.533, 0.565, 0.588), edge_scrape);
		rough = mix(rough, 0.26, edge_scrape);
		metal = mix(metal, 0.90, edge_scrape);

		float horiz_u = (v_world_pos.z * w.x + v_world_pos.x * w.z + (v_world_pos.x + v_world_pos.z) * 0.5 * w.y);
		float drip_col = smoothstep(0.56, 0.76, grad_noise(vec2(horiz_u * 7.2 + noise_a * 0.35, v_world_pos.y * 0.38)) * 0.65 + noise_b * 0.35);
		float lower_pool = 1.0 - smoothstep(kickplate_y_max - 0.35, kickplate_y_max + 0.10, v_world_pos.y);
		float oil_mask = clamp((drip_col * 0.66 + lower_pool * 0.42) * wear_amount, 0.0, 0.86);
		col = mix(col, vec3(0.035, 0.043, 0.039), oil_mask);
		rough = mix(rough, 0.09, oil_mask);
		metal = mix(metal, 0.06, oil_mask);
		spec = mix(0.52, 0.84, oil_mask);
		ao = mix(0.52, 1.0, arm.r);
	}

	float v_grease = clamp(((1.0 - v_ao) * 0.65 + v_drip * 0.45) * vertex_wear_strength, 0.0, 0.72);
	col = mix(col, vec3(0.035, 0.041, 0.038), v_grease * 0.65);
	rough = mix(rough, 0.22, v_drip * 0.45);
	ao *= mix(0.45, 1.0, v_ao);

	// Geometric Specular AA (distance-gated to <16m)
	if (cam_dist < 16.0) {
		vec3 dndu = dFdx(bumped_world_nrm);
		vec3 dndv = dFdy(bumped_world_nrm);
		float spec_aa_var = clamp(0.18 * (dot(dndu, dndu) + dot(dndv, dndv)), 0.0, 0.24);
		rough = sqrt(clamp(rough * rough + spec_aa_var, 0.0, 1.0));
	}

	ALBEDO = col;
	ROUGHNESS = rough;
	METALLIC = metal;
	SPECULAR = spec;
	AO = clamp(ao, 0.45, 1.0);
}
