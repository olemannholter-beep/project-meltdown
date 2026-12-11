shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

// Lightweight Forward+ shader for RBMK-1000 "Schema E" (Elena) ~1,860 square channel caps.
// Reads per-instance MultiMesh COLOR (color-coded channel category + subtle tile patina)
// and samples 2K OpenGL nor_gl + arm textures with world-space triplanar projection.

uniform float uv_scale : hint_range(0.1, 6.0) = 1.65;
uniform float normal_strength : hint_range(0.0, 3.0) = 1.65;
uniform float base_roughness : hint_range(0.05, 1.0) = 0.54;
uniform float base_metallic : hint_range(0.0, 1.0) = 0.22;
uniform float redline_chatter : hint_range(0.0, 1.0) = 0.0;

uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D arm_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

varying vec3 v_world_pos;
varying vec3 v_world_nrm;
varying vec3 v_local_pos;

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.53);
	return fract(p.x * p.y);
}

void vertex() {
	vec3 pos = VERTEX;
	if (redline_chatter > 0.001 && INSTANCE_CUSTOM.x > 0.05) {
		float phase = INSTANCE_CUSTOM.y * 6.283185 + TIME * 42.0;
		pos.y += abs(sin(phase)) * 0.0032 * redline_chatter * INSTANCE_CUSTOM.x;
	}
	v_local_pos = pos;
	v_world_pos = (MODEL_MATRIX * vec4(pos, 1.0)).xyz;
	v_world_nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	VERTEX = pos;
}

void fragment() {
	vec3 wn = normalize(v_world_nrm);
	vec3 awn = abs(wn);
	bool is_x = (awn.x >= awn.y && awn.x >= awn.z);
	bool is_y = (!is_x && awn.y >= awn.z);
	vec2 dom_p = is_x ? v_world_pos.zy : (is_y ? v_world_pos.xz : v_world_pos.xy);
	vec2 dom_uv = dom_p * uv_scale;

	vec3 arm;
	vec3 bumped_w;
	if (max(awn.x, max(awn.y, awn.z)) > 0.96) {
		arm = texture(arm_tex, dom_uv).rgb;
		vec3 tn = texture(normal_tex, dom_uv).xyz * 2.0 - 1.0;
		tn.xy *= normal_strength;
		bumped_w = is_x
			? normalize(vec3(wn.x, tn.y + wn.y, tn.x + wn.z))
			: (is_y ? normalize(vec3(tn.x + wn.x, wn.y, tn.y + wn.z))
			        : normalize(vec3(tn.x + wn.x, tn.y + wn.y, wn.z)));
	} else {
		vec3 w = awn * awn * awn;
		w /= max(w.x + w.y + w.z, 1e-5);

		vec2 uv_x = v_world_pos.zy * uv_scale;
		vec2 uv_y = v_world_pos.xz * uv_scale;
		vec2 uv_z = v_world_pos.xy * uv_scale;

		arm = texture(arm_tex, uv_x).rgb * w.x
			+ texture(arm_tex, uv_y).rgb * w.y
			+ texture(arm_tex, uv_z).rgb * w.z;

		vec3 tx = texture(normal_tex, uv_x).xyz * 2.0 - 1.0;
		vec3 ty = texture(normal_tex, uv_y).xyz * 2.0 - 1.0;
		vec3 tz = texture(normal_tex, uv_z).xyz * 2.0 - 1.0;
		tx.xy *= normal_strength;
		ty.xy *= normal_strength;
		tz.xy *= normal_strength;

		bumped_w = normalize(
			vec3(wn.x, tx.y + wn.y, tx.x + wn.z) * w.x
			+ vec3(ty.x + wn.x, wn.y, ty.y + wn.z) * w.y
			+ vec3(tz.x + wn.x, tz.y + wn.y, wn.z) * w.z
		);
	}
	NORMAL = normalize((VIEW_MATRIX * vec4(bumped_w, 0.0)).xyz);

	// Per-tile boot-wear patina & beveled steel edge wear around outer tile lip
	vec2 tile_id = floor((v_world_pos.xz + vec2(0.13)) / 0.26);
	float tile_var = hash21(tile_id);
	float edge_dist = max(abs(v_local_pos.x), abs(v_local_pos.z));
	float bevel_wear = smoothstep(0.104, 0.121, edge_dist);
	float center_recess = 1.0 - smoothstep(0.024, 0.050, edge_dist);

	// Preserve rich painted enamel saturation on color-coded rods (high chroma) vs steel fuel caps
	float chroma = max(COLOR.r, max(COLOR.g, COLOR.b)) - min(COLOR.r, min(COLOR.g, COLOR.b));
	float is_painted = smoothstep(0.06, 0.20, chroma);

	vec3 base_c = COLOR.rgb * mix(0.86, 1.10, tile_var) * mix(0.76, 1.04, arm.r);
	// Dark grime inside central keyway pocket & subtle worn steel edge highlights on chamfered rim
	base_c = mix(base_c, vec3(0.045, 0.050, 0.052), center_recess * 0.72);
	base_c = mix(base_c, vec3(0.32, 0.35, 0.37), bevel_wear * mix(0.45, 0.18, is_painted));

	float rough = clamp(base_roughness + (arm.g - 0.45) * 0.34, 0.28, 0.88);
	rough = mix(rough, 0.34, bevel_wear * 0.45);
	rough = mix(rough, 0.88, center_recess * 0.65);

	float metal = mix(mix(0.42, 0.12, is_painted), 0.72, bevel_wear * (1.0 - is_painted * 0.65));
	metal = mix(metal, 0.15, center_recess * 0.55);

	ALBEDO = base_c;
	ROUGHNESS = rough;
	METALLIC = metal;
	SPECULAR = mix(0.42, 0.32, is_painted);
	AO = clamp(mix(arm.r, 0.28, center_recess * 0.72), 0.28, 1.0);
}
