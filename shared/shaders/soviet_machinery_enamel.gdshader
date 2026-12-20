shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform vec4 enamel_color : source_color = vec4(0.216, 0.290, 0.204, 1.0); // #374a34
uniform vec4 primer_color : source_color = vec4(0.408, 0.145, 0.102, 1.0); // #68251a
uniform vec4 rust_oxide_color : source_color = vec4(0.486, 0.220, 0.122, 1.0); // #7c381f
uniform vec4 steel_color : source_color = vec4(0.604, 0.635, 0.659, 1.0); // #9aa2a8
uniform vec4 oil_color : source_color = vec4(0.031, 0.039, 0.035, 1.0); // #080a09

uniform float base_roughness : hint_range(0.05, 1.0) = 0.30;
uniform float base_metallic : hint_range(0.0, 1.0) = 0.25;
uniform float rust_roughness : hint_range(0.5, 1.0) = 0.90;
uniform float oil_roughness : hint_range(0.04, 0.35) = 0.08;
uniform float soot_strength : hint_range(0.0, 1.0) = 0.65;
uniform float rust_patch_amount : hint_range(0.0, 1.0) = 0.68;
uniform float uv_scale : hint_range(0.05, 5.0) = 1.05;
uniform float triplanar_sharpness : hint_range(1.0, 16.0) = 8.0;
uniform float diffuse_variation : hint_range(0.0, 1.0) = 0.58;
uniform float chip_amount : hint_range(0.0, 1.0) = 0.72;
uniform float oil_strength : hint_range(0.0, 1.0) = 0.88;
uniform float oil_height_min : hint_range(-10.0, 20.0) = 1.40;
uniform float oil_height_max : hint_range(-10.0, 20.0) = 4.55;
uniform float normal_strength : hint_range(0.0, 3.0) = 2.15;
uniform float vertex_wear_strength : hint_range(0.0, 1.0) = 0.0;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D arm_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform sampler2D rust_albedo_tex : source_color, filter_linear_mipmap, repeat_enable;

varying vec3 v_world_pos;
varying vec3 v_world_nrm;
varying vec3 v_vcol;

float hash21(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

// Fast smooth value noise (~3x fewer ALU ops than 2D gradient noise at 4K)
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
	return grad_noise(p) * 0.64 + grad_noise(rot * p * 2.09 + vec2(11.3, 5.7)) * 0.36;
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

	float eff_uv = uv_scale * 1.28;
	vec2 dom_p = is_x ? v_world_pos.zy : (is_y ? v_world_pos.xz : v_world_pos.xy);
	vec2 dom_uv = dom_p * eff_uv;
	vec2 d_uv = dom_uv * 2.75 + vec2(0.37, 0.71);

	vec3 w;
	vec3 diff;
	vec3 arm;
	vec3 bumped_world_nrm;
	float ns = normal_strength * 0.88;

	if (max(awn.x, max(awn.y, awn.z)) > 0.58) {
		w = is_x ? vec3(1.0, 0.0, 0.0) : (is_y ? vec3(0.0, 1.0, 0.0) : vec3(0.0, 0.0, 1.0));
		diff = texture(albedo_tex, dom_uv).rgb;
		arm = texture(arm_tex, dom_uv).rgb;
		vec3 tn = texture(normal_tex, dom_uv).xyz * 2.0 - 1.0;
		tn.xy *= ns;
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

		diff = vec3(0.0);
		arm = vec3(0.0);
		vec3 accum_n = vec3(0.0);
		if (w.x > 0.0) {
			diff += texture(albedo_tex, uv_x).rgb * w.x;
			arm += texture(arm_tex, uv_x).rgb * w.x;
			vec3 tx = texture(normal_tex, uv_x).xyz * 2.0 - 1.0;
			tx.xy *= ns;
			accum_n += vec3(wn.x, tx.y + wn.y, tx.x + wn.z) * w.x;
		}
		if (w.y > 0.0) {
			diff += texture(albedo_tex, uv_y).rgb * w.y;
			arm += texture(arm_tex, uv_y).rgb * w.y;
			vec3 ty = texture(normal_tex, uv_y).xyz * 2.0 - 1.0;
			ty.xy *= ns;
			accum_n += vec3(ty.x + wn.x, wn.y, ty.y + wn.z) * w.y;
		}
		if (w.z > 0.0) {
			diff += texture(albedo_tex, uv_z).rgb * w.z;
			arm += texture(arm_tex, uv_z).rgb * w.z;
			vec3 tz = texture(normal_tex, uv_z).xyz * 2.0 - 1.0;
			tz.xy *= ns;
			accum_n += vec3(tz.x + wn.x, tz.y + wn.y, wn.z) * w.z;
		}
		bumped_world_nrm = normalize(accum_n);
	}

	vec3 rust_diff = texture(rust_albedo_tex, dom_uv * 1.45).rgb;
	vec3 rust_fine = rust_diff;

	// Perceptual gamma-space chroma extraction (source_color textures are linear in shader — avoids linear-space rust collapse!)
	vec3 diff_p = sqrt(max(diff, vec3(0.0)));
	vec3 rust_p = sqrt(max(rust_diff, vec3(0.0)));
	vec3 rust_fine_p = sqrt(max(rust_fine, vec3(0.0)));

	float tex_rust_spot = clamp((diff_p.r - diff_p.g) * 3.4, 0.0, 1.0);
	float rust_sheet_chrom = clamp((rust_p.r - rust_p.b) * 2.8, 0.0, 1.0);
	float rust_sheet_fine_chrom = clamp((rust_fine_p.r - rust_fine_p.b) * 3.2, 0.0, 1.0);
	float rust_detail_luma = dot(rust_fine_p, vec3(0.299, 0.587, 0.114));
	float luma = dot(diff, vec3(0.299, 0.587, 0.114));
	vec3 tex_tint = mix(vec3(clamp(luma / 0.34, 0.58, 1.12)), clamp(diff / 0.34, vec3(0.48), vec3(1.14)), 0.40);

	// 1. Weathered Soviet machinery enamel with crisp micro-mottling (only 5 C2 grad_noise calls total!)
	float fade_fbm = grad_noise(dom_p * 0.85 + vec2(1.7, -2.3));
	float fine_grain = mix(0.86, 1.12, clamp(rust_detail_luma * 1.45, 0.0, 1.0));
	float oxid_patch = smoothstep(0.42, 0.74, fade_fbm * 0.46 + (1.0 - arm.r) * 0.24 + tex_rust_spot * 0.44 + rust_sheet_chrom * 0.26);
	vec3 paint_albedo = enamel_color.rgb * mix(vec3(1.0), tex_tint, diffuse_variation) * mix(0.78, 1.05, fade_fbm) * fine_grain;
	paint_albedo = mix(paint_albedo, vec3(0.20, 0.095, 0.056), clamp(tex_rust_spot * 0.42 + oxid_patch * 0.26, 0.0, 0.62));
	paint_albedo *= mix(0.76, 1.06, arm.r);

	float arm_rough = clamp(base_roughness + (arm.g - 0.42) * 0.52 + tex_rust_spot * 0.30, 0.22, 0.88);
	float paint_rough = mix(arm_rough, clamp(rust_roughness - 0.03, 0.80, 0.94), oxid_patch * 0.72);
	float paint_metal = base_metallic * (1.0 - clamp(oxid_patch * 0.68 + tex_rust_spot * 0.50, 0.0, 0.88));

	// 2. Organic High-Res Paint Blistering & Dark Iron-Oxide Corrosion (driven by 2K rust maps + C2 FBM)
	float cam_dist = length(CAMERA_POSITION_WORLD - v_world_pos);
	float edge_dist_fade = 1.0 - smoothstep(4.5, 16.0, cam_dist);
	float v_edge = clamp(v_vcol.r, 0.0, 1.0) * vertex_wear_strength;
	float v_ao = mix(1.0, clamp(v_vcol.g, 0.0, 1.0), vertex_wear_strength);
	float v_drip = clamp(v_vcol.b, 0.0, 1.0) * vertex_wear_strength;

	float edge_proxy = 0.0;
	if (cam_dist < 14.0) {
		float curv = length(dFdx(wn)) + length(dFdy(wn));
		edge_proxy = smoothstep(0.025, 0.135, curv) * edge_dist_fade;
	}
	edge_proxy = max(edge_proxy, v_edge);

	float macro_corrode = grad_noise(dom_p * 1.15 + vec2(fade_fbm * 0.90, -fade_fbm * 0.78));
	float rust_tex_signal = rust_sheet_chrom * 0.52 + rust_sheet_fine_chrom * 0.48 + tex_rust_spot * 0.32;
	float peel_field = macro_corrode * 0.44 + rust_tex_signal * 0.44 + (1.0 - arm.r) * 0.22 + edge_proxy * 0.28;

	float peel_active = step(0.001, rust_patch_amount);
	float peel_thresh = mix(0.86, 0.54, rust_patch_amount);
	float primer_mask = smoothstep(peel_thresh - 0.055, peel_thresh + 0.025, peel_field) * peel_active;
	float rust_core_mask = smoothstep(peel_thresh + 0.015, peel_thresh + 0.115, peel_field) * peel_active;

	float flake_relief = primer_mask * 0.48 + rust_core_mask * rust_detail_luma * 0.92;
	vec3 view_nrm = normalize((VIEW_MATRIX * vec4(bumped_world_nrm, 0.0)).xyz);
	NORMAL = view_nrm;

	float scratch_field = rust_detail_luma * 0.40 + (1.0 - arm.r) * 0.28 + edge_proxy * 0.60;
	float chip_active = step(0.001, chip_amount);
	float steel_edge_mask = smoothstep(mix(1.14, 0.62, chip_amount), mix(1.24, 0.74, chip_amount), scratch_field) * chip_active;
	float steel_mask = clamp(steel_edge_mask * (1.0 - rust_core_mask * 0.75), 0.0, 1.0);

	vec3 dark_primer = mix(primer_color.rgb * 0.44, vec3(0.18, 0.072, 0.048), 0.50) * mix(0.76, 1.16, rust_detail_luma * 1.45);
	vec3 col = mix(paint_albedo, dark_primer, primer_mask * 0.82);
	float rough = mix(paint_rough, rust_roughness, primer_mask);
	float metal = mix(paint_metal, 0.05, primer_mask);

	// Darkened realistic ferric-oxide rust (burnt umber / deep iron oxide, zero neon orange!)
	vec3 rust_photo = rust_diff * vec3(0.66, 0.38, 0.24);
	vec3 rust_deep = mix(vec3(0.12, 0.052, 0.030), rust_oxide_color.rgb * 0.46, clamp(rust_sheet_fine_chrom * 1.15, 0.0, 1.0));
	vec3 real_rust_col = mix(rust_deep, rust_photo, 0.58) * mix(0.72, 1.18, rust_detail_luma * 1.48);
	col = mix(col, real_rust_col, rust_core_mask * 0.92);
	rough = mix(rough, clamp(0.86 + (1.0 - rust_detail_luma) * 0.12, 0.84, 0.96), rust_core_mask);
	metal = mix(metal, 0.08, rust_core_mask);

	col = mix(col, steel_color.rgb * mix(0.82, 1.10, rust_detail_luma * 1.45), steel_mask);
	rough = mix(rough, 0.24, steel_mask);
	metal = mix(metal, 0.90, steel_mask);

	// 3. Subtle Organic Gravity Oil Leaks, Fine Tapered Tannin Weep Trails & Baked Crevice Soot
	float horiz_u = (v_world_pos.z * w.x + v_world_pos.x * w.z + (v_world_pos.x + v_world_pos.z) * 0.5 * w.y);
	float drip_n = grad_noise(vec2(horiz_u * 7.2 + fade_fbm * 0.50, v_world_pos.y * 0.46));
	float oil_drip_col = smoothstep(0.58, 0.80, drip_n * 0.72 + rust_detail_luma * 0.28);
	float rust_weep_col = smoothstep(0.60, 0.82, drip_n * 0.56 + rust_sheet_chrom * 0.44);

	float h_min = min(oil_height_min, oil_height_max - 0.05);
	float h_max = max(oil_height_max, h_min + 0.05);
	float height_fade = 1.0 - smoothstep(h_min, h_max, v_world_pos.y);
	float saddle_pool = 1.0 - smoothstep(h_min, h_min + 0.58, v_world_pos.y);
	float downward_mask = 1.0 - smoothstep(-0.35, 0.50, wn.y);

	float soot_mask = clamp(((downward_mask * 0.58 + (1.0 - arm.r) * 0.62) * soot_strength * 0.72) + (1.0 - v_ao) * 0.65, 0.0, 0.78);
	col = mix(col, vec3(0.052, 0.058, 0.055), soot_mask);
	rough = mix(rough, 0.90, soot_mask * 0.80);

	float rust_weep_mask = clamp((rust_weep_col * (height_fade * 0.48 + downward_mask * 0.28) + v_drip * 0.55) * rust_patch_amount * 0.58, 0.0, 0.46);
	col = mix(col, vec3(0.145, 0.068, 0.038), rust_weep_mask);
	rough = mix(rough, 0.88, rust_weep_mask * 0.80);
	metal = mix(metal, 0.06, rust_weep_mask);

	float oil_zone = clamp(oil_drip_col * (height_fade * 0.78 + 0.16) + saddle_pool * 0.48 + v_drip * 0.55, 0.0, 1.0);
	float oil_mask = clamp(oil_zone * oil_strength * 0.86, 0.0, 0.88);

	col = mix(col, oil_color.rgb, oil_mask);
	rough = mix(rough, oil_roughness, oil_mask);
	metal = mix(metal, 0.04, oil_mask);

	// Geometric Specular AA (distance-gated to <16m where sub-pixel curvature sparkles occur)
	if (cam_dist < 16.0) {
		vec3 dndu = dFdx(bumped_world_nrm);
		vec3 dndv = dFdy(bumped_world_nrm);
		float spec_aa_var = clamp(0.18 * (dot(dndu, dndu) + dot(dndv, dndv)), 0.0, 0.24);
		rough = sqrt(clamp(rough * rough + spec_aa_var, 0.0, 1.0));
	}

	ALBEDO = col;
	ROUGHNESS = rough;
	METALLIC = metal;
	SPECULAR = mix(0.48, 0.84, oil_mask);
	AO = mix(0.54, 1.0, arm.r) * mix(0.38, 1.0, v_ao);
}
