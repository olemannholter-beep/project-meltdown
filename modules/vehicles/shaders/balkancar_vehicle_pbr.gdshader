shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

// Sector 84 Object-Space Moving-Vehicle Poly Haven PBR Shader (Godot 4.7 Forward+)
// Strictly object-space triplanar (zero texture swimming during driving/tilting/lifting and
// zero corrugated world-space zebra stripes). Binds Poly Haven nor_gl + arm ORM maps with
// chipped red-oxide primer halos, rust patches, and lower-chassis industrial grease/grime.

uniform vec4 enamel_color : source_color = vec4(0.788, 0.561, 0.133, 1.0);
uniform vec4 primer_color : source_color = vec4(0.392, 0.133, 0.094, 1.0); // #642218
uniform vec4 grime_color : source_color = vec4(0.071, 0.078, 0.071, 1.0);  // #121412

uniform float uv_scale : hint_range(0.25, 6.0) = 1.35;
uniform float normal_strength : hint_range(0.1, 3.0) = 1.15;
uniform float base_roughness : hint_range(0.10, 1.0) = 0.46;
uniform float base_metallic : hint_range(0.0, 1.0) = 0.20;
uniform float wear_amount : hint_range(0.0, 1.0) = 0.42;
uniform float lower_grime_y : hint_range(-0.5, 2.5) = 0.48;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D arm_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

uniform sampler2D rust_albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rust_normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rust_arm_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

varying vec3 v_obj_pos;
varying vec3 v_obj_norm;

float hash31(vec3 p) {
	p = fract(p * 0.1031);
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z);
}

float noise3d(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	vec3 u = f * f * (3.0 - 2.0 * f);
	float n000 = hash31(i);
	float n100 = hash31(i + vec3(1.0, 0.0, 0.0));
	float n010 = hash31(i + vec3(0.0, 1.0, 0.0));
	float n110 = hash31(i + vec3(1.0, 1.0, 0.0));
	float n001 = hash31(i + vec3(0.0, 0.0, 1.0));
	float n101 = hash31(i + vec3(1.0, 0.0, 1.0));
	float n011 = hash31(i + vec3(0.0, 1.0, 1.0));
	float n111 = hash31(i + vec3(1.0, 1.0, 1.0));
	float nx00 = mix(n000, n100, u.x);
	float nx10 = mix(n010, n110, u.x);
	float nx01 = mix(n001, n101, u.x);
	float nx11 = mix(n011, n111, u.x);
	return mix(mix(nx00, nx10, u.y), mix(nx01, nx11, u.y), u.z);
}

void vertex() {
	v_obj_pos = VERTEX;
	v_obj_norm = normalize(NORMAL);
}

void fragment() {
	vec3 bw = pow(abs(v_obj_norm), vec3(4.0));
	bw /= max(bw.x + bw.y + bw.z, 0.0001);

	vec2 uv_x = v_obj_pos.zy * uv_scale;
	vec2 uv_y = v_obj_pos.xz * uv_scale;
	vec2 uv_z = v_obj_pos.xy * uv_scale;

	vec3 b_alb = texture(albedo_tex, uv_x).rgb * bw.x
		+ texture(albedo_tex, uv_y).rgb * bw.y
		+ texture(albedo_tex, uv_z).rgb * bw.z;
	vec3 b_nrm_v = normalize(
		(texture(normal_tex, uv_x).rgb * 2.0 - 1.0) * bw.x
		+ (texture(normal_tex, uv_y).rgb * 2.0 - 1.0) * bw.y
		+ (texture(normal_tex, uv_z).rgb * 2.0 - 1.0) * bw.z
	);
	vec3 b_arm = texture(arm_tex, uv_x).rgb * bw.x
		+ texture(arm_tex, uv_y).rgb * bw.y
		+ texture(arm_tex, uv_z).rgb * bw.z;

	// Neutralize strong albedo chroma variation while retaining micro-grain & subtle patina
	float b_luma = dot(b_alb, vec3(0.299, 0.587, 0.114));
	vec3 grain_tint = mix(vec3(clamp(b_luma * 2.1, 0.62, 1.24)), clamp(b_alb * 2.1, vec3(0.55), vec3(1.22)), 0.34);
	vec3 paint_col = enamel_color.rgb * grain_tint * mix(0.76, 1.12, b_arm.r);

	// Low & medium frequency 3D object-space rust/chip masks (computed BEFORE rust texture fetches!)
	float n_lo = noise3d(v_obj_pos * 2.4 + vec3(3.1, -1.7, 5.4));
	float n_med = noise3d(v_obj_pos * 7.8 + vec3(-4.2, 6.3, 1.9));
	float wear_sig = n_lo * 0.60 + n_med * 0.40 + (1.0 - b_arm.r) * 0.18;
	float thresh = mix(0.92, 0.42, wear_amount);
	float rust_mask = smoothstep(thresh, thresh + 0.18, wear_sig);
	float primer_halo = smoothstep(thresh - 0.07, thresh + 0.02, wear_sig) * (1.0 - rust_mask) * clamp(wear_amount * 1.4, 0.0, 1.0);

	vec3 r_alb = vec3(0.0);
	vec3 r_nrm_v = b_nrm_v;
	vec3 r_arm = b_arm;
	if (rust_mask > 0.01) {
		vec2 ruv_x = uv_x * 1.42 + vec2(0.17, -0.31);
		vec2 ruv_y = uv_y * 1.42 + vec2(-0.23, 0.41);
		vec2 ruv_z = uv_z * 1.42 + vec2(0.37, 0.13);

		r_alb = texture(rust_albedo_tex, ruv_x).rgb * bw.x
			+ texture(rust_albedo_tex, ruv_y).rgb * bw.y
			+ texture(rust_albedo_tex, ruv_z).rgb * bw.z;
		r_nrm_v = normalize(
			(texture(rust_normal_tex, ruv_x).rgb * 2.0 - 1.0) * bw.x
			+ (texture(rust_normal_tex, ruv_y).rgb * 2.0 - 1.0) * bw.y
			+ (texture(rust_normal_tex, ruv_z).rgb * 2.0 - 1.0) * bw.z
		);
		r_arm = texture(rust_arm_tex, ruv_x).rgb * bw.x
			+ texture(rust_arm_tex, ruv_y).rgb * bw.y
			+ texture(rust_arm_tex, ruv_z).rgb * bw.z;
	}

	vec3 col = mix(paint_col, primer_color.rgb * mix(0.80, 1.15, b_arm.r), primer_halo * 0.72);
	col = mix(col, r_alb * mix(0.72, 1.18, r_arm.r), rust_mask * 0.86);

	// Lower chassis oil, grease & road dust accumulation below lower_grime_y
	float grime_h = 1.0 - smoothstep(lower_grime_y - 0.24, lower_grime_y + 0.08, v_obj_pos.y + (n_med - 0.5) * 0.16);
	float grime_mask = clamp(grime_h * (0.45 + 0.55 * n_lo), 0.0, 0.76);
	col = mix(col, mix(col * 0.35, grime_color.rgb, 0.55), grime_mask);

	vec3 final_nrm_v = normalize(mix(b_nrm_v, r_nrm_v, rust_mask * 0.80));
	float paint_r = clamp(base_roughness + (b_arm.g - 0.45) * 0.44, 0.18, 0.88);
	float rust_r = clamp(mix(0.78, 0.96, r_arm.g), 0.74, 0.98);
	float r_val = mix(paint_r, rust_r, rust_mask);
	r_val = mix(r_val, 0.72, grime_mask * 0.55);

	ALBEDO = col;
	NORMAL_MAP = final_nrm_v * 0.5 + 0.5;
	NORMAL_MAP_DEPTH = mix(normal_strength, normal_strength * 1.30, rust_mask);
	ROUGHNESS = clamp(r_val, 0.16, 0.98);
	METALLIC = clamp(base_metallic * (1.0 - rust_mask * 0.82) * (1.0 - grime_mask * 0.45), 0.0, 0.95);
	AO = clamp(mix(b_arm.r, r_arm.r, rust_mask) * mix(1.0, 0.65, grime_mask), 0.20, 1.0);
}
