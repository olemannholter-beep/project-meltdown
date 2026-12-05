shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back, specular_schlick_ggx;

// RBMK Spent Fuel Cooling Pool ("Бассейн выдержки") — crystal-clear demineralized water (Godot 4.7 Forward+).
//   - Real water column thickness from DEPTH_TEXTURE (INV_PROJECTION_MATRIX reconstruction)
//   - Beer-Lambert exponential absorption: clear at the rim/shallows -> glowing deep sapphire-cyan Cherenkov depths
//   - Smooth multi-directional calm micro-ripples (NOT stormy noise) + depth-gated screen-space refraction
//   - Dual-layer animated underwater caustics + thin bright waterline meniscus
//   - Schlick Fresnel (F0 = 0.02): glassy reflections at grazing angles, see-through looking straight down
//   - Thermal boil (concentric rings + aerated Cherenkov froth) active ONLY when boil_intensity > 0.005
//     (uniforms driven by RBMKSpentFuelRig3D: boil_center_xz, boil_intensity).

uniform sampler2D depth_tex : hint_depth_texture, filter_linear_mipmap;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;

uniform vec4 shallow_tint : source_color = vec4(0.122, 0.498, 0.604, 1.0);
uniform vec4 deep_tint : source_color = vec4(0.024, 0.176, 0.329, 1.0);
uniform vec4 boil_foam_tint : source_color = vec4(0.56, 0.80, 0.96, 1.0);
uniform float water_roughness : hint_range(0.01, 0.30) = 0.025;
uniform float wave_speed : hint_range(0.05, 1.5) = 0.32;
uniform vec2 boil_center_xz = vec2(9.55, -54.50);
uniform float boil_radius : hint_range(0.3, 3.0) = 1.35;
uniform float boil_intensity : hint_range(0.0, 1.5) = 0.0;

// Optional extras (sensible defaults, not driven by scripts)
uniform vec4 cherenkov_glow_tint : source_color = vec4(0.063, 0.439, 0.784, 1.0);
uniform float glow_strength : hint_range(0.0, 2.0) = 0.55;
uniform float ripple_strength : hint_range(0.0, 2.0) = 1.0;
uniform float refraction_strength : hint_range(0.0, 0.2) = 0.06;
uniform float caustic_strength : hint_range(0.0, 2.0) = 0.55;
uniform float absorption_scale : hint_range(0.2, 3.0) = 1.0;

varying vec3 v_world_pos;

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.53);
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

// Five smooth directional sine swells -> analytic surface slope (calm pool, peak |slope| ~0.12)
vec2 calm_slope(vec2 p, float t) {
	p += 0.10 * vec2(sin(p.y * 1.7 + t * 0.9), cos(p.x * 1.3 - t * 0.8));
	vec2 s = vec2(0.0);
	s += vec2(0.900, 0.436) * (0.036 * cos(dot(p, vec2(0.900, 0.436)) * 4.6 + t * 3.4));
	s += vec2(-0.600, 0.800) * (0.030 * cos(dot(p, vec2(-0.600, 0.800)) * 7.9 + t * 4.6));
	s += vec2(0.200, -0.980) * (0.026 * cos(dot(p, vec2(0.200, -0.980)) * 11.3 + t * 5.8));
	s += vec2(-0.960, -0.280) * (0.020 * cos(dot(p, vec2(-0.960, -0.280)) * 17.0 + t * 7.2));
	s += vec2(0.500, 0.866) * (0.014 * cos(dot(p, vec2(0.500, 0.866)) * 26.0 + t * 9.0));
	return s;
}

// Tiling interference caustic (3 iterations, ALU only, zero texture taps)
float caustic_layer(vec2 uv, float t) {
	vec2 p = mod(uv * 6.28318, 6.28318) - 250.0;
	vec2 i = p;
	float c = 1.0;
	float inten = 0.012;
	for (int n = 0; n < 3; n++) {
		float tt = t * (1.0 - 3.5 / float(n + 2));
		i = p + vec2(cos(tt - i.x) + sin(tt + i.y), sin(tt - i.y) + cos(tt + i.x));
		c += 1.0 / length(vec2(p.x / (sin(i.x + tt) / inten), p.y / (cos(i.y + tt) / inten)));
	}
	c /= 3.0;
	c = 1.17 - pow(c, 1.4);
	return clamp(pow(abs(c), 8.0), 0.0, 1.0);
}

vec3 view_from_depth(vec2 uv, float depth, mat4 inv_proj) {
	vec4 v = inv_proj * vec4(uv * 2.0 - 1.0, depth, 1.0);
	return v.xyz / v.w;
}

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = v_world_pos.xz;
	float t = TIME * wave_speed;
	vec2 slope = calm_slope(p, t) * ripple_strength;

	// Localized thermal boiling disturbance & expanding concentric surface ripples around submerged rod
	float foam_mask = 0.0;
	float boil_local = 0.0;
	if (boil_intensity > 0.005) {
		vec2 dvec = p - boil_center_xz;
		float dist = length(dvec);
		float radial_env = exp(-(dist * dist) / max(boil_radius * boil_radius * 0.48, 0.08));
		boil_local = radial_env * clamp(boil_intensity, 0.0, 1.35);

		if (boil_local > 0.005) {
			float bt = TIME * 3.4;
			float ring_a = sin(dist * 16.0 - bt * 2.4);
			float ring_b = sin(dist * 26.0 - bt * 3.6 + vnoise(p * 5.0) * 3.2);
			float churn_n = vnoise(p * 11.5 + vec2(bt * 0.55, -bt * 0.42));
			float churn_fine = vnoise(p * 22.0 - vec2(bt * 0.85, bt * 0.62));
			vec2 rdir = dist > 0.001 ? (dvec / dist) : vec2(1.0, 0.0);
			float wave_slope = (ring_a * 0.55 + ring_b * 0.35) * boil_local * 0.85;
			slope += vec2(rdir.x * wave_slope + (churn_n - 0.5) * boil_local * 0.95,
				rdir.y * wave_slope + (churn_fine - 0.5) * boil_local * 0.95) * 0.40;

			float core_boil = exp(-(dist * dist) / max(boil_radius * boil_radius * 0.16, 0.04));
			float bubble_crest = smoothstep(0.56, 0.86, churn_n * 0.52 + churn_fine * 0.48 + ring_a * 0.14);
			foam_mask = clamp((core_boil * 0.42 + radial_env * bubble_crest * 0.68) * clamp(boil_intensity, 0.0, 1.2), 0.0, 0.72);
		}
	}

	vec3 world_n = normalize(vec3(-slope.x, 1.0, -slope.y));
	NORMAL = normalize((VIEW_MATRIX * vec4(world_n, 0.0)).xyz);

	float ndotv = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float fresnel = 0.02 + 0.98 * pow(1.0 - ndotv, 5.0);

	// --- True water column thickness along the view ray (depth buffer reconstruction) ---
	vec2 suv = SCREEN_UV;
	float scene_depth = textureLod(depth_tex, suv, 0.0).r;
	vec3 p_under = view_from_depth(suv, scene_depth, INV_PROJECTION_MATRIX);
	float path = clamp(length(p_under - VERTEX), 0.0, 9.0);

	// --- Screen-space refraction (strictly depth-gated: nothing above the surface bleeds into it) ---
	vec2 offs = NORMAL.xy * refraction_strength * clamp(path, 0.0, 1.6) * 0.5;
	vec2 ruv = clamp(suv + offs, vec2(0.002), vec2(0.998));
	float r_depth = textureLod(depth_tex, ruv, 0.0).r;
	vec3 p_refr = view_from_depth(ruv, r_depth, INV_PROJECTION_MATRIX);
	if (-p_refr.z < -VERTEX.z + 0.02) {
		ruv = suv;
	}
	vec3 scene = textureLod(screen_tex, ruv, 0.0).rgb;

	// --- Dual-layer caustics projected on whatever lies below (up-facing, lit, depth-attenuated) ---
	vec3 under_world = (INV_VIEW_MATRIX * vec4(p_under, 1.0)).xyz;
	float surf_world_y = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).y;
	float under_depth = max(surf_world_y - under_world.y, 0.0);
	vec3 n_u = normalize(cross(dFdx(p_under), dFdy(p_under)) + vec3(0.0, 0.0, 1e-6));
	float up_facing = smoothstep(0.35, 0.90, abs((INV_VIEW_MATRIX * vec4(n_u, 0.0)).y));
	float ct = TIME * 0.55 + 23.0;
	float caust = caustic_layer(under_world.xz * 0.45, ct) + 0.8 * caustic_layer(under_world.xz * 0.71 + vec2(3.7, -1.9), ct * 1.17 + 5.0);
	float clarity = smoothstep(0.02, 0.35, path);
	float scene_luma = dot(scene, vec3(0.299, 0.587, 0.114));
	float lit_gate = 0.10 + min(scene_luma * 4.0, 1.0);
	vec3 caustic_add = vec3(0.30, 0.75, 0.95) * caust * caustic_strength * up_facing * exp(-under_depth * 0.55) * clarity * lit_gate;

	// --- Beer-Lambert absorption: clear shallows -> deep sapphire-cyan, plus in-scattered Cherenkov glow ---
	vec3 absorb = exp(-path * vec3(1.15, 0.36, 0.14) * absorption_scale);
	vec3 trans = (scene + caustic_add) * absorb;
	float scat_w = 1.0 - exp(-path * 0.75);
	vec3 scat_col = mix(shallow_tint.rgb, deep_tint.rgb, 1.0 - exp(-path * 0.45));
	vec3 glow = cherenkov_glow_tint.rgb * (1.0 - exp(-path * 0.60)) * glow_strength;
	vec3 under_col = trans + scat_col * scat_w * 0.55 + glow;

	// --- Thin bright waterline meniscus where the surface meets liner / submerged steel ---
	float men = 1.0 - smoothstep(0.0, 0.07, path);
	float men_mod = 0.65 + 0.35 * sin(p.x * 31.0 + p.y * 23.0 + TIME * 1.7);
	vec3 meniscus = vec3(0.55, 0.85, 1.0) * men * men_mod * 0.30;

	vec3 water_emit = under_col * (1.0 - fresnel) + meniscus;
	vec3 foam_col = boil_foam_tint.rgb;
	water_emit = mix(water_emit, foam_col * 0.42, foam_mask * 0.80);

	ALBEDO = foam_col * foam_mask * 0.50;
	// Subsurface Cherenkov light transmission through aerated boiling foam crests
	EMISSION = water_emit + foam_col * foam_mask * clamp(boil_intensity, 0.0, 1.25) * 0.88;
	ROUGHNESS = mix(water_roughness, 0.32, foam_mask);
	METALLIC = 0.0;
	SPECULAR = 0.92;
	ALPHA = 1.0;
}
