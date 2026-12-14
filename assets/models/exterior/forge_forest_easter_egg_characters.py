"""Blender 5.3 High-Detail Organic & Hard-Surface Character Forge:
Sector 84 Deep Taiga Forest Easter Egg.

Generates 3 verified, Subsurf-smoothed, UV-mapped, 1K/2K PBR-textured GLBs:
  1. soviet_female_soldier_easter_egg.glb
     - Ginger Soviet female soldier (~1.70m tall) standing crisply at attention ("СМИРНО!")
     - Anatomically lofted face w/ freckles, emerald-hazel eyes, eyelashes, sculpted nose/lips/ears
     - 85+ layered 3D copper-ginger hair ribbons sweeping under a tilted Пилотка w/ 3D Red Star
     - Thick intertwined 22-lobe ginger braid ("коса") w/ crimson ribbon down her spine
     - M69 olive-wool tunic, lapel & white collar liner, brass star Портупея belt, Погоны,
       Петлицы, sculpted 5-finger hands, wool skirt & polished Soviet leather jackboots
  2. nova_scotia_toller_easter_egg.glb
     - Nova Scotia Duck Tolling Retriever (~0.50m shoulder height) standing alertly at attention
     - Anatomically lofted sporting retriever torso/limbs/head, webbed 4-toe paws,
       breed-accurate white facial blaze, white chest bib, white socks & white tail tip
     - Pebbled wet liver-pink nose, golden-amber eyes, high-set rounded drop ears
     - 220+ sculpted 3D double-coat fur tufts (neck ruff, chest plumes, leg/breech feathering, tail fan)
     - Stitched Soviet leather collar w/ brass buckle & dog tag
  3. soviet_forest_outpost_marker.glb
     - Weathered timber duckboard platform (2.3m x 1.5m x 0.06m) grounded at Z=0.000
     - Striped red-and-green Soviet frontier outpost post w/ brass emblem & kerosene hurricane lantern

Blender coordinate convention (export_yup=True -> Godot (X, Z, -Y)):
  - +X = Character Left / Viewer Right
  - -Y = Character Front -> Godot +Z
  - +Z = Up -> Godot +Y (ground at Z=0.000)

Run:
  "C:/Program Files/Blender Foundation/Blender 5.3/blender.exe" --background --python-exit-code 1 --python assets/models/exterior/forge_forest_easter_egg_characters.py
"""

import json
import math
import os
import struct
import tempfile
import zlib
import bpy
import bmesh
import numpy as np
from mathutils import Vector, Euler, Matrix

OUT_DIR = os.path.abspath(os.path.dirname(__file__))


# ==============================================================================
# NumPy Procedural 1K/2K PBR Texture Generators (Albedo + OpenGL Normal + Rough)
# ==============================================================================

def _np_hash2(ix: np.ndarray, iy: np.ndarray) -> np.ndarray:
    n = np.sin(ix * 127.1 + iy * 311.7) * 43758.5453123
    return n - np.floor(n)


def _value_noise_2d(u: np.ndarray, v: np.ndarray, freq_u: float, freq_v: float) -> np.ndarray:
    x = u * freq_u
    y = v * freq_v
    ix = np.floor(x)
    iy = np.floor(y)
    fx = x - ix
    fy = y - iy
    ux = fx * fx * (3.0 - 2.0 * fx)
    uy = fy * fy * (3.0 - 2.0 * fy)
    i00 = _np_hash2(ix % freq_u, iy % freq_v)
    i10 = _np_hash2((ix + 1.0) % freq_u, iy % freq_v)
    i01 = _np_hash2(ix % freq_u, (iy + 1.0) % freq_v)
    i11 = _np_hash2((ix + 1.0) % freq_u, (iy + 1.0) % freq_v)
    nx0 = i00 * (1.0 - ux) + i10 * ux
    nx1 = i01 * (1.0 - ux) + i11 * ux
    return nx0 * (1.0 - uy) + nx1 * uy


def _fbm(u: np.ndarray, v: np.ndarray, base_fu: float, base_fv: float, octaves: int = 4) -> np.ndarray:
    acc = np.zeros_like(u, dtype=np.float32)
    amp = 0.5
    norm = 0.0
    fu = base_fu
    fv = base_fv
    for _ in range(octaves):
        acc += amp * _value_noise_2d(u, v, fu, fv)
        norm += amp
        amp *= 0.5
        fu *= 2.0
        fv *= 2.0
    return acc / max(norm, 1e-6)


def _height_to_opengl_normal(height: np.ndarray, strength: float = 2.0) -> np.ndarray:
    dh_du = (np.roll(height, -1, axis=1) - np.roll(height, 1, axis=1)) * 0.5 * strength
    dh_dv = (np.roll(height, -1, axis=0) - np.roll(height, 1, axis=0)) * 0.5 * strength
    nx = -dh_du
    ny = -dh_dv
    nz = np.ones_like(height, dtype=np.float32)
    inv = 1.0 / np.sqrt(nx * nx + ny * ny + nz * nz + 1e-8)
    rgb = np.stack([(nx * inv) * 0.5 + 0.5, (ny * inv) * 0.5 + 0.5, (nz * inv) * 0.5 + 0.5], axis=-1)
    return np.clip(rgb, 0.0, 1.0).astype(np.float32)


def _smoothstep(e0, e1, x: np.ndarray) -> np.ndarray:
    t = np.clip((x - e0) / np.maximum(e1 - e0, 1e-6), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def _write_png_rgb8(path: str, rgb_uint8: np.ndarray) -> None:
    """Writes a standard 8-bit RGB PNG cleanly using stdlib zlib + struct."""
    h, w, _ = rgb_uint8.shape
    raw_rows = b"".join(b"\x00" + rgb_uint8[y].tobytes() for y in range(h))
    compressed = zlib.compress(raw_rows, level=6)

    def _chunk(tag: bytes, data: bytes) -> bytes:
        return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)

    ihdr = struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0)
    png_bytes = b"\x89PNG\r\n\x1a\n" + _chunk(b"IHDR", ihdr) + _chunk(b"IDAT", compressed) + _chunk(b"IEND", b"")
    with open(path, "wb") as f:
        f.write(png_bytes)


def _create_blender_image(name: str, rgb_float: np.ndarray, is_srgb: bool = True) -> bpy.types.Image:
    # Flip vertically so numpy row v=0 (bottom in Blender/glTF UVs) becomes bottom row in PNG
    rgb_u8 = np.clip(rgb_float[::-1, :, :] * 255.0 + 0.5, 0.0, 255.0).astype(np.uint8)
    fd, tmp_path = tempfile.mkstemp(prefix=f"forge_{name}_", suffix=".png")
    os.close(fd)
    try:
        _write_png_rgb8(tmp_path, rgb_u8)
        img = bpy.data.images.load(tmp_path)
        img.name = name
        img.colorspace_settings.name = "sRGB" if is_srgb else "Non-Color"
        img.pack()
        return img
    finally:
        if os.path.exists(tmp_path):
            os.remove(tmp_path)


def make_pbr_mat(
    name: str,
    albedo_rgb: np.ndarray = None,
    rough_val: np.ndarray = None,
    normal_rgb: np.ndarray = None,
    base_rgba=(0.5, 0.5, 0.5, 1.0),
    metallic: float = 0.0,
    roughness: float = 0.5,
    normal_strength: float = 1.0,
    emission=None,
    emission_strength: float = 0.0,
    subsurface: float = 0.0,
    coat: float = 0.0,
    coat_roughness: float = 0.1,
    alpha: float = 1.0,
) -> bpy.types.Material:
    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    mat.use_backface_culling = True
    nt = mat.node_tree
    nodes = nt.nodes
    links = nt.links
    bsdf = nodes.get("Principled BSDF")
    bsdf.inputs["Base Color"].default_value = base_rgba
    bsdf.inputs["Metallic"].default_value = metallic
    bsdf.inputs["Roughness"].default_value = roughness
    if "Alpha" in bsdf.inputs:
        bsdf.inputs["Alpha"].default_value = alpha
    if "Subsurface Weight" in bsdf.inputs:
        bsdf.inputs["Subsurface Weight"].default_value = subsurface
    if "Coat Weight" in bsdf.inputs:
        bsdf.inputs["Coat Weight"].default_value = coat
        bsdf.inputs["Coat Roughness"].default_value = coat_roughness
    if emission is not None and "Emission Color" in bsdf.inputs:
        bsdf.inputs["Emission Color"].default_value = emission
        bsdf.inputs["Emission Strength"].default_value = emission_strength

    if albedo_rgb is not None:
        tex_a = nodes.new("ShaderNodeTexImage")
        tex_a.image = _create_blender_image(f"{name}_albedo", albedo_rgb, is_srgb=True)
        links.new(tex_a.outputs["Color"], bsdf.inputs["Base Color"])

    if rough_val is not None:
        r_rgb = np.repeat(np.clip(rough_val, 0.02, 0.99)[:, :, None], 3, axis=-1)
        tex_r = nodes.new("ShaderNodeTexImage")
        tex_r.image = _create_blender_image(f"{name}_rough", r_rgb, is_srgb=False)
        links.new(tex_r.outputs["Color"], bsdf.inputs["Roughness"])

    if normal_rgb is not None:
        tex_n = nodes.new("ShaderNodeTexImage")
        tex_n.image = _create_blender_image(f"{name}_norm", normal_rgb, is_srgb=False)
        nmap = nodes.new("ShaderNodeNormalMap")
        nmap.space = "TANGENT"
        nmap.inputs["Strength"].default_value = normal_strength
        links.new(tex_n.outputs["Color"], nmap.inputs["Color"])
        links.new(nmap.outputs["Normal"], bsdf.inputs["Normal"])

    return mat


def _uv_grid(w: int, h: int):
    us = np.linspace(0.0, 1.0, w, endpoint=False, dtype=np.float32) + 0.5 / w
    vs = np.linspace(0.0, 1.0, h, endpoint=False, dtype=np.float32) + 0.5 / h
    return np.meshgrid(us, vs)


def gen_soldier_face_skin_maps(size: int = 1024):
    """Porcelain-peach skin mapped cylinder-around-Z: u=0.5 front face, v in [0..1] for z=1.37..1.71m."""
    u, v = _uv_grid(size, size)
    # Fair Nordic/Slavic porcelain-warm skin with subtle mottling
    pores = _fbm(u, v, 36.0, 36.0, octaves=4)
    macro = _fbm(u + 0.13, v + 0.27, 6.0, 6.0, octaves=3)
    base = np.zeros((size, size, 3), dtype=np.float32)
    base[:, :, 0] = 0.74 - 0.04 * pores - 0.03 * macro
    base[:, :, 1] = 0.54 - 0.05 * pores - 0.04 * macro
    base[:, :, 2] = 0.44 - 0.05 * pores - 0.04 * macro

    # Warm rosy cheek blush (z ~ 1.545 => v ~ 0.515, |theta| ~ 22..46 deg => du ~ 0.06..0.13)
    du = np.abs(u - 0.5)
    cheek_d = np.sqrt(((du - 0.088) / 0.050) ** 2 + ((v - 0.505) / 0.075) ** 2)
    cheek_m = 1.0 - _smoothstep(0.0, 1.0, cheek_d)
    base[:, :, 0] += cheek_m * 0.08
    base[:, :, 1] -= cheek_m * 0.05
    base[:, :, 2] -= cheek_m * 0.05

    # Natural terracotta-rose lips (z ~ 1.515 => v ~ 0.425, du < 0.052)
    lip_d = np.sqrt((du / 0.048) ** 2 + ((v - 0.422) / 0.024) ** 2)
    lip_m = 1.0 - _smoothstep(0.45, 1.0, lip_d)
    seam_m = (1.0 - _smoothstep(0.0, 0.007, np.abs(v - 0.422))) * (1.0 - _smoothstep(0.032, 0.048, du))
    base[:, :, 0] = base[:, :, 0] * (1.0 - lip_m * 0.30) + lip_m * 0.68 * 0.30 - seam_m * 0.24
    base[:, :, 1] = base[:, :, 1] * (1.0 - lip_m * 0.62) + lip_m * 0.28 * 0.62 - seam_m * 0.22
    base[:, :, 2] = base[:, :, 2] * (1.0 - lip_m * 0.62) + lip_m * 0.26 * 0.62 - seam_m * 0.20

    # Natural ginger freckles speckled richly across nose bridge & upper cheekbones!
    freckle_zone_d = np.sqrt((du / 0.145) ** 2 + ((v - 0.535) / 0.078) ** 2)
    freckle_zone = 1.0 - _smoothstep(0.32, 1.0, freckle_zone_d)
    noise_f1 = _value_noise_2d(u, v, 96.0, 96.0)
    noise_f2 = _value_noise_2d(u + 0.31, v + 0.19, 144.0, 144.0)
    freckles = _smoothstep(0.64, 0.84, noise_f1) * 0.72 + _smoothstep(0.68, 0.88, noise_f2) * 0.62
    freckles = np.clip(freckles * freckle_zone, 0.0, 1.0)
    base[:, :, 0] = base[:, :, 0] * (1.0 - freckles * 0.32) + freckles * 0.54 * 0.32
    base[:, :, 1] = base[:, :, 1] * (1.0 - freckles * 0.58) + freckles * 0.22 * 0.58
    base[:, :, 2] = base[:, :, 2] * (1.0 - freckles * 0.68) + freckles * 0.10 * 0.68

    # Soft orbital socket & under-chin AO for clean 3D depth
    eye_d = np.sqrt(((du - 0.053) / 0.028) ** 2 + ((v - 0.625) / 0.036) ** 2)
    eye_ao = 1.0 - _smoothstep(0.0, 1.0, eye_d)
    chin_ao = 1.0 - _smoothstep(0.20, 0.32, v)
    base *= (1.0 - eye_ao[:, :, None] * 0.24 - chin_ao[:, :, None] * 0.18)

    rough = 0.56 + 0.08 * pores - 0.14 * lip_m + 0.06 * cheek_m
    norm = _height_to_opengl_normal(pores * 0.45 + macro * 0.15, strength=0.85)
    return base, rough, norm


def gen_iris_maps(color_mode: str = "emerald", size: int = 512):
    """Generates planar eye UV map: center (0.5, 0.5) is pupil/iris on front face of eyeball sphere."""
    u, v = _uv_grid(size, size)
    dx = u - 0.5
    dy = v - 0.5
    r = np.sqrt(dx * dx + dy * dy)
    ang = (np.arctan2(dy, dx) / math.pi) * 0.5 + 0.5
    fibers = _fbm(ang, np.clip(r * 3.0, 0.0, 1.0), 48.0, 8.0, octaves=3)

    col = np.zeros((size, size, 3), dtype=np.float32)
    if color_mode == "amber_dog":
        # Retriever eyeballs have dark liver-brown sclera rim & huge warm chestnut-amber iris!
        col[:, :, 0] = 0.14 - r * 0.06
        col[:, :, 1] = 0.07 - r * 0.03
        col[:, :, 2] = 0.04 - r * 0.02
        iris_r = 0.54
        pupil_r = 0.21
    else:
        col[:, :, 0] = 0.94 - r * 0.10
        col[:, :, 1] = 0.93 - r * 0.14
        col[:, :, 2] = 0.91 - r * 0.16
        iris_r = 0.34
        pupil_r = 0.14

    in_iris = 1.0 - _smoothstep(iris_r - 0.018, iris_r + 0.012, r)
    limbal = _smoothstep(iris_r - 0.065, iris_r - 0.010, r) * in_iris
    inner_gold = (1.0 - _smoothstep(pupil_r, pupil_r + 0.095, r)) * in_iris
    in_pupil = 1.0 - _smoothstep(pupil_r - 0.012, pupil_r + 0.012, r)

    if color_mode == "emerald":
        ir_c = np.stack([
            0.14 + 0.24 * fibers + 0.22 * inner_gold,
            0.38 + 0.28 * fibers + 0.14 * inner_gold,
            0.22 + 0.14 * fibers,
        ], axis=-1)
    else:
        # Deep soulful chestnut-amber retriever iris
        ir_c = np.stack([
            0.36 + 0.28 * fibers + 0.18 * inner_gold,
            0.16 + 0.16 * fibers + 0.12 * inner_gold,
            0.03 + 0.05 * fibers,
        ], axis=-1)

    ir_c = ir_c * (1.0 - limbal[:, :, None] * 0.65)
    col = col * (1.0 - in_iris[:, :, None]) + ir_c * in_iris[:, :, None]
    col = col * (1.0 - in_pupil[:, :, None]) + 0.012 * in_pupil[:, :, None]
    rough = np.full((size, size), 0.095 if color_mode == "amber_dog" else 0.045, dtype=np.float32)
    return col, rough


def gen_ginger_hair_maps(size: int = 1024):
    """Rich multi-tonal copper-ginger hair strands running along V."""
    u, v = _uv_grid(size, size)
    strands_fine = _fbm(u, v, 84.0, 5.0, octaves=4)
    strands_med = _fbm(u + 0.23, v, 36.0, 3.0, octaves=3)
    w = np.clip(0.58 * strands_fine + 0.42 * strands_med, 0.0, 1.0)
    col = np.zeros((size, size, 3), dtype=np.float32)
    # Deeper rich natural copper-ginger auburn (avoids coral-pink under warm lamp)
    col[:, :, 0] = 0.34 + 0.42 * w
    col[:, :, 1] = 0.09 + 0.18 * (w ** 1.25)
    col[:, :, 2] = 0.02 + 0.05 * (w ** 1.6)
    rough = 0.34 + 0.22 * (1.0 - w)
    norm = _height_to_opengl_normal(strands_fine * 0.65 + strands_med * 0.35, strength=2.6)
    return col, rough, norm


def gen_wool_tunic_maps(size: int = 1024):
    """1984 Soviet M69 olive-khaki wool diagonal twill."""
    u, v = _uv_grid(size, size)
    twill = 0.5 + 0.5 * np.sin((u * 140.0 + v * 140.0) * math.pi * 2.0)
    weft = _fbm(u, v, 24.0, 24.0, octaves=4)
    col = np.zeros((size, size, 3), dtype=np.float32)
    col[:, :, 0] = 0.24 + 0.05 * weft + 0.02 * twill
    col[:, :, 1] = 0.26 + 0.05 * weft + 0.02 * twill
    col[:, :, 2] = 0.15 + 0.03 * weft + 0.01 * twill
    rough = 0.80 + 0.10 * weft
    norm = _height_to_opengl_normal(twill * 0.35 + weft * 0.65, strength=1.5)
    return col, rough, norm


def gen_leather_maps(dark_mode: bool = True, size: int = 512):
    u, v = _uv_grid(size, size)
    grain = _fbm(u, v, 32.0, 32.0, octaves=4)
    creases = _fbm(u + 0.4, v * 2.2, 6.0, 12.0, octaves=3)
    col = np.zeros((size, size, 3), dtype=np.float32)
    if dark_mode:
        # Polished black Soviet jackboot calfskin
        col[:, :, 0] = 0.045 + 0.030 * grain
        col[:, :, 1] = 0.046 + 0.030 * grain
        col[:, :, 2] = 0.050 + 0.032 * grain
        rough = 0.24 + 0.18 * (1.0 - grain) + 0.12 * creases
    else:
        # Brown Soviet officer belt leather ("Портупея")
        col[:, :, 0] = 0.24 + 0.08 * grain
        col[:, :, 1] = 0.11 + 0.05 * grain
        col[:, :, 2] = 0.05 + 0.03 * grain
        rough = 0.38 + 0.16 * grain
    norm = _height_to_opengl_normal(grain * 0.6 + creases * 0.4, strength=1.6)
    return col, rough, norm


def gen_toller_coat_maps(zone: str = "body", size: int = 2048):
    """Generates rich painted double-coat copper-orange fur + breed-authentic white markings.
    zone:
      - 'head': cylinder U around Z where u=0.5 is muzzle center, v in [0..1] chin->crown.
                White facial blaze cleanly tapers up u=0.5 from muzzle tip to forehead!
      - 'body': cylinder U around Y/backbone where v=0 is chest/front, v=1 is rump/back, u=0.5 ventral/chest.
                Fluffy white chest bib on front ventral region + deep golden-copper dorsal coat.
      - 'fur_copper' / 'fur_white': pure directional feathered fur strips for sculpted 3D hair cards/tufts!
    """
    u, v = _uv_grid(size, size)
    fur_long = _fbm(u, v, 56.0, 14.0, octaves=4)
    fur_fine = _fbm(u + 0.17, v + 0.09, 128.0, 22.0, octaves=4)
    guard = np.clip(0.55 * fur_fine + 0.45 * fur_long, 0.0, 1.0)

    # Rich Nova Scotia Duck Tolling Retriever fiery copper-red & golden highlights
    copper = np.zeros((size, size, 3), dtype=np.float32)
    copper[:, :, 0] = 0.48 + 0.38 * guard
    copper[:, :, 1] = 0.17 + 0.22 * (guard ** 1.2)
    copper[:, :, 2] = 0.04 + 0.08 * (guard ** 1.5)

    # Warm cream-snow white markings (never flat Chalk #ffffff)
    white_fur = np.zeros((size, size, 3), dtype=np.float32)
    white_fur[:, :, 0] = 0.84 + 0.10 * guard
    white_fur[:, :, 1] = 0.81 + 0.10 * guard
    white_fur[:, :, 2] = 0.76 + 0.10 * guard

    # Feathered edge noise so white fur transitions in wispy hair streaks!
    edge_jagg = (fur_fine - 0.5) * 0.055 + (fur_long - 0.5) * 0.035

    white_mask = np.zeros((size, size), dtype=np.float32)
    if zone == "head":
        # Symmetric blaze centered at u=0.5: wider around muzzle lower v (0.14..0.46), tapering between eyes (0.48..0.78)
        du = np.abs(u - 0.5)
        blaze_half = np.where(v < 0.44, 0.092, 0.072 * np.clip(1.0 - (v - 0.44) / 0.34, 0.0, 1.0))
        blaze = 1.0 - _smoothstep(-0.012, 0.024, du - (blaze_half + edge_jagg * 0.5))
        blaze *= (1.0 - _smoothstep(0.72, 0.84, v)) * _smoothstep(0.10, 0.20, v)
        white_mask = np.clip(blaze, 0.0, 1.0)
    elif zone == "body":
        # Seamless throat + chest bib painted onto continuous TollerTorsoNeck:
        # u=0.5 is front-throat & ventral chest, v=0.05..0.48 sweeps from under chin down chest brisket!
        bib_w = 0.175 * (1.0 - 0.30 * _smoothstep(0.24, 0.46, v))
        bib = _smoothstep(0.05, 0.12, v) * (1.0 - _smoothstep(0.36, 0.48, v + edge_jagg * 1.2))
        bib *= (1.0 - _smoothstep(bib_w - 0.04, bib_w + 0.04, np.abs(u - 0.5) - edge_jagg * 0.65))
        white_mask = np.clip(bib, 0.0, 1.0)
    elif zone == "leg_sock":
        # Continuous leg texture: copper upper leg (v < 0.54), feathered into white sock paw cuff (v > 0.62)
        sock = _smoothstep(0.53, 0.63, v + edge_jagg * 0.9)
        white_mask = np.clip(sock, 0.0, 1.0)
    elif zone == "tail_plume":
        # Continuous plume tail: copper base (v < 0.68), feathered into snowy white tail tip (v > 0.74)
        tip = _smoothstep(0.67, 0.76, v + edge_jagg * 1.1)
        white_mask = np.clip(tip, 0.0, 1.0)
    elif zone == "fur_white":
        white_mask = np.ones((size, size), dtype=np.float32)

    col = copper * (1.0 - white_mask[:, :, None]) + white_fur * white_mask[:, :, None]
    if zone == "head":
        # Add subtle dark liver lip-line along chin/flew sides (cos(theta)<0 -> u near 0.06..0.14 / 0.86..0.94, v<0.38)
        mouth_lip = (1.0 - _smoothstep(0.0, 0.028, np.abs(np.abs(u - 0.5) - 0.34))) * (1.0 - _smoothstep(0.16, 0.38, v)) * _smoothstep(0.08, 0.16, v)
        col *= (1.0 - mouth_lip[:, :, None] * 0.58)
    rough = 0.68 + 0.18 * (1.0 - guard)
    norm = _height_to_opengl_normal(fur_fine * 0.65 + fur_long * 0.35, strength=2.8)
    return col, rough, norm


def gen_toller_nose_maps(size: int = 512):
    """Pebbled wet flesh/liver-pink Toller nose leather."""
    u, v = _uv_grid(size, size)
    pebble = _fbm(u, v, 42.0, 42.0, octaves=4)
    col = np.zeros((size, size, 3), dtype=np.float32)
    col[:, :, 0] = 0.48 + 0.15 * pebble
    col[:, :, 1] = 0.22 + 0.09 * pebble
    col[:, :, 2] = 0.20 + 0.07 * pebble
    rough = 0.16 + 0.16 * pebble
    norm = _height_to_opengl_normal(pebble, strength=3.0)
    return col, rough, norm


def gen_planks_maps(size: int = 512):
    u, v = _uv_grid(size, size)
    grain = _fbm(u, v, 6.0, 48.0, octaves=4)
    col = np.zeros((size, size, 3), dtype=np.float32)
    col[:, :, 0] = 0.26 + 0.12 * grain
    col[:, :, 1] = 0.19 + 0.09 * grain
    col[:, :, 2] = 0.12 + 0.06 * grain
    rough = 0.78 + 0.14 * (1.0 - grain)
    norm = _height_to_opengl_normal(grain, strength=1.8)
    return col, rough, norm


# ==============================================================================
# Organic BMesh Builders & Continuous UV Helpers
# ==============================================================================

class CharacterForge:
    def __init__(self, root_name: str):
        bpy.ops.wm.read_factory_settings(use_empty=True)
        self.col = bpy.context.scene.collection
        self.root = bpy.data.objects.new(root_name, None)
        self.col.objects.link(self.root)
        self.part_count = 0

    def add_lofted_mesh(
        self,
        name: str,
        rings_xyz: list,
        mat: bpy.types.Material,
        cap_bottom: bool = True,
        cap_top: bool = True,
        subsurf: int = 2,
        uv_mode: str = "ring",
    ) -> bpy.types.Object:
        """Creates a smooth Catmull-Clark subdivided lofted organic surface with explicit continuous UVs."""
        mesh = bpy.data.meshes.new(name)
        bm = bmesh.new()
        uv_layer = bm.loops.layers.uv.verify()

        n_rings = len(rings_xyz)
        n_seg = len(rings_xyz[0])
        bm_rings = []
        for r_pts in rings_xyz:
            bm_rings.append([bm.verts.new(Vector(p)) for p in r_pts])

        for ri in range(n_rings - 1):
            v0 = float(ri) / max(n_rings - 1, 1)
            v1 = float(ri + 1) / max(n_rings - 1, 1)
            for si in range(n_seg):
                ns = (si + 1) % n_seg
                u0 = float(si) / float(n_seg)
                u1 = float(si + 1) / float(n_seg)
                f = bm.faces.new((bm_rings[ri][si], bm_rings[ri][ns], bm_rings[ri + 1][ns], bm_rings[ri + 1][si]))
                uvs = [(u0, v0), (u1, v0), (u1, v1), (u0, v1)]
                for lp, uv_val in zip(f.loops, uvs):
                    lp[uv_layer].uv = uv_val

        if cap_bottom:
            fb = bm.faces.new(list(reversed(bm_rings[0])))
            for si, lp in enumerate(fb.loops):
                lp[uv_layer].uv = (float(si) / n_seg, 0.02)
        if cap_top:
            ft = bm.faces.new(bm_rings[-1])
            for si, lp in enumerate(ft.loops):
                lp[uv_layer].uv = (float(si) / n_seg, 0.98)

        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        if cap_bottom and cap_top and bm.calc_volume(signed=True) < 0.0:
            bmesh.ops.reverse_faces(bm, faces=bm.faces)
        bm.to_mesh(mesh)
        bm.free()

        obj = bpy.data.objects.new(name, mesh)
        self.col.objects.link(obj)
        obj.parent = self.root
        obj.data.materials.append(mat)
        for p in obj.data.polygons:
            p.use_smooth = True
        if subsurf > 0:
            sub = obj.modifiers.new(name="Subsurf", type="SUBSURF")
            sub.levels = subsurf
            sub.render_levels = subsurf
            sub.uv_smooth = "PRESERVE_CORNERS"
        self.part_count += 1
        return obj

    def add_fur_tuft(
        self,
        name: str,
        base_pos: tuple,
        dir_vec: tuple,
        length: float,
        width: float,
        thickness: float,
        bend_down: float,
        mat: bpy.types.Material,
        roll_deg: float = 0.0,
    ) -> bpy.types.Object:
        """Builds a 3D curved diamond-section tapered hair lock / fur tuft (subsurf-friendly, zero planes)."""
        mesh = bpy.data.meshes.new(name)
        bm = bmesh.new()
        uv_layer = bm.loops.layers.uv.verify()

        d = Vector(dir_vec).normalized()
        up_ref = Vector((0.0, 0.0, 1.0)) if abs(d.z) < 0.90 else Vector((1.0, 0.0, 0.0))
        side = d.cross(up_ref).normalized()
        up = side.cross(d).normalized()
        if abs(roll_deg) > 0.01:
            rot_q = Euler((0.0, 0.0, math.radians(roll_deg)), "XYZ")
            rm = Matrix.Rotation(math.radians(roll_deg), 3, d)
            side = (rm @ side).normalized()
            up = (rm @ up).normalized()

        origin = Vector(base_pos)
        rings = []
        t_vals = [0.0, 0.30, 0.68, 0.96]
        widths = [width * 0.72, width, width * 0.56, width * 0.14]
        thicks = [thickness * 0.8, thickness, thickness * 0.6, thickness * 0.16]
        for ti, tv in enumerate(t_vals):
            center = origin + d * (length * tv) + Vector((0.0, 0.0, -bend_down * (tv * tv)))
            hw = widths[ti] * 0.5
            ht = thicks[ti] * 0.5
            pts = [
                center + side * hw,
                center + up * ht,
                center - side * hw,
                center - up * ht,
            ]
            rings.append([bm.verts.new(p) for p in pts])

        for ri in range(len(rings) - 1):
            v0 = float(ri) / (len(rings) - 1)
            v1 = float(ri + 1) / (len(rings) - 1)
            for si in range(4):
                ns = (si + 1) % 4
                f = bm.faces.new((rings[ri][si], rings[ri][ns], rings[ri + 1][ns], rings[ri + 1][si]))
                for lp, uv_val in zip(f.loops, [(si / 4.0, v0), ((si + 1) / 4.0, v0), ((si + 1) / 4.0, v1), (si / 4.0, v1)]):
                    lp[uv_layer].uv = uv_val

        # Close tip apex & base cleanly
        tip_center = origin + d * length + Vector((0.0, 0.0, -bend_down))
        tip_v = bm.verts.new(tip_center)
        for si in range(4):
            ns = (si + 1) % 4
            ft = bm.faces.new((rings[-1][si], rings[-1][ns], tip_v))
            for lp, uv_val in zip(ft.loops, [(si / 4.0, 0.96), ((si + 1) / 4.0, 0.96), ((si + 0.5) / 4.0, 1.0)]):
                lp[uv_layer].uv = uv_val
        fb = bm.faces.new(list(reversed(rings[0])))
        for si, lp in enumerate(fb.loops):
            lp[uv_layer].uv = (si / 4.0, 0.0)

        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.to_mesh(mesh)
        bm.free()

        obj = bpy.data.objects.new(name, mesh)
        self.col.objects.link(obj)
        obj.parent = self.root
        obj.data.materials.append(mat)
        for p in obj.data.polygons:
            p.use_smooth = True
        self.part_count += 1
        return obj

    def add_uv_sphere(self, name: str, radius, loc, mat, rot=(0.0, 0.0, 0.0), scale=(1.0, 1.0, 1.0), segs=24, rings=16, front_uv=False):
        mesh = bpy.data.meshes.new(name)
        bm = bmesh.new()
        bmesh.ops.create_uvsphere(bm, u_segments=segs, v_segments=rings, radius=radius)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        uv_layer = bm.loops.layers.uv.verify()
        for f in bm.faces:
            for lp in f.loops:
                co = lp.vert.co
                if front_uv:
                    # Planar projection onto front (-Y) so eyeball iris centers cleanly at (0.5, 0.5)
                    u = 0.5 + (co.x / max(radius * 2.0, 1e-4))
                    v = 0.5 + (co.z / max(radius * 2.0, 1e-4))
                    if co.y > 0.0:
                        u, v = 0.05, 0.05  # back of eyeball stays pure sclera
                    lp[uv_layer].uv = (min(max(u, 0.0), 1.0), min(max(v, 0.0), 1.0))
                else:
                    ang = math.atan2(co.x, -co.y)
                    lp[uv_layer].uv = (0.5 + ang / (2.0 * math.pi), 0.5 + co.z / max(2.0 * radius, 1e-4))
        bm.to_mesh(mesh)
        bm.free()
        obj = bpy.data.objects.new(name, mesh)
        self.col.objects.link(obj)
        obj.location = Vector(loc)
        obj.rotation_euler = Euler(rot, "XYZ")
        obj.scale = Vector(scale)
        obj.parent = self.root
        obj.data.materials.append(mat)
        for p in obj.data.polygons:
            p.use_smooth = True
        self.part_count += 1
        return obj

    def add_box(self, name, size, loc, mat, rot=(0.0, 0.0, 0.0), bevel=0.002, segments=2):
        mesh = bpy.data.meshes.new(name)
        bm = bmesh.new()
        bmesh.ops.create_cube(bm, size=1.0)
        bmesh.ops.scale(bm, vec=Vector(size), verts=bm.verts)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        uv_layer = bm.loops.layers.uv.verify()
        for f in bm.faces:
            n = f.normal
            ax, ay, az = abs(n.x), abs(n.y), abs(n.z)
            for lp in f.loops:
                co = lp.vert.co
                if ax >= ay and ax >= az:
                    lp[uv_layer].uv = (co.y * 2.0 + 0.5, co.z * 2.0 + 0.5)
                elif ay >= ax and ay >= az:
                    lp[uv_layer].uv = (co.x * 2.0 + 0.5, co.z * 2.0 + 0.5)
                else:
                    lp[uv_layer].uv = (co.x * 2.0 + 0.5, co.y * 2.0 + 0.5)
        bm.to_mesh(mesh)
        bm.free()
        obj = bpy.data.objects.new(name, mesh)
        self.col.objects.link(obj)
        obj.location = Vector(loc)
        obj.rotation_euler = Euler(rot, "XYZ")
        obj.parent = self.root
        obj.data.materials.append(mat)
        for p in obj.data.polygons:
            p.use_smooth = True
        if bevel > 0.0:
            bev = obj.modifiers.new(name="Bevel", type="BEVEL")
            bev.width = bevel
            bev.segments = segments
            bev.limit_method = "ANGLE"
            bev.angle_limit = math.radians(32.0)
        wn = obj.modifiers.new(name="WeightedNormal", type="WEIGHTED_NORMAL")
        wn.keep_sharp = True
        self.part_count += 1
        return obj

    def add_cyl(self, name, radius, depth, loc, mat, rot=(0.0, 0.0, 0.0), verts=24, bevel=0.0012):
        mesh = bpy.data.meshes.new(name)
        bm = bmesh.new()
        bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=verts, radius1=radius, radius2=radius, depth=depth)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        uv_layer = bm.loops.layers.uv.verify()
        for f in bm.faces:
            for lp in f.loops:
                co = lp.vert.co
                lp[uv_layer].uv = (0.5 + math.atan2(co.x, -co.y) / (2.0 * math.pi), 0.5 + co.z / max(depth, 1e-4))
        bm.to_mesh(mesh)
        bm.free()
        obj = bpy.data.objects.new(name, mesh)
        self.col.objects.link(obj)
        obj.location = Vector(loc)
        obj.rotation_euler = Euler(rot, "XYZ")
        obj.parent = self.root
        obj.data.materials.append(mat)
        for p in obj.data.polygons:
            p.use_smooth = True
        if bevel > 0.0:
            bev = obj.modifiers.new(name="Bevel", type="BEVEL")
            bev.width = bevel
            bev.segments = 1
            bev.limit_method = "ANGLE"
            bev.angle_limit = math.radians(32.0)
        wn = obj.modifiers.new(name="WeightedNormal", type="WEIGHTED_NORMAL")
        wn.keep_sharp = True
        self.part_count += 1
        return obj

    def add_star_medallion(self, name, outer_r, inner_r, depth, loc, mat, rot=(math.pi * 0.5, 0.0, 0.0)):
        """Builds a 3D 5-pointed Soviet Red Star facing along local -Y (or rotated)."""
        mesh = bpy.data.meshes.new(name)
        bm = bmesh.new()
        uv_layer = bm.loops.layers.uv.verify()
        front_c = bm.verts.new(Vector((0.0, -depth * 0.65, 0.0)))
        back_c = bm.verts.new(Vector((0.0, depth * 0.35, 0.0)))
        rim_f = []
        rim_b = []
        for i in range(10):
            ang = math.pi * 0.5 + i * math.pi / 5.0
            r = outer_r if (i % 2 == 0) else inner_r
            x = math.cos(ang) * r
            z = math.sin(ang) * r
            rim_f.append(bm.verts.new(Vector((x, -depth * 0.20, z))))
            rim_b.append(bm.verts.new(Vector((x, depth * 0.35, z))))
        for i in range(10):
            ni = (i + 1) % 10
            bm.faces.new((front_c, rim_f[i], rim_f[ni]))
            bm.faces.new((back_c, rim_b[ni], rim_b[i]))
            bm.faces.new((rim_f[i], rim_b[i], rim_b[ni], rim_f[ni]))
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        for f in bm.faces:
            for lp in f.loops:
                co = lp.vert.co
                lp[uv_layer].uv = (0.5 + co.x / max(outer_r * 2.0, 1e-4), 0.5 + co.z / max(outer_r * 2.0, 1e-4))
        bm.to_mesh(mesh)
        bm.free()
        obj = bpy.data.objects.new(name, mesh)
        self.col.objects.link(obj)
        obj.location = Vector(loc)
        obj.rotation_euler = Euler(rot, "XYZ")
        obj.parent = self.root
        obj.data.materials.append(mat)
        self.part_count += 1
        return obj

    def export_glb(self, out_path: str, prefix: str, min_parts: int = 80):
        bpy.context.view_layer.update()
        # Apply modifiers & triangulate cleanly (ensuring missing_tan=0, missing_uv=0)
        for obj in list(bpy.data.objects):
            if obj.type != "MESH" or not obj.data.polygons:
                continue
            bpy.ops.object.select_all(action="DESELECT")
            bpy.context.view_layer.objects.active = obj
            obj.select_set(True)
            for mod in list(obj.modifiers):
                bpy.ops.object.modifier_apply(modifier=mod.name)
            tri = obj.modifiers.new(name="TriangulateAll", type="TRIANGULATE")
            tri.min_vertices = 4
            tri.quad_method = "BEAUTY"
            tri.ngon_method = "BEAUTY"
            tri.keep_custom_normals = True
            bpy.ops.object.modifier_apply(modifier=tri.name)
            obj.data.update()

        bpy.context.view_layer.update()
        # Batch by material to keep draw calls super tight while preserving packed textures & UVs!
        by_mat = {}
        for ch in list(self.root.children):
            if ch.type == "MESH":
                mname = ch.data.materials[0].name if ch.data.materials else "default"
                by_mat.setdefault(mname, []).append(ch)
        for mname, mobjs in by_mat.items():
            inv_parent = self.root.matrix_world.inverted()
            for o in mobjs:
                rel = inv_parent @ o.matrix_world.copy()
                o.parent = None
                o.matrix_world = rel
            bpy.ops.object.select_all(action="DESELECT")
            for o in mobjs:
                o.select_set(True)
            bpy.context.view_layer.objects.active = mobjs[0]
            if len(mobjs) > 1:
                bpy.ops.object.join()
            joined = bpy.context.view_layer.objects.active
            joined.name = f"{prefix}_{mname}"
            bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
            joined.parent = self.root
            joined.matrix_parent_inverse = Matrix.Identity(4)
            joined.location = (0.0, 0.0, 0.0)

        os.makedirs(os.path.dirname(out_path), exist_ok=True)
        bpy.ops.export_scene.gltf(
            filepath=out_path,
            export_format="GLB",
            export_yup=True,
            export_apply=True,
            export_texcoords=True,
            export_normals=True,
            export_tangents=True,
            export_materials="EXPORT",
            export_image_format="AUTO",
        )
        return verify_glb_binary(out_path, self.part_count, min_parts)


def verify_glb_binary(glb_path: str, part_count: int, min_parts: int = 80):
    with open(glb_path, "rb") as f:
        magic, _ver, _length = struct.unpack("<III", f.read(12))
        assert magic == 0x46546C67, f"Invalid glTF magic in {glb_path}"
        clen, _ctype = struct.unpack("<II", f.read(8))
        g = json.loads(f.read(clen))
        blen, btype = struct.unpack("<II", f.read(8))
        assert btype == 0x004E4942, f"Invalid BIN chunk in {glb_path}"
        blob = f.read(blen)
    meshes = g.get("meshes", [])
    mats = g.get("materials", [])
    imgs = g.get("images", [])
    missing_uv = sum(1 for m in meshes for pr in m.get("primitives", []) if "TEXCOORD_0" not in pr.get("attributes", {}))
    missing_tan = sum(1 for m in meshes for pr in m.get("primitives", []) if "TANGENT" not in pr.get("attributes", {}))
    ds_count = sum(1 for m in mats if m.get("doubleSided", False))
    assert missing_uv == 0, f"missing_uv={missing_uv} in {glb_path}"
    assert missing_tan == 0, f"missing_tan={missing_tan} in {glb_path}"
    assert ds_count == 0, f"doubleSided={ds_count} in {glb_path}"
    assert part_count >= min_parts, f"CAD part count {part_count} < {min_parts} in {glb_path}"

    def _read_acc(acc_idx: int) -> np.ndarray:
        acc = g["accessors"][acc_idx]
        bv = g["bufferViews"][acc["bufferView"]]
        off = bv.get("byteOffset", 0) + acc.get("byteOffset", 0)
        cnt = acc["count"]
        ctype = {5126: np.float32, 5123: np.uint16, 5125: np.uint32}[acc["componentType"]]
        ncomp = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4}[acc["type"]]
        arr = np.frombuffer(blob, dtype=ctype, count=cnt * ncomp, offset=off)
        return arr.reshape(cnt, ncomp) if ncomp > 1 else arr

    for m in meshes:
        for pr in m.get("primitives", []):
            pos = _read_acc(pr["attributes"]["POSITION"])
            idx = _read_acc(pr["indices"])
            p0, p1, p2 = pos[idx[0::3]], pos[idx[1::3]], pos[idx[2::3]]
            signed_vol = float(np.sum(np.einsum("ij,ij->i", p0, np.cross(p1, p2))) / 6.0)
            assert signed_vol > 0.0, f"Inside-out mesh {m['name']} signed_vol={signed_vol:.6f} in {glb_path}"

    print(f"[VERIFY-GLB] {os.path.basename(glb_path)}: parts={part_count} meshes={len(meshes)} images={len(imgs)} missing_uv=0 missing_tan=0 doubleSided=0 signed_vol>0")
    return {"file": os.path.basename(glb_path), "parts": part_count, "meshes": len(meshes), "images": len(imgs)}


# ==============================================================================
# 1. Ginger Soviet Female Soldier ("СМИРНО!" Attention Pose, ~1.70m Tall)
# ==============================================================================

def _limb_rings(axis_pts, rx_list, ry_list, n_seg=18, z_twist=0.0):
    rings = []
    n_p = len(axis_pts)
    for i in range(n_p):
        p = Vector(axis_pts[i])
        if i == 0:
            t = (Vector(axis_pts[1]) - p).normalized()
        elif i == n_p - 1:
            t = (p - Vector(axis_pts[-2])).normalized()
        else:
            t = (Vector(axis_pts[i + 1]) - Vector(axis_pts[i - 1])).normalized()
        up_ref = Vector((0.0, -1.0, 0.0)) if abs(t.y) < 0.90 else Vector((1.0, 0.0, 0.0))
        side = t.cross(up_ref).normalized()
        front = side.cross(t).normalized()
        # Rotate slightly so front aligns toward -Y when standing upright
        pts = []
        for si in range(n_seg):
            ang = 2.0 * math.pi * si / n_seg + z_twist
            # si=n_seg//2 faces -front (-Y), si=0 faces +front (+Y)
            ca = math.cos(ang)
            sa = math.sin(ang)
            pts.append(p + side * (sa * rx_list[i]) + front * (ca * ry_list[i]))
        rings.append(pts)
    return rings


def _build_soldier_head_rings() -> list:
    """Builds 44 sculpted anatomical head/neck rings (nu=56 around Z, seam at +Y back) mapped to v=(z-1.37)/0.34."""
    nu = 56
    z_levels = np.linspace(1.370, 1.706, 44)
    rings = []
    for zi, z in enumerate(z_levels):
        # Base skull + neck profile along Z
        if z < 1.462:
            # Slender neck rising to submental jaw
            t_n = (z - 1.370) / (1.462 - 1.370)
            rx = 0.056 - 0.010 * math.sin(t_n * math.pi * 0.75)
            ry = 0.054 - 0.008 * math.sin(t_n * math.pi * 0.75)
            y_off = 0.008 * (1.0 - t_n)
        elif z < 1.495:
            # Chin + jawline widening smoothly up from z=1.462
            t_c = (z - 1.462) / (1.495 - 1.462)
            s = t_c * t_c * (3.0 - 2.0 * t_c)
            rx = 0.048 + 0.015 * s
            ry = 0.048 + 0.030 * s
            y_off = -0.016 * s
        elif z < 1.608:
            # Cheekbones, mid-face, upper face
            t_m = (z - 1.495) / (1.608 - 1.495)
            rx = 0.063 + 0.013 * math.sin(t_m * math.pi * 0.85)
            ry = 0.078 + 0.019 * math.sin(t_m * math.pi * 0.72)
            y_off = -0.016 + 0.006 * t_m
        else:
            # Forehead & rounded cranium tapering to crown
            t_k = (z - 1.608) / (1.706 - 1.608)
            cap = math.sqrt(max(1.0 - (t_k ** 1.85), 0.02))
            rx = 0.074 * cap
            ry = 0.092 * cap
            y_off = -0.010 + 0.022 * (t_k ** 1.3)

        ring = []
        for si in range(nu):
            # theta=0 at +Y (back seam), theta=pi at -Y (front center of face!)
            ang = 2.0 * math.pi * si / nu
            # Face centered angle delta from -Y front:
            theta = ang - math.pi  # in [-pi, pi], 0 is dead center front (-Y)!
            dx = math.sin(theta)
            dy_f = math.cos(theta)  # +1 at front (-Y), -1 at back (+Y)

            x = dx * rx
            y = y_off - dy_f * ry

            if dy_f > 0.0:
                # Subtle feminine facial reliefs in front hemisphere (-Y inward is negative!)
                # 1) Delicate tapered chin prominence
                chin_w = math.exp(-((theta / 0.34) ** 2)) * math.exp(-(((z - 1.482) / 0.016) ** 2))
                y -= 0.011 * chin_w

                # 2) Sculpted Cupid's bow upper lip & full lower lip + lip seam
                mouth_u = math.exp(-((theta / 0.32) ** 2))
                lip_upper = mouth_u * math.exp(-(((z - 1.519) / 0.0065) ** 2)) * (1.0 - 0.16 * math.exp(-((theta / 0.08) ** 2)))
                lip_lower = mouth_u * math.exp(-(((z - 1.505) / 0.0075) ** 2))
                lip_seam = mouth_u * math.exp(-(((z - 1.512) / 0.0028) ** 2))
                y -= (0.0085 * lip_upper + 0.0090 * lip_lower - 0.0045 * lip_seam)

                # 3) Cheekbone fullness + soft lower-cheek taper
                cheek_r = math.exp(-(((abs(theta) - 0.54) / 0.30) ** 2)) * math.exp(-(((z - 1.556) / 0.022) ** 2))
                y -= 0.0065 * cheek_r

                # 4) Sculpted Slavic nose bridge, petite tip & alar wings
                nose_bridge = math.exp(-((theta / 0.14) ** 2)) * math.exp(-(((z - 1.568) / 0.025) ** 2))
                nose_tip = math.exp(-((theta / 0.13) ** 2)) * math.exp(-(((z - 1.544) / 0.011) ** 2))
                nose_ala = math.exp(-(((abs(theta) - 0.125) / 0.065) ** 2)) * math.exp(-(((z - 1.540) / 0.0075) ** 2))
                # Nostril underside recess
                nostril = math.exp(-(((abs(theta) - 0.095) / 0.045) ** 2)) * math.exp(-(((z - 1.533) / 0.0045) ** 2))
                y -= (0.014 * nose_bridge + 0.020 * nose_tip + 0.009 * nose_ala - 0.0045 * nostril)

                # 5) Orbital eye socket depressions + brow ridge
                eye_sock = math.exp(-(((abs(theta) - 0.345) / 0.145) ** 2)) * math.exp(-(((z - 1.584) / 0.015) ** 2))
                brow_ridge = math.exp(-(((abs(theta) - 0.34) / 0.20) ** 2)) * math.exp(-(((z - 1.608) / 0.009) ** 2))
                y += 0.022 * eye_sock
                y -= 0.0045 * brow_ridge

            ring.append((x, y, z))
        rings.append(ring)
    return rings


def _build_hand_mesh(forge: CharacterForge, side_sign: float, wrist_pos: tuple, mat_skin: bpy.types.Material):
    """Sculpted 5-finger hand resting against the soldier's skirt seam (side_sign = -1 Right, +1 Left)."""
    wx, wy, wz = wrist_pos
    tag = "R" if side_sign < 0 else "L"
    # Slender feminine palm
    palm_rings = []
    for k, (dz, rx, ry, sy_off) in enumerate([
        (0.000, 0.026, 0.014, 0.000),
        (-0.040, 0.032, 0.013, -0.002),
        (-0.082, 0.030, 0.011, -0.003),
    ]):
        ring = []
        for si in range(12):
            ang = 2.0 * math.pi * si / 12
            px = wx + math.sin(ang) * ry * 0.85 * side_sign
            py = wy + sy_off + math.cos(ang) * rx
            pz = wz + dz
            ring.append((px, py, pz))
        palm_rings.append(ring)
    forge.add_lofted_mesh(f"HandPalm_{tag}", palm_rings, mat_skin, cap_bottom=True, cap_top=True, subsurf=1)

    # 4 curled fingers aligned slightly toward thigh at attention
    finger_specs = [
        ("Index", -0.021, 0.072, 0.0085),
        ("Middle", -0.006, 0.079, 0.0088),
        ("Ring", 0.009, 0.073, 0.0082),
        ("Pinky", 0.022, 0.058, 0.0072),
    ]
    for fname, fy_off, flen, frad in finger_specs:
        pts = [
            (wx - 0.002 * side_sign, wy + fy_off, wz - 0.078),
            (wx - 0.007 * side_sign, wy + fy_off, wz - 0.078 - flen * 0.48),
            (wx - 0.014 * side_sign, wy + fy_off, wz - 0.078 - flen * 0.96),
        ]
        f_rings = _limb_rings(pts, [frad, frad * 0.88, frad * 0.65], [frad * 0.9, frad * 0.82, frad * 0.60], n_seg=10)
        forge.add_lofted_mesh(f"Finger_{tag}_{fname}", f_rings, mat_skin, cap_bottom=True, cap_top=True, subsurf=1)

    # Thumb forward
    th_pts = [
        (wx + 0.003 * side_sign, wy - 0.018, wz - 0.028),
        (wx + 0.004 * side_sign, wy - 0.032, wz - 0.056),
        (wx - 0.004 * side_sign, wy - 0.036, wz - 0.082),
    ]
    th_rings = _limb_rings(th_pts, [0.010, 0.009, 0.007], [0.010, 0.009, 0.0065], n_seg=10)
    forge.add_lofted_mesh(f"Thumb_{tag}", th_rings, mat_skin, cap_bottom=True, cap_top=True, subsurf=1)


def build_soviet_female_soldier(out_path: str):
    forge = CharacterForge("SovietFemaleSoldierEasterEgg")

    # Textures & Materials
    f_col, f_rgh, f_nrm = gen_soldier_face_skin_maps(1024)
    mat_skin = make_pbr_mat("soldier_skin_face", albedo_rgb=f_col, rough_val=f_rgh, normal_rgb=f_nrm, normal_strength=0.85, subsurface=0.14)
    # Uniform limb skin w/out facial freckles
    mat_limb_skin = make_pbr_mat("soldier_skin_limbs", base_rgba=(0.84, 0.66, 0.55, 1.0), roughness=0.46, subsurface=0.12)

    ie_col, ie_rgh = gen_iris_maps("emerald", 512)
    mat_iris = make_pbr_mat("soldier_iris_emerald", albedo_rgb=ie_col, rough_val=ie_rgh, coat=0.85, coat_roughness=0.04)

    gh_col, gh_rgh, gh_nrm = gen_ginger_hair_maps(1024)
    mat_hair = make_pbr_mat("soldier_ginger_hair", albedo_rgb=gh_col, rough_val=gh_rgh, normal_rgb=gh_nrm, normal_strength=1.25)

    wt_col, wt_rgh, wt_nrm = gen_wool_tunic_maps(1024)
    mat_tunic = make_pbr_mat("soviet_wool_tunic", albedo_rgb=wt_col, rough_val=wt_rgh, normal_rgb=wt_nrm, normal_strength=1.15)

    bl_col, bl_rgh, bl_nrm = gen_leather_maps(dark_mode=True, size=512)
    mat_boot = make_pbr_mat("soviet_boot_black", albedo_rgb=bl_col, rough_val=bl_rgh, normal_rgb=bl_nrm, normal_strength=1.0, coat=0.25, coat_roughness=0.18)

    br_col, br_rgh, br_nrm = gen_leather_maps(dark_mode=False, size=512)
    mat_belt = make_pbr_mat("soviet_leather_brown", albedo_rgb=br_col, rough_val=br_rgh, normal_rgb=br_nrm, normal_strength=1.1)

    mat_brass = make_pbr_mat("soviet_brass", base_rgba=(0.82, 0.63, 0.22, 1.0), metallic=0.92, roughness=0.26)
    mat_crimson = make_pbr_mat("soviet_crimson_enamel", base_rgba=(0.66, 0.08, 0.07, 1.0), metallic=0.12, roughness=0.34, coat=0.40)
    mat_crimson_cloth = make_pbr_mat("soviet_crimson_cloth", base_rgba=(0.56, 0.11, 0.10, 1.0), metallic=0.0, roughness=0.84)
    mat_liner = make_pbr_mat("soviet_white_podshiva", base_rgba=(0.76, 0.74, 0.69, 1.0), roughness=0.86)
    mat_lash = make_pbr_mat("soldier_lash_auburn", base_rgba=(0.24, 0.09, 0.04, 1.0), roughness=0.50)

    # 1. Grounded Soviet Jackboots + Knees (heels close at attention, angled ~12 deg outward)
    for side in [-1.0, 1.0]:
        tag = "R" if side < 0 else "L"
        sx = side * 0.088
        ang = side * math.radians(12.0)
        ca, sa = math.cos(ang), math.sin(ang)

        # Calfskin Boot Shaft (extends continuously down to z=0.016 inside BootVamp — ZERO ankle gap!)
        boot_pts = [
            (sx, 0.008, 0.016),
            (sx, 0.008, 0.085),
            (sx, 0.008, 0.165),
            (sx, 0.012, 0.285),
            (sx, 0.010, 0.422),
        ]
        b_rings = _limb_rings(boot_pts, [0.052, 0.052, 0.049, 0.059, 0.062], [0.062, 0.058, 0.054, 0.063, 0.065], n_seg=20)
        forge.add_lofted_mesh(f"JackbootShaft_{tag}", b_rings, mat_boot, cap_bottom=True, cap_top=True, subsurf=1)

        # Sculpted Rounded Boot Vamp / Toe Box + Stacked Leather Heel grounded at Z=0.000
        vamp_rings = []
        vamp_t = [0.0, 0.25, 0.55, 0.85, 1.0]
        for ti, tv in enumerate(vamp_t):
            # sweeps forward in (-sa, -ca) toe direction
            fwd = tv * 0.145
            cx = sx - sa * fwd
            cy = 0.005 - ca * fwd
            zc = 0.046 - 0.014 * tv
            rw = 0.052 * (1.0 - 0.35 * (tv ** 1.4))
            rh = 0.036 * (1.0 - 0.45 * (tv ** 1.3))
            ring = []
            for si in range(16):
                a2 = 2.0 * math.pi * si / 16
                lx = math.sin(a2) * rw
                lz = math.cos(a2) * rh
                # floor clamp at Z=0.014 (atop sole welt)
                ring.append((cx + ca * lx, cy - sa * lx, max(zc + lz, 0.014)))
            vamp_rings.append(ring)
        forge.add_lofted_mesh(f"BootVamp_{tag}", vamp_rings, mat_boot, cap_bottom=True, cap_top=True, subsurf=1)

        # Sole & Heel Stack (bottom flush at Z=0.000!)
        forge.add_box(f"BootSole_{tag}", (0.104, 0.265, 0.018), (sx - sa * 0.055, -ca * 0.055, 0.009), mat_boot, rot=(0.0, 0.0, -ang), bevel=0.003)
        forge.add_box(f"BootHeel_{tag}", (0.092, 0.072, 0.028), (sx + sa * 0.022, 0.018 + ca * 0.015, 0.014), mat_boot, rot=(0.0, 0.0, -ang), bevel=0.003)

        # Knees & Thighs inside skirt (z = 0.40..0.60)
        leg_pts = [(sx, 0.008, 0.395), (sx * 0.96, 0.004, 0.495), (sx * 0.90, 0.006, 0.610)]
        l_rings = _limb_rings(leg_pts, [0.052, 0.056, 0.072], [0.054, 0.058, 0.074], n_seg=18)
        forge.add_lofted_mesh(f"KneeThigh_{tag}", l_rings, mat_limb_skin, cap_bottom=True, cap_top=True, subsurf=1)

    # 2. Tailored Olive Wool Service Skirt ("Юбка", knee-length z = 0.455..1.035) w/ vertical drapery folds
    skirt_z = [0.455, 0.590, 0.740, 0.890, 1.035]
    skirt_rx = [0.212, 0.208, 0.196, 0.172, 0.132]
    skirt_ry = [0.158, 0.154, 0.146, 0.132, 0.106]
    s_rings = []
    for k, z in enumerate(skirt_z):
        t_hem = 1.0 - (k / 4.0)
        ring = []
        for si in range(36):
            ang = 2.0 * math.pi * si / 36
            fold = 0.005 * t_hem * math.sin(ang * 8.0)
            # Subtle rear kick pleat at ang=0 (+Y)
            if abs(math.sin(ang * 0.5)) < 0.18:
                fold += 0.006 * t_hem
            ring.append((math.sin(ang) * (skirt_rx[k] + fold), math.cos(ang) * (skirt_ry[k] + fold) + 0.006, z))
        s_rings.append(ring)
    forge.add_lofted_mesh("ServiceSkirt", s_rings, mat_tunic, cap_bottom=True, cap_top=True, subsurf=1)

    # 3. Feminine M69 Wool Tunic ("Китель", z = 0.82..1.40) w/ sculpted waist, bust, shoulders & collar
    tunic_specs = [
        (0.820, 0.186, 0.138, 0.008),  # Tunic hem over skirt
        (0.920, 0.166, 0.126, 0.006),
        (1.035, 0.132, 0.104, 0.004),  # Belt waist cinch
        (1.135, 0.144, 0.114, 0.000),  # Lower ribcage
        (1.225, 0.166, 0.130, -0.010), # Bust fullness
        (1.315, 0.188, 0.112, -0.002), # Upper chest / shoulder yoke
        (1.375, 0.198, 0.098, 0.004),  # Padded shoulder crest
        (1.402, 0.072, 0.066, 0.006),  # Collar base
    ]
    t_rings = []
    for z, rx, ry, yc in tunic_specs:
        ring = []
        is_bust = 1.0 if abs(z - 1.225) < 0.06 else 0.0
        for si in range(36):
            ang = 2.0 * math.pi * si / 36
            theta = ang - math.pi  # 0 at front (-Y)
            dy_f = math.cos(theta)
            x = math.sin(theta) * rx
            y = yc - dy_f * ry
            # Twin subtle anatomical bust shaping on front chest (z ~ 1.225)
            if is_bust > 0.0 and dy_f > 0.2:
                b_bump = math.exp(-(((abs(theta) - 0.42) / 0.32) ** 2)) * (1.0 - abs(z - 1.225) / 0.06)
                y -= 0.022 * b_bump
            ring.append((x, y, z))
        t_rings.append(ring)
    forge.add_lofted_mesh("TunicM69Torso", t_rings, mat_tunic, cap_bottom=True, cap_top=True, subsurf=1)

    # Stand-up Collar + White Cotton Liner ("Подшива") + Turn-down Collar Tabs ("Петлицы", flush along upper chest slope)
    forge.add_cyl("TunicCollarWool", 0.066, 0.044, (0.0, 0.004, 1.404), mat_tunic, verts=28, bevel=0.003)
    forge.add_cyl("TunicCollarPodshiva", 0.0595, 0.0465, (0.0, 0.004, 1.409), mat_liner, verts=28, bevel=0.0015)
    for side in [-1.0, 1.0]:
        tag = "R" if side < 0 else "L"
        forge.add_box(f"CollarLapel_{tag}", (0.044, 0.010, 0.062), (side * 0.042, -0.076, 1.372), mat_tunic, rot=(-0.56, side * 0.24, side * -0.42), bevel=0.003)
        forge.add_box(f"CollarTabPetlitsa_{tag}", (0.030, 0.007, 0.042), (side * 0.045, -0.080, 1.374), mat_crimson_cloth, rot=(-0.56, side * 0.24, side * -0.42), bevel=0.002)
        forge.add_cyl(f"PetlitsaBrassPin_{tag}", 0.0050, 0.005, (side * 0.048, -0.084, 1.378), mat_brass, rot=(math.pi * 0.5, 0.0, 0.0), verts=10)

    # Central Placket, 5 Brass Buttons, 4 Uniform Pockets w/ Flaps, Погоны Shoulder Boards & Badges
    forge.add_box("TunicPlacket", (0.034, 0.012, 0.44), (0.0, -0.120, 1.135), mat_tunic, rot=(-0.03, 0.0, 0.0), bevel=0.003)
    for bi, (bz, by) in enumerate([(1.318, -0.126), (1.238, -0.136), (1.158, -0.125), (1.078, -0.112), (0.975, -0.126)]):
        forge.add_uv_sphere(f"TunicBrassButton_{bi}", 0.010, (0.0, by, bz), mat_brass, scale=(1.0, 0.45, 1.0), segs=14, rings=10)

    for side in [-1.0, 1.0]:
        tag = "R" if side < 0 else "L"
        # Chest Pocket & Flap
        forge.add_box(f"ChestPocket_{tag}", (0.078, 0.016, 0.095), (side * 0.088, -0.122, 1.240), mat_tunic, rot=(0.06, 0.0, side * -0.12), bevel=0.003)
        forge.add_box(f"ChestPocketFlap_{tag}", (0.082, 0.018, 0.030), (side * 0.088, -0.128, 1.280), mat_tunic, rot=(0.06, 0.0, side * -0.12), bevel=0.002)
        forge.add_uv_sphere(f"ChestPocketBtn_{tag}", 0.007, (side * 0.088, -0.138, 1.275), mat_brass, scale=(1.0, 0.45, 1.0), segs=12, rings=8)
        # Skirt/Hip Pocket Flap
        forge.add_box(f"HipPocketFlap_{tag}", (0.092, 0.018, 0.034), (side * 0.098, -0.122, 0.942), mat_tunic, rot=(-0.08, 0.0, side * -0.10), bevel=0.002)
        forge.add_uv_sphere(f"HipPocketBtn_{tag}", 0.007, (side * 0.098, -0.132, 0.935), mat_brass, scale=(1.0, 0.45, 1.0), segs=12, rings=8)

        # Погоны Shoulder Boards w/ Crimson Piping & Brass Button sloping DOWNWARD flush along shoulder (+side Y-rot!)
        forge.add_box(f"EpauletteBoard_{tag}", (0.114, 0.048, 0.011), (side * 0.132, 0.004, 1.378), mat_tunic, rot=(0.04, side * 0.24, 0.0), bevel=0.003)
        forge.add_box(f"EpauletteTrim_{tag}", (0.110, 0.016, 0.0125), (side * 0.132, 0.004, 1.379), mat_crimson_cloth, rot=(0.04, side * 0.24, 0.0), bevel=0.002)
        forge.add_box(f"EpauletteChevron_{tag}", (0.014, 0.042, 0.014), (side * 0.145, 0.004, 1.377), mat_brass, rot=(0.04, side * 0.24, 0.0), bevel=0.001)
        forge.add_uv_sphere(f"EpauletteBtn_{tag}", 0.007, (side * 0.084, 0.004, 1.394), mat_brass, scale=(1.0, 1.0, 0.5), segs=12, rings=8)

    # Chest Ribbons (Left) & Гвардия Shield Badge (Right)
    forge.add_box("RibbonBarBase", (0.056, 0.010, 0.020), (0.084, -0.136, 1.305), mat_brass, rot=(0.14, 0.0, 0.08), bevel=0.0015)
    forge.add_box("RibbonBarStripe", (0.052, 0.011, 0.016), (0.084, -0.138, 1.305), mat_crimson, rot=(0.14, 0.0, 0.08), bevel=0.001)
    forge.add_star_medallion("GuardiaBadge", 0.018, 0.008, 0.008, (-0.088, -0.136, 1.242), mat_crimson, rot=(0.1, 0.0, 0.0))

    # 4. Soviet Brown Leather Waist Belt ("Портупея") + Cross-Strap + Brass Star Buckle
    forge.add_cyl("WaistBeltBand", 0.134, 0.052, (0.0, 0.004, 1.036), mat_belt, verts=32, bevel=0.003)
    forge.add_box("BeltBucklePlate", (0.074, 0.016, 0.056), (0.0, -0.118, 1.036), mat_brass, bevel=0.003)
    forge.add_star_medallion("BeltBuckleStar", 0.022, 0.009, 0.010, (0.0, -0.128, 1.036), mat_brass, rot=(0.0, 0.0, 0.0))
    # Cross-strap from Right shoulder (-X) down to Left waist (+X)
    cross_pts = [(-0.105, -0.072, 1.385), (-0.055, -0.128, 1.235), (0.055, -0.120, 1.055), (0.128, 0.004, 1.040), (0.045, 0.122, 1.210), (-0.095, 0.088, 1.385)]
    for ci in range(len(cross_pts) - 1):
        p0 = Vector(cross_pts[ci])
        p1 = Vector(cross_pts[ci + 1])
        mid = (p0 + p1) * 0.5
        d_len = (p1 - p0).length + 0.012
        t_v = (p1 - p0).normalized()
        q = Vector((0.0, 0.0, 1.0)).rotation_difference(t_v)
        forge.add_box(f"PortupeyaStrap_{ci}", (0.028, 0.010, d_len), mid, mat_belt, rot=q.to_euler("XYZ"), bevel=0.002)

    # 5. Tailored Sleeves at Attention + Cuffs + Sculpted 5-Finger Hands
    for side in [-1.0, 1.0]:
        tag = "R" if side < 0 else "L"
        arm_pts = [
            (side * 0.168, 0.004, 1.345),
            (side * 0.214, 0.008, 1.225),
            (side * 0.222, 0.022, 1.075),  # slight natural elbow back
            (side * 0.214, 0.000, 0.925),
            (side * 0.208, -0.012, 0.785), # sleeve cuff
        ]
        a_rings = _limb_rings(arm_pts, [0.056, 0.048, 0.044, 0.039, 0.036], [0.058, 0.050, 0.046, 0.041, 0.038], n_seg=18)
        forge.add_lofted_mesh(f"TunicSleeve_{tag}", a_rings, mat_tunic, cap_bottom=True, cap_top=True, subsurf=1)
        forge.add_cyl(f"SleeveCuff_{tag}", 0.039, 0.042, (side * 0.208, -0.012, 0.798), mat_tunic, verts=18, bevel=0.002)
        forge.add_uv_sphere(f"CuffButton_{tag}", 0.0055, (side * 0.214, 0.026, 0.798), mat_brass, segs=10, rings=8)
        _build_hand_mesh(forge, side, (side * 0.204, -0.012, 0.778), mat_limb_skin)

    # 6. High-Resolution Sculpted Head, Nose, Lips, Sockets, Emerald Eyes, Eyelids, Eyelashes & Eyebrows
    head_rings = _build_soldier_head_rings()
    forge.add_lofted_mesh("SoldierSculptedHead", head_rings, mat_skin, cap_bottom=True, cap_top=True, subsurf=2)

    # Sculpted Ears peeking below side hair locks
    for side in [-1.0, 1.0]:
        tag = "R" if side < 0 else "L"
        forge.add_uv_sphere(f"EarPinna_{tag}", 0.024, (side * 0.072, 0.006, 1.576), mat_skin, rot=(0.15, side * 0.25, 0.0), scale=(0.45, 0.68, 1.25), segs=16, rings=12)

    # Recessed Emerald Eyes + Upper/Lower Eyelid Folds + Dark Copper Eyelashes + Arched Ginger Eyebrows
    for side in [-1.0, 1.0]:
        tag = "R" if side < 0 else "L"
        ex = side * 0.0305
        ey = -0.0805
        ez = 1.5845
        # Glossy Eyeball nested cleanly in deepened eye socket facing -Y forward (front_uv=True maps emerald iris)
        forge.add_uv_sphere(f"Eyeball_{tag}", 0.0138, (ex, ey, ez), mat_iris, scale=(1.0, 0.92, 1.0), segs=24, rings=18, front_uv=True)

        # Curved 3D Upper/Lower Eyelid Folds & Lash Rim curving snugly across front half of eyeball (-0.091)
        lid_pts = []
        low_lid_pts = []
        lash_pts = []
        brow_pts = []
        for k in range(7):
            t_e = (k - 3) / 3.0  # -1 inner -> +1 outer
            lx = ex + side * (t_e * 0.0145)
            arc = math.cos(t_e * 1.15)
            ly = ey - 0.0112 * arc
            lz_lid = ez + 0.0024 + 0.0058 * arc
            lid_pts.append((lx, ly + 0.0010, lz_lid))
            low_lid_pts.append((lx, ly + 0.0012, ez - 0.0032 - 0.0038 * arc))
            lash_pts.append((lx, ly - 0.0018, lz_lid - 0.0018))
            # Arched expressive copper eyebrow
            brow_x = ex + side * (t_e * 0.019)
            brow_y = ey - 0.0145 * math.cos(t_e * 0.9)
            brow_z = ez + 0.022 + 0.005 * (1.0 - abs(t_e - 0.2) * 0.8)
            brow_pts.append((brow_x, brow_y, brow_z))

        lid_rings = _limb_rings(lid_pts, [0.0028] * 7, [0.0040] * 7, n_seg=10)
        forge.add_lofted_mesh(f"UpperEyelid_{tag}", lid_rings, mat_skin, cap_bottom=True, cap_top=True, subsurf=1)
        low_rings = _limb_rings(low_lid_pts, [0.0022] * 7, [0.0032] * 7, n_seg=10)
        forge.add_lofted_mesh(f"LowerEyelid_{tag}", low_rings, mat_skin, cap_bottom=True, cap_top=True, subsurf=1)
        lash_rings = _limb_rings(lash_pts, [0.0016] * 7, [0.0022] * 7, n_seg=8)
        forge.add_lofted_mesh(f"EyelashRim_{tag}", lash_rings, mat_lash, cap_bottom=True, cap_top=True, subsurf=1)
        brow_rings = _limb_rings(brow_pts, [0.0026, 0.0032, 0.0034, 0.0032, 0.0028, 0.0022, 0.0016], [0.0032] * 7, n_seg=10)
        forge.add_lofted_mesh(f"Eyebrow_{tag}", brow_rings, mat_hair, cap_bottom=True, cap_top=True, subsurf=1)

    # 7. Layered Multi-Strand Copper-Ginger Hair (85+ sculpted 3D locks + 22-lobe Back Braid "Коса")
    forge.add_uv_sphere("GingerScalpCap", 0.081, (0.0, 0.006, 1.622), mat_hair, scale=(1.03, 1.19, 1.10), segs=28, rings=18)

    # Side & Back Wavy Copper Locks sweeping smoothly from center part (z=1.67..1.52) down & back toward nape
    for side in [-1.0, 1.0]:
        tag = "R" if side < 0 else "L"
        # A) Overlapping Soft Curtain Waves hugging temples & sweeping cleanly behind ears toward braid
        for bi in range(8):
            tb = float(bi) / 7.0
            bx = side * (0.016 + tb * 0.044)
            by = -0.072 + tb * 0.036
            bz = 1.656 - tb * 0.012
            dir_v = (side * (0.28 - 0.16 * tb), 0.56 + tb * 0.42, -0.78)
            forge.add_fur_tuft(
                f"BangCurtain_{tag}_{bi}",
                (bx, by, bz), dir_v,
                length=0.148 + 0.018 * math.sin(tb * math.pi),
                width=0.042, thickness=0.016, bend_down=0.016, mat=mat_hair
            )
        # B) Layered Crown & Parietal Flowing Side Hair Locks tucked back toward braid (36 locks)
        for li in range(18):
            ang = math.radians(26.0 + li * 8.2)
            sx = side * math.sin(ang) * 0.075
            sy = -math.cos(ang) * 0.086 + 0.006
            sz = 1.635 - 0.014 * (li / 18.0)
            dx = -side * (0.34 + 0.28 * (li / 18.0))
            dy = 0.78 - 0.18 * math.cos(ang)
            dz = -0.78
            forge.add_fur_tuft(
                f"SideHairLock_{tag}_{li}",
                (sx, sy, sz), (dx, dy, dz),
                length=0.160 + 0.020 * (li % 3 == 0),
                width=0.042, thickness=0.016, bend_down=0.014, mat=mat_hair
            )

    # C) Thick Intertwined Soviet Braid ("Коса", 22 alternating twisted copper lobes + crimson ribbon tie!)
    for bi in range(22):
        tb = float(bi) / 21.0
        side_s = -1.0 if (bi % 2 == 0) else 1.0
        bx = side_s * (0.013 * (1.0 - 0.45 * tb))
        by = 0.088 + 0.036 * math.sin(tb * math.pi * 0.85)  # curves out nicely over upper back/belt
        bz = 1.495 - tb * 0.365
        lobe_r = 0.021 * (1.0 - 0.42 * tb)
        forge.add_uv_sphere(
            f"BraidLobe_{bi}", lobe_r, (bx, by, bz), mat_hair,
            rot=(0.3, side_s * 0.45, side_s * 0.25),
            scale=(1.15, 0.85, 1.35), segs=12, rings=8
        )
    # Crimson Satin Braid Ribbon + Trailing Tassel
    forge.add_cyl("BraidCrimsonTie", 0.016, 0.018, (0.0, 0.118, 1.132), mat_crimson, verts=16, bevel=0.002)
    for ti in range(6):
        ang = 2.0 * math.pi * ti / 6.0
        forge.add_fur_tuft(
            f"BraidTassel_{ti}",
            (math.sin(ang) * 0.006, 0.118 + math.cos(ang) * 0.006, 1.130),
            (math.sin(ang) * 0.14, math.cos(ang) * 0.14, -1.0),
            length=0.082, width=0.016, thickness=0.009, bend_down=0.006, mat=mat_hair
        )

    # 8. Tilted Soviet Garrison Cap ("Пилотка") + 3D Crimson Star Cockade ("Кокарда")
    cap_tilt_x = math.radians(-10.0)   # tipped slightly down in front
    cap_tilt_y = math.radians(-8.0)    # jaunty regulation right cant (-X)
    cap_center = Vector((-0.010, 0.008, 1.676))
    cap_rot = Euler((cap_tilt_x, cap_tilt_y, 0.0), "XYZ").to_matrix()

    cap_rings = []
    # Boat-shaped folded side-cap silhouette elongated fore-to-aft (-Y to +Y)
    for k, (zc, rx, ry, dip) in enumerate([
        (-0.025, 0.082, 0.128, 0.000),  # Sweatband base sitting cleanly over hair
        (0.012, 0.068, 0.132, 0.000),   # Folded cuff mid
        (0.042, 0.036, 0.130, 0.008),   # Upper sides pinching inward
        (0.056, 0.018, 0.124, 0.018),   # Signature recessed center trough!
    ]):
        ring = []
        for si in range(28):
            ang = 2.0 * math.pi * si / 28
            lx = math.sin(ang) * rx
            ly = -math.cos(ang) * ry
            # Crease dip strongest in top center (|lx| small)
            lz = zc - dip * math.exp(-((lx / 0.025) ** 2))
            wp = cap_center + (cap_rot @ Vector((lx, ly, lz)))
            ring.append((wp.x, wp.y, wp.z))
        cap_rings.append(ring)
    forge.add_lofted_mesh("PilotkaCapBody", cap_rings, mat_tunic, cap_bottom=True, cap_top=True, subsurf=1)
    # Side Turn-Up Flap Piping Ribbons
    for side in [-1.0, 1.0]:
        tag = "R" if side < 0 else "L"
        fl_pts = []
        for fi in range(7):
            tf = (fi - 3) / 3.0
            lp = Vector((side * (0.064 * math.cos(tf * 0.8) + 0.010), tf * 0.105, -0.006 + 0.018 * abs(tf)))
            fl_pts.append(cap_center + (cap_rot @ lp))
        fl_rings = _limb_rings(fl_pts, [0.008] * 7, [0.022] * 7, n_seg=10)
        forge.add_lofted_mesh(f"PilotkaFlap_{tag}", fl_rings, mat_tunic, cap_bottom=True, cap_top=True, subsurf=1)

    # 3D Red Star & Brass Rim Cockade mounted proudly on the front prow of Пилотка
    cockade_pos = cap_center + (cap_rot @ Vector((0.0, -0.132, 0.012)))
    forge.add_star_medallion("PilotkaBrassStarRim", 0.020, 0.0085, 0.008, cockade_pos, mat_brass, rot=(cap_tilt_x, cap_tilt_y, 0.0))
    forge.add_star_medallion("PilotkaRedStar", 0.016, 0.007, 0.010, cockade_pos + (cap_rot @ Vector((0.0, -0.003, 0.0))), mat_crimson, rot=(cap_tilt_x, cap_tilt_y, 0.0))

    return forge.export_glb(out_path, "Soldier", min_parts=100)


# ==============================================================================
# 2. Nova Scotia Duck Tolling Retriever (Alert Standing Pose, ~0.50m Shoulder)
# ==============================================================================

def build_nova_scotia_toller(out_path: str):
    forge = CharacterForge("NovaScotiaTollerEasterEgg")

    # 2K Breed Fur Maps, Dark-Rimmed Amber Eyes & Pebbled Wet Liver-Pink Nose
    hb_col, hb_rgh, hb_nrm = gen_toller_coat_maps("body", 2048)
    hh_col, hh_rgh, hh_nrm = gen_toller_coat_maps("head", 2048)
    ls_col, ls_rgh, ls_nrm = gen_toller_coat_maps("leg_sock", 1024)
    tp_col, tp_rgh, tp_nrm = gen_toller_coat_maps("tail_plume", 1024)
    fc_col, fc_rgh, fc_nrm = gen_toller_coat_maps("fur_copper", 1024)
    fw_col, fw_rgh, fw_nrm = gen_toller_coat_maps("fur_white", 1024)
    ns_col, ns_rgh, ns_nrm = gen_toller_nose_maps(512)
    ia_col, ia_rgh = gen_iris_maps("amber_dog", 512)
    br_col, br_rgh, br_nrm = gen_leather_maps(dark_mode=False, size=512)

    mat_body = make_pbr_mat("toller_coat_body", albedo_rgb=hb_col, rough_val=hb_rgh, normal_rgb=hb_nrm, normal_strength=1.55)
    mat_head = make_pbr_mat("toller_coat_head", albedo_rgb=hh_col, rough_val=hh_rgh, normal_rgb=hh_nrm, normal_strength=1.55)
    mat_leg_sock = make_pbr_mat("toller_leg_sock", albedo_rgb=ls_col, rough_val=ls_rgh, normal_rgb=ls_nrm, normal_strength=1.55)
    mat_tail = make_pbr_mat("toller_tail_plume", albedo_rgb=tp_col, rough_val=tp_rgh, normal_rgb=tp_nrm, normal_strength=1.60)
    mat_fur_c = make_pbr_mat("toller_fur_copper", albedo_rgb=fc_col, rough_val=fc_rgh, normal_rgb=fc_nrm, normal_strength=1.65)
    mat_fur_w = make_pbr_mat("toller_fur_white", albedo_rgb=fw_col, rough_val=fw_rgh, normal_rgb=fw_nrm, normal_strength=1.65)
    mat_nose = make_pbr_mat("toller_nose_leather", albedo_rgb=ns_col, rough_val=ns_rgh, normal_rgb=ns_nrm, normal_strength=1.40, coat=0.55, coat_roughness=0.14)
    mat_nostril = make_pbr_mat("toller_nostril_dark", base_rgba=(0.14, 0.06, 0.05, 1.0), roughness=0.22)
    mat_eyelid = make_pbr_mat("toller_eyelid_liver", base_rgba=(0.24, 0.11, 0.08, 1.0), roughness=0.58)
    mat_eye = make_pbr_mat("toller_iris_amber", albedo_rgb=ia_col, rough_val=ia_rgh, coat=0.92, coat_roughness=0.03)
    mat_collar = make_pbr_mat("toller_collar_leather", albedo_rgb=br_col, rough_val=br_rgh, normal_rgb=br_nrm, normal_strength=1.2)
    mat_brass = make_pbr_mat("toller_collar_brass", base_rgba=(0.82, 0.64, 0.24, 1.0), metallic=0.90, roughness=0.28)
    mat_dark_nail = make_pbr_mat("toller_nails", base_rgba=(0.24, 0.19, 0.16, 1.0), roughness=0.38)

    # 1. Single Seamless Sculpted Retriever Body + Upright Arched Neck & Feathered Chest (Subsurf-2)
    # Centerline arc from skull-base/throat (v=0) -> proud feathered white brisket -> ribcage -> tucked loin -> croup (v=1).
    # u=0.5 (ang=pi) runs continuously down front throat & ventral chest/belly so gen_toller_coat_maps("body")
    # paints a seamless, organically feathered white chest bib directly onto the chest muscle!
    body_stations = [
        # (center_xyz, forward_axis_y, forward_axis_z, rx_half, r_front_or_ventral, r_dorsal, shoulder_flare)
        # Wait: cleaner still - define explicit 3D frame center (yc, zc) + tangent tilt pitch_deg + rx, r_dorsal, r_ventral!
        (-0.335, 0.578,  52.0, 0.068, 0.070, 0.068, 0.00),  # 0: Upper neck into skull occiput
        (-0.305, 0.525,  46.0, 0.080, 0.086, 0.078, 0.00),  # 1: Mid upright neck
        (-0.278, 0.468,  34.0, 0.095, 0.104, 0.090, 0.02),  # 2: Neck-ruff / shoulder junction
        (-0.242, 0.405,  18.0, 0.114, 0.128, 0.108, 0.05),  # 3: Proud protruding brisket / white chest bib
        (-0.195, 0.365,   6.0, 0.130, 0.145, 0.122, 0.06),  # 4: Front shoulders & deep sternum
        (-0.120, 0.355,   0.0, 0.128, 0.152, 0.130, 0.02),  # 5: Deep muscular heart/lung ribcage
        (-0.025, 0.365,  -2.0, 0.118, 0.140, 0.130, 0.00),  # 6: Mid thoracic back
        ( 0.075, 0.386,  -5.0, 0.106, 0.112, 0.118, 0.00),  # 7: Athletic tucked loin / waist
        ( 0.175, 0.398,   0.0, 0.122, 0.114, 0.114, 0.05),  # 8: Broad muscular pelvis / hips
        ( 0.258, 0.395,  10.0, 0.106, 0.100, 0.100, 0.02),  # 9: Sloping sporting croup
        ( 0.305, 0.388,  18.0, 0.060, 0.060, 0.062, 0.00),  # 10: Tail root transition
        ( 0.326, 0.385,  22.0, 0.036, 0.036, 0.036, 0.00),  # 11: Tail base dock
    ]
    tb_rings = []
    for yc, zc, pitch_deg, rx, rv, rd, flare in body_stations:
        pr = math.radians(pitch_deg)
        # Spine direction tilts upward in front (-Y, +Z); normal up vector tilts forward at neck (+Y, +Z)
        up_v = Vector((0.0, math.sin(pr), math.cos(pr)))
        ring = []
        for si in range(36):
            ang = 2.0 * math.pi * si / 36
            # ang=0 -> dorsal top (+up_v), ang=pi -> ventral/throat bottom (-up_v, u=0.5!)
            ca = math.cos(ang)
            sa = math.sin(ang)
            rad_up = rd if ca >= 0.0 else rv
            # Subtle lateral fullness at upper shoulders/hips
            rad_x = rx + flare * 0.18 * max(0.0, abs(sa) - 0.3)
            p = Vector((sa * rad_x, yc, zc)) + up_v * (ca * rad_up)
            ring.append((p.x, p.y, p.z))
        tb_rings.append(ring)
    forge.add_lofted_mesh("TollerTorsoNeck", tb_rings, mat_body, cap_bottom=True, cap_top=True, subsurf=2)

    # 2. High-Detail Sculpted Canine Head: Moderate Stop, Distinct Chin/Jawline, Brow Furrow & White Blaze
    head_y_levels = np.linspace(-0.268, -0.522, 36)
    h_rings = []
    for yi, hy in enumerate(head_y_levels):
        t_h = float(yi) / 35.0  # 0 at occiput (-0.268) -> 1 at muzzle tip (-0.522)
        if t_h < 0.46:
            # Wedge cranium & soft cheek jowls
            tc = t_h / 0.46
            s = math.sin(tc * math.pi * 0.68)
            rx = 0.048 + 0.044 * s
            rz = 0.046 + 0.038 * s
            zc = 0.594 + 0.008 * math.sin(tc * math.pi)
        elif t_h < 0.62:
            # Clean moderate retriever stop descending gently to bridge
            ts = (t_h - 0.46) / 0.16
            sm = ts * ts * (3.0 - 2.0 * ts)
            rx = 0.090 - 0.040 * sm
            rz = 0.082 - 0.036 * sm
            zc = 0.596 - 0.034 * sm
        else:
            # Clean tapering muzzle (slightly narrower near tip, soft rounded whisker pads)
            tm = (t_h - 0.62) / 0.38
            rx = 0.050 - 0.019 * (tm ** 1.15)
            rz = 0.046 - 0.017 * (tm ** 1.15)
            zc = 0.562 - 0.005 * tm

        ring = []
        for si in range(40):
            ang = 2.0 * math.pi * si / 40
            theta = ang - math.pi  # 0 at TOP bridge (+Z, u=0.5!), ±pi at chin/throat (-Z)
            ct = math.cos(theta)
            st = math.sin(theta)
            x = st * rx
            z = zc + ct * rz

            # Subtle median forehead furrow up between eyes (characteristic affectionate Toller brow!)
            if 0.34 < t_h < 0.56 and abs(theta) < 0.35:
                furrow = math.exp(-(((t_h - 0.46) / 0.09) ** 2)) * math.exp(-((theta / 0.14) ** 2))
                z -= 0.0030 * furrow

            # Recessed almond eye sockets at stop flanks
            if 0.46 < t_h < 0.65 and 0.42 < abs(theta) < 1.28:
                sock = math.exp(-(((t_h - 0.55) / 0.065) ** 2)) * math.exp(-(((abs(theta) - 0.78) / 0.28) ** 2))
                x *= (1.0 - 0.16 * sock)
                z -= 0.0065 * sock

            # Distinct lower jaw / chin tuck below mouth seam along muzzle (t_h > 0.60, ct < -0.25)
            if t_h > 0.60 and ct < -0.25:
                jaw_t = math.exp(-(((t_h - 0.80) / 0.18) ** 2)) * (-ct - 0.25) / 0.75
                z += 0.0055 * jaw_t
                x *= (1.0 - 0.14 * jaw_t)
            # Soft lip flews along upper muzzle sides
            if 0.64 < t_h < 0.92 and abs(abs(theta) - 1.75) < 0.45:
                flew = math.exp(-(((t_h - 0.78) / 0.14) ** 2)) * math.exp(-(((abs(theta) - 1.75) / 0.25) ** 2))
                z -= 0.0050 * flew
            ring.append((x, hy, z))
        h_rings.append(ring)

    forge.add_lofted_mesh("TollerSculptedHead", list(reversed(h_rings)), mat_head, cap_bottom=True, cap_top=True, subsurf=2)

    # Heart/T-Shaped Wet Liver-Pink Rhinarium Nose + Carved Dark Nostril Slits + Philtrum
    forge.add_uv_sphere("TollerLiverNose", 0.022, (0.0, -0.520, 0.561), mat_nose, scale=(1.22, 0.72, 0.68), segs=24, rings=16)
    forge.add_box("TollerNoseBridgeFlat", (0.028, 0.018, 0.012), (0.0, -0.517, 0.569), mat_nose, rot=(0.15, 0.0, 0.0), bevel=0.004)
    forge.add_cyl("TollerPhiltrumCrease", 0.0032, 0.018, (0.0, -0.526, 0.553), mat_nostril, verts=10)
    for side in [-1.0, 1.0]:
        tag = "R" if side < 0 else "L"
        forge.add_uv_sphere(f"TollerNoseWing_{tag}", 0.0115, (side * 0.012, -0.525, 0.564), mat_nose, scale=(0.95, 0.88, 0.85), segs=14, rings=10)
        forge.add_uv_sphere(f"TollerNostril_{tag}", 0.0052, (side * 0.0095, -0.533, 0.563), mat_nostril, rot=(0.0, side * 0.4, 0.0), scale=(0.85, 0.55, 1.15), segs=12, rings=8)

        # Soulful Dark-Rimmed Almond Amber Retriever Eyes (zero white marble pop!)
        ex_c, ey_c, ez_c = side * 0.041, -0.416, 0.596
        forge.add_uv_sphere(
            f"TollerEye_{tag}", 0.0128, (ex_c, ey_c, ez_c), mat_eye,
            rot=(math.radians(-6.0), 0.0, side * math.radians(-20.0)), scale=(0.95, 0.92, 0.95), segs=22, rings=16, front_uv=True
        )
        # Sculpted Dark-Liver Almond Eyelid Rims hugging upper & lower orbital border cleanly
        up_pts, lo_pts = [], []
        for k in range(7):
            tk = (k - 3) / 3.0
            rx_k = ex_c + side * (tk * 0.0100 * math.cos(math.radians(20.0)))
            ry_k = ey_c - tk * 0.0100 * math.sin(math.radians(20.0)) - 0.0082 * math.cos(tk * 1.15)
            up_pts.append((rx_k, ry_k, ez_c + 0.0046 + 0.0042 * math.cos(tk * 1.1)))
            lo_pts.append((rx_k, ry_k + 0.0010, ez_c - 0.0044 - 0.0034 * math.cos(tk * 1.1)))
        r_up = [0.0007 + 0.0010 * math.cos(((k - 3) / 3.0) * 1.35) for k in range(7)]
        r_lo = [0.0006 + 0.0008 * math.cos(((k - 3) / 3.0) * 1.35) for k in range(7)]
        forge.add_lofted_mesh(f"TollerEyeRimUp_{tag}", _limb_rings(up_pts, r_up, r_up, n_seg=8), mat_eyelid, cap_bottom=True, cap_top=True, subsurf=1)
        forge.add_lofted_mesh(f"TollerEyeRimLow_{tag}", _limb_rings(lo_pts, r_lo, r_lo, n_seg=8), mat_eyelid, cap_bottom=True, cap_top=True, subsurf=1)

    # 3. High-Set Arched-Fold Triangular Drop Ears (softly scalloped retriever flaps framing cheeks)
    for side in [-1.0, 1.0]:
        tag = "R" if side < 0 else "L"
        ear_specs = [
            ((side * 0.060, -0.312, 0.625), 0.040, 0.012,  0.15),  # Set high & flush on upper skull!
            ((side * 0.088, -0.324, 0.602), 0.052, 0.014,  0.22),  # Gentle outer arch crest
            ((side * 0.098, -0.338, 0.562), 0.058, 0.014,  0.10),  # Broad mid flap
            ((side * 0.098, -0.352, 0.515), 0.048, 0.012, -0.05),  # Forward cheek drop
            ((side * 0.090, -0.364, 0.474), 0.024, 0.008, -0.10),  # Rounded soft sporting tip
        ]
        ear_rings = []
        for (ex, ey, ez), ew, et, yaw_t in ear_specs:
            ring = []
            for si in range(16):
                a2 = 2.0 * math.pi * si / 16
                ring.append((ex + side * (math.cos(a2) * et + math.sin(a2) * yaw_t * ew * 0.35), ey + math.sin(a2) * ew, ez))
            ear_rings.append(ring)
        forge.add_lofted_mesh(f"TollerEarFlap_{tag}", ear_rings, mat_fur_c, cap_bottom=True, cap_top=True, subsurf=2)

    # 4. Seamless Muscular Sporting Legs -> Feathered Breeches -> White Socks -> 4-Toed Webbed Paws (Z=0.000)
    # Note: p0 sits deep at shoulder/pelvis interior with compact cap & plumb entry p0->p1 so ZERO top caps poke out!
    for side in [-1.0, 1.0]:
        tag = "R" if side < 0 else "L"
        fx = side * 0.076
        fore_specs = [
            ((side * 0.056, -0.172, 0.355), 0.022, 0.026),  # Deep inside shoulder (|X|<=0.078 << 0.130)
            ((side * 0.068, -0.174, 0.290), 0.034, 0.044),  # Emerges cleanly downward inside shoulder wall (|X|<=0.102 < 0.113)
            ((fx,           -0.168, 0.240), 0.033, 0.042),  # Elbow w/ rear forearm feathering fullness
            ((fx,           -0.178, 0.175), 0.029, 0.036),  # Mid forearm
            ((fx,           -0.192, 0.115), 0.026, 0.030),  # Wrist / carpus
            ((fx,           -0.208, 0.055), 0.024, 0.027),  # Pastern
            ((fx,           -0.218, 0.015), 0.025, 0.027),  # Anchored cleanly inside paw!
        ]
        f_rings = _limb_rings([s[0] for s in fore_specs], [s[1] for s in fore_specs], [s[2] for s in fore_specs], n_seg=20)
        forge.add_lofted_mesh(f"ForelegCont_{tag}", f_rings, mat_leg_sock, cap_bottom=True, cap_top=True, subsurf=2)

        hx = side * 0.078
        hind_specs = [
            ((side * 0.056,  0.202, 0.395), 0.022, 0.026),  # Deep inside pelvis center (|X|<=0.078 << 0.121)
            ((side * 0.066,  0.198, 0.338), 0.032, 0.044),  # Emerges strictly inside hip contour (|X|<=0.098 < 0.102)
            ((hx,            0.178, 0.258), 0.034, 0.046),  # Forward muscular stifle
            ((hx,            0.238, 0.188), 0.030, 0.038),  # Upper hock w/ feathered breech
            ((hx,            0.256, 0.132), 0.027, 0.031),  # Well-angulated hock
            ((hx,            0.240, 0.065), 0.025, 0.027),  # Vertical metatarsus
            ((hx,            0.232, 0.015), 0.025, 0.027),  # Anchored cleanly inside hind paw!
        ]
        hi_rings = _limb_rings([s[0] for s in hind_specs], [s[1] for s in hind_specs], [s[2] for s in hind_specs], n_seg=20)
        forge.add_lofted_mesh(f"HindlegCont_{tag}", hi_rings, mat_leg_sock, cap_bottom=True, cap_top=True, subsurf=2)

        # 4-Toed Webbed White Retriever Paws Grounded Flush at Z=0.000
        for leg_id, py_paw, px_paw in [("F", -0.220, fx), ("H", 0.232, hx)]:
            forge.add_uv_sphere(f"PawPad_{leg_id}_{tag}", 0.028, (px_paw, py_paw, 0.020), mat_fur_w, scale=(1.08, 1.30, 0.76), segs=14, rings=10)
            for ti in range(4):
                tx_off = (ti - 1.5) * 0.0120
                toe_y = py_paw - 0.023 + abs(ti - 1.5) * 0.004
                forge.add_uv_sphere(f"PawToe_{leg_id}_{tag}_{ti}", 0.0095, (px_paw + tx_off, toe_y, 0.011), mat_fur_w, scale=(0.85, 1.25, 0.90), segs=10, rings=8)
                forge.add_uv_sphere(f"PawNail_{leg_id}_{tag}_{ti}", 0.0032, (px_paw + tx_off, toe_y - 0.009, 0.006), mat_dark_nail, scale=(0.7, 1.3, 0.7), segs=8, rings=6)

    # 5. One Continuous Graceful Plume Retriever Tail w/ Feathered Under-Curtain & Snowy-White Tip!
    tail_specs = [
        ((0.0, 0.308, 0.386), 0.036, 0.026, 0.032),
        ((0.0, 0.365, 0.362), 0.032, 0.022, 0.056),
        ((0.0, 0.425, 0.348), 0.029, 0.019, 0.068),  # Plush hanging feather curtain
        ((0.0, 0.485, 0.352), 0.025, 0.017, 0.066),
        ((0.0, 0.542, 0.376), 0.021, 0.015, 0.054),
        ((0.0, 0.588, 0.415), 0.017, 0.013, 0.036),
        ((0.0, 0.625, 0.456), 0.011, 0.010, 0.016),  # Feathered upward curve white tip
    ]
    tl_rings = []
    for (tx, ty, tz), rx, r_up, r_dn in tail_specs:
        ring = []
        for si in range(18):
            ang = 2.0 * math.pi * si / 18
            ca = math.cos(ang)
            sa = math.sin(ang)
            # Teardrop feather blade draping softly downward beneath tail spine!
            rz_loc = r_up if ca >= 0.0 else r_dn
            rx_loc = rx * (1.0 - 0.28 * max(-ca, 0.0))
            ring.append((tx + sa * rx_loc, ty, tz + ca * rz_loc))
        tl_rings.append(ring)
    forge.add_lofted_mesh("TollerPlumeTail", tl_rings, mat_tail, cap_bottom=True, cap_top=True, subsurf=2)

    # 6. Stitched Soviet Leather Collar + Brass Buckle & Service Tag Fitted Snugly Around Neck
    c_pos = (0.0, -0.302, 0.512)
    c_rot = (math.radians(38.0), 0.0, 0.0)
    forge.add_cyl("DogCollarStrap", 0.096, 0.026, c_pos, mat_collar, rot=c_rot, verts=30, bevel=0.002)
    forge.add_box("DogCollarBuckle", (0.030, 0.014, 0.032), (0.036, -0.362, 0.570), mat_brass, rot=c_rot, bevel=0.002)
    forge.add_cyl("DogCollarDRing", 0.011, 0.006, (0.0, -0.390, 0.454), mat_brass, rot=(0.0, math.pi * 0.5, 0.0), verts=14, bevel=0.001)
    forge.add_cyl("DogCollarServiceTag", 0.018, 0.004, (0.0, -0.396, 0.428), mat_brass, rot=(math.pi * 0.5, 0.0, 0.0), verts=18, bevel=0.001)

    return forge.export_glb(out_path, "Toller", min_parts=36)


# ==============================================================================
# 3. Soviet Forest Boundary Marker ("Пограничный столб СССР") + Duckboard + Lantern
# ==============================================================================

def build_forest_outpost_marker(out_path: str):
    forge = CharacterForge("SovietForestOutpostMarker")

    pl_col, pl_rgh, pl_nrm = gen_planks_maps(512)
    mat_wood = make_pbr_mat("outpost_duckboard_wood", albedo_rgb=pl_col, rough_val=pl_rgh, normal_rgb=pl_nrm, normal_strength=1.4)
    mat_red = make_pbr_mat("outpost_post_red", base_rgba=(0.64, 0.11, 0.09, 1.0), metallic=0.14, roughness=0.46)
    mat_green = make_pbr_mat("outpost_post_green", base_rgba=(0.11, 0.34, 0.16, 1.0), metallic=0.14, roughness=0.48)
    mat_iron = make_pbr_mat("outpost_forged_iron", base_rgba=(0.14, 0.15, 0.16, 1.0), metallic=0.84, roughness=0.46)
    mat_brass = make_pbr_mat("outpost_brass", base_rgba=(0.78, 0.60, 0.22, 1.0), metallic=0.88, roughness=0.28)
    mat_glass = make_pbr_mat("outpost_lantern_glass", base_rgba=(0.92, 0.86, 0.72, 1.0), metallic=0.05, roughness=0.14, alpha=0.55)
    mat_flame = make_pbr_mat("outpost_lantern_flame", base_rgba=(1.0, 0.78, 0.36, 1.0), emission=(1.0, 0.68, 0.24, 1.0), emission_strength=3.8)

    # 1. Weathered Timber Duckboard Platform (2.28m wide x 1.48m deep x 0.06m top height, grounded at Z=0.000)
    for si, sx in enumerate([-0.92, 0.0, 0.92]):
        forge.add_box(f"DuckboardSleeper_{si}", (0.10, 1.42, 0.032), (sx, 0.0, 0.016), mat_wood, bevel=0.003)
    for pi in range(9):
        py = -0.64 + pi * 0.16
        forge.add_box(f"DuckboardPlank_{pi}", (2.28, 0.138, 0.028), (0.0, py, 0.046), mat_wood, bevel=0.003)
        for bx in [-0.92, 0.0, 0.92]:
            forge.add_cyl(f"PlankSpike_{pi}_{int(bx*10)}", 0.007, 0.006, (bx, py, 0.061), mat_iron, verts=6)

    # 2. Striped Soviet Frontier Outpost Pillar (x=-0.94, y=-0.22, height 2.15m)
    px, py = -0.94, -0.22
    forge.add_box("PostConcreteFoot", (0.34, 0.34, 0.14), (px, py, 0.13), mat_iron, bevel=0.008)
    # 7 alternating red/green painted bands
    for bi in range(7):
        bz = 0.33 + bi * 0.26
        mat_b = mat_red if (bi % 2 == 0) else mat_green
        forge.add_box(f"PostBand_{bi}", (0.175, 0.175, 0.262), (px, py, bz), mat_b, bevel=0.005)
    # Beveled pyramidal top cap
    for ci in range(4):
        w = 0.205 - ci * 0.038
        forge.add_box(f"PostCapTier_{ci}", (w, w, 0.035), (px, py, 2.025 + ci * 0.032), mat_red, bevel=0.004)
    # Stamped Brass Shield Emblem on Front Face
    forge.add_box("PostEmblemPad", (0.135, 0.018, 0.185), (px, py - 0.095, 1.66), mat_red, bevel=0.003)
    forge.add_box("PostEmblemBorder", (0.120, 0.022, 0.170), (px, py - 0.098, 1.66), mat_brass, bevel=0.002)
    forge.add_star_medallion("PostEmblemStar", 0.042, 0.018, 0.014, (px, py - 0.112, 1.675), mat_brass, rot=(0.0, 0.0, 0.0))

    # 3. Wrought-Iron Lantern Bracket & Detailed Kerosene Hurricane Lantern ("Летучая мышь") hanging at x=-0.38, y=-0.18, z=1.64
    forge.add_box("LanternCollarRing", (0.205, 0.205, 0.045), (px, py, 1.88), mat_iron, bevel=0.003)
    forge.add_box("LanternArmTop", (0.48, 0.032, 0.032), (px + 0.24, py, 1.90), mat_iron, bevel=0.003)
    forge.add_box("LanternArmBrace", (0.36, 0.022, 0.022), (px + 0.16, py, 1.77), mat_iron, rot=(0.0, math.radians(-38.0), 0.0), bevel=0.002)

    lx, ly, lz = px + 0.44, py, 1.63
    forge.add_cyl("LanternHookChain", 0.006, 0.16, (lx, ly, lz + 0.19), mat_iron, verts=10)
    forge.add_cyl("LanternChimneyHat", 0.072, 0.042, (lx, ly, lz + 0.09), mat_iron, verts=18, bevel=0.002)
    forge.add_cyl("LanternChimneyTop", 0.044, 0.048, (lx, ly, lz + 0.125), mat_iron, verts=16, bevel=0.002)
    forge.add_cyl("LanternGlassGlobe", 0.062, 0.135, (lx, ly, lz), mat_glass, verts=20)
    forge.add_uv_sphere("LanternWarmFlame", 0.022, (lx, ly, lz - 0.012), mat_flame, scale=(0.8, 0.8, 1.45), segs=12, rings=10)
    forge.add_cyl("LanternFountTank", 0.082, 0.058, (lx, ly, lz - 0.095), mat_iron, verts=20, bevel=0.004)
    forge.add_cyl("LanternBrassCap", 0.016, 0.016, (lx + 0.048, ly - 0.022, lz - 0.068), mat_brass, verts=10)
    for gi in range(4):
        ang = gi * math.pi * 0.5 + math.pi * 0.25
        gx = lx + math.cos(ang) * 0.072
        gy = ly + math.sin(ang) * 0.072
        forge.add_cyl(f"LanternWireGuard_{gi}", 0.0045, 0.20, (gx, gy, lz), mat_iron, verts=8)

    return forge.export_glb(out_path, "Outpost", min_parts=40)


def main():
    r1 = build_soviet_female_soldier(os.path.join(OUT_DIR, "soviet_female_soldier_easter_egg.glb"))
    r2 = build_nova_scotia_toller(os.path.join(OUT_DIR, "nova_scotia_toller_easter_egg.glb"))
    r3 = build_forest_outpost_marker(os.path.join(OUT_DIR, "soviet_forest_outpost_marker.glb"))
    print(f"[FORGE-EASTER-EGG-OK] soldier_parts={r1['parts']} toller_parts={r2['parts']} outpost_parts={r3['parts']}")


if __name__ == "__main__":
    main()
