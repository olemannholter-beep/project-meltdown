shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

// Sector 84 Broad Ural/Siberian Massif & Dual-Layer Parallax Mountain Shader (Godot 4.7 Forward+)
// 100% Poly Haven 2K CC0 PBRs: triplanar tiger_rock dark terraced granite cliffs + 37-deg rotated snow_02
// wind-packed alpine ridges & concave snow-filled couloirs (COLOR.r = gully, COLOR.g = terraced cliff band).

uniform sampler2D snow_albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D snow_normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D snow_arm_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

uniform sampler2D rock_albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rock_normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rock_arm_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

uniform sampler2D noise_tex : hint_default_white, filter_linear_mipmap, repeat_enable;

uniform float snow_tile_m : hint_range(4.0, 128.0) = 28.0;
uniform float rock_tile_m : hint_range(4.0, 128.0) = 18.0;
uniform vec4 snow_tint : source_color = vec4(0.84, 0.90, 0.98, 1.0);
uniform vec4 rock_tint : source_color = vec4(0.24, 0.28, 0.34, 1.0);
uniform vec4 foothill_tint : source_color = vec4(0.095, 0.14, 0.15, 1.0);

// Dual-layer parallax atmospheric separation (0.0 for inner massifs, >0.0 for distant background range)
uniform float far_range_haze : hint_range(0.0, 1.0) = 0.0;
uniform vec4 far_haze_color : source_color = vec4(0.135, 0.205, 0.305, 1.0);
uniform float treeline_mist_height : hint_range(10.0, 160.0) = 68.0;
uniform float treeline_mist_strength : hint_range(0.0, 1.0) = 0.62;
uniform vec4 treeline_mist_color : source_color = vec4(0.145, 0.215, 0.320, 1.0);
uniform float east_glow_strength : hint_range(0.0, 1.0) = 0.34;
uniform float alert_tint : hint_range(0.0, 1.0) = 0.0;

varying vec3 v_world_pos;
varying vec3 v_world_norm;
varying vec3 v_mtn_data; // r = concave snow gully/couloir, g = terraced cliff band, b = layer tag

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_norm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	v_mtn_data = COLOR.rgb;
}

void fragment() {
	mat2 rot37 = mat2(vec2(0.7986355, 0.6018150), vec2(-0.6018150, 0.7986355));
	mat2 inv_rot37 = mat2(vec2(0.7986355, -0.6018150), vec2(0.6018150, 0.7986355));
	mat2 rot_m23 = mat2(vec2(0.9205049, -0.3907311), vec2(0.3907311, 0.9205049));

	vec4 n_mac = texture(noise_tex, (rot37 * v_world_pos.xz) * 0.0022 + vec2(0.13, -0.21));
	vec4 n_mid = texture(noise_tex, (rot_m23 * v_world_pos.xz) * 0.0095 + (n_mac.rg - 0.5) * 0.30 + vec2(0.31, -0.17));
	vec4 n_vert = texture(noise_tex, vec2((v_world_pos.x * 0.65 + v_world_pos.z * 0.76) * 0.0038, v_world_pos.y * 0.0145) + (n_mac.ba - 0.5) * 0.24);

	// Rotated domain-warped Poly Haven 2K snow_02 UVs (zero grid tiling across broad massifs)
	vec2 uv_s = (rot37 * v_world_pos.xz) / snow_tile_m + (n_mac.rg - 0.5) * 0.36;
	vec3 s_alb = texture(snow_albedo_tex, uv_s).rgb * snow_tint.rgb;
	vec2 s_nxy = inv_rot37 * (texture(snow_normal_tex, uv_s).xy * 2.0 - 1.0);
	vec3 s_nrm = normalize(vec3(s_nxy, sqrt(max(1.0 - dot(s_nxy, s_nxy), 0.04)))) * 0.5 + 0.5;
	vec3 s_arm = texture(snow_arm_tex, uv_s).rgb;

	// Dual-scale domain-warped triplanar Poly Haven 2K tiger_rock:
	// Macro ~70m geological strata sweeps eliminate distant tiling while 18m detail stays crisp near Tunnel No. 4!
	// Distant far-range mountains (>1km in haze) use a fast single-plane strata sample to save 4K bandwidth.
	vec3 bw = pow(abs(v_world_norm), vec3(4.5));
	bw /= max(bw.x + bw.y + bw.z, 0.0001);

	vec3 rp = v_world_pos;
	vec2 warp_r = (n_mac.rg - 0.5) * 0.44 + (n_vert.rg - 0.5) * 0.24;
	float mac_tile = rock_tile_m * 3.90;
	vec3 r_alb_raw;
	vec3 r_nrm_v;
	vec3 r_arm;
	if (far_range_haze > 0.40) {
		vec2 uv_far = (rot37 * rp.xz) / (mac_tile * 1.35) + warp_r * 0.6;
		r_alb_raw = texture(rock_albedo_tex, uv_far).rgb;
		r_nrm_v = vec3(0.0, 0.0, 1.0);
		r_arm = texture(rock_arm_tex, uv_far).rgb;
	} else {
		vec2 uv_rx_m = (rot_m23 * vec2(rp.z, rp.y * 1.24)) / mac_tile + warp_r;
		vec2 uv_ry_m = (rot37 * rp.xz) / (mac_tile * 1.15) - warp_r * 0.7;
		vec2 uv_rz_m = (rot_m23 * vec2(rp.x, rp.y * 1.24)) / mac_tile + warp_r.yx;

		vec3 r_alb_mac = vec3(0.0);
		vec3 r_nrm_mac_acc = vec3(0.0);
		vec3 r_arm_mac = vec3(0.0);
		if (bw.x > 0.02) {
			r_alb_mac += texture(rock_albedo_tex, uv_rx_m).rgb * bw.x;
			r_nrm_mac_acc += (texture(rock_normal_tex, uv_rx_m).rgb * 2.0 - 1.0) * bw.x;
			r_arm_mac += texture(rock_arm_tex, uv_rx_m).rgb * bw.x;
		}
		if (bw.y > 0.02) {
			r_alb_mac += texture(rock_albedo_tex, uv_ry_m).rgb * bw.y;
			r_nrm_mac_acc += (texture(rock_normal_tex, uv_ry_m).rgb * 2.0 - 1.0) * bw.y;
			r_arm_mac += texture(rock_arm_tex, uv_ry_m).rgb * bw.y;
		}
		if (bw.z > 0.02) {
			r_alb_mac += texture(rock_albedo_tex, uv_rz_m).rgb * bw.z;
			r_nrm_mac_acc += (texture(rock_normal_tex, uv_rz_m).rgb * 2.0 - 1.0) * bw.z;
			r_arm_mac += texture(rock_arm_tex, uv_rz_m).rgb * bw.z;
		}
		vec3 r_nrm_mac = (dot(r_nrm_mac_acc, r_nrm_mac_acc) > 1e-5) ? normalize(r_nrm_mac_acc) : vec3(0.0, 0.0, 1.0);

		float view_dist = length(VERTEX);
		float detail_w = (1.0 - smoothstep(115.0, 320.0, view_dist)) * 0.58;
		r_alb_raw = r_alb_mac;
		r_nrm_v = r_nrm_mac;
		r_arm = r_arm_mac;
		if (detail_w > 0.02) {
			vec2 uv_rx_d = vec2(rp.z, rp.y * 1.22 + rp.z * 0.14) / rock_tile_m + (n_mid.rg - 0.5) * 0.18;
			vec2 uv_ry_d = (rot37 * rp.xz) / (rock_tile_m * 1.15) + (n_mid.ba - 0.5) * 0.18;
			vec2 uv_rz_d = vec2(rp.x, rp.y * 1.22 - rp.x * 0.14) / rock_tile_m + (n_mid.gr - 0.5) * 0.18;
			vec3 r_alb_det = vec3(0.0);
			vec3 r_nrm_det_acc = vec3(0.0);
			vec3 r_arm_det = vec3(0.0);
			if (bw.x > 0.02) {
				r_alb_det += texture(rock_albedo_tex, uv_rx_d).rgb * bw.x;
				r_nrm_det_acc += (texture(rock_normal_tex, uv_rx_d).rgb * 2.0 - 1.0) * bw.x;
				r_arm_det += texture(rock_arm_tex, uv_rx_d).rgb * bw.x;
			}
			if (bw.y > 0.02) {
				r_alb_det += texture(rock_albedo_tex, uv_ry_d).rgb * bw.y;
				r_nrm_det_acc += (texture(rock_normal_tex, uv_ry_d).rgb * 2.0 - 1.0) * bw.y;
				r_arm_det += texture(rock_arm_tex, uv_ry_d).rgb * bw.y;
			}
			if (bw.z > 0.02) {
				r_alb_det += texture(rock_albedo_tex, uv_rz_d).rgb * bw.z;
				r_nrm_det_acc += (texture(rock_normal_tex, uv_rz_d).rgb * 2.0 - 1.0) * bw.z;
				r_arm_det += texture(rock_arm_tex, uv_rz_d).rgb * bw.z;
			}
			vec3 r_nrm_det = (dot(r_nrm_det_acc, r_nrm_det_acc) > 1e-5) ? normalize(r_nrm_det_acc) : r_nrm_mac;
			r_alb_raw = mix(r_alb_mac, r_alb_det, detail_w);
			r_nrm_v = normalize(mix(r_nrm_mac, r_nrm_det, detail_w));
			r_arm = mix(r_arm_mac, r_arm_det, detail_w);
		}
	}
	vec3 r_nrm = r_nrm_v * 0.5 + 0.5;

	// Dark sub-Arctic Ural/Siberian granite with non-periodic warped geological strata & fracture ledges (zero zebra stripes!)
	float r_luma = dot(r_alb_raw, vec3(0.299, 0.587, 0.114));
	vec3 granite_base = mix(vec3(r_luma), r_alb_raw, 0.34) * rock_tint.rgb * mix(0.74, 1.46, r_arm.r);
	vec4 n_strata = texture(noise_tex, vec2((v_world_pos.x * 0.52 - v_world_pos.z * 0.85) * 0.0028, v_world_pos.y * 0.016) + (n_mac.rg - 0.5) * 0.42);
	float strata_band = smoothstep(0.24, 0.78, n_strata.r * 0.54 + n_vert.r * 0.46);
	float fracture_seam = smoothstep(0.66, 0.90, n_vert.g * 0.50 + n_mid.g * 0.50);
	vec3 r_alb = granite_base * mix(0.64, 1.36, strata_band) * (1.0 - fracture_seam * 0.32);

	// High-contrast geological snow vs fractured striated tiger_rock cliff faces + bright concave snow couloirs!
	// Calibrated for broad Ural/Siberian massif slopes (ny ~ 0.80..0.96) so dark terraced granite cliff bands
	// carve boldly across massif flanks while concave couloirs & high benches stay bright wind-packed snow!
	float ny = clamp(v_world_norm.y, 0.0, 1.0);
	float elev = max(v_world_pos.y - 4.4, 0.0);
	float gully_chute = clamp(v_mtn_data.r, 0.0, 1.0);
	float cliff_terrace = clamp(v_mtn_data.g, 0.0, 1.0);

	float rock_micro = (r_arm.r - 0.5) * 0.30 + (r_nrm_v.y * 0.22) + (n_strata.g - 0.5) * 0.30;
	float ledge_strata = smoothstep(0.46, 0.84, strata_band) * 0.14;
	float alt_snow = smoothstep(48.0, 175.0, elev) * 0.10;
	// Mid-upper wind-scoured massif shoulders expose fractured granite ledges broken by rock strata (zero smooth blobs!)
	float scoured_escarpment = smoothstep(26.0, 105.0, elev) * (1.0 - smoothstep(0.945, 0.990, ny)) * smoothstep(0.38, 0.80, n_strata.r * 0.58 + n_vert.r * 0.42);
	float snow_score = ny + alt_snow + ledge_strata
		+ gully_chute * 0.44
		- cliff_terrace * 0.34
		- scoured_escarpment * 0.22
		+ rock_micro
		+ (n_mid.r - 0.5) * 0.32;
	float snow_mask = smoothstep(0.80, 0.92, snow_score);
	// Force concave snow-filled couloirs to cut crisply down steeper dark granite massif walls
	float couloir_snow = smoothstep(0.24, 0.60, gully_chute + (n_mid.b - 0.5) * 0.20) * smoothstep(18.0, 52.0, elev);
	snow_mask = max(snow_mask, couloir_snow * 0.96);

	// Pine-forested lower foothills (0..44m elevation) blending seamlessly into the LOD2 taiga belt
	float toe_suppress = smoothstep(8.0, 32.0, elev);
	snow_mask *= mix(0.28, 1.0, toe_suppress);
	float foothill_mask = (1.0 - smoothstep(16.0, 48.0, elev)) * (1.0 - far_range_haze * 0.75);
	float pine_dapple = smoothstep(0.30, 0.74, n_mid.g * 0.55 + n_mac.g * 0.45);
	vec3 foothill_col = mix(foothill_tint.rgb * (0.64 + 0.46 * n_mac.g), s_alb * 0.46, pine_dapple * 0.42);
	vec3 base_rock = mix(r_alb, foothill_col, foothill_mask * 0.72);

	vec3 snow_lit = s_alb * mix(0.86, 1.18, n_mac.r * 0.6 + couloir_snow * 0.4);
	vec3 col = mix(base_rock, snow_lit, snow_mask);
	vec3 nrm = mix(r_nrm, s_nrm, snow_mask);
	float rough = mix(clamp(r_arm.g, 0.66, 0.95), clamp(s_arm.g, 0.52, 0.84), snow_mask);
	float ao = mix(r_arm.r, s_arm.r, snow_mask);

	// Directional eastern RBMK warm sodium bounce (shifting sinister crimson during reactor redline!)
	float east_face = clamp(dot(normalize(vec2(v_world_pos.x + 648.0, v_world_pos.z + 110.0)), vec2(1.0, 0.0)), 0.0, 1.0);
	float east_rim = pow(east_face, 2.6) * smoothstep(18.0, 130.0, elev) * east_glow_strength;
	vec3 east_col = mix(vec3(0.56, 0.29, 0.10), vec3(0.76, 0.10, 0.07), clamp(alert_tint, 0.0, 1.0));
	vec3 east_tint = east_col * east_rim * (0.42 + 0.58 * snow_mask);

	// Moonlit alpine snow crest & couloir sheen vs deep dark granite faces (prevents blurry monochrome slopes!)
	float crest_snow = smoothstep(42.0, 175.0, elev) * snow_mask;
	float rock_chisel = smoothstep(36.0, 160.0, elev) * (1.0 - snow_mask) * smoothstep(0.24, 0.66, ny);
	col = mix(col, snow_tint.rgb * 1.18, crest_snow * 0.34);

	// Dual-layer parallax atmospheric winter haze separating taller distant range behind inner silhouettes
	float base_valley_mist = (1.0 - smoothstep(45.0, 290.0, elev)) * 0.38;
	float haze_amt = clamp(far_range_haze * (0.68 + base_valley_mist), 0.0, 0.88);
	col = mix(col, far_haze_color.rgb, haze_amt);

	// Treeline mountain-base atmospheric mist band so the forest horizon blends smoothly into the peaks
	float m_dist = length(VERTEX);
	float mist_dist_w = smoothstep(180.0, 720.0, m_dist);
	float mist_wave = (n_mac.g * 0.60 + n_mid.r * 0.40 - 0.5) * 28.0;
	float tl_band = 1.0 - smoothstep(4.0, treeline_mist_height + mist_wave, elev);
	float tl_mist = clamp(tl_band * treeline_mist_strength * mix(0.45, 1.0, mist_dist_w), 0.0, 0.82);
	vec3 tl_col = mix(treeline_mist_color.rgb, east_col * 0.42, clamp(east_rim * 0.65, 0.0, 0.55));
	col = mix(col, tl_col, tl_mist);

	vec3 em_base = snow_tint.rgb * (crest_snow * (0.185 + 0.070 * couloir_snow))
		+ vec3(0.22, 0.30, 0.42) * ((rock_chisel * 0.058) + (1.0 - snow_mask) * smoothstep(14.0, 75.0, elev) * 0.025)
		+ east_tint;
	vec3 em_far = far_haze_color.rgb * (0.16 * far_range_haze) + snow_tint.rgb * (crest_snow * far_range_haze * 0.14) + east_tint * 0.65;

	ALBEDO = col;
	EMISSION = mix(em_base, em_far, far_range_haze * 0.72) + tl_col * (tl_mist * 0.32);
	NORMAL_MAP = nrm;
	NORMAL_MAP_DEPTH = mix(1.62, 0.92, snow_mask) * (1.0 - far_range_haze * 0.45);
	AO = ao;
	ROUGHNESS = clamp(rough, 0.50, 0.96);
	METALLIC = 0.0;
	SPECULAR = mix(0.26, 0.48, snow_mask) * (1.0 - far_range_haze * 0.5);
}
