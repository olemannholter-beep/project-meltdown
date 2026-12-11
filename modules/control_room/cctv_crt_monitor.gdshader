shader_type spatial;
render_mode unshaded, cull_back;

uniform sampler2D cctv_tex : source_color, filter_nearest;
uniform vec3 phosphor_tint : source_color = vec3(0.55, 0.96, 0.68);
uniform float agc_gain : hint_range(0.5, 4.0) = 2.05;
uniform float emission_boost : hint_range(0.5, 3.0) = 1.45;
uniform float time_sec = 0.0;
uniform float cam_seed = 0.0;

void fragment() {
	vec3 raw = texture(cctv_tex, UV).rgb;

	// Crisp CRT horizontal scanlines + subtle vignette + 50Hz analog hum bar
	float scan = 0.86 + 0.14 * sin(UV.y * 160.0 * 3.14159265);
	vec2 dv = UV - vec2(0.5);
	float vig = clamp(1.0 - dot(dv, dv) * 0.72, 0.42, 1.0);
	float hum = 0.95 + 0.05 * sin(UV.y * 6.2831853 - time_sec * 1.4 + cam_seed);
	float grain = fract(sin(dot(floor(UV * vec2(256.0, 160.0)), vec2(12.9898, 78.233)) + floor(time_sec * 12.0 + cam_seed * 17.0)) * 43758.5453);
	float noise = 0.94 + 0.08 * grain;

	// OSD color-key preservation so REC dot & camera headers stay razor-sharp
	vec3 final_col;
	if (raw.r > 0.82 && raw.g < 0.22 && raw.b < 0.22) {
		final_col = vec3(1.0, 0.16, 0.16) * 1.35;
	} else if (raw.g > 0.86 && raw.r < 0.22 && raw.b < 0.35) {
		final_col = vec3(0.42, 1.0, 0.60) * 1.25;
	} else {
		float lum = dot(raw, vec3(0.299, 0.587, 0.114));
		float lifted = pow(clamp(lum * agc_gain, 0.0, 1.0), 0.72);
		vec3 color_lift = pow(clamp(raw * agc_gain, 0.0, 1.0), vec3(0.76));
		vec3 mono = phosphor_tint * lifted;
		final_col = mix(mono, color_lift, 0.18) * scan * vig * hum * noise;
	}

	ALBEDO = final_col;
	EMISSION = final_col * emission_boost;
}
