shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

// Sector 84 Weathered & Wet-Bottom Soviet Military Burlap Sandbag Shader (Godot 4.7 Forward+)
// Binds Poly Haven hessian_230 (nor_gl + arm), snow_02 & macro noise to eliminate plastic yellow domes.
// Delivers fine woven jute cloth micro-relief, per-bag stain variance, wet slush capillary soak
// near GRADE_Y = 4.40, and subtle frost rime inside upward cloth folds.

uniform sampler2D burlap_albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D burlap_normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D burlap_arm_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D snow_albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D noise_tex : hint_default_white, filter_linear_mipmap, repeat_enable;

uniform float cloth_tile_m : hint_range(0.08, 1.5) = 0.34;
uniform float grade_y : hint_range(0.0, 20.0) = 4.40;
uniform vec4 base_tint : source_color = vec4(0.36, 0.33, 0.26, 1.0);
uniform vec4 wet_slush_tint : source_color = vec4(0.14, 0.13, 0.10, 1.0);
uniform vec4 frost_tint : source_color = vec4(0.76, 0.84, 0.94, 1.0);

varying vec3 v_world_pos;
varying vec3 v_world_norm;
varying vec3 v_obj_pos;
varying vec3 v_obj_norm;

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_norm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	v_obj_pos = VERTEX;
	v_obj_norm = normalize(NORMAL);
}

void fragment() {
	// Object-space triplanar woven burlap so weave conforms around sculpted bag folds without swimming
	vec3 bw = pow(abs(v_obj_norm), vec3(4.0));
	bw /= max(bw.x + bw.y + bw.z, 0.0001);

	vec2 uv_x = v_obj_pos.zy / cloth_tile_m;
	vec2 uv_y = v_obj_pos.xz / cloth_tile_m;
	vec2 uv_z = v_obj_pos.xy / cloth_tile_m;

	vec3 c_alb = texture(burlap_albedo_tex, uv_x).rgb * bw.x
		+ texture(burlap_albedo_tex, uv_y).rgb * bw.y
		+ texture(burlap_albedo_tex, uv_z).rgb * bw.z;
	vec3 c_nrm_v = normalize(
		(texture(burlap_normal_tex, uv_x).rgb * 2.0 - 1.0) * bw.x
		+ (texture(burlap_normal_tex, uv_y).rgb * 2.0 - 1.0) * bw.y
		+ (texture(burlap_normal_tex, uv_z).rgb * 2.0 - 1.0) * bw.z
	);
	vec3 c_arm = texture(burlap_arm_tex, uv_x).rgb * bw.x
		+ texture(burlap_arm_tex, uv_y).rgb * bw.y
		+ texture(burlap_arm_tex, uv_z).rgb * bw.z;

	// Macro world-space grime / dust / weathered sack variation
	vec4 n_mac = texture(noise_tex, v_world_pos.xz * 0.85 + vec2(v_world_pos.y * 0.37, -0.41));
	vec4 n_mic = texture(noise_tex, v_world_pos.xz * 3.6 + vec2(-0.19, v_world_pos.y * 1.4));

	float luma = dot(c_alb, vec3(0.299, 0.587, 0.114));
	vec3 jute_base = mix(vec3(luma), c_alb, 0.45) * base_tint.rgb * mix(0.76, 1.18, c_arm.r);
	jute_base *= mix(0.78, 1.12, n_mac.r * 0.65 + n_mic.g * 0.35);

	// Wet slush / mud capillary soak along bottom 0.00..0.14m above GRADE_Y (4.40)
	float h_above = v_world_pos.y - grade_y + (n_mic.r - 0.5) * 0.045;
	float wet_mask = 1.0 - smoothstep(0.01, 0.14, h_above);
	vec3 col = mix(jute_base, jute_base * 0.38 + wet_slush_tint.rgb * 0.36, wet_mask * 0.88);

	// Subtle frost / wind-blown snow rime strictly in upward cloth folds above wet rim
	float up_fac = clamp(v_world_norm.y, 0.0, 1.0);
	float frost_height = smoothstep(grade_y + 0.14, grade_y + 0.24, v_world_pos.y);
	float frost_mask = smoothstep(0.72, 0.90, up_fac)
		* smoothstep(0.48, 0.78, n_mac.b * 0.55 + n_mic.b * 0.45)
		* frost_height * 0.52;
	vec3 snow_alb = texture(snow_albedo_tex, v_world_pos.xz * 0.35).rgb * frost_tint.rgb;
	col = mix(col, snow_alb, frost_mask);

	ALBEDO = col;
	NORMAL_MAP = c_nrm_v * 0.5 + 0.5;
	NORMAL_MAP_DEPTH = mix(1.35, 0.72, frost_mask);
	float dry_rough = clamp(mix(0.84, 0.99, c_arm.g), 0.78, 0.99);
	float soaked_rough = mix(dry_rough, 0.58, wet_mask * 0.92);
	ROUGHNESS = mix(soaked_rough, 0.86, frost_mask);
	AO = clamp(mix(c_arm.r * 0.90, 0.55, wet_mask * 0.45), 0.22, 1.0);
	METALLIC = 0.0;
	SPECULAR = mix(0.24, 0.44, wet_mask);
}
