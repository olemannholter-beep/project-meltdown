shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

// Sector 84 Control Room A ("БЩУ-4") Dry Indoor Anti-Static Epoxy Tile / Concrete Slab Floor.
// Ultra-lean 4-tap shader with per-tile UV offset + textureGrad() hidden cleanly inside 1.5m joints.
// ZERO standing puddles, ZERO oil-slick rainbows, ZERO narrow-corridor width blackout.

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D arm_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

uniform float tile_size_m : hint_range(1.0, 8.0) = 2.8;
uniform vec4 floor_tint : source_color = vec4(0.175, 0.198, 0.190, 1.0);
uniform float slab_joint_size_m : hint_range(0.8, 4.0) = 1.5;
uniform float slab_joint_strength : hint_range(0.0, 1.0) = 0.62;
uniform float dry_roughness : hint_range(0.30, 0.96) = 0.62;
uniform float normal_strength : hint_range(0.0, 1.8) = 0.65;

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
	vec2 slab_coord = v_world_pos.xz / slab_joint_size_m;
	vec2 slab_id = floor(slab_coord);
	vec2 slab_rel = (fract(slab_coord + 0.5) - 0.5) * slab_joint_size_m;
	vec2 slab_abs = abs(slab_rel);

	vec2 slab_off = hash22(slab_id * 1.37 + vec2(4.2, -7.1)) * 0.5 + 0.5;
	float tile_tone = mix(0.93, 1.06, fract(sin(dot(slab_id, vec2(12.9898, 78.233))) * 43758.5453));

	vec2 world_uv = v_world_pos.xz / tile_size_m;
	vec2 slab_uv = world_uv + slab_off;
	vec2 detail_uv = v_world_pos.xz / (tile_size_m * 0.44) + slab_off * 0.73;

	vec2 ddx_w = dFdx(world_uv);
	vec2 ddy_w = dFdy(world_uv);
	vec2 ddx_d = dFdx(v_world_pos.xz / (tile_size_m * 0.44));
	vec2 ddy_d = dFdy(v_world_pos.xz / (tile_size_m * 0.44));

	// 4 lean texture taps with zero mipmap seams
	vec3 raw_col = textureGrad(albedo_tex, slab_uv, ddx_w, ddy_w).rgb;
	vec3 arm = textureGrad(arm_tex, slab_uv, ddx_w, ddy_w).rgb;
	vec3 nrm_base = textureGrad(normal_tex, slab_uv, ddx_w, ddy_w).rgb;
	vec3 nrm_fine = textureGrad(normal_tex, detail_uv, ddx_d, ddy_d).rgb;

	float raw_luma = dot(raw_col, vec3(0.299, 0.587, 0.114));
	vec3 muted_col = mix(raw_col, vec3(raw_luma), 0.55);
	vec3 norm_col = clamp(muted_col / 0.135, vec3(0.55), vec3(1.38));
	vec3 base_albedo = norm_col * floor_tint.rgb * tile_tone;

	float macro_n = fbm2(v_world_pos.xz * 0.28 + vec2(4.1, -2.3));
	float micro_n = grad_noise(v_world_pos.xz * 3.4 + vec2(-5.4, 8.2));
	base_albedo *= mix(0.92, 1.07, macro_n);

	// Gentle foot-traffic & rolling-chair wear centered naturally around Control Room arc (-8.8, -40.0)
	float arc_dist = length((v_world_pos.xz - vec2(-8.8, -40.0)) * vec2(0.24, 0.20));
	float foot_traffic = clamp(1.0 - smoothstep(0.35, 1.35, arc_dist), 0.0, 1.0);
	float scuff_var = smoothstep(0.42, 0.72, fbm2(v_world_pos.xz * 1.15 + vec2(-2.1, 5.4))) * foot_traffic;

	// Faint traffic darkening & mild outer-edge dust (no wet corridor blackout)
	base_albedo *= mix(1.0, 0.86, scuff_var * 0.65);

	// Crisp 1.5m tile/slab expansion joints
	float jw = 0.011 + micro_n * 0.004;
	float jx = 1.0 - smoothstep(0.004, jw + 0.010, slab_abs.x);
	float jz = 1.0 - smoothstep(0.004, jw + 0.010, slab_abs.y);
	float joint_line = max(jx, jz);
	vec2 joint_nrm_xy = vec2(
		sign(slab_rel.x) * (1.0 - smoothstep(0.004, 0.024, slab_abs.x)) * smoothstep(0.002, 0.010, slab_abs.x),
		sign(slab_rel.y) * (1.0 - smoothstep(0.004, 0.024, slab_abs.y)) * smoothstep(0.002, 0.010, slab_abs.y)
	);

	vec3 col = mix(base_albedo, base_albedo * 0.34, joint_line * slab_joint_strength);
	float rough = clamp(
		dry_roughness + (arm.g - 0.50) * 0.22 - foot_traffic * 0.14 + (1.0 - foot_traffic) * 0.08,
		0.44,
		0.76
	);
	rough = mix(rough, 0.90, joint_line * 0.85);

	vec2 t_xy = (nrm_base.xy * 2.0 - 1.0) + (nrm_fine.xy * 2.0 - 1.0) * 0.34;
	t_xy *= normal_strength * (1.0 - foot_traffic * 0.22);
	t_xy += joint_nrm_xy * slab_joint_strength * 0.85;
	vec3 world_n = normalize(vec3(t_xy.x, 1.0, t_xy.y));
	NORMAL = normalize((VIEW_MATRIX * vec4(world_n, 0.0)).xyz);

	ALBEDO = col;
	ROUGHNESS = clamp(rough, 0.44, 0.92);
	METALLIC = 0.02;
	SPECULAR = 0.42;
	AO = clamp(mix(0.74, 1.0, arm.r) * (1.0 - joint_line * 0.32), 0.56, 1.0);
}
