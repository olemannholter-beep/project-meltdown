shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D mosaic_tex : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D noise_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform float grout_scale : hint_range(20.0, 180.0) = 96.0;

varying vec3 v_world_pos;

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 19.19);
	return fract(p.x * p.y);
}

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 raw_art = texture(mosaic_tex, UV).rgb;

	// 2.5cm Soviet smalt-tile grid + per-tile angle jitter + chipped mortar weathering
	vec2 tile_grid = UV * vec2(grout_scale * 2.0, grout_scale);
	vec2 tile_id = floor(tile_grid);
	vec2 tile_uv = fract(tile_grid);
	float t_rand = hash21(tile_id);

	float edge = min(min(tile_uv.x, 1.0 - tile_uv.x), min(tile_uv.y, 1.0 - tile_uv.y));
	float grout_mask = 1.0 - smoothstep(0.06, 0.15, edge);

	float chip_n = texture(noise_tex, UV * 3.5 + vec2(0.19, 0.73)).r;
	float chipped = step(0.84, chip_n * 0.65 + t_rand * 0.35);

	float soot_n = texture(noise_tex, vec2(UV.x * 6.0, UV.y * 0.6)).g;
	float soot = smoothstep(0.42, 0.78, soot_n) * 0.38;

	vec3 tile_col = raw_art * mix(0.86, 1.14, t_rand);
	vec3 grout_col = vec3(0.15, 0.15, 0.14);
	vec3 col = mix(tile_col, grout_col, clamp(grout_mask + chipped * 0.85, 0.0, 1.0));
	col *= (1.0 - soot);

	vec2 tilt = (vec2(t_rand, fract(t_rand * 13.7)) - 0.5) * 0.24;
	vec3 tile_n = normalize(vec3(tilt, 1.0)) * 0.5 + 0.5;
	vec3 mortar_n = texture(normal_tex, UV * 6.0).rgb;

	ALBEDO = col;
	NORMAL_MAP = mix(tile_n, mortar_n, max(grout_mask, chipped));
	NORMAL_MAP_DEPTH = 0.75;
	ROUGHNESS = mix(0.24, 0.88, clamp(grout_mask + chipped + soot * 0.6, 0.0, 1.0));
	METALLIC = mix(0.08, 0.0, grout_mask);
	SPECULAR = mix(0.72, 0.30, max(grout_mask, chipped));
	EMISSION = raw_art * 0.12 * (1.0 - grout_mask) * (1.0 - chipped);
}
