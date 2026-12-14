shader_type sky;

// Sector 84 Siberian Winter Night Sky Shader (Godot 4.7 Forward+ — Phase 4)
// Overcast Arctic cloud deck, pale icy moon halo aligned with ExteriorMoonlightSun (LIGHT0),
// directional +X eastern RBMK Block 4 & VT-2 sodium-amber cloud/horizon glow (crimson on alert_tint),
// and seamless winter mist horizon blend.

uniform vec3 zenith_color : source_color = vec3(0.028, 0.060, 0.110);       // #070f1c deep arctic night
uniform vec3 horizon_color : source_color = vec3(0.118, 0.188, 0.282);      // #1e3048 overcast slate
uniform vec3 ground_color : source_color = vec3(0.075, 0.118, 0.173);       // #131e2c seamless lower mist
uniform vec3 cloud_tint : source_color = vec3(0.185, 0.285, 0.402);         // #2f4967 cold cloud ridges
uniform vec3 sodium_glow_color : source_color = vec3(0.84, 0.42, 0.14);     // eastern RBMK sodium-amber glow
uniform vec3 alert_glow_color : source_color = vec3(0.95, 0.13, 0.08);      // redline crimson cloud-glow
uniform float cloud_speed = 0.008;
uniform float moon_halo_strength : hint_range(0.0, 2.0) = 0.94;
uniform float alert_tint : hint_range(0.0, 1.0) = 0.0;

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

float cloud_fbm(vec2 p) {
	float v = 0.0;
	float amp = 0.52;
	v += amp * value_noise(p);
	p = p * 2.07 + vec2(13.1, 7.7);
	amp *= 0.5;
	v += amp * value_noise(p);
	p = p * 2.11 - vec2(5.4, 11.2);
	amp *= 0.5;
	v += amp * value_noise(p);
	return v;
}

void sky() {
	vec3 dir = normalize(EYEDIR);
	float up = clamp(dir.y, -1.0, 1.0);

	// Base vertical winter gradient with seamless ground-horizon dissolve
	float up_mask = smoothstep(-0.06, 0.62, up);
	vec3 col = mix(ground_color, horizon_color, smoothstep(-0.28, 0.02, up));
	col = mix(col, zenith_color, up_mask);

	// Drifting multi-layer Siberian overcast cloud deck above horizon
	float cloud_cover = 0.0;
	float horizon_fade = 0.0;
	if (up > -0.02) {
		float plane_y = max(up, 0.055);
		vec2 sky_uv = dir.xz / plane_y;
		vec2 drift = vec2(TIME * cloud_speed, TIME * cloud_speed * 0.42);
		float n1 = cloud_fbm(sky_uv * 0.42 + drift);
		float n2 = cloud_fbm(sky_uv * 0.88 - drift * 0.65 + vec2(4.3, 9.1));
		cloud_cover = smoothstep(0.28, 0.80, n1 * 0.65 + n2 * 0.35);
		horizon_fade = smoothstep(-0.01, 0.14, up);
		col = mix(col, cloud_tint, cloud_cover * horizon_fade * 0.68);
	}

	// Directional +X eastern RBMK Block 4 & VT-2 sodium-amber horizon & under-cloud glow
	// Shifts dramatically toward sinister crimson when alert_tint rises during reactor redline!
	vec2 hdir = normalize(dir.xz + vec2(0.00001, 0.0));
	vec2 east_plant = normalize(vec2(1.0, -0.10));
	float east_dot = clamp(dot(hdir, east_plant), 0.0, 1.0);
	float east_wide = pow(east_dot, 2.2);
	float east_core = pow(east_dot, 6.2);

	float hor_low = exp(-abs(up - 0.028) * 9.5);
	float hor_dome = exp(-max(up, 0.0) * 3.6) * smoothstep(-0.04, 0.04, up);
	vec3 plant_glow = mix(sodium_glow_color, alert_glow_color, clamp(alert_tint, 0.0, 1.0));

	// Subtle ambient distant town glow around full horizon + dominant +X RBMK sodium dome & lit cloud undersides
	col += plant_glow * hor_low * 0.08;
	col += plant_glow * hor_low * (east_wide * 0.44 + east_core * 0.56);
	col += plant_glow * hor_dome * (east_wide * 0.24 + east_core * 0.34) * (0.50 + 0.78 * cloud_cover);

	// Pale winter moon disc & misty ice halo aligned to ExteriorMoonlightSun (LIGHT0)
	if (LIGHT0_ENABLED) {
		float sun_dot = max(dot(dir, normalize(LIGHT0_DIRECTION)), 0.0);
		float halo_wide = pow(sun_dot, 10.0) * 0.22 * moon_halo_strength;
		float halo_tight = pow(sun_dot, 85.0) * 0.38 * moon_halo_strength;
		float disc = smoothstep(0.9991, 0.9996, sun_dot) * 0.85 * moon_halo_strength;
		vec3 moon_col = vec3(0.72, 0.84, 0.97);
		col += moon_col * (halo_wide + halo_tight + disc) * smoothstep(-0.03, 0.08, up);
	}

	COLOR = col;
}
