shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

// Sector 84 Deep Glossy Leaded Armored Viewport Glass (0 texture taps — ultra-lean 4K!).
// Renders thick bottle-green/black nuclear safety glass with crisp dark steel wire-mesh grid
// on BOTH X-facing side doors and Z-facing blast door portholes, plus Fresnel reflection.

uniform vec4 glass_deep_color : source_color = vec4(0.028, 0.068, 0.052, 1.0); // #07110d leaded bottle-green black
uniform vec4 glass_rim_tint : source_color = vec4(0.065, 0.145, 0.118, 1.0);   // Subtle cold leaded-glass Fresnel sheen
uniform vec4 wire_color : source_color = vec4(0.025, 0.028, 0.030, 1.0);       // Dark embedded steel wire mesh
uniform vec4 grime_color : source_color = vec4(0.042, 0.046, 0.044, 1.0);      // Subtle corner dust/condensation

uniform float base_roughness : hint_range(0.04, 0.35) = 0.095;
uniform float wire_spacing_m : hint_range(0.015, 0.12) = 0.034;
uniform float wire_thickness : hint_range(0.02, 0.22) = 0.085;
uniform float grime_strength : hint_range(0.0, 1.0) = 0.36;
uniform float depth_glow : hint_range(0.0, 0.15) = 0.028;

varying vec3 v_local_pos;
varying vec3 v_local_nrm;

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.5);
	return fract(p.x * p.y);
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
	vec3 ms = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
	v_local_pos = VERTEX * ms;
	v_local_nrm = abs(normalize(NORMAL));
}

void fragment() {
	// Axis-aware metric pane coords so wire-mesh grid stays perfectly square on X, Y, and Z viewports!
	vec2 pane_p = (v_local_nrm.x >= v_local_nrm.y && v_local_nrm.x >= v_local_nrm.z)
		? v_local_pos.zy
		: ((v_local_nrm.y >= v_local_nrm.z) ? v_local_pos.xz : v_local_pos.xy);

	vec2 grid_c = pane_p / max(wire_spacing_m, 0.01);
	vec2 grid_d = abs(fract(grid_c - 0.5) - 0.5) * 2.0;
	vec2 fw = clamp(fwidth(grid_c), vec2(0.02), vec2(0.35));
	float wx = 1.0 - smoothstep(wire_thickness, wire_thickness + fw.x * 1.35, grid_d.x);
	float wy = 1.0 - smoothstep(wire_thickness, wire_thickness + fw.y * 1.35, grid_d.y);
	float wire_mask = max(wx, wy);

	// Subtle glass wipe & dust streaks + thick leaded perimeter vignette (0 texture taps)
	float streak = vnoise(vec2(pane_p.x * 14.0, pane_p.y * 4.5)) * 0.6 + vnoise(pane_p * 26.0) * 0.4;
	float wipe = sin((pane_p.x + pane_p.y) * 28.0 + streak * 2.4) * 0.5 + 0.5;
	float grime = smoothstep(0.46, 0.86, streak) * grime_strength;

	float ndotv = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	float fres = pow(1.0 - ndotv, 2.8);

	vec3 steel_wire_col = mix(wire_color.rgb, vec3(0.14, 0.16, 0.17), fres * 0.65);
	vec3 col = mix(glass_deep_color.rgb, glass_rim_tint.rgb, clamp(fres * 0.82 + wipe * 0.08, 0.0, 1.0));
	col = mix(col, grime_color.rgb, grime * 0.46);
	col = mix(col, steel_wire_col, wire_mask * 0.94);

	ALBEDO = col;
	ROUGHNESS = clamp(mix(base_roughness, 0.30, grime * 0.65 + wipe * 0.15) + wire_mask * 0.34, 0.06, 0.65);
	METALLIC = mix(0.16, 0.72, wire_mask);
	SPECULAR = mix(0.88, 0.52, grime * 0.50 + wire_mask * 0.35);
	// Subtle interior leaded-glass depth sheen so portholes never crush to a flat #000000 hole
	EMISSION = glass_rim_tint.rgb * depth_glow * (1.0 - wire_mask * 0.88) * (1.0 - grime * 0.55) * (0.45 + 0.55 * fres);
}
