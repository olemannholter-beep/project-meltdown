shader_type fog;

// Sector 84 Forward+ 3D Volumetric Fog Shader (Godot 4.7)
// Samples a seamless tileable 64^3 3D noise volume across 2 counter-drifting octaves
// (slow vertical thermal buoyancy + opposing lateral drafts) and multiplies DENSITY by
// smooth UVW box-edge & height falloff so zero FogVolume bounding-box seams ever show.

uniform sampler3D noise_tex : filter_linear, repeat_enable;

uniform vec4 fog_albedo : source_color = vec4(0.435, 0.620, 0.769, 1.0);
uniform vec4 fog_emission : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform float base_density : hint_range(0.0, 0.50) = 0.024;

// Two counter-drifting 3D octaves (subtracted from WORLD_POSITION so +Y drift rises upward!)
uniform vec3 noise_scale_a = vec3(0.11, 0.10, 0.11);
uniform vec3 noise_scale_b = vec3(0.23, 0.21, 0.23);
uniform vec3 drift_a = vec3(0.028, 0.065, -0.022);
uniform vec3 drift_b = vec3(-0.042, 0.095, 0.034);
uniform float octave_blend : hint_range(0.0, 1.0) = 0.42;
uniform float noise_low : hint_range(0.0, 0.8) = 0.22;
uniform float noise_high : hint_range(0.2, 1.0) = 0.84;
uniform float base_fill : hint_range(0.0, 1.0) = 0.30;
uniform float noise_peak : hint_range(0.5, 2.5) = 1.48;

// Smooth UVW bounding-box edge & height falloff (zero hard FogVolume edges when walking through!)
uniform vec3 edge_fade_xyz = vec3(0.26, 0.20, 0.24);
uniform float height_fade_bottom : hint_range(0.01, 0.5) = 0.14;
uniform float height_fade_top_start : hint_range(0.1, 0.98) = 0.45;
uniform float height_falloff_pow : hint_range(0.4, 3.0) = 1.25;
uniform float ellipsoid_mask : hint_range(0.0, 1.0) = 0.0;

void fog() {
	if (base_density <= 0.0001) {
		DENSITY = 0.0;
		ALBEDO = fog_albedo.rgb;
		EMISSION = vec3(0.0);
	} else {
		// Smooth XZ box-edge fade (reaches strict 0.0 with zero derivative at all 4 lateral faces)
		vec3 fade = clamp(edge_fade_xyz, vec3(0.02), vec3(0.49));
		vec2 edge_in_xz = smoothstep(vec2(0.0), fade.xz, UVW.xz);
		vec2 edge_out_xz = smoothstep(vec2(0.0), fade.xz, vec2(1.0) - UVW.xz);
		float box_mask = edge_in_xz.x * edge_in_xz.y * edge_out_xz.x * edge_out_xz.y;

		// Smooth vertical height profile (strict 0.0 at UVW.y = 0 and UVW.y = 1 — no double Y fade!)
		float h_bot = smoothstep(0.0, max(max(height_fade_bottom, fade.y * 0.5), 0.02), UVW.y);
		float h_lin = clamp(1.0 - smoothstep(min(height_fade_top_start, 0.96), 1.0, UVW.y), 0.0, 1.0);
		float h_top = pow(max(h_lin, 0.0), height_falloff_pow);
		float height_mask = h_bot * h_top;

		// Optional soft radial ellipsoid shaping for clerestory beams and thermal pool domes
		vec3 centered = (UVW - vec3(0.5)) * 2.0;
		float radial = smoothstep(1.0, 0.06, dot(centered, centered));
		float shape_mask = mix(1.0, radial, ellipsoid_mask);

		float envelope = box_mask * height_mask * shape_mask;
		if (envelope <= 0.005) {
			DENSITY = 0.0;
			ALBEDO = fog_albedo.rgb;
			EMISSION = vec3(0.0);
		} else {
			// 2-octave counter-drifting seamless 64^3 3D noise (genuine 3D billowing, never rigid sliding)
			vec3 uvw_a = WORLD_POSITION * noise_scale_a - drift_a * TIME;
			vec3 uvw_b = WORLD_POSITION * noise_scale_b - drift_b * TIME + vec3(0.37, 0.71, 0.19);
			float n_a = texture(noise_tex, uvw_a).r;
			float n_b = texture(noise_tex, uvw_b).r;
			float billow = mix(n_a, n_b, octave_blend);
			float shaped = smoothstep(noise_low, noise_high, billow);
			float noise_mod = mix(base_fill, noise_peak, shaped);

			DENSITY = base_density * envelope * noise_mod;
			ALBEDO = fog_albedo.rgb;
			EMISSION = fog_emission.rgb * envelope * noise_mod;
		}
	}
}
