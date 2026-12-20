shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, ambient_light_disabled, specular_disabled;

// Sector 84 Forward+ Real-Lit Volumetric Steam & Vapor Shader (Godot 4.7 Reverse-Z)
// Key guarantees:
//   1. Seamless pre-baked 256x256 RGBA8 billow/erosion texture (ZERO procedural fragment FBM!)
//   2. Immutable per-particle random UV offsets from INSTANCE_CUSTOM.z + age-driven edge erosion
//      from INSTANCE_CUSTOM.y (ZERO linear TIME UV wallpaper scrolling, ZERO view-depth sort strobing!)
//   3. Real Forward+ custom light() using NORMAL = VIEW soft spherical wrapping + forward-scattering
//      translucency (ATTENUATION * LIGHT_COLOR) so plumes react live to rotating #ff2a2a beacons,
//      window-mullion clerestory shafts, lamp #7 flicker, facility_mw brownouts & #2b6eff Cherenkov!
//   4. Subtle dark slate ambient floor (#090d11) so unlit shadow wisps never turn pitch-black soot.

uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
uniform sampler2D billow_tex : filter_linear_mipmap, repeat_enable;

uniform vec4 steam_color_core : source_color = vec4(0.86, 0.91, 0.95, 1.0);
uniform vec4 steam_color_edge : source_color = vec4(0.56, 0.65, 0.72, 1.0);
uniform vec4 ambient_floor_color : source_color = vec4(0.0353, 0.0510, 0.0667, 1.0); // #090d11 sRGB

uniform float light_response : hint_range(0.2, 4.0) = 1.65;
uniform float wrap_amount : hint_range(0.2, 1.2) = 0.85;
uniform float forward_scatter_strength : hint_range(0.0, 2.5) = 1.15;
uniform float density_multiplier : hint_range(0.0, 1.8) = 0.48;
uniform float max_alpha : hint_range(0.05, 0.85) = 0.46;
uniform float depth_fade_distance : hint_range(0.1, 3.5) = 1.25;
uniform float near_fade_start : hint_range(0.1, 2.5) = 0.55;
uniform float near_fade_end : hint_range(0.5, 4.5) = 2.10;
uniform float tex_scale : hint_range(0.25, 3.0) = 0.82;
uniform float erosion_strength : hint_range(0.0, 1.2) = 0.88;
uniform float radial_softness : hint_range(2.0, 6.0) = 3.2;

varying vec2 v_uv_off_a;
varying vec2 v_uv_off_b;
varying vec2 v_curl_cs;
varying float v_life;

void vertex() {
	// Immutable per-particle random seed from INSTANCE_CUSTOM.z (anim_offset 0..1, speed 0)
	float s0 = INSTANCE_CUSTOM.z;
	float h1 = fract(sin(s0 * 127.1 + 1.37) * 43758.5453);
	float h2 = fract(sin(s0 * 269.5 + 4.19) * 43758.5453);
	float h3 = fract(sin(s0 * 419.2 + 7.91) * 43758.5453);
	float h4 = fract(sin(s0 * 571.7 + 2.63) * 43758.5453);

	v_life = clamp(INSTANCE_CUSTOM.y, 0.0, 1.0);
	v_uv_off_a = vec2(h1, h2);
	v_uv_off_b = vec2(h3, h4);

	// Gentle per-particle static orientation + slow age-driven curl (zero dizzying spin, zero TIME scroll!)
	float curl_sign = (h4 > 0.5) ? 1.0 : -1.0;
	float ang = (h1 - 0.5) * 6.2831853 + v_life * 0.42 * curl_sign;
	v_curl_cs = vec2(cos(ang), sin(ang));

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
	MODELVIEW_NORMAL_MATRIX = mat3(VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], vec4(0.0, 0.0, 0.0, 1.0)));
}

void fragment() {
	vec2 centered = UV - vec2(0.5);
	float dist = length(centered) * 2.0;
	if (dist >= 0.96) {
		discard;
	}

	// Compact Gaussian early in life -> softer broader envelope as vapor expands
	float falloff_k = mix(radial_softness * 1.18, radial_softness * 0.72, v_life);
	float gauss = exp(-dist * dist * falloff_k);
	float edge_env = smoothstep(0.96, 0.18, dist);
	float radial_mask = gauss * edge_env;

	// Fast early-out before texture & depth lookups on outer transparent pixels (4K 60 FPS!)
	if (radial_mask * COLOR.a * density_multiplier <= 0.012) {
		discard;
	}

	// Curled local puff coordinates expanding slightly with age (ZERO linear UV wallpaper scrolling!)
	vec2 curled = vec2(
		v_curl_cs.x * centered.x - v_curl_cs.y * centered.y,
		v_curl_cs.y * centered.x + v_curl_cs.x * centered.y
	);
	float age_zoom = mix(0.86, 1.14, v_life);
	vec2 uv_a = curled * (tex_scale * age_zoom) + v_uv_off_a;
	vec4 tap_a = texture(billow_tex, uv_a);

	// Second uncorrelated tap softly warped by tap_a (breaks repetition across puffs with zero procedural noise!)
	vec2 warp = (tap_a.rg - vec2(0.5)) * mix(0.08, 0.19, v_life);
	vec2 uv_b = centered * (tex_scale * 1.48) + warp + v_uv_off_b;
	vec4 tap_b = texture(billow_tex, uv_b);

	// R = coarse billow, G = fine curling wisps, B = uncorrelated erosion breakup, A = puff thickness
	float billow_body = tap_a.r * 0.50 + tap_b.b * 0.30 + tap_a.g * 0.20;
	float thickness = clamp(tap_a.a * 0.65 + tap_a.r * 0.35, 0.0, 1.0);

	// Age-driven edge erosion: young puffs keep full textured billow breakup (zero flat circular snowballs!),
	// while older wisps dissolve from the outer rim inward into delicate curling tendrils as v_life -> 1.
	float edge_erode_bias = dist * mix(0.14, 0.30, v_life);
	float erode_lo = mix(0.05, 0.58, pow(v_life, 1.05) * erosion_strength) + edge_erode_bias;
	float erode_hi = mix(0.68, 0.96, v_life * 0.85) + edge_erode_bias * 0.35;
	float vapor_wisp = smoothstep(erode_lo, max(erode_hi, erode_lo + 0.09), billow_body);

	float puff_body = radial_mask * mix(0.06, 1.24, vapor_wisp);

	// Forward+ Reverse-Z soft geometry depth fade + camera near fade
	float scene_depth_raw = texture(depth_tex, SCREEN_UV).r;
	vec4 scene_ndc = vec4(SCREEN_UV * 2.0 - 1.0, scene_depth_raw, 1.0);
	vec4 scene_view = INV_PROJECTION_MATRIX * scene_ndc;
	scene_view.xyz /= max(abs(scene_view.w), 0.0001);
	float depth_diff = VERTEX.z - scene_view.z;
	float soft_depth = smoothstep(0.0, depth_fade_distance, depth_diff);
	float near_fade = smoothstep(near_fade_start, near_fade_end, -VERTEX.z);

	float final_alpha = clamp(puff_body * COLOR.a * density_multiplier * soft_depth * near_fade, 0.0, max_alpha);
	if (final_alpha <= 0.008) {
		discard;
	}

	// Neutral physical vapor albedo modulated by puff density (all color comes from REAL Forward+ lights!)
	vec3 base_albedo = mix(steam_color_edge.rgb, steam_color_core.rgb, clamp(puff_body * 1.15 + thickness * 0.22, 0.0, 1.0)) * COLOR.rgb;
	ALBEDO = base_albedo;
	ALPHA = final_alpha;
	// Camera-facing spherical base normal for soft wrap lighting in light()
	NORMAL = VIEW;
	// Subtle dark slate ambient floor (#090d11) so completely unlit shadow wisps never turn black soot
	EMISSION = ambient_floor_color.rgb * mix(0.75, 1.15, thickness) * mix(0.85, 1.0, vapor_wisp);
}

void light() {
	// Soft spherical wrapped diffuse around camera-facing NORMAL (= VIEW)
	float ndotl = dot(NORMAL, LIGHT);
	float wrap_diff = clamp((ndotl + wrap_amount) / (1.0 + wrap_amount), 0.0, 1.0);
	wrap_diff = mix(0.28, 1.0, wrap_diff * wrap_diff);

	// Forward-scattering translucency (silver-lining glow when backlit by shafts, beacons, or Cherenkov!)
	float radial_thin = clamp(length(UV - vec2(0.5)) * 2.0, 0.0, 1.0);
	float back_dot = clamp(dot(-LIGHT, VIEW), 0.0, 1.0);
	float fwd_scatter = pow(back_dot, 2.6) * forward_scatter_strength * mix(0.55, 1.25, radial_thin);

	// Soft omnidirectional multi-scatter term so steam plumes catch nearby beacons & lamps cleanly
	float scatter = (wrap_diff * 0.72 + fwd_scatter + 0.18) * light_response;
	vec3 safe_light = clamp(max(LIGHT_COLOR, vec3(0.0)), vec3(0.0), vec3(160.0));
	float safe_att = clamp(max(ATTENUATION, 0.0), 0.0, 4.0);
	vec3 contrib = ALBEDO * (safe_light / 3.14159265) * safe_att * scatter;
	// Chroma-preserving soft HDR shoulder prevents near-field Cherenkov/beacon blowout to clipped white!
	float peak = max(contrib.r, max(contrib.g, contrib.b));
	if (peak > 1.15) {
		float compressed = 1.15 + (peak - 1.15) / (1.0 + (peak - 1.15) * 0.90);
		contrib *= compressed / peak;
	}
	DIFFUSE_LIGHT += contrib;
}
