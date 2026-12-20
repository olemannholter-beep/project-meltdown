shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, diffuse_burley, specular_schlick_ggx;

// Sector 84 Persistent Snow Imprint Shader (Godot 4.7 Forward+)
// Shared by:
//   - Player snowbank boot-prints (INSTANCE_CUSTOM.x > 0.5 mirrors left foot cleanly with right-handed det > 0!)
//   - Lada 2106 snowy-shoulder tire ruts
//   - Wolf & Elk wildlife trail tracks
// Blends Poly Haven snow_03 (nor_gl + arm) with crisp procedurally baked imprint depth/normal map.

uniform sampler2D snow_albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D snow_normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D snow_arm_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

uniform sampler2D track_mask_tex : hint_default_white, filter_linear_mipmap, repeat_disable;
uniform sampler2D track_normal_tex : hint_normal, filter_linear_mipmap, repeat_disable;

uniform vec3 recessed_tint : source_color = vec3(0.34, 0.44, 0.56);
uniform vec3 rim_tint : source_color = vec3(0.84, 0.90, 0.96);
uniform float opacity_scale : hint_range(0.0, 1.0) = 0.92;
uniform float normal_strength : hint_range(0.0, 2.5) = 1.65;

varying vec3 v_world_pos;
varying float v_mirror;

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_mirror = INSTANCE_CUSTOM.x;
}

void fragment() {
	vec2 uv_t = UV;
	bool is_mirrored = v_mirror > 0.5;
	if (is_mirrored) {
		uv_t.x = 1.0 - uv_t.x;
	}
	vec4 m = texture(track_mask_tex, uv_t);
	// m.r = depression cavity depth (0..1), m.g = raised snow rim (0..1), m.a = footprint alpha mask
	float alpha = m.a * opacity_scale;
	if (alpha < 0.02) {
		discard;
	}
	vec2 w_uv = v_world_pos.xz * 0.38;
	vec3 sn_alb = texture(snow_albedo_tex, w_uv).rgb;
	vec3 sn_arm = texture(snow_arm_tex, w_uv).rgb;
	vec2 sn_n = texture(snow_normal_tex, w_uv).xy * 2.0 - 1.0;
	vec2 tr_n = texture(track_normal_tex, uv_t).xy * 2.0 - 1.0;
	if (is_mirrored) {
		tr_n.x = -tr_n.x;
	}

	vec2 comb_n = sn_n * 0.45 + tr_n * normal_strength;
	float nz = sqrt(max(1.0 - dot(comb_n, comb_n), 0.04));
	vec3 final_n = normalize(vec3(comb_n, nz)) * 0.5 + 0.5;

	// Deep compressed snow cavity looks cooler/darker blue-shadowed; displaced rim catches moonlight/headlights
	vec3 col = mix(sn_alb * rim_tint, sn_alb * recessed_tint, clamp(m.r * 1.15, 0.0, 1.0));
	col = mix(col, sn_alb * rim_tint * 1.08, m.g * 0.55);

	ALBEDO = col;
	ALPHA = clamp(alpha, 0.0, 0.96);
	NORMAL_MAP = final_n;
	NORMAL_MAP_DEPTH = 1.25;
	AO = clamp(mix(sn_arm.r, 0.32, m.r * 0.85), 0.22, 1.0);
	ROUGHNESS = clamp(mix(sn_arm.g, 0.52, m.r * 0.65), 0.38, 0.92);
	METALLIC = 0.0;
	SPECULAR = mix(0.42, 0.62, m.r);
}
