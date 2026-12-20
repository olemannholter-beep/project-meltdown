shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D arm_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D puddle_noise_tex : hint_default_white, filter_linear_mipmap, repeat_enable;

uniform float tile_size_m : hint_range(0.5, 16.0) = 4.2;
uniform vec4 concrete_tint : source_color = vec4(0.137, 0.149, 0.157, 1.0);

uniform float dry_roughness : hint_range(0.5, 1.0) = 0.86;
uniform float dry_normal_scale : hint_range(0.1, 1.5) = 0.56;
uniform float puddle_roughness : hint_range(0.01, 0.25) = 0.05;
uniform float puddle_coverage : hint_range(0.0, 1.0) = 0.44;
uniform float puddle_edge_softness : hint_range(0.02, 0.30) = 0.14;
uniform float puddle_scale : hint_range(0.03, 0.6) = 0.145;
uniform float slab_joint_size_m : hint_range(1.5, 6.0) = 3.0;
uniform float slab_joint_strength : hint_range(0.0, 1.0) = 0.62;
uniform float capillary_rim_width : hint_range(0.04, 0.32) = 0.16;
uniform float oil_sheen_strength : hint_range(0.0, 1.0) = 0.55;
uniform float ripple_strength : hint_range(0.0, 1.0) = 0.52;
uniform float walkway_stripe_strength : hint_range(0.0, 1.0) = 0.78;

varying vec3 v_world_pos;

vec2 compute_drip_ripple_grad(vec2 xz, vec2 center, float t, float phase, float radius_max) {
	vec2 d = xz - center;
	float dist = length(d);
	if (dist > radius_max || dist < 0.004) {
		return vec2(0.0);
	}
	// Repeating droplet burst cycle (~2.2s period) with expanding damped concentric micro-rings
	float cycle = fract(t * 0.45 + phase);
	float front_r = cycle * radius_max * 1.15;
	float env_front = exp(-abs(dist - front_r) * 5.2);
	float env_radial = exp(-dist * 1.85) * (1.0 - smoothstep(radius_max * 0.65, radius_max, dist));
	float env_fade = (1.0 - cycle) * smoothstep(0.0, 0.06, cycle);
	float wave = cos(dist * 46.0 - t * 14.0 + phase * 6.28318);
	float amp = wave * env_radial * (0.35 + 0.65 * env_front) * env_fade;
	return (d / dist) * amp;
}

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 world_uv = v_world_pos.xz / tile_size_m;
	vec2 detail_uv = v_world_pos.xz / (tile_size_m * 0.36);

	// Desaturate hangar concrete with dual-scale fine aggregate detail, normalized around its linear mean (~0.026)
	// so concrete_tint (#232628) drives true dark oil-stained charcoal-slate PBR albedo with full 2K micro-contrast!
	vec3 raw_col = mix(texture(albedo_tex, world_uv).rgb, texture(albedo_tex, detail_uv + vec2(0.37, 0.61)).rgb, 0.34);
	float luma = dot(raw_col, vec3(0.299, 0.587, 0.114));
	vec3 base_albedo = vec3(clamp(luma / 0.026, 0.62, 1.38)) * concrete_tint.rgb;

	vec3 arm = texture(arm_tex, world_uv).rgb;
	vec3 nrm_base = texture(normal_tex, world_uv).rgb;
	vec3 nrm_fine = texture(normal_tex, detail_uv + vec2(0.37, 0.61)).rgb;

	// Pre-baked 512x512 seamless RGBA8 noise taps replacing 17 per-pixel grad_noise() calls!
	vec4 pn_lo = texture(puddle_noise_tex, v_world_pos.xz * (puddle_scale * 0.25) + vec2(0.15, -0.35));
	vec4 pn_hi = texture(puddle_noise_tex, v_world_pos.xz * 0.19 + vec2(0.37, 0.61));
	float macro_grime = pn_lo.b;
	float chip_noise = pn_hi.a;
	base_albedo *= mix(0.80, 1.12, macro_grime);

	vec2 slab_rel = (fract(v_world_pos.xz / slab_joint_size_m + 0.5) - 0.5) * slab_joint_size_m;
	vec2 slab_abs = abs(slab_rel);
	float joint_w_x = 0.018 + chip_noise * 0.012;
	float joint_w_z = 0.018 + chip_noise * 0.012;
	float jx = 1.0 - smoothstep(0.009, joint_w_x + 0.016, slab_abs.x);
	float jz = 1.0 - smoothstep(0.009, joint_w_z + 0.016, slab_abs.y);
	float joint_line = max(jx, jz);
	// Subtle V-groove tangent normal tilt along slab edges
	vec2 joint_nrm_xy = vec2(
		sign(slab_rel.x) * (1.0 - smoothstep(0.006, 0.036, slab_abs.x)) * smoothstep(0.002, 0.014, slab_abs.x),
		sign(slab_rel.y) * (1.0 - smoothstep(0.006, 0.036, slab_abs.y)) * smoothstep(0.002, 0.014, slab_abs.y)
	);

	// Chipped & faded Soviet safety-yellow walkway border stripes framing the entry apron & side operator aisles
	float ax_abs = abs(v_world_pos.x);
	float aisle_in_z = smoothstep(-25.5, -24.5, v_world_pos.z) * (1.0 - smoothstep(21.6, 22.0, v_world_pos.z));
	float stripe_inner = (1.0 - smoothstep(0.048, 0.068, abs(ax_abs - 4.42))) * aisle_in_z;
	float stripe_outer = (1.0 - smoothstep(0.048, 0.068, abs(ax_abs - 6.62))) * aisle_in_z;
	float apron_z_band = smoothstep(16.2, 16.6, v_world_pos.z) * (1.0 - smoothstep(21.6, 21.95, v_world_pos.z));
	float apron_side_stripes = (1.0 - smoothstep(0.052, 0.072, abs(ax_abs - 3.65))) * apron_z_band;
	float apron_cross_n = (1.0 - smoothstep(0.052, 0.072, abs(v_world_pos.z - 17.55))) * (1.0 - smoothstep(3.65, 3.78, ax_abs));
	float apron_cross_s = (1.0 - smoothstep(0.052, 0.072, abs(v_world_pos.z - 21.72))) * (1.0 - smoothstep(5.40, 5.58, ax_abs));
	float raw_stripe = clamp(max(max(stripe_inner, stripe_outer), max(apron_side_stripes, max(apron_cross_n, apron_cross_s))), 0.0, 1.0);
	// Seamless domain-warped world-space FBM puddle contours from baked noise texture
	float n_large = pn_lo.r;
	float n_medium = pn_lo.g;

	// Enrich dry concrete slab micro-contrast, 3.0m joint spalling & mottled industrial soot/oil staining
	float dry_fine_n = pn_hi.b;
	float dry_soot_stain = smoothstep(0.50, 0.65, n_large * 0.65 + dry_fine_n * 0.35);
	float joint_spall = (1.0 - smoothstep(0.015, 0.11, min(slab_abs.x, slab_abs.y)))
		* smoothstep(0.44, 0.62, chip_noise * 0.65 + macro_grime * 0.35);
	base_albedo *= mix(0.68, 1.14, arm.r) * mix(0.84, 1.14, n_large * 0.6 + dry_fine_n * 0.4);
	base_albedo *= mix(1.0, 0.60, dry_soot_stain);
	base_albedo *= mix(1.0, 0.58, joint_spall * slab_joint_strength);

	// Heavy boot-scuffing, flaking paint chips & oil wear
	float paint_wear_n = n_medium * 0.58 + pn_hi.g * 0.42;
	float paint_chip_n = chip_noise;
	float paint_keep = smoothstep(0.32, 0.62, paint_wear_n * 0.65 + paint_chip_n * 0.35);
	// Break stripe over expansion joints
	float stripe_mask = raw_stripe * paint_keep * (1.0 - joint_line * 0.85) * walkway_stripe_strength;
	vec3 stripe_col = mix(vec3(0.24, 0.17, 0.038), vec3(0.38, 0.27, 0.062), paint_chip_n);

	float dz = (v_world_pos.z - 20.15) / 3.4;
	float dx = (v_world_pos.x - 1.35) / 3.2;
	float ax = (ax_abs - 5.15) / 1.9;
	float entry_pool = exp(-(dz * dz)) * exp(-(dx * dx)) * 0.14;
	float aisle_pool = exp(-(ax * ax)) * 0.11;
	// Localized drip pools under overhead leaking pipe flanges (balanced so dry slab joints & dark capillary rims frame puddles!)
	float d_fg = dot(v_world_pos.xz - vec2(1.85, 20.15), v_world_pos.xz - vec2(1.85, 20.15));
	float d_ea = dot(v_world_pos.xz - vec2(6.15, 11.40), v_world_pos.xz - vec2(6.15, 11.40));
	float drip_pools = exp(-d_fg / 2.2) * 0.18 + exp(-d_ea / 2.0) * 0.17;
	float puddle_height = n_large * 0.66 + n_medium * 0.34 + (1.0 - arm.r) * 0.04 + entry_pool + aisle_pool + drip_pools;

	float threshold = 1.0 - puddle_coverage;
	// Explicit 15-20 cm dark damp capillary wicking rim before standing mirror puddles!
	float damp_mask = smoothstep(threshold - capillary_rim_width, threshold - 0.005, puddle_height);
	float puddle_mask = smoothstep(threshold - 0.006, threshold + puddle_edge_softness * 0.48, puddle_height);
	// Capillary rim band isolated right outside the puddle edge (high contrast wet concrete transition)
	float capillary_rim = clamp(damp_mask - puddle_mask * 0.85, 0.0, 1.0);

	// Composite walkway paint onto concrete before darkening for joints/damp/puddles
	base_albedo = mix(base_albedo, stripe_col, stripe_mask * (1.0 - puddle_mask * 0.42));

	// Apply recessed dark tar/grime slab expansion joints primarily on dry/damp concrete so puddles bridge smoothly
	base_albedo *= (1.0 - joint_line * slab_joint_strength * 0.70 * (1.0 - puddle_mask * 0.72));

	// Physical 3-zone blending: dry oil-stained charcoal (#232628) -> dark capillary rim -> glossy #121416 wet film
	vec3 damp_albedo = base_albedo * 0.52;
	vec3 puddle_albedo = mix(base_albedo * 0.36, vec3(0.0061, 0.0069, 0.0080), 0.55);
	vec3 final_albedo = mix(base_albedo, damp_albedo, damp_mask);
	final_albedo = mix(final_albedo, puddle_albedo, puddle_mask);

	// Subtle oily thin-film petrol iridescence inside standing puddles
	float oil_patch_n = n_large * 0.55 + pn_hi.r * 0.45;
	float oil_slick_mask = smoothstep(0.46, 0.72, oil_patch_n) * puddle_mask * oil_sheen_strength;
	float ndotv = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	float fresnel = (1.0 - ndotv) * (1.0 - ndotv);
	float film_phase = oil_patch_n * 11.5 + fresnel * 5.2 + (v_world_pos.x * 0.35 - v_world_pos.z * 0.25);
	vec3 irid_col = 0.5 + 0.5 * cos(film_phase + vec3(0.0, 2.094, 4.188));
	// Keep petrol tint muted, dark-industrial teal/violet/amber so it never washes out #121416 puddles
	vec3 petrol_tint = mix(vec3(0.010, 0.015, 0.017), irid_col * vec3(0.032, 0.038, 0.044), 0.72);
	final_albedo += petrol_tint * oil_slick_mask * (0.28 + 0.72 * fresnel);
	final_albedo = max(final_albedo, vec3(0.0045, 0.0050, 0.0056));

	// Roughness: ~0.74-0.92 dry concrete w/ soot & spall breakup, 0.34-0.48 worn epoxy sheen, 0.38-0.48 damp capillary rim, 0.035 oily water film
	float dry_sheen = smoothstep(0.44, 0.74, n_medium * 0.55 + pn_hi.r * 0.25 + (1.0 - arm.g) * 0.30) * (1.0 - joint_line) * (1.0 - joint_spall * 0.85);
	float dry_r = clamp(mix(dry_roughness - 0.10, dry_roughness + 0.08, arm.g), 0.74, 0.92);
	dry_r = mix(dry_r, mix(0.34, 0.48, arm.g), dry_sheen * 0.72);
	dry_r = mix(dry_r, clamp(dry_r - 0.09, 0.62, 0.86), dry_soot_stain * 0.65);
	dry_r = mix(dry_r, 0.92, joint_spall * 0.75);
	dry_r = mix(dry_r, 0.72, stripe_mask * 0.55);
	float damp_r = mix(dry_r, 0.42, damp_mask);
	float final_roughness = mix(damp_r, puddle_roughness + oil_slick_mask * 0.015, puddle_mask);

	// Unpack tangent-space normals (reconstruct Z from 2-channel RG compressed normal maps!) + slab V-groove bevel + micro-ripples
	vec2 n_b = nrm_base.xy * 2.0 - 1.0;
	vec2 n_f = nrm_fine.xy * 2.0 - 1.0;
	float nb_z = sqrt(max(1.0 - dot(n_b, n_b), 0.001));
	float fine_weight = 0.24 * dry_normal_scale * (1.0 - damp_mask * 0.72);
	vec2 groove_n = joint_nrm_xy * slab_joint_strength * 0.72 * (1.0 - puddle_mask * 0.78);
	vec3 dry_n_ts = normalize(vec3(n_b * dry_normal_scale + n_f * fine_weight + groove_n, nb_z));
	vec3 dry_normal = dry_n_ts * 0.5 + 0.5;

	// Animated micro-ripples around the 4 overhead condensate drip impact points (early-skip on dry concrete!)
	vec2 rip = vec2(0.0);
	if (puddle_mask > 0.02) {
		rip += compute_drip_ripple_grad(v_world_pos.xz, vec2(1.85, 20.15), TIME, 0.12, 1.35);
		rip += compute_drip_ripple_grad(v_world_pos.xz, vec2(6.15, 11.40), TIME, 0.47, 1.25);
		rip += compute_drip_ripple_grad(v_world_pos.xz, vec2(4.95, -3.60), TIME, 0.78, 1.20);
		rip += compute_drip_ripple_grad(v_world_pos.xz, vec2(10.18, 19.95), TIME, 0.31, 1.15);
	}
	// Subtle ambient turbine floor vibration micro-shimmer on standing water
	float vib = sin(v_world_pos.x * 28.0 + TIME * 5.2) * cos(v_world_pos.z * 26.0 - TIME * 4.6) * 0.018;
	vec2 water_n_xy = (rip * 0.24 * ripple_strength + vec2(vib, -vib)) * puddle_mask;
	vec3 water_normal = normalize(vec3(water_n_xy, 1.0)) * 0.5 + 0.5;

	float norm_flat = smoothstep(0.0, 0.68, puddle_mask);
	vec3 damp_normal = mix(dry_normal, vec3(0.5, 0.5, 1.0), damp_mask * 0.20);
	vec3 final_normal = mix(damp_normal, water_normal, norm_flat);

	float damp_nrm_depth = mix(dry_normal_scale, 0.26, damp_mask);
	float ripple_depth = clamp(length(rip) * 0.45 * ripple_strength, 0.0, 0.32);
	float final_nrm_depth = mix(damp_nrm_depth, 0.08 + ripple_depth, norm_flat);

	float base_spec = mix(0.42, 0.58, dry_sheen * 0.72);
	float damp_spec = mix(base_spec, 0.58, damp_mask) - capillary_rim * 0.06;
	float final_spec = mix(damp_spec, 0.80 + oil_slick_mask * 0.12, puddle_mask);

	ALBEDO = final_albedo;
	NORMAL_MAP = final_normal;
	NORMAL_MAP_DEPTH = final_nrm_depth;
	ROUGHNESS = final_roughness;
	METALLIC = oil_slick_mask * 0.08;
	SPECULAR = final_spec;
	AO = mix(arm.r * (1.0 - joint_line * 0.42), 0.94, puddle_mask * 0.80);
}
