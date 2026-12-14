shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform vec4 enamel_tint : source_color = vec4(0.135, 0.205, 0.168, 1.0);
uniform vec4 wear_tint : source_color = vec4(0.065, 0.072, 0.070, 1.0);
uniform float uv_scale = 1.15;
uniform float floor_y = 15.00;
uniform float base_metallic : hint_range(0.0, 1.0) = 0.28;
uniform float base_roughness : hint_range(0.05, 0.95) = 0.46;
uniform float normal_strength : hint_range(0.0, 1.5) = 0.72;

uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D arm_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

varying vec3 v_world_pos;
varying vec3 v_world_nrm;

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec2 uv = UV * uv_scale;
	vec3 nor = texture(normal_tex, uv).rgb;
	vec3 arm = texture(arm_tex, uv).rgb;

	float floor_grime = smoothstep(0.48, 0.0, v_world_pos.y - floor_y) * 0.42;
	float top_dust = clamp(v_world_nrm.y, 0.0, 1.0) * 0.16;
	float grime = clamp(floor_grime + top_dust, 0.0, 0.65);

	ALBEDO = mix(enamel_tint.rgb * (0.78 + 0.35 * arm.r), wear_tint.rgb, grime);
	NORMAL_MAP = nor;
	NORMAL_MAP_DEPTH = normal_strength;
	AO = clamp(arm.r * (1.0 - grime * 0.28), 0.35, 1.0);
	ROUGHNESS = clamp(mix(base_roughness, arm.g, 0.45) + grime * 0.22, 0.18, 0.94);
	METALLIC = clamp(mix(base_metallic, arm.b, 0.35) * (1.0 - grime * 0.45), 0.05, 0.92);
}
