shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform vec4 outer_winter_color : source_color = vec4(0.46, 0.66, 0.80, 1.0);
uniform vec4 deep_glass_color : source_color = vec4(0.24, 0.42, 0.56, 1.0);
uniform vec4 mortar_tint : source_color = vec4(0.14, 0.18, 0.20, 1.0);
uniform float emission_strength = 0.88;

varying vec3 v_local_pos;
varying vec3 v_world_pos;

void vertex() {
	v_local_pos = VERTEX;
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	// Tile pressed Soviet glass block ribbing in world Y/Z + subtle height winter sky gradient
	vec2 grid_uv = fract(v_world_pos.zy * vec2(3.1, 3.1));
	vec2 centered = abs(grid_uv - 0.5) * 2.0;
	float edge_bevel = smoothstep(0.68, 0.98, max(centered.x, centered.y));
	float ripple = sin(v_world_pos.y * 28.0 + sin(v_world_pos.z * 22.0) * 1.4) * 0.5 + 0.5;
	float frost_var = sin(v_world_pos.z * 9.0 + v_world_pos.y * 7.0) * 0.5 + 0.5;
	float sky_grad = clamp((v_world_pos.y - 5.2) / 3.1, 0.0, 1.0);

	vec3 base_col = mix(deep_glass_color.rgb, outer_winter_color.rgb, 0.38 + 0.48 * sky_grad + 0.14 * ripple);
	base_col = mix(base_col, mortar_tint.rgb, edge_bevel * 0.68);

	ALBEDO = base_col;
	ROUGHNESS = mix(0.16, 0.48, edge_bevel * 0.6 + frost_var * 0.4);
	METALLIC = 0.04;
	SPECULAR = 0.72;
	EMISSION = base_col * emission_strength * (1.0 - edge_bevel * 0.65) * (0.72 + 0.28 * sky_grad);
}
