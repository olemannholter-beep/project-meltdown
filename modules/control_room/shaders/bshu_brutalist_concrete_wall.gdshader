shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

// Sector 84 Floor 2 Control Room A ("БЩУ-4") Brutalist Cast-Concrete Wall Shader.
// Powered by Poly Haven 2K brushed_concrete_04 (nor_gl + arm ORM) with formwork seams.

uniform vec4 concrete_tint : source_color = vec4(0.36, 0.38, 0.35, 1.0);
uniform vec4 soot_tint : source_color = vec4(0.11, 0.12, 0.11, 1.0);
uniform float uv_scale = 0.28;
uniform float floor_y = 10.00;
uniform float ceiling_h = 6.40;
uniform float normal_strength : hint_range(0.0, 1.5) = 0.82;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D arm_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

varying vec3 v_world_pos;
varying vec3 v_world_nrm;

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 blend = abs(v_world_nrm);
	blend = pow(blend, vec3(4.0));
	blend /= max(blend.x + blend.y + blend.z, 0.0001);

	vec2 uv_x = v_world_pos.zy * uv_scale;
	vec2 uv_y = v_world_pos.xz * uv_scale;
	vec2 uv_z = v_world_pos.xy * uv_scale;

	vec3 alb = texture(albedo_tex, uv_x).rgb * blend.x
		+ texture(albedo_tex, uv_y).rgb * blend.y
		+ texture(albedo_tex, uv_z).rgb * blend.z;
	vec3 nor = texture(normal_tex, uv_x).rgb * blend.x
		+ texture(normal_tex, uv_y).rgb * blend.y
		+ texture(normal_tex, uv_z).rgb * blend.z;
	vec3 arm = texture(arm_tex, uv_x).rgb * blend.x
		+ texture(arm_tex, uv_y).rgb * blend.y
		+ texture(arm_tex, uv_z).rgb * blend.z;

	// Brutalist cast formwork panel joints every 2.5m horizontally & 2.6m vertically
	float seam_x = 1.0 - smoothstep(0.014, 0.042, min(fract(v_world_pos.x / 2.50), 1.0 - fract(v_world_pos.x / 2.50)));
	float seam_z = 1.0 - smoothstep(0.014, 0.042, min(fract(v_world_pos.z / 2.50), 1.0 - fract(v_world_pos.z / 2.50)));
	float seam_h = 1.0 - smoothstep(0.014, 0.042, min(fract((v_world_pos.y - floor_y) / 2.60), 1.0 - fract((v_world_pos.y - floor_y) / 2.60)));
	float wall_vert = (1.0 - blend.y) * max(seam_x * blend.z, seam_z * blend.x);
	float formwork = clamp(max(wall_vert, seam_h * (1.0 - blend.y)), 0.0, 1.0);

	float h_rel = clamp((v_world_pos.y - floor_y) / max(ceiling_h, 1.0), 0.0, 1.0);
	float bottom_scuff = smoothstep(0.45, 0.0, v_world_pos.y - floor_y) * 0.42;
	float top_soot = smoothstep(0.72, 1.0, h_rel) * 0.34;
	float dirt = clamp(bottom_scuff + top_soot + formwork * 0.32, 0.0, 0.74);

	vec3 base_col = alb * concrete_tint.rgb * 1.65;
	base_col = mix(base_col, soot_tint.rgb, dirt);

	ALBEDO = base_col;
	NORMAL_MAP = nor;
	NORMAL_MAP_DEPTH = normal_strength;
	AO = clamp(arm.r * (1.0 - formwork * 0.35), 0.38, 1.0);
	ROUGHNESS = clamp(arm.g * 0.90 + 0.08 - bottom_scuff * 0.16, 0.42, 0.96);
	METALLIC = 0.02;
}
