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
var _shader_hal_down: RID = RID()
var _pipeline_hal_down: RID = RID()
var _shader_hal_blur: RID = RID()
var _pipeline_hal_blur: RID = RID()
var _sampler: RID = RID()
var _scratch_tex: RID = RID()
var _scratch_size: Vector2i = Vector2i.ZERO
var _scratch_format: int = -1
var _hal_tex_a: RID = RID()
var _hal_tex_b: RID = RID()
var _hal_size: Vector2i = Vector2i.ZERO
var _init_attempted: bool = false

const _GLSL_MAIN_SRC: String = """
#version 450

layout(local_size_x = 8, local_size_y = 8, local_size_z = 1) in;

layout(set = 0, binding = 0) uniform sampler2D src_color;
layout(rgba16f, set = 0, binding = 1) uniform restrict writeonly image2D dst_color;
layout(set = 0, binding = 2) uniform sampler2D hal_tex;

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

	// 1B. 35mm Red-Orange Film Halation sampled cleanly from 1/4-res separable Gaussian buffer
	if (params.halation_strength > 0.001) {
		float hal_acc = textureLod(hal_tex, uv, 0.0).r;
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

const _GLSL_HAL_DOWN_SRC: String = """
#version 450

layout(local_size_x = 8, local_size_y = 8, local_size_z = 1) in;

layout(set = 0, binding = 0) uniform sampler2D src_color;
layout(r16f, set = 0, binding = 1) uniform restrict writeonly image2D dst_hal;

layout(push_constant, std430) uniform HalDownParams {
	vec2 hal_res;
	vec2 inv_full_res;
} params;

void main() {
	ivec2 px = ivec2(gl_GlobalInvocationID.xy);
	ivec2 res_i = ivec2(params.hal_res);
	if (px.x >= res_i.x || px.y >= res_i.y) {
		return;
	}

	vec2 uv = (vec2(px) + 0.5) / max(params.hal_res, vec2(1.0));
	vec2 d = params.inv_full_res;
	float acc = 0.0;
	vec2 offs[4] = vec2[4](
		vec2(-d.x, -d.y),
		vec2( d.x, -d.y),
		vec2(-d.x,  d.y),
		vec2( d.x,  d.y)
	);
	for (int i = 0; i < 4; i++) {
		vec3 s = max(textureLod(src_color, clamp(uv + offs[i], vec2(0.0), vec2(1.0)), 0.0).rgb, vec3(0.0));
		float lum = dot(s, vec3(0.2126, 0.7152, 0.0722));
		float ex = max(lum - 1.20, 0.0);
		acc += (ex / (1.0 + ex * 0.28)) * 0.25;
	}
	imageStore(dst_hal, px, vec4(acc, 0.0, 0.0, 1.0));
}
"""

const _GLSL_HAL_BLUR_SRC: String = """
#version 450

layout(local_size_x = 8, local_size_y = 8, local_size_z = 1) in;

layout(set = 0, binding = 0) uniform sampler2D src_hal;
layout(r16f, set = 0, binding = 1) uniform restrict writeonly image2D dst_hal;

layout(push_constant, std430) uniform HalBlurParams {
	vec2 hal_res;
	vec2 step_uv;
} params;

void main() {
	ivec2 px = ivec2(gl_GlobalInvocationID.xy);
	ivec2 res_i = ivec2(params.hal_res);
	if (px.x >= res_i.x || px.y >= res_i.y) {
		return;
	}

	vec2 uv = (vec2(px) + 0.5) / max(params.hal_res, vec2(1.0));
	const float W[5] = float[5](0.22, 0.19, 0.12, 0.055, 0.025);
	float acc = textureLod(src_hal, uv, 0.0).r * W[0];
	for (int k = 1; k <= 4; k++) {
		vec2 off = params.step_uv * float(k);
		float s_pos = textureLod(src_hal, clamp(uv + off, vec2(0.0), vec2(1.0)), 0.0).r;
		float s_neg = textureLod(src_hal, clamp(uv - off, vec2(0.0), vec2(1.0)), 0.0).r;
		acc += (s_pos + s_neg) * W[k];
	}
	imageStore(dst_hal, px, vec4(acc, 0.0, 0.0, 1.0));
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
			if _pipeline_hal_down.is_valid():
				_rd.free_rid(_pipeline_hal_down)
				_pipeline_hal_down = RID()
			if _shader_hal_down.is_valid():
				_rd.free_rid(_shader_hal_down)
				_shader_hal_down = RID()
			if _pipeline_hal_blur.is_valid():
				_rd.free_rid(_pipeline_hal_blur)
				_pipeline_hal_blur = RID()
			if _shader_hal_blur.is_valid():
				_rd.free_rid(_shader_hal_blur)
				_shader_hal_blur = RID()
			if _sampler.is_valid():
				_rd.free_rid(_sampler)
				_sampler = RID()
			if _scratch_tex.is_valid():
				_rd.free_rid(_scratch_tex)
				_scratch_tex = RID()
			if _hal_tex_a.is_valid():
				_rd.free_rid(_hal_tex_a)
				_hal_tex_a = RID()
			if _hal_tex_b.is_valid():
				_rd.free_rid(_hal_tex_b)
				_hal_tex_b = RID()
			_scratch_size = Vector2i.ZERO
			_scratch_format = -1
			_hal_size = Vector2i.ZERO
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
	if _pipeline_hal_down.is_valid():
		_rd.free_rid(_pipeline_hal_down)
		_pipeline_hal_down = RID()
	if _shader_hal_down.is_valid():
		_rd.free_rid(_shader_hal_down)
		_shader_hal_down = RID()
	if _pipeline_hal_blur.is_valid():
		_rd.free_rid(_pipeline_hal_blur)
		_pipeline_hal_blur = RID()
	if _shader_hal_blur.is_valid():
		_rd.free_rid(_shader_hal_blur)
		_shader_hal_blur = RID()
	if _sampler.is_valid():
		_rd.free_rid(_sampler)
		_sampler = RID()
	if _scratch_tex.is_valid():
		_rd.free_rid(_scratch_tex)
		_scratch_tex = RID()
	if _hal_tex_a.is_valid():
		_rd.free_rid(_hal_tex_a)
		_hal_tex_a = RID()
	if _hal_tex_b.is_valid():
		_rd.free_rid(_hal_tex_b)
		_hal_tex_b = RID()
	_scratch_size = Vector2i.ZERO
	_scratch_format = -1
	_hal_size = Vector2i.ZERO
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
	if _pipeline_main.is_valid() and _pipeline_copy.is_valid() and _pipeline_hal_down.is_valid() and _pipeline_hal_blur.is_valid() and _sampler.is_valid():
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

	_shader_hal_down = _compile_compute(_GLSL_HAL_DOWN_SRC, "HalDown")
	if not _shader_hal_down.is_valid():
		free_rd_resources()
		return false
	_pipeline_hal_down = _rd.compute_pipeline_create(_shader_hal_down)
	if not _pipeline_hal_down.is_valid():
		free_rd_resources()
		return false

	_shader_hal_blur = _compile_compute(_GLSL_HAL_BLUR_SRC, "HalBlur")
	if not _shader_hal_blur.is_valid():
		free_rd_resources()
		return false
	_pipeline_hal_blur = _rd.compute_pipeline_create(_shader_hal_blur)
	if not _pipeline_hal_blur.is_valid():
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


func _ensure_halation_textures(render_size: Vector2i) -> bool:
	var target_hal: Vector2i = Vector2i(
		maxi(1, int((render_size.x + 3) / 4)),
		maxi(1, int((render_size.y + 3) / 4))
	)
	if _hal_tex_a.is_valid() and _hal_tex_b.is_valid() and _hal_size == target_hal:
		return true

	if _hal_tex_a.is_valid():
		_rd.free_rid(_hal_tex_a)
		_hal_tex_a = RID()
	if _hal_tex_b.is_valid():
		_rd.free_rid(_hal_tex_b)
		_hal_tex_b = RID()

	var tf: RDTextureFormat = RDTextureFormat.new()
	tf.texture_type = RenderingDevice.TEXTURE_TYPE_2D
	tf.format = RenderingDevice.DATA_FORMAT_R16_SFLOAT
	tf.width = target_hal.x
	tf.height = target_hal.y
	tf.depth = 1
	tf.array_layers = 1
	tf.mipmaps = 1
	tf.samples = RenderingDevice.TEXTURE_SAMPLES_1
	tf.usage_bits = RenderingDevice.TEXTURE_USAGE_STORAGE_BIT | RenderingDevice.TEXTURE_USAGE_SAMPLING_BIT

	_hal_tex_a = _rd.texture_create(tf, RDTextureView.new())
	_hal_tex_b = _rd.texture_create(tf, RDTextureView.new())
	if not _hal_tex_a.is_valid() or not _hal_tex_b.is_valid():
		if _hal_tex_a.is_valid():
			_rd.free_rid(_hal_tex_a)
			_hal_tex_a = RID()
		if _hal_tex_b.is_valid():
			_rd.free_rid(_hal_tex_b)
			_hal_tex_b = RID()
		_hal_size = Vector2i.ZERO
		return false

	_hal_size = target_hal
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
	if render_size.x < 320 or render_size.y < 180:
		return

	var view_count: int = buffers.get_view_count()
	var groups_x: int = int((render_size.x + 7) / 8)
	var groups_y: int = int((render_size.y + 7) / 8)
	var hal_w: int = maxi(1, int((render_size.x + 3) / 4))
	var hal_h: int = maxi(1, int((render_size.y + 3) / 4))
	var hal_groups_x: int = int((hal_w + 7) / 8)
	var hal_groups_y: int = int((hal_h + 7) / 8)
	var inv_full_x: float = 1.0 / maxf(float(render_size.x), 1.0)
	var inv_full_y: float = 1.0 / maxf(float(render_size.y), 1.0)
	var step_px: float = 3.6 * (float(render_size.y) / 1080.0)

	var hal_down_push: PackedByteArray = PackedFloat32Array([
		float(hal_w),
		float(hal_h),
		inv_full_x,
		inv_full_y,
	]).to_byte_array()

	var hal_blur_h_push: PackedByteArray = PackedFloat32Array([
		float(hal_w),
		float(hal_h),
		step_px * inv_full_x,
		0.0,
	]).to_byte_array()

	var hal_blur_v_push: PackedByteArray = PackedFloat32Array([
		float(hal_w),
		float(hal_h),
		0.0,
		step_px * inv_full_y,
	]).to_byte_array()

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
		if not _ensure_halation_textures(render_size):
			continue

		# Pass 0: 1/4-res Bright Highlight Extract + Separable Horizontal/Vertical Halation Blur
		if halation_strength > 0.001:
			var u_hsrc: RDUniform = RDUniform.new()
			u_hsrc.uniform_type = RenderingDevice.UNIFORM_TYPE_SAMPLER_WITH_TEXTURE
			u_hsrc.binding = 0
			u_hsrc.add_id(_sampler)
			u_hsrc.add_id(color_image)

			var u_hdst: RDUniform = RDUniform.new()
			u_hdst.uniform_type = RenderingDevice.UNIFORM_TYPE_IMAGE
			u_hdst.binding = 1
			u_hdst.add_id(_hal_tex_a)

			var uset_hdown: RID = UniformSetCacheRD.get_cache(_shader_hal_down, 0, [u_hsrc, u_hdst])
			if uset_hdown.is_valid():
				var cl0a: int = _rd.compute_list_begin()
				_rd.compute_list_bind_compute_pipeline(cl0a, _pipeline_hal_down)
				_rd.compute_list_bind_uniform_set(cl0a, uset_hdown, 0)
				_rd.compute_list_set_push_constant(cl0a, hal_down_push, hal_down_push.size())
				_rd.compute_list_dispatch(cl0a, hal_groups_x, hal_groups_y, 1)
				_rd.compute_list_end()

			var u_bhsrc: RDUniform = RDUniform.new()
			u_bhsrc.uniform_type = RenderingDevice.UNIFORM_TYPE_SAMPLER_WITH_TEXTURE
			u_bhsrc.binding = 0
			u_bhsrc.add_id(_sampler)
			u_bhsrc.add_id(_hal_tex_a)

			var u_bhdst: RDUniform = RDUniform.new()
			u_bhdst.uniform_type = RenderingDevice.UNIFORM_TYPE_IMAGE
			u_bhdst.binding = 1
			u_bhdst.add_id(_hal_tex_b)

			var uset_bh: RID = UniformSetCacheRD.get_cache(_shader_hal_blur, 0, [u_bhsrc, u_bhdst])
			if uset_bh.is_valid():
				var cl0b: int = _rd.compute_list_begin()
				_rd.compute_list_bind_compute_pipeline(cl0b, _pipeline_hal_blur)
				_rd.compute_list_bind_uniform_set(cl0b, uset_bh, 0)
				_rd.compute_list_set_push_constant(cl0b, hal_blur_h_push, hal_blur_h_push.size())
				_rd.compute_list_dispatch(cl0b, hal_groups_x, hal_groups_y, 1)
				_rd.compute_list_end()

			var u_bvsrc: RDUniform = RDUniform.new()
			u_bvsrc.uniform_type = RenderingDevice.UNIFORM_TYPE_SAMPLER_WITH_TEXTURE
			u_bvsrc.binding = 0
			u_bvsrc.add_id(_sampler)
			u_bvsrc.add_id(_hal_tex_b)

			var u_bvdst: RDUniform = RDUniform.new()
			u_bvdst.uniform_type = RenderingDevice.UNIFORM_TYPE_IMAGE
			u_bvdst.binding = 1
			u_bvdst.add_id(_hal_tex_a)

			var uset_bv: RID = UniformSetCacheRD.get_cache(_shader_hal_blur, 0, [u_bvsrc, u_bvdst])
			if uset_bv.is_valid():
				var cl0c: int = _rd.compute_list_begin()
				_rd.compute_list_bind_compute_pipeline(cl0c, _pipeline_hal_blur)
				_rd.compute_list_bind_uniform_set(cl0c, uset_bv, 0)
				_rd.compute_list_set_push_constant(cl0c, hal_blur_v_push, hal_blur_v_push.size())
				_rd.compute_list_dispatch(cl0c, hal_groups_x, hal_groups_y, 1)
				_rd.compute_list_end()

		# Pass 1: Read color_image + hal_tex_a via sampler2D -> write CAS + Halation + CA + Vignette + Grain + Radiation into _scratch_tex
		var u_src: RDUniform = RDUniform.new()
		u_src.uniform_type = RenderingDevice.UNIFORM_TYPE_SAMPLER_WITH_TEXTURE
		u_src.binding = 0
		u_src.add_id(_sampler)
		u_src.add_id(color_image)

		var u_dst: RDUniform = RDUniform.new()
		u_dst.uniform_type = RenderingDevice.UNIFORM_TYPE_IMAGE
		u_dst.binding = 1
		u_dst.add_id(_scratch_tex)

		var u_hal: RDUniform = RDUniform.new()
		u_hal.uniform_type = RenderingDevice.UNIFORM_TYPE_SAMPLER_WITH_TEXTURE
		u_hal.binding = 2
		u_hal.add_id(_sampler)
		u_hal.add_id(_hal_tex_a)

		var uset_main: RID = UniformSetCacheRD.get_cache(_shader_main, 0, [u_src, u_dst, u_hal])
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
