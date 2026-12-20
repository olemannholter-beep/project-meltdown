shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

// Sector 84 Taiga Wind-Catenary Overhead Telegraph Wire Shader (Godot 4.7 Forward+)
// Uses Poly Haven rusty_metal_03 CC0 PBR (nor_gl + arm) darkened to frosted steel/copper wire.
// UV.x runs 0..1 along each span (strictly pinned at insulator tips: sin(UV.x * PI) == 0 at ends).
// COLOR.r encodes per-span phase seed (0..1); COLOR.g encodes lateral sway axis X (mapped 0..1 -> -1..+1);
// COLOR.b encodes lateral sway axis Z (mapped 0..1 -> -1..+1).

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D arm_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

uniform vec2 wind_dir = vec2(-0.93, 0.37);
uniform float wind_gust_strength : hint_range(0.0, 2.5) = 1.0;
uniform float wind_speed : hint_range(0.0, 4.0) = 1.15;
uniform float sway_amplitude : hint_range(0.0, 0.85) = 0.28;
uniform vec3 wire_tint : source_color = vec3(0.16, 0.18, 0.21);
uniform vec3 frost_rime_tint : source_color = vec3(0.68, 0.76, 0.85);

varying float v_world_up;

void vertex() {
	float span_u = clamp(UV.x, 0.0, 1.0);
	float pin = sin(span_u * 3.14159265);
	float span_phase = COLOR.r * 6.2831853;
	vec2 lat_axis = normalize((COLOR.gb * 2.0 - 1.0) + vec2(1e-4, 0.0));
	vec2 wd = normalize(wind_dir + vec2(1e-5, 0.0));

	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float proj = dot(wp.xz, wd);
	float gust_front = 0.58 + 0.42 * sin(proj * 0.042 - TIME * 0.52 + span_phase * 0.4);
	float eff_g = wind_gust_strength * gust_front;

	// Primary catenary pendulum sway + harmonic aeolian ripple along span
	float t = TIME * wind_speed;
	float primary = sin(t * 1.65 + span_phase) * 0.68 + sin(t * 2.85 + span_phase * 1.7) * 0.32;
	float ripple = sin(span_u * 9.4247 - t * 4.4 + span_phase) * 0.16;
	float sway_m = pin * eff_g * sway_amplitude * (0.28 + primary * 0.72 + ripple);
	// Slight upward arc lift as wire swings out laterally, plus crisp sag bounce
	float vert_m = -0.14 * abs(sway_m) * pin + pin * eff_g * 0.032 * cos(t * 3.2 + span_phase);

	VERTEX.x += lat_axis.x * sway_m;
	VERTEX.z += lat_axis.y * sway_m;
	VERTEX.y += vert_m;

	v_world_up = clamp((MODEL_MATRIX * vec4(NORMAL, 0.0)).y, -1.0, 1.0);
}

void fragment() {
	vec2 p_uv = vec2(UV.x * 26.0, UV.y * 2.0);
	vec3 alb = texture(albedo_tex, p_uv).rgb * wire_tint;
	vec3 arm = texture(arm_tex, p_uv).rgb;
	// Subtle hoarfrost rime along upward-facing wire crest
	float rime = smoothstep(0.35, 0.85, v_world_up) * 0.30;
	ALBEDO = mix(alb, frost_rime_tint, rime);
	NORMAL_MAP = texture(normal_tex, p_uv).rgb;
	NORMAL_MAP_DEPTH = 0.85;
	AO = arm.r;
	ROUGHNESS = clamp(mix(arm.g * 0.75, 0.76, rime), 0.32, 0.88);
	METALLIC = mix(0.62, 0.08, rime);
}
