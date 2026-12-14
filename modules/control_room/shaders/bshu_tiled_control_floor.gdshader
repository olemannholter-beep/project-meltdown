shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

// Sector 84 Floor 2 Control Room A ("БЩУ-4") Anti-Static Institutional Tile Floor.
// Powered by Poly Haven 2K interior_tiles (nor_gl + arm ORM) with expansion joints & wear.

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D arm_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

uniform float tile_size_m : hint_range(1.0, 6.0) = 2.40;
uniform vec4 floor_tint : source_color = vec4(0.24, 0.275, 0.26, 1.0);
uniform vec4 traffic_tint : source_color = vec4(0.30, 0.33, 0.31, 1.0);
uniform float slab_joint_size_m : hint_range(0.8, 4.0) = 1.80;
uniform float slab_joint_strength : hint_range(0.0, 1.0) = 0.56;
uniform float normal_strength : hint_range(0.0, 1.8) = 0.72;
uniform vec2 bay_center_xz = vec2(-15.20, -40.00);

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

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 slab_coord = v_world_pos.xz / slab_joint_size_m;
	vec2 slab_id = floor(slab_coord);
	vec2 slab_rel = (fract(slab_coord + 0.5) - 0.5) * slab_joint_size_m;
	vec2 slab_abs = abs(slab_rel);

	vec2 slab_off = hash22(slab_id * 1.37 + vec2(3.1, -6.4)) * 0.5 + 0.5;
	float tile_tone = mix(0.92, 1.08, fract(sin(dot(slab_id, vec2(12.9898, 78.233))) * 43758.5453));

	vec2 world_uv = v_world_pos.xz / tile_size_m;
	vec2 slab_uv = world_uv + slab_off;
	vec2 ddx_w = dFdx(world_uv);
	vec2 ddy_w = dFdy(world_uv);

	vec3 raw_col = textureGrad(albedo_tex, slab_uv, ddx_w, ddy_w).rgb;
	vec3 arm = textureGrad(arm_tex, slab_uv, ddx_w, ddy_w).rgb;
	vec3 nrm = textureGrad(normal_tex, slab_uv, ddx_w, ddy_w).rgb;

	float luma = dot(raw_col, vec3(0.299, 0.587, 0.114));
	vec3 muted = mix(raw_col, vec3(luma), 0.42);
	vec3 norm_col = clamp(muted / 0.24, vec3(0.55), vec3(1.38));
	vec3 base_albedo = norm_col * floor_tint.rgb * tile_tone;

	float macro_n = grad_noise(v_world_pos.xz * 0.35 + vec2(4.1, -2.3));
	float micro_n = grad_noise(v_world_pos.xz * 3.2 + vec2(-5.4, 8.2));
	base_albedo *= mix(0.92, 1.08, macro_n);

	// Foot-traffic lane from East Archway (-1.6, -40) into Reserved Control Bay (-15.2, -40)
	float aisle_wear = exp(-pow((v_world_pos.z + 40.0) / 1.85, 2.0)) * smoothstep(-24.0, -3.0, v_world_pos.x);
	float bay_r = length((v_world_pos.xz - bay_center_xz) * vec2(0.18, 0.22));
	float bay_wear = clamp(1.0 - smoothstep(0.45, 1.35, bay_r), 0.0, 1.0);
	float wear = clamp(max(aisle_wear * 0.55, bay_wear * 0.72), 0.0, 1.0);
	base_albedo = mix(base_albedo, traffic_tint.rgb * norm_col, wear * 0.48);

	float jw = 0.011 + micro_n * 0.004;
	float jx = 1.0 - smoothstep(0.004, jw + 0.010, slab_abs.x);
	float jz = 1.0 - smoothstep(0.004, jw + 0.010, slab_abs.y);
	float joint_line = max(jx, jz);
	vec2 joint_nrm_xy = vec2(
		sign(slab_rel.x) * (1.0 - smoothstep(0.004, 0.024, slab_abs.x)) * smoothstep(0.002, 0.010, slab_abs.x),
		sign(slab_rel.y) * (1.0 - smoothstep(0.004, 0.024, slab_abs.y)) * smoothstep(0.002, 0.010, slab_abs.y)
	);

	vec3 col = mix(base_albedo, base_albedo * 0.34, joint_line * slab_joint_strength);
	float rough = clamp(mix(0.62, 0.44, wear) + (arm.g - 0.50) * 0.26, 0.32, 0.84);
	rough = mix(rough, 0.90, joint_line * 0.85);

	vec2 t_xy = (nrm.xy * 2.0 - 1.0) * normal_strength + joint_nrm_xy * slab_joint_strength * 0.82;
	vec3 world_n = normalize(vec3(t_xy.x, 1.0, t_xy.y));
	NORMAL = normalize((VIEW_MATRIX * vec4(world_n, 0.0)).xyz);

	ALBEDO = col;
	ROUGHNESS = clamp(rough, 0.32, 0.92);
	METALLIC = 0.03;
	SPECULAR = mix(0.42, 0.58, wear * 0.5);
	AO = clamp(mix(0.72, 1.0, arm.r) * (1.0 - joint_line * 0.32), 0.50, 1.0);
}
