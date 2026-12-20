shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform vec4 leaf_base_color : source_color = vec4(0.085, 0.205, 0.095, 1.0);
uniform vec4 leaf_tip_color : source_color = vec4(0.175, 0.335, 0.155, 1.0);
uniform vec4 vein_color : source_color = vec4(0.235, 0.380, 0.185, 1.0);
uniform float roughness_base : hint_range(0.15, 0.85) = 0.34;
uniform float vein_strength : hint_range(0.0, 1.0) = 0.55;

varying vec3 v_world_pos;
varying vec3 v_world_nrm;

float hash21(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(hash21(i), hash21(i + vec2(1.0, 0.0)), u.x),
		mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), u.x),
		u.y
	);
}

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	// Natural leaf-to-leaf organic variation + herringbone venation via world/UV coords
	float macro_n = vnoise(v_world_pos.xz * 3.8 + v_world_pos.y * 2.1);
	float micro_n = vnoise(UV * 18.0);
	float midrib = exp(-pow(abs(fract(UV.x * 2.0) - 0.5) * 7.5, 2.0));
	float lat_vein = pow(max(0.0, sin((UV.y * 14.0 + abs(UV.x - 0.5) * 10.0) * 3.14159)), 6.0);
	float vein_mask = clamp((midrib * 0.7 + lat_vein * 0.45) * vein_strength, 0.0, 1.0);

	vec3 col = mix(leaf_base_color.rgb, leaf_tip_color.rgb, clamp(macro_n * 0.75 + micro_n * 0.25, 0.0, 1.0));
	col = mix(col, vein_color.rgb, vein_mask * 0.48);

	// Subtle organic dust settling on upward-facing leaf tops
	float top_dust = clamp(v_world_nrm.y, 0.0, 1.0) * smoothstep(0.55, 0.85, micro_n) * 0.14;
	col = mix(col, vec3(0.24, 0.25, 0.21), top_dust);

	ALBEDO = col;
	ROUGHNESS = clamp(roughness_base + (1.0 - vein_mask) * 0.08 + top_dust * 1.4, 0.22, 0.78);
	METALLIC = 0.0;
	SPECULAR = 0.58;
	BACKLIGHT = vec3(0.14, 0.24, 0.10);
}
