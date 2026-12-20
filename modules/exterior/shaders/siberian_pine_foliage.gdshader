shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, diffuse_lambert, specular_schlick_ggx;

// Sector 84 Botanical Siberian Pine/Spruce Bough Shader (Godot 4.7 Forward+)
// Alpha-scissored botanical frond spray with woody spine, OpenGL nor_gl needle normals,
// organic wind-dusted frost, vertex wind sway weighted by UV.y tip factor, and translucent backlight.

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap, repeat_disable;
uniform sampler2D arm_tex : hint_default_white, filter_linear_mipmap, repeat_disable;

uniform float alpha_scissor : hint_range(0.1, 0.85) = 0.40;
uniform float wind_speed : hint_range(0.0, 4.0) = 1.15;
uniform float wind_strength : hint_range(0.0, 0.35) = 0.085;
uniform float frost_boost : hint_range(0.0, 1.5) = 1.0;
uniform float snow_amount : hint_range(0.0, 1.0) = 0.65;
uniform vec3 snow_color : source_color = vec3(0.76, 0.82, 0.90);
uniform float backlight_strength : hint_range(0.0, 1.5) = 0.68;
uniform vec3 backlight_moon_tint : source_color = vec3(0.30, 0.48, 0.68);

varying float v_tree_seed;
varying float v_world_up;

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

void vertex() {
	vec3 world_base = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	v_tree_seed = hash12(world_base.xz * 0.17);

	// Anchor trunk joints (UV.y = 0) and gently sway outer bough tips (UV.y = 1)
	float tip_w = smoothstep(0.08, 0.95, UV.y);
	float phase = TIME * wind_speed + world_base.x * 0.27 + world_base.z * 0.31 + VERTEX.y * 0.35;
	float gust = sin(phase) * 0.65 + cos(phase * 1.73 + v_tree_seed * 6.28) * 0.35;
	VERTEX.x += gust * wind_strength * tip_w;
	VERTEX.y += cos(phase * 1.15) * (wind_strength * 0.35) * tip_w;
	v_world_up = clamp(normalize(transpose(inverse(mat3(MODEL_MATRIX))) * NORMAL).y, -1.0, 1.0);
}

void fragment() {
	vec4 tex_col = texture(albedo_tex, UV);
	vec3 arm = texture(arm_tex, UV).rgb;

	// Subtle per-tree hue & frost variation so dense stands never read as identical clones
	vec3 warm_pine = tex_col.rgb * vec3(1.06, 1.02, 0.92);
	vec3 cold_spruce = tex_col.rgb * vec3(0.92, 1.05, 1.12);
	vec3 col = mix(warm_pine, cold_spruce, v_tree_seed);

	// Upward-normal snow dusting (normal.y > 0.35) + slight tip frost variation
	float tip_frost = smoothstep(0.55, 0.92, arm.r) * (0.25 + 0.75 * v_tree_seed) * frost_boost;
	col = mix(col, max(col, vec3(0.46, 0.54, 0.64)), tip_frost * 0.16);
	col *= 1.08;
	float up_snow = smoothstep(0.35, 0.78, v_world_up) * (FRONT_FACING ? 1.0 : 0.12) * snow_amount;
	col = mix(col, snow_color, clamp(up_snow * 0.82, 0.0, 0.85));

	ALBEDO = col;
	ALPHA = tex_col.a;
	ALPHA_SCISSOR_THRESHOLD = alpha_scissor;

	NORMAL_MAP = texture(normal_tex, UV).rgb;
	NORMAL_MAP_DEPTH = 1.15;
	AO = arm.r;
	ROUGHNESS = clamp(mix(arm.g, 0.76, up_snow * 0.65), 0.45, 0.95);
	METALLIC = 0.0;
	SPECULAR = 0.38;
	BACKLIGHT = mix(vec3(0.26, 0.42, 0.24), backlight_moon_tint, 0.52) * (max(arm.b, 0.18) * backlight_strength * (1.0 - up_snow * 0.45));
}
