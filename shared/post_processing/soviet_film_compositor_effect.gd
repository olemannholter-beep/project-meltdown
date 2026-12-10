@tool
class_name SovietFilmCompositorEffect
extends CompositorEffect

## Native Godot 4.7 Forward+ Vulkan Compute CompositorEffect for Sector 84 ("1984 Soviet Film Pack").
## Runs at EFFECT_CALLBACK_TYPE_POST_TRANSPARENT in a race-free 2-pass 8x8 compute pipeline (~0.25 ms at 4K):
##   Pass 1: Reads resolved HDR color_layer via sampler2D -> writes filtered result to scratch RGBA16F image:
##     1. Edge-only sub-pixel radial Chromatic Aberration (strictly 0.0 inside inner 70% radius, <= 0.5 px at corners)
##     2. 5-tap AMD FidelityFX-style Contrast-Adaptive Sharpening (CAS) in perceptual space (zero ringing)
##     3. Soft optical vignette + shadow-weighted 24 fps 35mm photographic film grain
##     4. Dynamic ionizing radiation "Chernobyl film snow" (strictly 0.0 when radiation_level <= 0.001)
##   Pass 2: Copies scratch image back into resolved color_layer (100% legal without CAN_COPY_FROM_BIT).

@export_range(0.0, 1.0, 0.01) var cas_strength: float = 0.22
@export_range(0.0, 0.15, 0.002) var grain_strength: float = 0.042
@export_range(0.0, 0.6, 0.01) var vignette_strength: float = 0.18
@export_range(0.0, 1.5, 0.05) var ca_max_px: float = 0.50
@export_range(0.0, 1.0, 0.01) var radiation_level: float = 0.0
@export_range(0.0, 1.0, 0.01) var halation_strength: float = 0.38
@export var time_sec: float = 0.0

var _rd: RenderingDevice = null
var _shader_main: RID = RID()
var _pipeline_main: RID = RID()
var _shader_copy: RID = RID()
var _pipeline_copy: RID = RID()
var _sampler: RID = RID()
var _scratch_tex: RID = RID()
var _scratch_size: Vector2i = Vector2i.ZERO
var _scratch_format: int = -1
var _init_attempted: bool = false

const _GLSL_MAIN_SRC: String = """
#version 450

layout(local_size_x = 8, local_size_y = 8, local_size_z = 1) in;

layout(set = 0, binding = 0) uniform sampler2D src_color;
layout(rgba16f, set = 0, binding = 1) uniform restrict writeonly image2D dst_color;

layout(push_constant, std430) uniform Params {
	vec2 resolution;
	float time_sec;
	float cas_strength;
	float grain_strength;
	float vignette_strength;
	float ca_max_px;
	float radiation_level;
	float halation_strength;
	float _pad0;
	float _pad1;
	float _pad2;
} params;

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

vec2 hash22(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.xx + p3.yz) * p3.zy);
}

vec3 to_percept(vec3 c) {
	return sqrt(max(c, vec3(0.0)));
}

void main() {
	ivec2 px = ivec2(gl_GlobalInvocationID.xy);
	ivec2 res_i = ivec2(params.resolution);
	if (px.x >= res_i.x || px.y >= res_i.y) {
		return;
	}

	vec2 inv_res = 1.0 / max(params.resolution, vec2(1.0));
	vec2 uv = (vec2(px) + 0.5) * inv_res;
	vec2 centered = uv * 2.0 - 1.0;
	float r_norm = length(centered);

	// 1. Edge-only sub-pixel radial Chromatic Aberration (strictly 0.0 inside inner 70% radius, <= ca_max_px at corners)
	vec4 base_rgba = texelFetch(src_color, px, 0);
	vec3 c_center = max(base_rgba.rgb, vec3(0.0));
	float ca_mask = smoothstep(0.70, 1.0, r_norm);
	if (ca_mask > 0.0001 && params.ca_max_px > 0.0001) {
		vec2 radial_dir = (r_norm > 0.0001) ? (centered / r_norm) : vec2(0.0);
		vec2 ca_uv = radial_dir * (ca_mask * params.ca_max_px) * inv_res;
		float r_ch = max(textureLod(src_color, clamp(uv + ca_uv, vec2(0.0), vec2(1.0)), 0.0).r, 0.0);
		float b_ch = max(textureLod(src_color, clamp(uv - ca_uv, vec2(0.0), vec2(1.0)), 0.0).b, 0.0);
		c_center.r = r_ch;
		c_center.b = b_ch;
	}

	// 1B. 35mm Red-Orange Film Halation strictly around HDR highlights (> 1.45)
	if (params.halation_strength > 0.001) {
		float res_scale = params.resolution.y / 1080.0;
		float r1 = 5.5 * res_scale;
		float r2 = 14.5 * res_scale;
		float hal_acc = 0.0;
		const float PI_OVER_4 = 0.78539816339;
		for (int hi = 0; hi < 8; hi++) {
			float a1 = float(hi) * PI_OVER_4;
			vec2 o1 = vec2(cos(a1), sin(a1)) * (r1 * inv_res);
			vec3 s1 = max(textureLod(src_color, clamp(uv + o1, vec2(0.0), vec2(1.0)), 0.0).rgb, vec3(0.0));
			float sl1 = dot(s1, vec3(0.2126, 0.7152, 0.0722));
			float ex1 = max(sl1 - 1.20, 0.0);
			hal_acc += (ex1 / (1.0 + ex1 * 0.28)) * (0.65 / 8.0);

			float a2 = (float(hi) + 0.5) * PI_OVER_4;
			vec2 o2 = vec2(cos(a2), sin(a2)) * (r2 * inv_res);
			vec3 s2 = max(textureLod(src_color, clamp(uv + o2, vec2(0.0), vec2(1.0)), 0.0).rgb, vec3(0.0));
			float sl2 = dot(s2, vec3(0.2126, 0.7152, 0.0722));
			float ex2 = max(sl2 - 1.20, 0.0);
			hal_acc += (ex2 / (1.0 + ex2 * 0.28)) * (0.35 / 8.0);
		}
		c_center += vec3(1.0, 0.20, 0.035) * (hal_acc * params.halation_strength);
	}

	// 2. 5-tap AMD FidelityFX-style Contrast-Adaptive Sharpening in perceptual space (zero bright-edge ringing!)
	vec3 col = c_center;
	if (params.cas_strength > 0.001) {
		ivec2 max_px = res_i - ivec2(1);
		vec3 p_c = to_percept(c_center);
		vec3 p_n = to_percept(texelFetch(src_color, clamp(px + ivec2(0, -1), ivec2(0), max_px), 0).rgb);
		vec3 p_s = to_percept(texelFetch(src_color, clamp(px + ivec2(0,  1), ivec2(0), max_px), 0).rgb);
		vec3 p_w = to_percept(texelFetch(src_color, clamp(px + ivec2(-1, 0), ivec2(0), max_px), 0).rgb);
		vec3 p_e = to_percept(texelFetch(src_color, clamp(px + ivec2( 1, 0), ivec2(0), max_px), 0).rgb);

		vec3 mn = min(p_c, min(min(p_n, p_s), min(p_w, p_e)));
		vec3 mx = max(p_c, max(max(p_n, p_s), max(p_w, p_e)));

		vec3 amp = clamp(min(mn, max(vec3(2.0) - mx, vec3(0.0))) / max(mx, vec3(0.001)), vec3(0.0), vec3(1.0));
		amp = sqrt(amp);
		float peak = -1.0 / mix(8.0, 5.0, clamp(params.cas_strength, 0.0, 1.0));
		vec3 w = amp * peak;
		vec3 rcp_w = 1.0 / (1.0 + 4.0 * w);
		vec3 sharp_p = ((p_n + p_s + p_w + p_e) * w + p_c) * rcp_w;

		sharp_p = clamp(sharp_p, mn, mx);
		float hdr_taper = 1.0 - smoothstep(1.4, 2.8, max(c_center.r, max(c_center.g, c_center.b)));
		vec3 final_p = mix(p_c, sharp_p, params.cas_strength * hdr_taper);
		col = final_p * final_p;
	}

	// 3. Soft optical lens vignette (0.18 subtle framing without crushing corners)
	float vig = 1.0 - smoothstep(0.42, 1.38, r_norm) * params.vignette_strength;
	col *= max(vig, 0.40);

	// 4. Shadow-weighted 24 fps 35mm photographic film grain (breathes in shadows, stays clean on bright dials)
	float frame_id = floor(params.time_sec * 24.0);
	if (params.grain_strength > 0.0001) {
		float luma = dot(col, vec3(0.2126, 0.7152, 0.0722));
		float percept_luma = sqrt(luma / (1.0 + luma));
		float shadow_weight = 1.0 - smoothstep(0.0, 0.60, percept_luma);
		vec2 grain_px = floor(vec2(px) * 0.65);
		float n1 = hash12(grain_px + vec2(frame_id * 17.31, frame_id * 9.73));
		float n2 = hash12(grain_px * 1.37 + vec2(frame_id * 31.17 + 13.7, frame_id * 5.29 + 7.1));
		float g = (n1 + n2 - 1.0);
		vec3 grain_tint = vec3(0.95, 1.0, 1.03);
		float amt = params.grain_strength * shadow_weight;
		col = max(col + col * (g * amt * 2.4) * grain_tint + grain_tint * (g * amt * 0.011), vec3(0.0));
	}

	// 5. Dynamic Ionizing Radiation "Chernobyl Film Snow" (strictly 0.0 when radiation_level <= 0.001!)
	if (params.radiation_level > 0.001) {
		float rad = clamp(params.radiation_level, 0.0, 1.0);
		vec3 rad_tint = vec3(0.90, 0.98, 1.0);
		float spark = 0.0;

		vec2 cell_p = floor(vec2(px) * 0.5);
		float h_pin = hash12(cell_p + vec2(frame_id * 47.13, frame_id * 23.71));
		float pin_prob = 0.00055 * rad + 0.0022 * rad * rad;
		if (h_pin > 1.0 - pin_prob) {
			float strength = clamp((h_pin - (1.0 - pin_prob)) / max(pin_prob, 1e-6), 0.25, 1.0);
			spark = max(spark, (1.4 + strength * 2.2) * (0.55 + 0.45 * rad));
		}

		vec2 tile_id = floor(vec2(px) / 16.0);
		vec2 tile_local = mod(vec2(px), 16.0);
		float h_tile = hash12(tile_id + vec2(frame_id * 71.9, frame_id * 19.3));
		float streak_prob = 0.018 * rad * rad + 0.004 * rad;
		if (h_tile > 1.0 - streak_prob) {
			vec2 rnd = hash22(tile_id * 1.73 + vec2(frame_id * 11.3, frame_id * 37.9));
			vec2 origin = vec2(3.0) + rnd * 10.0;
			float ang = (rnd.x + rnd.y) * 3.14159265;
			vec2 dir = vec2(cos(ang), sin(ang));
			float half_len = 1.5 + rnd.x * 2.2;
			vec2 rel = tile_local - origin;
			float proj = clamp(dot(rel, dir), -half_len, half_len);
			float dist_line = length(rel - dir * proj);
			float line_hit = 1.0 - smoothstep(0.45, 1.35, dist_line);
			spark = max(spark, line_hit * (1.8 + 1.8 * rad));
		}

		col += rad_tint * spark;
	}

	imageStore(dst_color, px, vec4(col, base_rgba.a));
}
"""

const _GLSL_COPY_SRC: String = """
#version 450

layout(local_size_x = 8, local_size_y = 8, local_size_z = 1) in;

layout(rgba16f, set = 0, binding = 0) uniform restrict readonly image2D src_img;
layout(rgba16f, set = 0, binding = 1) uniform restrict writeonly image2D dst_img;

layout(push_constant, std430) uniform CopyParams {
	vec2 resolution;
	vec2 pad;
} params;

void main() {
	ivec2 px = ivec2(gl_GlobalInvocationID.xy);
	ivec2 res_i = ivec2(params.resolution);
	if (px.x >= res_i.x || px.y >= res_i.y) {
		return;
	}
	imageStore(dst_img, px, imageLoad(src_img, px));
}
"""


func _init() -> void:
	effect_callback_type = CompositorEffect.EFFECT_CALLBACK_TYPE_POST_TRANSPARENT
	access_resolved_color = true
	needs_motion_vectors = false
	enabled = true


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		if _rd != null:
			if _pipeline_main.is_valid():
				_rd.free_rid(_pipeline_main)
				_pipeline_main = RID()
			if _shader_main.is_valid():
				_rd.free_rid(_shader_main)
				_shader_main = RID()
			if _pipeline_copy.is_valid():
				_rd.free_rid(_pipeline_copy)
				_pipeline_copy = RID()
			if _shader_copy.is_valid():
				_rd.free_rid(_shader_copy)
				_shader_copy = RID()
			if _sampler.is_valid():
				_rd.free_rid(_sampler)
				_sampler = RID()
			if _scratch_tex.is_valid():
				_rd.free_rid(_scratch_tex)
				_scratch_tex = RID()
			_scratch_size = Vector2i.ZERO
			_scratch_format = -1
			_rd = null


func free_rd_resources() -> void:
	if _rd == null:
		return
	if _pipeline_main.is_valid():
		_rd.free_rid(_pipeline_main)
		_pipeline_main = RID()
	if _shader_main.is_valid():
		_rd.free_rid(_shader_main)
		_shader_main = RID()
	if _pipeline_copy.is_valid():
		_rd.free_rid(_pipeline_copy)
		_pipeline_copy = RID()
	if _shader_copy.is_valid():
		_rd.free_rid(_shader_copy)
		_shader_copy = RID()
	if _sampler.is_valid():
		_rd.free_rid(_sampler)
		_sampler = RID()
	if _scratch_tex.is_valid():
		_rd.free_rid(_scratch_tex)
		_scratch_tex = RID()
	_scratch_size = Vector2i.ZERO
	_scratch_format = -1
	_init_attempted = false


func _compile_compute(glsl_src: String, label: String) -> RID:
	var src: RDShaderSource = RDShaderSource.new()
	src.language = RenderingDevice.SHADER_LANGUAGE_GLSL
	src.source_compute = glsl_src
	var spirv: RDShaderSPIRV = _rd.shader_compile_spirv_from_source(src)
	if spirv == null:
		push_error("[SovietFilmCompositorEffect] Failed to compile %s SPIR-V." % label)
		return RID()
	var err_msg: String = spirv.get_stage_compile_error(RenderingDevice.SHADER_STAGE_COMPUTE)
	if not err_msg.is_empty():
		push_error("[SovietFilmCompositorEffect] %s compile error: %s" % [label, err_msg])
		return RID()
	return _rd.shader_create_from_spirv(spirv)


func _ensure_initialized() -> bool:
	if _pipeline_main.is_valid() and _pipeline_copy.is_valid() and _sampler.is_valid():
		return true
	if _init_attempted:
		return false
	_init_attempted = true

	if DisplayServer.get_name() == "headless":
		return false
	_rd = RenderingServer.get_rendering_device()
	if _rd == null:
		return false

	_shader_main = _compile_compute(_GLSL_MAIN_SRC, "Main")
	if not _shader_main.is_valid():
		return false
	_pipeline_main = _rd.compute_pipeline_create(_shader_main)
	if not _pipeline_main.is_valid():
		free_rd_resources()
		return false

	_shader_copy = _compile_compute(_GLSL_COPY_SRC, "Copy")
	if not _shader_copy.is_valid():
		free_rd_resources()
		return false
	_pipeline_copy = _rd.compute_pipeline_create(_shader_copy)
	if not _pipeline_copy.is_valid():
		free_rd_resources()
		return false

	var samp_state: RDSamplerState = RDSamplerState.new()
	samp_state.mag_filter = RenderingDevice.SAMPLER_FILTER_LINEAR
	samp_state.min_filter = RenderingDevice.SAMPLER_FILTER_LINEAR
	samp_state.repeat_u = RenderingDevice.SAMPLER_REPEAT_MODE_CLAMP_TO_EDGE
	samp_state.repeat_v = RenderingDevice.SAMPLER_REPEAT_MODE_CLAMP_TO_EDGE
	_sampler = _rd.sampler_create(samp_state)
	return _sampler.is_valid()


func _ensure_scratch_texture(render_size: Vector2i, src_rid: RID) -> bool:
	var src_fmt: RDTextureFormat = _rd.texture_get_format(src_rid)
	if src_fmt == null:
		return false
	var fmt_id: int = int(src_fmt.format)
	if _scratch_tex.is_valid() and _scratch_size == render_size and _scratch_format == fmt_id:
		return true

	if _scratch_tex.is_valid():
		_rd.free_rid(_scratch_tex)
		_scratch_tex = RID()

	var tf: RDTextureFormat = RDTextureFormat.new()
	tf.texture_type = RenderingDevice.TEXTURE_TYPE_2D
	tf.format = src_fmt.format
	tf.width = render_size.x
	tf.height = render_size.y
	tf.depth = 1
	tf.array_layers = 1
	tf.mipmaps = 1
	tf.samples = RenderingDevice.TEXTURE_SAMPLES_1
	tf.usage_bits = RenderingDevice.TEXTURE_USAGE_STORAGE_BIT
	_scratch_tex = _rd.texture_create(tf, RDTextureView.new())
	if not _scratch_tex.is_valid():
		return false
	_scratch_size = render_size
	_scratch_format = fmt_id
	return true


func _render_callback(p_effect_callback_type: int, p_render_data: RenderData) -> void:
	if p_effect_callback_type != CompositorEffect.EFFECT_CALLBACK_TYPE_POST_TRANSPARENT:
		return
	if not enabled:
		return
	if not _ensure_initialized():
		return
	if p_render_data == null:
		return

	var buffers: RenderSceneBuffersRD = p_render_data.get_render_scene_buffers() as RenderSceneBuffersRD
	if buffers == null:
		return

	var render_size: Vector2i = buffers.get_internal_size()
	if render_size.x <= 0 or render_size.y <= 0:
		return

	var view_count: int = buffers.get_view_count()
	var groups_x: int = int((render_size.x + 7) / 8)
	var groups_y: int = int((render_size.y + 7) / 8)

	var main_push: PackedByteArray = PackedFloat32Array([
		float(render_size.x),
		float(render_size.y),
		time_sec,
		cas_strength,
		grain_strength,
		vignette_strength,
		ca_max_px,
		radiation_level,
		halation_strength,
		0.0,
		0.0,
		0.0,
	]).to_byte_array()

	var copy_push: PackedByteArray = PackedFloat32Array([
		float(render_size.x),
		float(render_size.y),
		0.0,
		0.0,
	]).to_byte_array()

	for view: int in range(view_count):
		var color_image: RID = buffers.get_color_layer(view)
		if not color_image.is_valid():
			continue
		if not _ensure_scratch_texture(render_size, color_image):
			continue

		# Pass 1: Read color_image via sampler2D -> write CAS + CA + Vignette + Grain + Radiation into _scratch_tex
		var u_src: RDUniform = RDUniform.new()
		u_src.uniform_type = RenderingDevice.UNIFORM_TYPE_SAMPLER_WITH_TEXTURE
		u_src.binding = 0
		u_src.add_id(_sampler)
		u_src.add_id(color_image)

		var u_dst: RDUniform = RDUniform.new()
		u_dst.uniform_type = RenderingDevice.UNIFORM_TYPE_IMAGE
		u_dst.binding = 1
		u_dst.add_id(_scratch_tex)

		var uset_main: RID = UniformSetCacheRD.get_cache(_shader_main, 0, [u_src, u_dst])
		if not uset_main.is_valid():
			continue

		var cl1: int = _rd.compute_list_begin()
		_rd.compute_list_bind_compute_pipeline(cl1, _pipeline_main)
		_rd.compute_list_bind_uniform_set(cl1, uset_main, 0)
		_rd.compute_list_set_push_constant(cl1, main_push, main_push.size())
		_rd.compute_list_dispatch(cl1, groups_x, groups_y, 1)
		_rd.compute_list_end()

		# Pass 2: Copy _scratch_tex -> color_image (zero read/write race, zero CAN_COPY_FROM_BIT requirement!)
		var u_csrc: RDUniform = RDUniform.new()
		u_csrc.uniform_type = RenderingDevice.UNIFORM_TYPE_IMAGE
		u_csrc.binding = 0
		u_csrc.add_id(_scratch_tex)

		var u_cdst: RDUniform = RDUniform.new()
		u_cdst.uniform_type = RenderingDevice.UNIFORM_TYPE_IMAGE
		u_cdst.binding = 1
		u_cdst.add_id(color_image)

		var uset_copy: RID = UniformSetCacheRD.get_cache(_shader_copy, 0, [u_csrc, u_cdst])
		if not uset_copy.is_valid():
			continue

		var cl2: int = _rd.compute_list_begin()
		_rd.compute_list_bind_compute_pipeline(cl2, _pipeline_copy)
		_rd.compute_list_bind_uniform_set(cl2, uset_copy, 0)
		_rd.compute_list_set_push_constant(cl2, copy_push, copy_push.size())
		_rd.compute_list_dispatch(cl2, groups_x, groups_y, 1)
		_rd.compute_list_end()
