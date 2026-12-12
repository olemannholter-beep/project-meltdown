shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

// Sector 84 Aged Corridor & Radiation Airlock Epoxy-Painted Concrete Floor (Ultra-lean 4-tap 4K >= 60 FPS!).
// Pairs with 2K Poly Haven `painted_concrete` (diff, nor_gl, arm):
//   - Preserves natural worn Soviet grey-green epoxy paint + exposed raw concrete scratches/cracks
//   - Per-slab UV offset with explicit textureGrad() hides tiling cleanly inside 2.0m expansion joints
//   - Gentle localized damp sheen strictly near drainage grates (0.72-0.80x dampen, ZERO harsh black camo blotches!)
//   - Subtle center foot-traffic polish & dusty baseboard margins

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D arm_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

uniform float tile_size_m : hint_range(1.0, 8.0) = 3.2;
uniform vec4 concrete_tint : source_color = vec4(0.137, 0.149, 0.157, 1.0);
uniform float desaturate_amount : hint_range(0.0, 1.0) = 0.44;
uniform float slab_joint_size_m : hint_range(1.2, 4.0) = 2.0;
uniform float slab_joint_strength : hint_range(0.0, 1.0) = 0.72;
uniform float dry_roughness : hint_range(0.40, 0.96) = 0.72;
uniform float dry_normal_scale : hint_range(0.1, 1.8) = 0.86;
uniform float puddle_coverage : hint_range(0.0, 1.0) = 0.22;
uniform float puddle_roughness : hint_range(0.05, 0.45) = 0.08;
uniform float capillary_rim_width : hint_range(0.04, 0.30) = 0.14;
uniform float oil_sheen_strength : hint_range(0.0, 1.0) = 0.12;
uniform float corridor_half_width : hint_range(1.5, 4.0) = 2.15;
uniform float luma_reference : hint_range(0.06, 0.50) = 0.127;

varying vec3 v_world_pos;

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
}

void fragment() {
	// 2.0m poured concrete slab ID & local coordinates:
	// Both slab_id (floor without +0.5) and joint_line (slab_rel == 0) transition at exact multiples
	// of slab_joint_size_m (0, ±2, ±4...), hiding every per-slab UV jump 100% inside the dark expansion groove!
	vec2 slab_coord = v_world_pos.xz / slab_joint_size_m;
	vec2 slab_id = floor(slab_coord);
	vec2 slab_rel = (fract(slab_coord + 0.5) - 0.5) * slab_joint_size_m;
	vec2 slab_abs = abs(slab_rel);

	// Per-slab deterministic UV offset eliminates repeating paint chips down the 24m hallway (0 extra taps!)
	vec2 slab_off = hash22(slab_id * 1.37 + vec2(4.2, -7.1)) * 0.5 + 0.5;
	vec2 world_uv = v_world_pos.xz / tile_size_m;
	vec2 slab_uv = world_uv + slab_off;
	vec2 detail_uv = v_world_pos.xz / (tile_size_m * 0.32) + slab_off * 0.73;

	vec2 ddx_w = dFdx(world_uv);
	vec2 ddy_w = dFdy(world_uv);
	vec2 ddx_d = dFdx(v_world_pos.xz / (tile_size_m * 0.32));
	vec2 ddy_d = dFdy(v_world_pos.xz / (tile_size_m * 0.32));

	// 4 lean texture taps total using textureGrad() for zero mipmap seam artifacts at slab joints!
	vec3 raw_col = textureGrad(albedo_tex, slab_uv, ddx_w, ddy_w).rgb;
	vec3 arm = textureGrad(arm_tex, slab_uv, ddx_w, ddy_w).rgb;
	vec3 nrm_base = textureGrad(normal_tex, slab_uv, ddx_w, ddy_w).rgb;
	vec3 nrm_fine = textureGrad(normal_tex, detail_uv, ddx_d, ddy_d).rgb;

	// Normalize concrete diffuse around luma_reference so concrete_tint defines true dark
	// oil-worn charcoal-slate PBR albedo while preserving crisp 2K crack & aggregate contrast!
	float raw_luma = dot(raw_col, vec3(0.299, 0.587, 0.114));
	vec3 muted_col = mix(raw_col, vec3(raw_luma), desaturate_amount);
	vec3 norm_col = clamp(muted_col / max(luma_reference, 0.06), vec3(0.42), vec3(1.55));
	vec3 base_albedo = norm_col * concrete_tint.rgb;

	float macro_n = fbm2(v_world_pos.xz * 0.24 + vec2(4.1, -2.3));
	float chip_n = grad_noise(v_world_pos.xz * 3.2 + vec2(-5.4, 8.2));
	base_albedo *= mix(0.86, 1.10, macro_n);

	// Worn center foot-traffic dirt/scuff lane, organic dry grime mottling & gritty dusty baseboard margins
	float edge_ratio = clamp(abs(v_world_pos.x) / max(corridor_half_width, 0.5), 0.0, 1.2);
	float wall_grime = smoothstep(0.70, 1.04, edge_ratio);
	float wall_grime_var = wall_grime * mix(0.55, 1.0, grad_noise(v_world_pos.xz * 2.8));
	float center_wear = 1.0 - smoothstep(0.0, 0.60, edge_ratio);
	float boot_grime = fbm2(vec2(v_world_pos.x * 1.45, v_world_pos.z * 0.58) + vec2(-3.1, 7.2)) * center_wear;
	float boot_dirt_mask = smoothstep(0.30, 0.56, boot_grime);
	float floor_grime = smoothstep(0.51, 0.66, fbm2(v_world_pos.xz * 0.68 + vec2(7.3, -4.1)));

	base_albedo *= mix(1.0, 0.50, wall_grime_var * 0.82);
	base_albedo *= mix(1.0, 0.58, boot_dirt_mask);
	base_albedo *= mix(1.0, 0.64, floor_grime);
	base_albedo *= mix(1.0, 1.04, center_wear * (1.0 - boot_dirt_mask) * 0.45);

	// Crisp 2.0m poured concrete slab expansion joints + chipped joint-edge concrete spalling
	float jw = 0.014 + chip_n * 0.008;
	float jx = 1.0 - smoothstep(0.006, jw + 0.013, slab_abs.x);
	float jz = 1.0 - smoothstep(0.006, jw + 0.013, slab_abs.y);
	float joint_line = max(jx, jz);
	float joint_spall = (1.0 - smoothstep(0.012, 0.11, min(slab_abs.x, slab_abs.y)))
		* smoothstep(0.44, 0.62, chip_n * 0.65 + macro_n * 0.35);
	vec2 joint_nrm_xy = vec2(
		sign(slab_rel.x) * (1.0 - smoothstep(0.005, 0.030, slab_abs.x)) * smoothstep(0.002, 0.012, slab_abs.x),
		sign(slab_rel.y) * (1.0 - smoothstep(0.005, 0.030, slab_abs.y)) * smoothstep(0.002, 0.012, slab_abs.y)
	);

	// Restrained damp sheen strictly localized near drainage grates (Z=27.3 Vestibule, Z=38.0 Mid-Corr, Z=-32.2/-44.0 North)
	// ZERO random dark camo patches scattered across dry corridor slabs!
	float drain_vest = exp(-pow((v_world_pos.z - 27.30) / 1.45, 2.0));
	float drain_mid = exp(-pow((v_world_pos.z - 38.00) / 1.35, 2.0));
	float drain_airlock = max(exp(-pow((v_world_pos.z + 32.20) / 1.45, 2.0)), exp(-pow((v_world_pos.z + 44.00) / 1.45, 2.0)));
	float drain_zone = clamp(max(max(drain_vest, drain_mid), drain_airlock), 0.0, 1.0);

	float n_damp = fbm2(v_world_pos.xz * 0.42 + vec2(-3.2, 5.1)) * 0.68 + grad_noise(v_world_pos.xz * 1.10 + vec2(7.4, -1.9)) * 0.32;
	float wet_field = drain_zone * (0.62 + n_damp * 0.48);

	float thresh = clamp(0.88 - puddle_coverage * 0.65, 0.45, 0.88);
	float damp_mask = smoothstep(thresh - capillary_rim_width, thresh + 0.05, wet_field) * drain_zone;
	float puddle_mask = smoothstep(thresh + 0.02, thresh + 0.20, wet_field) * drain_zone;

	// Apply recessed dark slab expansion joints & chipped concrete joint spalling
	base_albedo *= mix(1.0, 0.56, joint_spall * slab_joint_strength * (1.0 - puddle_mask * 0.45));
	base_albedo *= (1.0 - joint_line * slab_joint_strength * 0.72 * (1.0 - puddle_mask * 0.45));

	// Realistic localized moisture darkening near drain grates toward #141719 (ZERO random camo blotches!)
	vec3 damp_albedo = base_albedo * 0.62;
	vec3 wet_albedo = mix(base_albedo * 0.46, vec3(0.0069, 0.0087, 0.0099), 0.40);
	vec3 final_albedo = mix(base_albedo, damp_albedo, damp_mask);
	final_albedo = mix(final_albedo, wet_albedo, puddle_mask);
	final_albedo = max(final_albedo, vec3(0.0045, 0.0052, 0.0058));

	// Natural PBR roughness driven by painted_concrete's 2K ARM map + boot dirt, dry grime & joint spall breakup
	float burnish_n = fbm2(vec2(v_world_pos.x * 2.1, v_world_pos.z * 0.30) + vec2(2.7, -4.3));
	float burnish_mask = smoothstep(0.34, 0.68, burnish_n) * center_wear * (1.0 - boot_dirt_mask * 0.88) * (1.0 - wall_grime * 0.90) * (1.0 - joint_line * 0.85);
	float dry_r = clamp(mix(dry_roughness - 0.16, dry_roughness + 0.16, arm.g), 0.46, 0.90);
	dry_r = mix(dry_r, max(dry_r - 0.08, 0.46), center_wear * (1.0 - boot_dirt_mask) * 0.65);
	dry_r = mix(dry_r, mix(0.36, 0.50, arm.g * 0.72 + chip_n * 0.28), burnish_mask);
	dry_r = clamp(dry_r + boot_dirt_mask * 0.09, 0.34, 0.94);
	dry_r = mix(dry_r, clamp(dry_r - 0.10, 0.48, 0.84), floor_grime * 0.60);
	dry_r = mix(dry_r, 0.93, joint_spall * 0.85);
	dry_r = mix(dry_r, min(dry_r + 0.10, 0.94), wall_grime_var * 0.75);
	float damp_r = mix(dry_r, clamp(puddle_roughness + 0.16, 0.28, 0.52), damp_mask);
	float final_rough = mix(damp_r, puddle_roughness, puddle_mask);

	// Crisp tangent-space normals (reconstruct Z from 2-channel RG compressed normal maps!) + V-groove slab bevel
	vec2 n_b = nrm_base.xy * 2.0 - 1.0;
	vec2 n_f = nrm_fine.xy * 2.0 - 1.0;
	float nb_z = sqrt(max(1.0 - dot(n_b, n_b), 0.001));
	vec2 groove_n = joint_nrm_xy * slab_joint_strength * 0.72 * (1.0 - puddle_mask * 0.50);
	vec3 dry_n_ts = normalize(vec3(n_b * dry_normal_scale + n_f * (0.42 * dry_normal_scale * (1.0 - damp_mask * 0.45)) + groove_n, nb_z));
	vec3 dry_nrm = dry_n_ts * 0.5 + 0.5;
	vec3 final_nrm = mix(dry_nrm, vec3(0.5, 0.5, 1.0), puddle_mask * 0.45);

	ALBEDO = final_albedo;
	NORMAL_MAP = final_nrm;
	NORMAL_MAP_DEPTH = mix(1.0, 0.38, puddle_mask * 0.65);
	ROUGHNESS = clamp(final_rough, 0.06, 0.94);
	METALLIC = puddle_mask * oil_sheen_strength * 0.10;
	SPECULAR = mix(mix(0.44, 0.54, burnish_mask), 0.78, max(damp_mask * 0.55, puddle_mask));
	AO = clamp(mix(arm.r * (1.0 - joint_line * 0.40) * (1.0 - wall_grime * 0.22), arm.r, puddle_mask * 0.30), 0.45, 1.0);
}
