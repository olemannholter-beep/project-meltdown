shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform vec4 daylight_color : source_color = vec4(0.357, 0.518, 0.769, 1.0);
uniform vec4 soot_color : source_color = vec4(0.045, 0.050, 0.052, 1.0);
uniform vec4 wire_color : source_color = vec4(0.06, 0.065, 0.07, 1.0);
uniform float emission_energy : hint_range(0.0, 0.85) = 0.52;
uniform float base_roughness : hint_range(0.05, 1.0) = 0.58;
uniform float base_metallic : hint_range(0.0, 1.0) = 0.08;
uniform float wire_spacing_m : hint_range(0.04, 0.40) = 0.095;
uniform float wire_thickness : hint_range(0.01, 0.25) = 0.055;
uniform float grime_strength : hint_range(0.0, 1.0) = 0.94;
uniform vec2 pane_size_m = vec2(5.85, 3.76);

varying vec3 v_local_pos;
varying vec3 v_local_nrm;
varying vec3 v_world_pos;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float value_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float fbm(vec2 p) {
	float sum = 0.0;
	float amp = 0.5;
	mat2 rot = mat2(vec2(0.80, 0.60), vec2(-0.60, 0.80));
	for (int i = 0; i < 3; i++) {
		sum += amp * value_noise(p);
		p = rot * p * 2.07 + vec2(13.7, 7.1);
		amp *= 0.5;
	}
	return sum;
}

void vertex() {
	v_local_pos = VERTEX;
	v_local_nrm = abs(NORMAL);
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	// Pane/axis-aligned steel wire-mesh reinforcement grid (works on X-facing clerestories AND Z-facing blast door viewports!)
	vec2 pane_local = (v_local_nrm.x >= v_local_nrm.z) ? v_local_pos.zy : v_local_pos.xy;
	vec2 grid_coord = pane_local / max(wire_spacing_m, 0.01);
	vec2 grid_dist = abs(fract(grid_coord - 0.5) - 0.5) * 2.0;
	vec2 fw = clamp(fwidth(grid_coord), vec2(0.015), vec2(0.35));
	float wx = 1.0 - smoothstep(wire_thickness, wire_thickness + fw.x * 1.4, grid_dist.x);
	float wy = 1.0 - smoothstep(wire_thickness, wire_thickness + fw.y * 1.4, grid_dist.y);
	float wire_mask = max(wx, wy);

	// Perimeter soot vignette around steel window frame + mullion joints
	float edge_u = min(UV.x, 1.0 - UV.x);
	float edge_v = min(UV.y, 1.0 - UV.y);
	float perim_vignette = 1.0 - smoothstep(0.01, 0.16, min(edge_u, edge_v));

	float mu_x = abs(fract((UV.x - 0.10) * 5.0 + 0.5) - 0.5) * 0.20;
	float mullion_soot_x = 1.0 - smoothstep(0.008, 0.048, mu_x);
	float d_h1 = abs(UV.y - 0.22);
	float d_h2 = abs(UV.y - 0.50);
	float d_h3 = abs(UV.y - 0.78);
	float mullion_soot_y = 1.0 - smoothstep(0.010, 0.060, min(d_h1, min(d_h2, d_h3)));

	// Sill-edge soot settling & procedural frost/condensation rain streaks
	float norm_y = clamp((v_local_pos.y / max(pane_size_m.y * 0.5, 0.10)) * 0.5 + 0.5, 0.0, 1.0);
	float sill_soot = pow(1.0 - norm_y, 2.2) * 0.85;
	float streaks = fbm(vec2(v_world_pos.z * 1.15, v_world_pos.y * 0.35));
	float frost = fbm(v_world_pos.zy * 2.60 + vec2(3.1, 7.4));

	float raw_grime = max(perim_vignette * 0.92, max(mullion_soot_x, mullion_soot_y) * 0.65);
	raw_grime = max(raw_grime, sill_soot * (0.55 + 0.55 * streaks));
	raw_grime += (streaks * 0.32 + frost * 0.18) - 0.14;
	float grime = clamp(raw_grime * grime_strength, 0.0, 0.94);

	vec3 glass_albedo = mix(daylight_color.rgb * 0.62, soot_color.rgb, grime);
	glass_albedo = mix(glass_albedo, wire_color.rgb, wire_mask * 0.88);

	ALBEDO = glass_albedo;
	ROUGHNESS = clamp(mix(base_roughness, 0.88, grime * 0.70 + frost * 0.25), 0.35, 0.95);
	METALLIC = mix(base_metallic, 0.55, wire_mask * 0.70);

	float light_transmission = (1.0 - grime * 0.86) * (1.0 - wire_mask * 0.88) * (0.82 + 0.18 * frost);
	EMISSION = daylight_color.rgb * min(emission_energy, 0.85) * light_transmission;
	ALPHA = clamp(0.70 + grime * 0.25 + wire_mask * 0.24, 0.68, 0.96);
}
