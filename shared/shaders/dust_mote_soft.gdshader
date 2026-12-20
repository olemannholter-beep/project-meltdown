shader_type spatial;
render_mode blend_add, depth_draw_never, cull_disabled, unshaded;

uniform float brightness : hint_range(0.05, 1.5) = 0.34;

varying float v_seed;

void vertex() {
	v_seed = INSTANCE_CUSTOM.x;

	// Spherical camera-facing billboard preserving per-particle scale
	float sx = length(MODEL_MATRIX[0].xyz);
	float sy = length(MODEL_MATRIX[1].xyz);
	float sz = length(MODEL_MATRIX[2].xyz);

	mat4 mv = VIEW_MATRIX * mat4(
		INV_VIEW_MATRIX[0],
		INV_VIEW_MATRIX[1],
		INV_VIEW_MATRIX[2],
		MODEL_MATRIX[3]
	);
	mat4 scale_mat = mat4(
		vec4(sx, 0.0, 0.0, 0.0),
		vec4(0.0, sy, 0.0, 0.0),
		vec4(0.0, 0.0, sz, 0.0),
		vec4(0.0, 0.0, 0.0, 1.0)
	);
	MODELVIEW_MATRIX = mv * scale_mat;
	MODELVIEW_NORMAL_MATRIX = mat3(MODELVIEW_MATRIX);
}

void fragment() {
	vec2 centered = UV - vec2(0.5);
	float dist = length(centered) * 2.0;
	if (dist >= 1.0) {
		discard;
	}

	float gaussian = exp(-dot(centered, centered) * 18.0);
	float edge_fade = smoothstep(1.0, 0.80, dist);
	float twinkle = 0.72 + 0.28 * sin(TIME * 2.1 + v_seed * 19.0);
	float near_fade = smoothstep(0.35, 1.25, -VERTEX.z);

	float alpha = clamp(gaussian * edge_fade * twinkle * near_fade * COLOR.a * brightness, 0.0, 1.0);
	if (alpha <= 0.001) {
		discard;
	}

	ALBEDO = COLOR.rgb;
	ALPHA = alpha;
}
