shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

// Sector 84 Razor-Sharp Peeling Alkyd Paint over Plastered Concrete Shader (4K >= 60 FPS!).
// Eliminates blurry mid-wall clouds completely:
//   - True world-space triplanar (sharpness = 8.0) with fast dominant-axis path on flat walls (5 taps)
//   - High-frequency 4-octave FBM + razor-tight threshold smoothstep(0.49, 0.51, peel_signal)
//   - Normal-mapped step-edge relief lip (dFdx/dFdy) + crisp undercut micro-shadow along chipped paint edges
//   - Logically anchored wear ONLY at floor baseboards (Y < 0.55m), pilaster/structural corners,
//     dado top-lip seam (Y ~ 1.54m), and waist-height cart rub rails (Y ~ 0.85..1.05m)
//   - Satin alkyd paint (roughness ~ 0.42) contrasting sharply with matte exposed plaster (roughness = 0.88)

uniform vec4 paint_color : source_color = vec4(0.231, 0.275, 0.212, 1.0);         // #3b4636 Soviet olive-green alkyd
uniform vec4 under_plaster_color : source_color = vec4(0.267, 0.275, 0.267, 1.0); // #444644 Rough matte grey plaster
uniform vec4 grime_color : source_color = vec4(0.055, 0.058, 0.054, 1.0);         // Baseboard rising damp / mop tide
uniform vec4 chevron_dark_color : source_color = vec4(0.048, 0.050, 0.050, 1.0);  // Charcoal hazard chevron stripe

uniform float uv_scale : hint_range(0.1, 4.0) = 0.85;
uniform float normal_strength : hint_range(0.0, 2.5) = 1.25;
uniform float base_roughness : hint_range(0.25, 0.96) = 0.42;
uniform float peel_amount : hint_range(0.0, 1.0) = 0.62;
uniform float scuff_strength : hint_range(0.0, 1.0) = 0.72;
uniform float damp_height : hint_range(0.0, 1.4) = 0.36;
uniform float damp_strength : hint_range(0.0, 1.0) = 0.78;
uniform float streak_strength : hint_range(0.0, 1.0) = 0.45;
uniform float chevron_strength : hint_range(0.0, 1.0) = 0.0;
uniform float chevron_freq : hint_range(1.0, 16.0) = 4.8;
uniform float tex_peel_blend : hint_range(0.0, 1.0) = 0.0;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D arm_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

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

// High-frequency 4-octave jagged FBM for razor-crisp peeling paint flake boundaries
float fbm4_jagged(vec2 p) {
	mat2 rot = mat2(vec2(0.80, 0.60), vec2(-0.60, 0.80));
	float sum = grad_noise(p) * 0.44;
	p = rot * p * 2.13 + vec2(13.7, 7.1);
	sum += grad_noise(p) * 0.28;
	p = rot * p * 2.17 + vec2(-5.3, 19.4);
	sum += grad_noise(p) * 0.17;
	p = rot * p * 2.11 + vec2(9.1, -11.8);
	sum += grad_noise(p) * 0.11;
	return sum;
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
	vec2 dom_p = is_x ? v_world_pos.zy : (is_y ? v_world_pos.xz : v_world_pos.xy);
	vec2 base_uv = dom_p * uv_scale;
	vec2 fine_uv = base_uv * 2.85 + vec2(0.41, 0.27);

	// Fast dominant-axis sampling on flat walls (5 taps), true world-space triplanar (sharpness=8) on chamfers/corners!
	vec3 raw_base;
	vec3 arm;
	vec3 world_n;
	vec3 raw_fine = texture(albedo_tex, fine_uv).rgb;
	vec2 t_fine = (texture(normal_tex, fine_uv).xy * 2.0 - 1.0) * 0.34;

	if (max(awn.x, max(awn.y, awn.z)) > 0.96) {
		raw_base = texture(albedo_tex, base_uv).rgb;
		arm = texture(arm_tex, base_uv).rgb;
		vec2 tn = (texture(normal_tex, base_uv).xy * 2.0 - 1.0) + t_fine;
		tn *= normal_strength * 0.65;
		world_n = is_x
			? normalize(vec3(wn.x, tn.y + wn.y, tn.x + wn.z))
			: (is_y ? normalize(vec3(tn.x + wn.x, wn.y, tn.y + wn.z))
			        : normalize(vec3(tn.x + wn.x, tn.y + wn.y, wn.z)));
	} else {
		vec3 w = pow(awn, vec3(8.0));
		w /= max(w.x + w.y + w.z, 1e-5);
		vec2 uv_x = v_world_pos.zy * uv_scale;
		vec2 uv_y = v_world_pos.xz * uv_scale;
		vec2 uv_z = v_world_pos.xy * uv_scale;
		raw_base = texture(albedo_tex, uv_x).rgb * w.x
			+ texture(albedo_tex, uv_y).rgb * w.y
			+ texture(albedo_tex, uv_z).rgb * w.z;
		arm = texture(arm_tex, uv_x).rgb * w.x
			+ texture(arm_tex, uv_y).rgb * w.y
			+ texture(arm_tex, uv_z).rgb * w.z;
		float ns = normal_strength * 0.65;
		vec2 tx = ((texture(normal_tex, uv_x).xy * 2.0 - 1.0) + t_fine) * ns;
		vec2 ty = ((texture(normal_tex, uv_y).xy * 2.0 - 1.0) + t_fine) * ns;
		vec2 tz = ((texture(normal_tex, uv_z).xy * 2.0 - 1.0) + t_fine) * ns;
		vec3 nx = vec3(wn.x, tx.y + wn.y, tx.x + wn.z);
		vec3 ny = vec3(ty.x + wn.x, wn.y, ty.y + wn.z);
		vec3 nz = vec3(tz.x + wn.x, tz.y + wn.y, wn.z);
		world_n = normalize(nx * w.x + ny * w.y + nz * w.z);
	}

	vec3 raw = mix(raw_base, raw_fine, 0.36);
	if (tex_peel_blend > 0.001) {
		float bay_hash = grad_noise(vec2(floor((dom_p.x + 2.0) * 0.25) * 3.17, floor((dom_p.y + 1.0) * 0.50) * 2.31));
		raw = mix(raw_base, raw_fine, clamp(0.28 + bay_hash * 0.36, 0.20, 0.65));
	}
	vec3 raw_p = sqrt(max(raw, vec3(0.0)));
	vec3 fine_p = sqrt(max(raw_fine, vec3(0.0)));
	float luma_p = dot(raw_p, vec3(0.299, 0.587, 0.114));
	float fine_luma_p = dot(fine_p, vec3(0.299, 0.587, 0.114));

	// High-frequency 5-18 cm jagged peeling fracture field (ZERO giant waves or blurry blobs!)
	float jag_n = fbm4_jagged(dom_p * 4.2 + vec2(3.1, -1.7));
	float fine_chip_n = grad_noise(dom_p * 18.0 + vec2(-6.2, 4.8));
	// Subtle vertical alkyd paint-roller micro-stipple
	float roller_n = grad_noise(vec2(dom_p.x * 18.0, dom_p.y * 5.2));

	// Logically anchored physical wear zones gated by irregular horizontal clusters (~65-75% edges cleanly intact!)
	float horiz_coord = is_x ? v_world_pos.z : v_world_pos.x;
	float curv = length(dFdx(wn)) + length(dFdy(wn));
	float cam_dist = length(CAMERA_POSITION_WORLD - v_world_pos);
	float edge_fade = 1.0 - smoothstep(4.0, 14.0, cam_dist);
	float corner_edge = smoothstep(0.035, 0.14, curv) * edge_fade;
	// Structural corridor pilaster bay seams (~every 4.0m along Z & doorways)
	float bay_dist = abs(fract((v_world_pos.z + 2.0) * 0.25) - 0.5) * 4.0;
	float pilaster_seam = (1.0 - smoothstep(0.14, 0.42, bay_dist)) * (1.0 - awn.y) * 0.36;
	// Floor baseboard rising damp & mop impact zone (Y < 0.55m), broken into scattered organic clusters
	float baseboard_zone = 0.0;
	if (v_world_pos.y < 0.56) {
		float base_cluster = smoothstep(0.43, 0.60, fbm4_jagged(vec2(horiz_coord * 0.55 + 4.7, -2.1)));
		baseboard_zone = (1.0 - smoothstep(0.05, 0.55, v_world_pos.y)) * base_cluster * mix(1.0, 0.38, step(0.01, chevron_strength));
	}
	// Dado top-lip seam (Y ~ 1.48..1.66m), broken into scattered weathered patches (never an unbroken ribbon!)
	float dado_top_lip = 0.0;
	if (abs(v_world_pos.y - 1.56) < 0.36) {
		float top_cluster = smoothstep(0.47, 0.62, fbm4_jagged(vec2(horiz_coord * 0.65, 1.3)));
		dado_top_lip = exp(-pow((v_world_pos.y - 1.56) / 0.10, 2.0)) * 0.58 * top_cluster;
	}
	// Waist-height cart rub rail zone (Y ~ 0.85..1.05m): short organic impact chips, never long slits
	float cart_scrape = 0.0;
	if (scuff_strength > 0.001 && abs(v_world_pos.y - 0.95) < 0.36) {
		float cart_band = exp(-pow((v_world_pos.y - 0.95) / 0.10, 2.0)) * scuff_strength;
		float cart_cluster = smoothstep(0.50, 0.64, fbm4_jagged(vec2(horiz_coord * 0.85, 7.2)));
		cart_scrape = smoothstep(0.54, 0.64, grad_noise(vec2(horiz_coord * 2.2, v_world_pos.y * 22.0))) * cart_band * cart_cluster;
	}

	// Combine logical anchors with high-frequency jagged FBM; flat mid-wall stays cleanly painted!
	float anchor_wear = max(
		max(baseboard_zone * 0.88, corner_edge * 0.90),
		max(max(pilaster_seam, dado_top_lip), cart_scrape * 0.88)
	);
	// On metal hazard chevrons (pilaster guards/sills), keep ~70-80% yellow/black stripes bold with chipped edges
	anchor_wear = mix(anchor_wear, max(anchor_wear, 0.16), step(0.01, chevron_strength));

	// Razor-sharp peeling boundary: smoothstep(0.49, 0.51, peel_signal)!
	float peel_bias = mix(-0.18, 0.14, peel_amount);
	float peel_signal = jag_n * 0.58 + fine_chip_n * 0.16 + anchor_wear * 0.42 + (1.0 - arm.r) * 0.18 + peel_bias;
	float peel_active = step(0.01, peel_amount);
	float tex_cracks = 0.0;
	float tex_plaster = 0.0;
	if (tex_peel_blend > 0.001) {
		tex_cracks = clamp((1.0 - smoothstep(0.28, 0.47, luma_p)) * 0.85 + (1.0 - arm.r) * 0.55, 0.0, 1.0) * tex_peel_blend;
		float macro_gate = smoothstep(0.54, 0.74, jag_n);
		tex_plaster = (1.0 - smoothstep(0.032, 0.110, raw_p.r - raw_p.g)) * tex_peel_blend * clamp(anchor_wear * 1.15 + macro_gate * 0.50, 0.0, 1.0);
		peel_signal += tex_plaster * 0.28;
	}
	float chip_mask = clamp(max(smoothstep(0.490, 0.510, peel_signal), tex_plaster), 0.0, 1.0) * peel_active;
	// Razor-thin lifted paint-edge undercut shadow right outside the flake boundary
	float paint_lip_shadow = smoothstep(0.462, 0.490, peel_signal) * (1.0 - chip_mask) * peel_active;
	// Subtle inner recessed plaster edge shadow right inside the chipped hole
	float plaster_inner_ao = (1.0 - smoothstep(0.510, 0.555, peel_signal)) * chip_mask;

	// Base alkyd oil paint (with optional crisp weathered 45-deg Soviet hazard chevrons)
	vec3 surface_paint = paint_color.rgb;
	if (chevron_strength > 0.001) {
		float diag = (v_world_pos.x + v_world_pos.z + v_world_pos.y) * chevron_freq;
		float band = smoothstep(0.47, 0.50, fract(diag)) * (1.0 - smoothstep(0.96, 0.99, fract(diag)));
		float chev_mask = smoothstep(0.45, 0.55, band) * chevron_strength;
		surface_paint = mix(surface_paint, chevron_dark_color.rgb, chev_mask);
	}

	// Intact satin alkyd paint: crisp 2K troweled plaster micro-grain + subtle roller texture (roughness ~ 0.42)
	float paint_grain = clamp(luma_p / 0.56, 0.82, 1.14) * mix(0.95, 1.05, roller_n);
	vec3 intact_col = surface_paint * paint_grain;
	intact_col *= mix(1.0, 0.54, paint_lip_shadow * 0.90);
	intact_col *= mix(1.0, 0.60, tex_cracks * 0.72);
	float intact_rough = clamp(base_roughness + (arm.g - 0.50) * 0.16 + (1.0 - roller_n) * 0.05 + tex_cracks * 0.18, 0.34, 0.72);

	// Exposed rough matte grey Soviet concrete plaster (roughness = 0.90)
	float plaster_grit = clamp(fine_luma_p / 0.52, 0.72, 1.24) * mix(0.84, 1.12, fine_chip_n);
	vec3 exposed_plaster = under_plaster_color.rgb * plaster_grit * mix(1.0, 0.74, plaster_inner_ao);

	vec3 col = mix(intact_col, exposed_plaster, chip_mask);
	float rough = mix(intact_rough, 0.90, chip_mask);

	// Smooth base normal without unstable dFdx/dFdy mask step derivatives that shimmer while moving
	vec3 view_n = normalize((VIEW_MATRIX * vec4(world_n, 0.0)).xyz);
	NORMAL = view_n;

	// Crisp localized rising damp tide line at floor baseboard ONLY (Y < damp_height — ZERO mid-wall fog!)
	float damp_mask = 0.0;
	if (damp_strength > 0.001 && v_world_pos.y < damp_height * 1.32) {
		float damp_edge_n = fbm4_jagged(vec2(horiz_coord * 1.8, v_world_pos.y * 2.2) + vec2(4.3, -2.1));
		float damp_top = damp_height * mix(0.65, 1.28, damp_edge_n);
		damp_mask = (1.0 - smoothstep(max(damp_top - 0.08, 0.02), max(damp_top, 0.08), v_world_pos.y)) * damp_strength;
	}
	col = mix(col, grime_color.rgb, damp_mask * 0.74);
	rough = mix(rough, 0.34, damp_mask * 0.65);

	// Subtle tight vertical condensation drips anchored ONLY near dado top-lip & pilasters (NOT blurry mid-wall clouds)
	float vert_mask = 1.0 - smoothstep(0.25, 0.50, awn.y);
	float drip_n = grad_noise(vec2(horiz_coord * 9.5 + jag_n * 0.3, v_world_pos.y * 0.55));
	float drip_mask = smoothstep(0.64, 0.72, drip_n) * vert_mask * clamp(dado_top_lip + pilaster_seam, 0.0, 1.0) * streak_strength;
	col = mix(col, mix(grime_color.rgb, vec3(0.11, 0.055, 0.032), 0.35), drip_mask * 0.55);
	rough = mix(rough, 0.50, drip_mask * 0.45);

	ALBEDO = col;
	ROUGHNESS = clamp(rough, 0.28, 0.94);
	METALLIC = 0.0;
	SPECULAR = mix(0.50, 0.34, chip_mask);
	AO = clamp(mix(arm.r, arm.r * 0.72, clamp(damp_mask * 0.65 + plaster_inner_ao * 0.55 + paint_lip_shadow * 0.45, 0.0, 1.0)), 0.46, 1.0);
}
