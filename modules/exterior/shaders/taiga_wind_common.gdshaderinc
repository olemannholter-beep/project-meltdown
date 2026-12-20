// Shared Siberian Wind Deformation for Sector 84 Taiga Trees & Impostors
// Keeps LOD0/LOD1 bark, needle sprays, real-time trunk shadows, and LOD2 ridge impostors
// mathematically welded 1:1 with zero detachment, zero trunk rubber-stretching,
// and static immunity for boulders/logs/stumps (vcol.r == 0 && vcol.g == 0).

vec3 eval_taiga_wind_disp(
	vec3 world_origin,
	vec4 vcol,
	float t_sec,
	vec2 p_dir,
	float p_gust,
	float p_travel_speed,
	float p_wind_speed,
	float p_trunk_amp,
	float p_branch_amp
) {
	float trunk_w = vcol.r;
	float radial_w = vcol.g;
	if (trunk_w < 0.0005 && radial_w < 0.0005) {
		return vec3(0.0);
	}

	float branch_phase = vcol.b * 6.2831853;
	vec2 wd = normalize(p_dir + vec2(1e-5, 0.0));
	vec2 wc = vec2(-wd.y, wd.x);

	// Travelling Siberian winter gust front sweeping across the valley in wind_dir
	float proj = dot(world_origin.xz, wd);
	float cross_p = dot(world_origin.xz, wc);
	float wave_front = 0.55 + 0.45 * sin(proj * 0.048 - t_sec * p_travel_speed + sin(cross_p * 0.032 + t_sec * 0.21) * 1.35);
	float micro_gust = 0.72 + 0.28 * sin(proj * 0.14 - t_sec * (p_travel_speed * 2.1) + cross_p * 0.09);
	float eff_gust = p_gust * wave_front * micro_gust;

	// Macro trunk bend: directional lean + oscillation + crosswind sway + arc-length droop
	float t_macro = t_sec * p_wind_speed + world_origin.x * 0.17 + world_origin.z * 0.21;
	float along_bend = (0.38 * eff_gust + (0.62 * sin(t_macro) + 0.38 * sin(t_macro * 2.07 + 1.1)) * 0.52 * eff_gust) * p_trunk_amp * trunk_w;
	float cross_bend = (0.65 * cos(t_macro * 0.83 + 0.7) + 0.35 * cos(t_macro * 1.71)) * (p_trunk_amp * 0.42 * eff_gust) * trunk_w;
	vec2 bend_xz = wd * along_bend + wc * cross_bend;
	float arc_droop = -clamp(0.11 * dot(bend_xz, bend_xz), 0.0, 0.38 * trunk_w);

	// Outer branch whip & needle spray flutter with per-branch random phase
	float t_br = t_sec * (p_wind_speed * 2.35) + branch_phase + proj * 0.26;
	float br_wave = sin(t_br) * 0.68 + sin(t_br * 1.83 + 0.9) * 0.32;
	float br_lat = br_wave * p_branch_amp * radial_w * (0.35 + 0.65 * trunk_w) * (0.55 + 0.60 * eff_gust);
	float br_lift = cos(t_br * 1.31 + branch_phase * 0.5) * (p_branch_amp * 0.48) * radial_w * (0.55 + 0.50 * eff_gust);
	vec2 flutter_xz = wd * br_lat + wc * (br_lat * 0.48);

	return vec3(bend_xz.x + flutter_xz.x, arc_droop + br_lift, bend_xz.y + flutter_xz.y);
}

// Springy tactile contact bend for young saplings & roadside brush pushed by operator or Lada 2106.
// contact_pos_amp: xyz = world contact point, w = signed damped spring bend amplitude (-1..+1)
// contact_dir_rad: xz = horizontal push direction, y = radius (meters), w = max trunk height gate (meters)
vec3 eval_taiga_brush_contact_disp(
	vec3 world_origin,
	vec3 local_vert,
	vec4 vcol,
	vec4 contact_pos_amp,
	vec4 contact_dir_rad
) {
	float amp = contact_pos_amp.w;
	if (abs(amp) < 0.001) {
		return vec3(0.0);
	}
	float bend_w = max(vcol.r, vcol.g * 0.72);
	if (bend_w < 0.001) {
		return vec3(0.0);
	}
	vec2 d_xz = world_origin.xz - contact_pos_amp.xz;
	float rad = max(contact_dir_rad.y, 0.5);
	float dist2 = dot(d_xz, d_xz);
	if (dist2 > rad * rad) {
		return vec3(0.0);
	}
	float prox = 1.0 - smoothstep(0.25, rad, sqrt(dist2));
	// Restrict springy bend to low saplings & brush (entire 4m sapling bends freely; tall 12-18m trunks stay stiff!)
	float height_gate = 1.0 - smoothstep(contact_dir_rad.w * 0.72, contact_dir_rad.w * 1.06, max(local_vert.y, 0.0));
	vec2 push_dir = contact_dir_rad.xz;
	if (dot(push_dir, push_dir) < 0.0001) {
		push_dir = normalize(d_xz + vec2(0.001, 0.001));
	} else {
		push_dir = normalize(push_dir);
	}
	float lat = amp * prox * bend_w * height_gate * 0.68;
	float droop = -abs(lat) * 0.24;
	return vec3(push_dir.x * lat, droop, push_dir.y * lat);
}
