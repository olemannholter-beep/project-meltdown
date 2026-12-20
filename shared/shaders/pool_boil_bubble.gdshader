shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, unshaded;

// Specular Hollow-Center Underwater Boiling Bubble Shader for Spent Fuel Cooling Pool.
//   - Immutable per-particle seed via INSTANCE_CUSTOM.z (zero sort strobing!)
//   - Translucent hollow bubble center with crisp Cherenkov Fresnel rim & upper-left specular glint
//   - Clips cleanly at world-space water_surface_y (-0.45m) so bubbles burst AT the water surface!

uniform vec4 bubble_rim_color : source_color = vec4(0.46, 0.78, 1.00, 1.0);
uniform vec4 bubble_glint_color : source_color = vec4(0.88, 0.96, 1.00, 1.0);
uniform float water_surface_y = -0.45;
uniform float bubble_opacity : hint_range(0.0, 1.0) = 0.78;
uniform float wobble_amplitude : hint_range(0.0, 0.15) = 0.045;

varying float v_seed;
varying float v_life;
varying float v_world_y;

void vertex() {
	float raw_seed = INSTANCE_CUSTOM.z;
	v_seed = fract(sin(raw_seed * 127.1 + 3.17) * 43758.5453);
	v_life = clamp(INSTANCE_CUSTOM.y, 0.0, 1.0);

	// Gentle organic buoyant lateral wobble as bubble rises through water
	vec3 world_origin = MODEL_MATRIX[3].xyz;
	float phase = TIME * (4.2 + v_seed * 3.0) + v_seed * 6.28318;
	world_origin.x += sin(phase) * wobble_amplitude * v_life;
	world_origin.z += cos(phase * 0.87 + 1.3) * wobble_amplitude * v_life;
	v_world_y = world_origin.y;

	float sx = length(MODEL_MATRIX[0].xyz);
	float sy = length(MODEL_MATRIX[1].xyz);
	float sz = length(MODEL_MATRIX[2].xyz);

	// Slight oblate spheroid squish for larger rising bubbles
	float squish_x = 1.0 + 0.12 * sin(phase * 1.4);
	float squish_y = 1.0 / squish_x;

	mat4 mv = VIEW_MATRIX * mat4(
		INV_VIEW_MATRIX[0],
		INV_VIEW_MATRIX[1],
		INV_VIEW_MATRIX[2],
		vec4(world_origin, 1.0)
	);
	mat4 scale_mat = mat4(
		vec4(sx * squish_x, 0.0, 0.0, 0.0),
		vec4(0.0, sy * squish_y, 0.0, 0.0),
		vec4(0.0, 0.0, sz, 0.0),
		vec4(0.0, 0.0, 0.0, 1.0)
	);
	MODELVIEW_MATRIX = mv * scale_mat;
	MODELVIEW_NORMAL_MATRIX = mat3(MODELVIEW_MATRIX);
}

void fragment() {
	// Never let underwater bubbles (even their top rim!) poke above the pool water plane!
	float below_surface = smoothstep(water_surface_y - 0.015, water_surface_y - 0.15, v_world_y);
	if (below_surface <= 0.005) {
		discard;
	}

	vec2 c = (UV - vec2(0.5)) * 2.0;
	float r = length(c);
	if (r >= 1.0) {
		discard;
	}

	// Hollow sphere shell: translucent center, crisp Cherenkov Fresnel rim + bright specular highlight
	float rim = smoothstep(0.32, 0.86, r) * (1.0 - smoothstep(0.86, 1.0, r));
	float core_tint = (1.0 - r * r) * 0.22;
	vec2 glint_pos = vec2(-0.30, -0.32);
	float glint = exp(-dot(c - glint_pos, c - glint_pos) * 14.0);
	float sub_glint = exp(-dot(c - vec2(0.28, 0.32), c - vec2(0.28, 0.32)) * 20.0) * 0.42;

	float shell_alpha = clamp((rim * 0.86 + core_tint + glint * 0.95 + sub_glint) * bubble_opacity * COLOR.a * below_surface, 0.0, 0.96);
	if (shell_alpha <= 0.01) {
		discard;
	}

	vec3 col = mix(bubble_rim_color.rgb * COLOR.rgb * 1.15, bubble_glint_color.rgb * 1.25, clamp(glint * 0.90 + rim * 0.32, 0.0, 1.0));
	ALBEDO = col;
	ALPHA = shell_alpha;
}
