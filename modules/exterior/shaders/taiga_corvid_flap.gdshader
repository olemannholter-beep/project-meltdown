shader_type spatial;
render_mode cull_back, depth_draw_opaque;

// GPU Vertex Wing-Flap Shader for Sector 84 Winter Corvids (Rooks / Hooded Crows).
// Reads linear COLOR_0 baked by tools/forge_taiga_corvid.py:
//   COLOR.r = lateral wingtip weight (0.0 body/head/tail -> 1.0 outer primary tip)
//   COLOR.g = leading-to-trailing wing chord weight (0.0 -> 1.0)
//   COLOR.b = tail fan weight (0.0 -> 1.0)
// Reads INSTANCE_CUSTOM per bird:
//   x = phase offset (radians)
//   y = flap frequency (Hz)
//   z = flap amplitude [0.0 = stiff cold-air glide, 1.0 = full wingbeat]
//   w = shade variation [0.0..1.0]

uniform vec3 plumage_dark : source_color = vec3(0.032, 0.038, 0.046);
uniform vec3 plumage_slate : source_color = vec3(0.075, 0.088, 0.105);
uniform vec3 rim_tint : source_color = vec3(0.28, 0.36, 0.46);
uniform float rim_strength : hint_range(0.0, 0.8) = 0.22;

varying float v_shade_var;
varying float v_wing_w;

void vertex() {
	float w = clamp(COLOR.r, 0.0, 1.0);
	float chord = clamp(COLOR.g, 0.0, 1.0);
	float tail_w = clamp(COLOR.b, 0.0, 1.0);

	float phase = INSTANCE_CUSTOM.x;
	float hz = INSTANCE_CUSTOM.y;
	float amp = clamp(INSTANCE_CUSTOM.z, 0.0, 1.0);
	v_shade_var = INSTANCE_CUSTOM.w;
	v_wing_w = w;

	float bend = pow(w, 1.35);
	float base_ang = TIME * hz * 6.2831853 + phase;
	float tip_ang = base_ang - w * 0.65;
	float stroke = sin(tip_ang);

	// Vertical wingbeat + stiff upward V-dihedral during cold-air glide
	float flap_y = stroke * bend * 0.34 * amp;
	float glide_dihedral = bend * 0.085 * (1.0 - amp);
	// Wing chord feather pitch twist on down/up stroke
	float twist_y = (chord - 0.5) * cos(tip_ang) * bend * 0.065 * amp;
	// Counter-phase torso lift bob so every downstroke visibly carries body weight
	float body_bob = -sin(base_ang) * 0.038 * (1.0 - w) * amp;
	// Subtle tail pitch recovery bob
	float tail_bob = sin(base_ang - 1.1) * tail_w * 0.024 * amp;

	VERTEX.y += flap_y + glide_dihedral + twist_y + body_bob + tail_bob;
	// Slight lateral foreshortening tuck at peak stroke angles
	VERTEX.x *= 1.0 - 0.14 * stroke * stroke * bend * amp;
}

void fragment() {
	vec3 base = mix(plumage_dark, plumage_slate, v_shade_var * 0.72 + v_wing_w * 0.28);
	// Subtle cool moon/haze Fresnel edge so dark silhouettes stay legible against sky & sodium glow
	float fres = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), 3.0);
	ALBEDO = base;
	ROUGHNESS = 0.86;
	METALLIC = 0.0;
	SPECULAR = 0.20;
	EMISSION = rim_tint * fres * rim_strength * 0.22;
}
