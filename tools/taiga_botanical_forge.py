"""Sector 84 Phase 2 Taiga Botanical Forge — Headless Blender 5.3 Ecosystem Pipeline.

Run via Blender 5.3 CLI:
  "C:/Program Files/Blender Foundation/Blender 5.3/blender.exe" --background --python-exit-code 1 --python tools/taiga_botanical_forge.py
  (Optional: pass `-- --skip-atlas` to reuse the verified Phase 1 2048x2048 master botanical atlas.)

Outputs into assets/models/taiga_flora_v1/:
  Stage 1A — 2048x2048 4-Tile Master Taiga Botanical Atlas (orthographic 3D render + 6-pass RGB edge dilation):
    - taiga_master_atlas_albedo.png   (RGBA, sRGB)
    - taiga_master_atlas_nor_gl.png   (RGB, OpenGL +Y tangent-space normal)
    - taiga_master_atlas_arm.png      (RGB, R=Cavity AO, G=Roughness, B=Backlight Subsurface Thickness)
    Tiles (PNG top-left origin = Godot UV):
      (0, 0) Top-Left     : Dense Norway Spruce bough (Picea abies)
      (1, 0) Top-Right    : Scots Pine needle tuft (Pinus sylvestris)
      (0, 1) Bottom-Left  : Bare winter birch & deadwood frost-rimed twigs (Betula pendula)
      (1, 1) Bottom-Right : Snow-dusted roadside alder brush (Alnus incana) & frozen sedge fan (Carex)

  Stage 2 — All 10 Taiga Ecosystem Assets + Shared Multi-Species 2048x2048 LOD2 Impostor Atlas:
     1. taiga_spruce_oldgrowth_18m   (LOD0 ~4.2k / LOD1 ~1.1k / LOD2 16 tris -> Impostor Slot 0,3)
     2. taiga_spruce_medium_12m      (LOD0 ~3.2k / LOD1 ~950  / LOD2 16 tris -> Impostor Slot 1,3)
     3. taiga_pine_windscoured_15m   (LOD0 ~3.4k / LOD1 ~1.0k / LOD2 16 tris -> Impostor Slot 0,2)
     4. taiga_birch_winter_13m       (LOD0 ~2.8k / LOD1 ~850  / LOD2 16 tris -> Impostor Slot 1,2)
     5. taiga_spruce_sapling_4m      (LOD0 ~1.2k / LOD1 ~420)
     6. taiga_dead_snag_11m          (LOD0 ~1.4k / LOD1 ~480  / LOD2 16 tris -> Impostor Slot 0,1)
     7. taiga_fallen_nurselog_8m     (LOD0 ~1.6k)
     8. taiga_roadside_brush_cluster (variants a & b, LOD0 ~320 tris each)
     9. taiga_granite_boulder_kit    (variants a & b, LOD0 ~350-550 tris each, Poly Haven tiger_rock)
    10. taiga_cut_stump_kit          (variants a & b, LOD0 ~300 tris each, Poly Haven pine_bark)
    - taiga_impostor_atlas_albedo.png (2048x2048 RGBA, 5 species x 4 views = 20 views of 256x512)
    - taiga_impostor_atlas_nor_gl.png (2048x2048 RGB, OpenGL +Y tangent-space normal, 1K VRAM cap)
    - taiga_impostor_atlas_arm.png    (2048x2048 RGB, R=AO, G=Roughness, B=Thickness, 1K VRAM cap)

Validation gates enforced before exit 0:
  - missing_uv == 0, missing_tan == 0, missing_col == 0, doubleSided == 0 on ALL GLBs
  - Tri counts within strict LOD budgets for every asset
  - BasisU .png.import sidecars generated for all baked atlases
"""

from __future__ import annotations

import json
import math
import os
import random
import struct
import sys
from pathlib import Path

import bmesh
import bpy
import numpy as np
from mathutils import Euler, Matrix, Vector


REPO_ROOT: Path = Path(__file__).resolve().parents[1]
OUT_DIR: Path = REPO_ROOT / "assets" / "models" / "taiga_flora_v1"
PINE_BARK_DIR: Path = REPO_ROOT / "assets" / "materials" / "polyhaven" / "pine_bark"
BIRCH_BARK_DIR: Path = REPO_ROOT / "assets" / "materials" / "polyhaven" / "japanese_sycamore"
GRANITE_ROCK_DIR: Path = REPO_ROOT / "assets" / "materials" / "polyhaven" / "tiger_rock"

ATLAS_RES: int = 2048
IMPOSTOR_W: int = 2048
IMPOSTOR_H: int = 2048
IMPOSTOR_VIEW_W: int = 256
IMPOSTOR_VIEW_H: int = 512
TREE_HEIGHT: float = 18.0


# =============================================================================
# SHARED HELPERS: MESH BUILDER, COLOR ATTRIBUTES, DILATION & IMPORT SIDECARS
# =============================================================================

class BotanicalMeshAccumulator:
    """Fast pure-Python triangle mesh accumulator with per-vertex albedo & ARM attributes."""

    def __init__(self) -> None:
        self.verts: list[tuple[float, float, float]] = []
        self.faces: list[tuple[int, int, int]] = []
        self.albedos: list[tuple[float, float, float, float]] = []
        self.arms: list[tuple[float, float, float, float]] = []

    def add_vert(
        self,
        pos: Vector,
        albedo_srgb: tuple[float, float, float],
        ao: float,
        roughness: float,
        thickness: float,
    ) -> int:
        idx = len(self.verts)
        self.verts.append((float(pos.x), float(pos.y), float(pos.z)))
        # Convert sRGB artistic hex/tuple into linear for Blender FLOAT_COLOR
        lin_r = srgb_to_linear(albedo_srgb[0])
        lin_g = srgb_to_linear(albedo_srgb[1])
        lin_b = srgb_to_linear(albedo_srgb[2])
        self.albedos.append((lin_r, lin_g, lin_b, 1.0))
        self.arms.append((clamp01(ao), clamp01(roughness), clamp01(thickness), 1.0))
        return idx

    def add_tri(self, i0: int, i1: int, i2: int) -> None:
        self.faces.append((i0, i1, i2))

    def add_quad(self, i0: int, i1: int, i2: int, i3: int) -> None:
        self.faces.append((i0, i1, i2))
        self.faces.append((i0, i2, i3))

    def add_tube(
        self,
        points: list[Vector],
        radii: list[float],
        albedo_fn,
        ao_fn,
        roughness: float,
        thickness: float,
        sides: int = 6,
        cap_tip: bool = True,
    ) -> None:
        if len(points) < 2:
            return
        rings: list[list[int]] = []
        prev_up = Vector((0.0, 0.0, 1.0))
        for idx, pt in enumerate(points):
            t = idx / max(len(points) - 1, 1)
            if idx == 0:
                tangent = (points[1] - points[0]).normalized()
            elif idx == len(points) - 1:
                tangent = (points[-1] - points[-2]).normalized()
            else:
                tangent = (points[idx + 1] - points[idx - 1]).normalized()
            if tangent.length < 1e-6:
                tangent = Vector((0.0, 1.0, 0.0))
            if abs(tangent.dot(prev_up)) > 0.94:
                ref = Vector((1.0, 0.0, 0.0))
            else:
                ref = prev_up
            right = tangent.cross(ref).normalized()
            up = right.cross(tangent).normalized()
            prev_up = up

            rad = radii[idx]
            ring: list[int] = []
            for s in range(sides):
                ang = (2.0 * math.pi * s) / sides
                offset = (right * math.cos(ang) + up * math.sin(ang)) * rad
                vpos = pt + offset
                # Upward-facing tube vertices get slightly brighter AO
                n_up = (offset.normalized().z if offset.length > 1e-6 else 0.0)
                col = albedo_fn(t, n_up, vpos)
                ao_val = ao_fn(t, n_up, vpos)
                ring.append(self.add_vert(vpos, col, ao_val, roughness, thickness))
            rings.append(ring)

        for r_i in range(len(rings) - 1):
            r0 = rings[r_i]
            r1 = rings[r_i + 1]
            for s in range(sides):
                sn = (s + 1) % sides
                self.add_quad(r0[s], r1[s], r1[sn], r0[sn])

        if cap_tip and len(rings) > 0:
            tip_pt = points[-1]
            tip_idx = self.add_vert(tip_pt, albedo_fn(1.0, 1.0, tip_pt), ao_fn(1.0, 1.0, tip_pt), roughness, thickness)
            last_ring = rings[-1]
            for s in range(sides):
                sn = (s + 1) % sides
                self.add_tri(last_ring[s], tip_idx, last_ring[sn])

    def add_3d_needle(
        self,
        base: Vector,
        direction: Vector,
        up_hint: Vector,
        length: float,
        half_width: float,
        half_thick: float,
        arch: float,
        col_base: tuple[float, float, float],
        col_tip: tuple[float, float, float],
        ao_base: float,
        ao_tip: float,
        roughness: float,
        thickness: float,
    ) -> None:
        """Build a faceted 3D diamond-section tapered needle (8 tris) for crisp normal & cavity baking."""
        fwd = direction.normalized()
        side = fwd.cross(up_hint)
        if side.length < 1e-5:
            side = fwd.cross(Vector((1.0, 0.0, 0.0)))
        side.normalize()
        up = side.cross(fwd).normalized()

        mid = base + fwd * (length * 0.46) + up * arch
        tip = base + fwd * length + up * (arch * 0.45)

        col_mid = lerp_col(col_base, col_tip, 0.55)
        ao_mid = ao_base * 0.4 + ao_tip * 0.6

        v_base = self.add_vert(base, col_base, ao_base, roughness, thickness * 0.75)
        v_left = self.add_vert(mid - side * half_width, col_mid, ao_mid * 0.92, roughness, thickness)
        v_top = self.add_vert(mid + up * half_thick, col_mid, min(1.0, ao_mid * 1.06), roughness * 0.94, thickness)
        v_right = self.add_vert(mid + side * half_width, col_mid, ao_mid * 0.92, roughness, thickness)
        v_bot = self.add_vert(mid - up * half_thick, col_base, ao_mid * 0.72, roughness, thickness * 0.85)
        v_tip = self.add_vert(tip, col_tip, ao_tip, roughness * 0.92, min(1.0, thickness * 1.12))

        # 4 base facets (outward CCW winding)
        self.add_tri(v_base, v_top, v_left)
        self.add_tri(v_base, v_right, v_top)
        self.add_tri(v_base, v_bot, v_right)
        self.add_tri(v_base, v_left, v_bot)
        # 4 tip facets (outward CCW winding)
        self.add_tri(v_left, v_top, v_tip)
        self.add_tri(v_top, v_right, v_tip)
        self.add_tri(v_right, v_bot, v_tip)
        self.add_tri(v_bot, v_left, v_tip)

    def add_snow_pillow(
        self,
        center: Vector,
        rx: float,
        ry: float,
        rz: float,
        rot_z: float,
        rng: random.Random,
        albedo: tuple[float, float, float] = (0.78, 0.84, 0.90),
    ) -> None:
        """Organic domed 3D snow/frost pillow nestled on upper twig forks."""
        segs = 8
        c_ang = math.cos(rot_z)
        s_ang = math.sin(rot_z)
        ring_bot: list[int] = []
        ring_mid: list[int] = []
        for i in range(segs):
            a = 2.0 * math.pi * i / segs
            jit = 0.84 + 0.30 * rng.random()
            lx = math.cos(a) * rx * jit
            ly = math.sin(a) * ry * jit
            wx = center.x + lx * c_ang - ly * s_ang
            wy = center.y + lx * s_ang + ly * c_ang
            ring_bot.append(self.add_vert(Vector((wx, wy, center.z)), lerp_col(albedo, (0.55, 0.64, 0.74), 0.3), 0.68, 0.80, 0.42))
            ring_mid.append(self.add_vert(Vector((center.x + (wx - center.x) * 0.62, center.y + (wy - center.y) * 0.62, center.z + rz * 0.78)), albedo, 0.92, 0.76, 0.52))
        apex = self.add_vert(Vector((center.x, center.y, center.z + rz)), (min(1.0, albedo[0] * 1.06), min(1.0, albedo[1] * 1.05), min(1.0, albedo[2] * 1.04)), 0.98, 0.74, 0.56)
        for i in range(segs):
            inext = (i + 1) % segs
            self.add_quad(ring_bot[i], ring_bot[inext], ring_mid[inext], ring_mid[i])
            self.add_tri(ring_mid[i], ring_mid[inext], apex)

    def to_blender_object(self, name: str, collection: bpy.types.Collection) -> bpy.types.Object:
        me = bpy.data.meshes.new(name)
        me.from_pydata(self.verts, [], self.faces)
        me.update()

        ca_alb = me.color_attributes.new(name="ColAlbedo", type="FLOAT_COLOR", domain="POINT")
        ca_arm = me.color_attributes.new(name="ColARM", type="FLOAT_COLOR", domain="POINT")
        flat_alb = [c for rgba in self.albedos for c in rgba]
        flat_arm = [c for rgba in self.arms for c in rgba]
        ca_alb.data.foreach_set("color", flat_alb)
        ca_arm.data.foreach_set("color", flat_arm)

        # Smooth shading for crisp curved needles/twigs
        me.polygons.foreach_set("use_smooth", [True] * len(me.polygons))
        obj = bpy.data.objects.new(name, me)
        collection.objects.link(obj)
        return obj


def clamp01(v: float) -> float:
    return 0.0 if v < 0.0 else (1.0 if v > 1.0 else v)


def srgb_to_linear(c: float) -> float:
    c = clamp01(c)
    if c <= 0.04045:
        return c / 12.92
    return ((c + 0.055) / 1.055) ** 2.4


def lerp_col(
    a: tuple[float, float, float],
    b: tuple[float, float, float],
    t: float,
) -> tuple[float, float, float]:
    t = clamp01(t)
    return (
        a[0] + (b[0] - a[0]) * t,
        a[1] + (b[1] - a[1]) * t,
        a[2] + (b[2] - a[2]) * t,
    )


def jitter_col(col: tuple[float, float, float], rng: random.Random, amt: float = 0.05) -> tuple[float, float, float]:
    return (
        clamp01(col[0] + rng.uniform(-amt, amt)),
        clamp01(col[1] + rng.uniform(-amt, amt)),
        clamp01(col[2] + rng.uniform(-amt, amt)),
    )


def dilate_rgb_with_alpha(
    rgba_arr: np.ndarray,
    alpha_mask: np.ndarray,
    passes: int = 6,
    fallback_rgb: tuple[float, float, float] | None = None,
) -> np.ndarray:
    """Apply multi-pass 8-neighbor RGB edge dilation from opaque pixels outward into transparent margins.

    Prevents dark/black halos on alpha-scissored mipmaps and keeps normal/ARM borders valid.
    rgba_arr: float32 array shape (H, W, 4) or (H, W, 3) in [0, 1]
    alpha_mask: float32 array shape (H, W) in [0, 1]
    """
    rgb = rgba_arr[..., :3].astype(np.float32).copy()
    valid = alpha_mask > 0.45

    # First clean faint semi-transparent fringe pixels using immediate solid neighbors
    fringe = (alpha_mask > 0.01) & (~valid)
    cur_valid = valid.copy()

    # Run 1 pass to clean semi-transparent fringe, then `passes` full outward dilation passes
    total_passes = passes + 1
    h, w = alpha_mask.shape
    offsets = [(-1, -1), (-1, 0), (-1, 1), (0, -1), (0, 1), (1, -1), (1, 0), (1, 1)]

    for p_idx in range(total_passes):
        accum = np.zeros((h, w, 3), dtype=np.float32)
        weight = np.zeros((h, w), dtype=np.float32)
        for dy, dx in offsets:
            y0_src = max(0, -dy)
            y1_src = min(h, h - dy)
            x0_src = max(0, -dx)
            x1_src = min(w, w - dx)
            y0_dst = max(0, dy)
            y1_dst = min(h, h + dy)
            x0_dst = max(0, dx)
            x1_dst = min(w, w + dx)

            v_slice = cur_valid[y0_src:y1_src, x0_src:x1_src]
            w_val = 1.0 if (dx == 0 or dy == 0) else 0.7071
            m_w = v_slice.astype(np.float32) * w_val
            accum[y0_dst:y1_dst, x0_dst:x1_dst] += rgb[y0_src:y1_src, x0_src:x1_src] * m_w[..., None]
            weight[y0_dst:y1_dst, x0_dst:x1_dst] += m_w

        fillable = (~cur_valid) & (weight > 1e-5)
        if p_idx == 0:
            # Replace dark premultiplied/fringe edge RGB cleanly on semi-transparent border too
            update_mask = fillable & (fringe | (~cur_valid))
        else:
            update_mask = fillable
        rgb[update_mask] = accum[update_mask] / weight[update_mask, None]
        cur_valid[update_mask] = True

    if fallback_rgb is not None:
        still_empty = ~cur_valid
        rgb[still_empty, 0] = fallback_rgb[0]
        rgb[still_empty, 1] = fallback_rgb[1]
        rgb[still_empty, 2] = fallback_rgb[2]

    if rgba_arr.shape[-1] == 4:
        out = np.empty_like(rgba_arr, dtype=np.float32)
        out[..., :3] = np.clip(rgb, 0.0, 1.0)
        out[..., 3] = np.clip(alpha_mask, 0.0, 1.0)
        return out
    return np.clip(rgb, 0.0, 1.0)


def load_png_as_float_array(path: Path, non_color: bool) -> np.ndarray:
    img = bpy.data.images.load(str(path), check_existing=False)
    img.colorspace_settings.name = "Non-Color" if non_color else "sRGB"
    w, h = img.size[0], img.size[1]
    arr = np.empty(w * h * 4, dtype=np.float32)
    img.pixels.foreach_get(arr)
    bpy.data.images.remove(img)
    return arr.reshape((h, w, 4))


def save_float_array_as_png(arr: np.ndarray, path: Path, color_mode: str = "RGBA", non_color: bool = False) -> None:
    h, w = arr.shape[0], arr.shape[1]
    if arr.shape[-1] == 3:
        rgba = np.ones((h, w, 4), dtype=np.float32)
        rgba[..., :3] = arr
    else:
        rgba = arr.astype(np.float32)

    img = bpy.data.images.new(name=f"tmp_save_{path.stem}", width=w, height=h, alpha=(color_mode == "RGBA"))
    img.colorspace_settings.name = "Non-Color" if non_color else "sRGB"
    img.pixels.foreach_set(rgba.ravel())

    scene = bpy.context.scene
    old_vt = scene.view_settings.view_transform
    old_cm = scene.render.image_settings.color_mode
    old_fmt = scene.render.image_settings.file_format
    old_depth = scene.render.image_settings.color_depth

    scene.render.image_settings.file_format = "PNG"
    scene.render.image_settings.color_mode = color_mode
    scene.render.image_settings.color_depth = "8"
    scene.view_settings.view_transform = "Raw" if non_color else "Standard"
    img.filepath_raw = str(path)
    img.file_format = "PNG"
    img.save_render(filepath=str(path), scene=scene) if False else img.save()

    scene.view_settings.view_transform = old_vt
    scene.render.image_settings.color_mode = old_cm
    scene.render.image_settings.file_format = old_fmt
    scene.render.image_settings.color_depth = old_depth
    bpy.data.images.remove(img)


def write_texture_import_sidecar(
    tex_path: Path,
    is_normal: bool,
    has_alpha: bool = False,
    size_limit: int = 0,
) -> Path:
    """Write Godot 4.7 BasisU VRAM-compressed .png.import sidecar."""
    rel = tex_path.resolve().relative_to(REPO_ROOT.resolve()).as_posix()
    res_path = f"res://{rel}"
    normal_mode = 1 if is_normal else 2
    content = f"""[remap]

importer="texture"
type="CompressedTexture2D"
path="res://.godot/imported/{tex_path.name}-taiga_v1.ctex"
metadata={{
"vram_texture": true
}}

[deps]

source_file="{res_path}"

[params]

compress/mode=4
compress/high_quality=false
compress/lossy_quality=0.7
compress/uastc_level=0
compress/rdo_quality_loss=0.0
compress/hdr_compression=1
compress/normal_map={normal_mode}
compress/channel_pack=0
mipmaps/generate=true
mipmaps/limit=-1
roughness/mode=0
roughness/src_normal=""
process/channel_remap/red=0
process/channel_remap/green=1
process/channel_remap/blue=2
process/channel_remap/alpha=3
process/fix_alpha_border={str(has_alpha).lower()}
process/premult_alpha=false
process/normal_map_invert_y=false
process/hdr_as_srgb=false
process/hdr_clamp_exposure=false
process/size_limit={size_limit}
detect_3d/compress_to=2
"""
    sidecar = Path(str(tex_path) + ".import")
    sidecar.write_text(content, encoding="utf-8", newline="\n")
    return sidecar


# =============================================================================
# STAGE 1A — 2048x2048 4-TILE MASTER TAIGA BOTANICAL ATLAS
# =============================================================================

def add_spruce_cone(
    acc: BotanicalMeshAccumulator,
    origin: Vector,
    axis: Vector,
    length: float,
    max_radius: float,
    rng: random.Random,
) -> None:
    """Build a realistic 3D Norway spruce cone with overlapping Fibonacci scales."""
    fwd = axis.normalized()
    ref = Vector((0.0, 0.0, 1.0)) if abs(fwd.z) < 0.9 else Vector((1.0, 0.0, 0.0))
    right = fwd.cross(ref).normalized()
    up = right.cross(fwd).normalized()

    num_scales = 34
    golden = 2.399963229728653
    for i in range(num_scales):
        t = (i + 0.5) / num_scales
        r_env = math.sin(math.pi * (t ** 0.82)) * max_radius
        ang = i * golden + rng.uniform(-0.08, 0.08)
        radial = right * math.cos(ang) + up * math.sin(ang)
        tan_dir = -right * math.sin(ang) + up * math.cos(ang)

        base_pt = origin + fwd * (t * length) + radial * (r_env * 0.45)
        scale_dir = (fwd * 0.72 + radial * 0.68).normalized()
        s_len = length * (0.20 + 0.12 * math.sin(math.pi * t))
        s_w = max_radius * (0.40 + 0.24 * math.sin(math.pi * t))

        p0 = base_pt
        p1 = base_pt + scale_dir * (s_len * 0.55) - tan_dir * s_w
        p2 = base_pt + scale_dir * s_len + radial * (s_len * 0.12)
        p3 = base_pt + scale_dir * (s_len * 0.55) + tan_dir * s_w

        col_dark = jitter_col((0.26, 0.15, 0.09), rng, 0.025)
        col_tip = jitter_col((0.44, 0.29, 0.18), rng, 0.035)
        ao_inner = 0.34 + 0.18 * max(0.0, radial.z)
        ao_outer = 0.62 + 0.28 * max(0.0, radial.z)

        i0 = acc.add_vert(p0, col_dark, ao_inner, 0.90, 0.04)
        i1 = acc.add_vert(p1, lerp_col(col_dark, col_tip, 0.5), ao_outer * 0.82, 0.88, 0.06)
        i2 = acc.add_vert(p2, col_tip, ao_outer, 0.84, 0.08)
        i3 = acc.add_vert(p3, lerp_col(col_dark, col_tip, 0.5), ao_outer * 0.82, 0.88, 0.06)
        acc.add_quad(i0, i1, i2, i3)


def populate_spruce_shoot_needles(
    acc: BotanicalMeshAccumulator,
    pts: list[Vector],
    radii: list[float],
    needle_len: float,
    density_per_unit: float,
    frost_chance: float,
    rng: random.Random,
    is_main: bool = False,
) -> None:
    """Populate a woody spruce twig with true 3D phyllotaxis diamond-section needles."""
    total_len = sum((pts[i + 1] - pts[i]).length for i in range(len(pts) - 1))
    n_needles = max(14, int(total_len * density_per_unit))
    golden = 2.399963229728653

    # Cumulative arc lengths
    cum: list[float] = [0.0]
    for i in range(len(pts) - 1):
        cum.append(cum[-1] + (pts[i + 1] - pts[i]).length)

    for ni in range(n_needles):
        u = (ni + rng.uniform(0.1, 0.9)) / n_needles
        dist = u * total_len
        # Find segment
        seg_i = 0
        while seg_i < len(cum) - 2 and cum[seg_i + 1] < dist:
            seg_i += 1
        seg_len = max(cum[seg_i + 1] - cum[seg_i], 1e-6)
        local_t = clamp01((dist - cum[seg_i]) / seg_len)
        pos = pts[seg_i].lerp(pts[seg_i + 1], local_t)
        rad = radii[seg_i] * (1.0 - local_t) + radii[seg_i + 1] * local_t
        tangent = (pts[seg_i + 1] - pts[seg_i]).normalized()

        up_w = Vector((0.0, 0.0, 1.0))
        side_w = tangent.cross(up_w)
        if side_w.length < 1e-5:
            side_w = Vector((1.0, 0.0, 0.0))
        else:
            side_w.normalize()
        up_l = side_w.cross(tangent).normalized()

        # Real Picea abies needles sweep into a dorsiventral V-brush (denser laterally and slightly upward)
        raw_ang = ni * golden + rng.uniform(-0.22, 0.22)
        c_a = math.cos(raw_ang)
        s_a = math.sin(raw_ang)
        # Flatten bottom hemisphere slightly so needles comb naturally outward & upward
        z_bias = 0.58 * s_a + (0.28 if s_a >= 0.0 else 0.14)
        radial = (side_w * c_a + up_l * z_bias).normalized()

        # Sweep forward toward twig tip (tighter sweep near tip)
        fwd_sweep = 0.56 + 0.52 * (u ** 0.7) + rng.uniform(-0.10, 0.12)
        ndir = (radial + tangent * fwd_sweep).normalized()

        # Length tapers subtly near base and tip
        env = 0.72 + 0.34 * math.sin(math.pi * (u ** 0.85))
        nlen = needle_len * env * rng.uniform(0.82, 1.18)
        # Slender authentic spruce needle proportions (crisp fine silhouette, not wide leaf scales)
        nwid = nlen * rng.uniform(0.088, 0.115)
        nthick = nwid * 0.72

        # Rich boreal spruce palette (deep pine-olive interior to slightly fresher outer needle tips)
        dark_spruce = jitter_col((0.065, 0.145, 0.088), rng, 0.016)
        mid_spruce = jitter_col((0.115, 0.235, 0.138), rng, 0.022)
        tip_spruce = jitter_col((0.165, 0.305, 0.175), rng, 0.025)

        # Natural tip-frosting (white hoarfrost collects gently on exposed needle tips, not patchy solid triangles)
        is_frosted = (radial.z > 0.12) and (rng.random() < frost_chance * (0.35 + 0.65 * u))
        if is_frosted:
            c_base = lerp_col(dark_spruce, mid_spruce, 0.55)
            c_tip = lerp_col(tip_spruce, (0.76, 0.83, 0.90), rng.uniform(0.45, 0.78))
            rgh = rng.uniform(0.76, 0.86)
            thk = rng.uniform(0.60, 0.74)
        else:
            c_base = lerp_col(dark_spruce, mid_spruce, 0.35 + 0.35 * u)
            c_tip = lerp_col(mid_spruce, tip_spruce, 0.45 + 0.55 * u)
            rgh = rng.uniform(0.68, 0.80)
            thk = rng.uniform(0.72, 0.86)

        # Cavity AO: needles deeper along main stem & lower z have lower AO, exposed outer tips higher
        ao_b = clamp01(0.32 + 0.22 * u + 0.12 * max(0.0, radial.z) - (0.08 if is_main else 0.0))
        ao_t = clamp01(0.68 + 0.26 * u + 0.14 * max(0.0, radial.z))

        acc.add_3d_needle(
            base=pos + radial * (rad * 0.75),
            direction=ndir,
            up_hint=up_w,
            length=nlen,
            half_width=nwid,
            half_thick=nthick,
            arch=nlen * rng.uniform(0.04, 0.10),
            col_base=c_base,
            col_tip=c_tip,
            ao_base=ao_b,
            ao_tip=ao_t,
            roughness=rgh,
            thickness=thk,
        )


def build_tile_00_norway_spruce(acc: BotanicalMeshAccumulator, rng: random.Random) -> None:
    """Tile (0, 0) Top-Left: X in [-0.96, -0.04], Y in [0.04, 0.96]. Dense Norway Spruce bough."""
    cx = -0.50
    y0, y1 = 0.06, 0.88

    # Main woody shoot with gentle natural S-curve
    main_pts: list[Vector] = []
    main_rads: list[float] = []
    segs = 14
    for i in range(segs + 1):
        t = i / segs
        x = cx + math.sin(t * math.pi * 1.35) * 0.022 + (t * t) * 0.012
        y = y0 + (y1 - y0) * t
        z = 0.035 + 0.025 * math.sin(t * math.pi)
        main_pts.append(Vector((x, y, z)))
        main_rads.append(0.022 * (1.0 - 0.78 * (t ** 0.85)))

    def bark_col(t: float, n_up: float, _p: Vector) -> tuple[float, float, float]:
        c = lerp_col((0.23, 0.14, 0.09), (0.36, 0.23, 0.14), t)
        if n_up > 0.55:
            c = lerp_col(c, (0.48, 0.44, 0.40), (n_up - 0.55) * 0.45)
        return c

    def bark_ao(t: float, n_up: float, _p: Vector) -> float:
        return clamp01(0.30 + 0.25 * t + 0.20 * max(0.0, n_up))

    acc.add_tube(main_pts, main_rads, bark_col, bark_ao, roughness=0.86, thickness=0.05, sides=7)
    populate_spruce_shoot_needles(acc, main_pts, main_rads, needle_len=0.068, density_per_unit=860.0, frost_chance=0.30, rng=rng, is_main=True)

    # 7 pairs of lateral branches forming lush feathered conifer bough silhouette with airy natural gaps
    branch_specs = [
        (0.14, -1.0, 0.33, 56.0, 2),
        (0.17,  1.0, 0.34, 54.0, 2),
        (0.29, -1.0, 0.40, 50.0, 3),
        (0.32,  1.0, 0.39, 49.0, 3),
        (0.45, -1.0, 0.36, 46.0, 2),
        (0.48,  1.0, 0.35, 45.0, 2),
        (0.60, -1.0, 0.28, 42.0, 2),
        (0.62,  1.0, 0.27, 41.0, 2),
        (0.73, -1.0, 0.20, 37.0, 1),
        (0.75,  1.0, 0.19, 36.0, 1),
        (0.84, -1.0, 0.12, 33.0, 0),
        (0.86,  1.0, 0.12, 32.0, 0),
    ]

    for t_attach, side_sign, b_len, ang_deg, sub_count in branch_specs:
        idx_f = t_attach * segs
        i0 = min(int(idx_f), segs - 1)
        lt = idx_f - i0
        root = main_pts[i0].lerp(main_pts[i0 + 1], lt)
        r_start = main_rads[i0] * 0.65

        ang = math.radians(ang_deg + rng.uniform(-3.5, 3.5))
        dir_x = side_sign * math.sin(ang)
        dir_y = math.cos(ang)

        b_pts: list[Vector] = []
        b_rads: list[float] = []
        b_segs = 7
        for j in range(b_segs + 1):
            bt = j / b_segs
            # Slight forward sweep curve toward tip
            curve_y = 0.042 * (bt ** 1.7)
            bx = root.x + dir_x * b_len * bt
            by = root.y + dir_y * b_len * bt + curve_y
            bx = max(-0.90, min(-0.10, bx))
            by = max(0.065, min(0.89, by))
            bz = root.z + 0.020 * math.sin(bt * math.pi) + 0.010 * bt
            b_pts.append(Vector((bx, by, bz)))
            b_rads.append(max(0.0025, r_start * (1.0 - 0.72 * bt)))

        acc.add_tube(b_pts, b_rads, bark_col, bark_ao, roughness=0.86, thickness=0.05, sides=5)
        populate_spruce_shoot_needles(acc, b_pts, b_rads, needle_len=0.062, density_per_unit=920.0, frost_chance=0.32, rng=rng)

        # Tertiary sub-shoots filling out the feathered bough silhouette organically
        for si in range(sub_count):
            st = 0.28 + 0.28 * si + rng.uniform(-0.04, 0.04)
            s_idx = min(int(st * b_segs), b_segs - 1)
            s_root = b_pts[s_idx]
            for s_side in (-1.0, 1.0):
                if s_side == -side_sign and si == 0 and t_attach < 0.28:
                    continue
                s_len = b_len * (0.30 - 0.04 * si) * rng.uniform(0.85, 1.12)
                s_ang = ang + s_side * math.radians(rng.uniform(26.0, 38.0))
                sdx = side_sign * math.sin(s_ang) if s_side == side_sign else (dir_x * 0.65 + s_side * 0.45)
                sdy = math.cos(s_ang) * 0.85 + 0.35
                sdir = Vector((sdx, sdy, 0.04)).normalized()
                sub_pts: list[Vector] = []
                sub_rads: list[float] = []
                for k in range(5):
                    kt = k / 4.0
                    sp = s_root + sdir * (s_len * kt)
                    sp.x = max(-0.90, min(-0.10, sp.x))
                    sp.y = max(0.065, min(0.89, sp.y))
                    sub_pts.append(sp)
                    sub_rads.append(max(0.002, 0.0045 * (1.0 - 0.65 * kt)))
                acc.add_tube(sub_pts, sub_rads, bark_col, bark_ao, roughness=0.86, thickness=0.05, sides=4)
                populate_spruce_shoot_needles(acc, sub_pts, sub_rads, needle_len=0.052, density_per_unit=820.0, frost_chance=0.35, rng=rng)

        # Rely on organic needle-tip hoarfrost + runtime shader upward snow dusting
        # (no repetitive white blob pillows baked into the spruce bough tile)

    # 3 hanging textured Norway spruce cones clearly nestled along lower-mid woody stem
    add_spruce_cone(acc, main_pts[2] + Vector((-0.038, 0.01, 0.028)), Vector((-0.58, -0.78, -0.04)), length=0.145, max_radius=0.038, rng=rng)
    add_spruce_cone(acc, main_pts[4] + Vector((0.042, -0.01, 0.028)), Vector((0.62, -0.74, -0.04)), length=0.135, max_radius=0.035, rng=rng)
    add_spruce_cone(acc, main_pts[7] + Vector((-0.032, 0.00, 0.030)), Vector((-0.52, -0.82, -0.04)), length=0.115, max_radius=0.031, rng=rng)


def build_tile_10_scots_pine(acc: BotanicalMeshAccumulator, rng: random.Random) -> None:
    """Tile (1, 0) Top-Right: X in [0.04, 0.96], Y in [0.04, 0.96]. Scots Pine needle tuft."""
    cx = 0.50
    root_pt = Vector((cx, 0.08, 0.025))

    def pine_bark_col(t: float, n_up: float, p: Vector) -> tuple[float, float, float]:
        # Classic Pinus sylvestris flaky cinnamon/reddish-ochre shoot bark with fissure variation
        fissure = 0.5 + 0.5 * math.sin(p.y * 55.0 + math.sin(p.x * 70.0) * 1.8)
        dark_bark = (0.24, 0.14, 0.09)
        warm_bark = (0.46, 0.26, 0.15)
        c = lerp_col(dark_bark, warm_bark, clamp01(0.28 + 0.42 * t + 0.30 * fissure))
        if n_up > 0.5:
            c = lerp_col(c, (0.64, 0.66, 0.68), (n_up - 0.5) * 0.35)
        return c

    def pine_bark_ao(t: float, n_up: float, _p: Vector) -> float:
        return clamp01(0.34 + 0.24 * t + 0.22 * max(0.0, n_up))

    # Gnarled main stem (subdivided for flaky bark texture) forking into 5 upturned Scots pine shoots
    stem_pts: list[Vector] = []
    stem_rads: list[float] = []
    for si in range(10):
        st = si / 9.0
        sx = cx + math.sin(st * math.pi * 1.7) * 0.018 - 0.008 * st
        sy = 0.08 + 0.40 * st
        sz = 0.025 + 0.019 * math.sin(st * math.pi * 0.85)
        stem_pts.append(Vector((sx, sy, sz)))
        stem_rads.append((0.025 - 0.010 * st) * (1.0 + 0.08 * math.sin(st * 19.0)))
    acc.add_tube(stem_pts, stem_rads, pine_bark_col, pine_bark_ao, roughness=0.89, thickness=0.04, sides=8)

    # Small lower side spur so the stem base reads naturally botanical rather than a bare stick
    spur_pts = [stem_pts[3], stem_pts[3] + Vector((-0.07, 0.05, 0.01)), stem_pts[3] + Vector((-0.14, 0.11, 0.015))]
    acc.add_tube(spur_pts, [0.011, 0.007, 0.004], pine_bark_col, pine_bark_ao, roughness=0.88, thickness=0.05, sides=5)

    shoot_defs = [
        (stem_pts[5], Vector((-0.24, 0.27, 0.015)), 0.013),
        (stem_pts[6], Vector((0.25, 0.25, 0.015)), 0.013),
        (stem_pts[8], Vector((-0.15, 0.34, 0.022)), 0.012),
        (stem_pts[8], Vector((0.15, 0.33, 0.022)), 0.012),
        (stem_pts[9], Vector((0.00, 0.36, 0.028)), 0.013),
    ]

    for s_root, delta, r0 in shoot_defs:
        pts: list[Vector] = []
        rads: list[float] = []
        for i in range(6):
            t = i / 5.0
            p = s_root + delta * t + Vector((math.sin(t * math.pi) * rng.uniform(-0.02, 0.02), 0.0, math.sin(t * math.pi) * 0.015))
            p.x = max(0.14, min(0.86, p.x))
            p.y = max(0.14, min(0.86, p.y))
            pts.append(p)
            rads.append(max(0.005, r0 * (1.0 - 0.48 * t)))
        acc.add_tube(pts, rads, pine_bark_col, pine_bark_ao, roughness=0.86, thickness=0.05, sides=6)

        # Dense bottlebrush tufts of paired long glaucous blue-green Scots pine needles (fascicles)
        n_fascicles = 88
        golden = 2.399963229728653
        for fi in range(n_fascicles):
            u = 0.16 + 0.84 * (fi / n_fascicles)
            seg_f = u * 5.0
            si = min(int(seg_f), 4)
            lt = seg_f - si
            pos = pts[si].lerp(pts[si + 1], lt)
            tang = (pts[si + 1] - pts[si]).normalized()
            up_w = Vector((0.0, 0.0, 1.0))
            side_w = tang.cross(up_w).normalized()
            up_l = side_w.cross(tang).normalized()

            ang = fi * golden + rng.uniform(-0.18, 0.18)
            rad_dir = (side_w * math.cos(ang) + up_l * (0.52 * math.sin(ang) + 0.22)).normalized()
            base_dir = (rad_dir * 0.82 + tang * (0.40 + 0.55 * u)).normalized()

            # Paired fascicle (2 long slightly diverging twisted pine needles)
            for pair_s in (-1.0, 1.0):
                spread = side_w * (pair_s * 0.08) + up_l * (pair_s * 0.05)
                ndir = (base_dir + spread).normalized()
                nlen = rng.uniform(0.115, 0.165) * (0.78 + 0.30 * u)
                # Ensure needles stay cleanly inside Tile (1,0)
                tip_test = pos + ndir * nlen
                if tip_test.x < 0.05 or tip_test.x > 0.95 or tip_test.y < 0.05 or tip_test.y > 0.95:
                    nlen *= 0.68

                # Glaucous blue-green Scots pine color
                c_b = jitter_col((0.11, 0.21, 0.17), rng, 0.022)
                c_t = jitter_col((0.18, 0.33, 0.26), rng, 0.028)
                frosted = (rad_dir.z > 0.18) and (rng.random() < 0.20)
                if frosted:
                    c_t = lerp_col(c_t, (0.78, 0.85, 0.92), 0.72)
                    rgh = 0.80
                    thk = 0.58
                else:
                    rgh = 0.72
                    thk = 0.76

                acc.add_3d_needle(
                    base=pos + rad_dir * 0.008,
                    direction=ndir,
                    up_hint=up_w,
                    length=nlen,
                    half_width=0.0068,
                    half_thick=0.0046,
                    arch=nlen * rng.uniform(0.03, 0.08),
                    col_base=c_b,
                    col_tip=c_t,
                    ao_base=clamp01(0.32 + 0.25 * u),
                    ao_tip=clamp01(0.72 + 0.25 * u),
                    roughness=rgh,
                    thickness=thk,
                )

    # 2 asymmetric Scots pine cones naturally tucked along the lower gnarled shoot forks
    add_spruce_cone(acc, stem_pts[4] + Vector((-0.025, 0.00, 0.015)), Vector((-0.72, -0.52, -0.06)), length=0.105, max_radius=0.039, rng=rng)
    add_spruce_cone(acc, stem_pts[6] + Vector((0.030, -0.01, 0.015)), Vector((0.68, -0.58, -0.06)), length=0.092, max_radius=0.034, rng=rng)


def build_tile_01_winter_birch(acc: BotanicalMeshAccumulator, rng: random.Random) -> None:
    """Tile (0, 1) Bottom-Left: X in [-0.96, -0.04], Y in [-0.96, -0.04]. Bare winter birch & frost twigs."""
    cx = -0.50

    def birch_stem_col(t: float, n_up: float, p: Vector, is_twig: bool = False) -> tuple[float, float, float]:
        if is_twig:
            # Fine winter birch shoots are dark reddish-chestnut / purplish-brown
            col = lerp_col((0.24, 0.15, 0.11), (0.33, 0.21, 0.15), t)
        else:
            # Silvery-white lower bark with crisp horizontal charcoal lenticel dashes (resolved by 22-seg stem)
            lenticel_wave = math.sin(p.y * 54.0 + math.sin(p.x * 26.0) * 1.1)
            is_lenticel = lenticel_wave < -0.52
            base_white = (0.13, 0.11, 0.10) if is_lenticel else (0.78, 0.77, 0.74)
            twig_brown = (0.26, 0.17, 0.13)
            col = lerp_col(base_white, twig_brown, clamp01((t - 0.38) * 1.45))
        # Crisp winter hoarfrost riming along upper / windward edges
        if n_up > 0.44:
            col = lerp_col(col, (0.82, 0.88, 0.94), clamp01((n_up - 0.44) * 1.15))
        return col

    def birch_ao(t: float, n_up: float, _p: Vector) -> float:
        return clamp01(0.45 + 0.28 * t + 0.22 * max(0.0, n_up))

    def add_birch_branch(
        start: Vector,
        direction: Vector,
        length: float,
        r0: float,
        r1: float,
        depth: int,
        weeping: float,
    ) -> None:
        segs = 22 if depth == 0 else (10 if depth == 1 else 6)
        pts: list[Vector] = []
        rads: list[float] = []
        cur = start.copy()
        d = direction.normalized()
        drift_x = rng.uniform(-0.04, 0.04)
        for i in range(segs + 1):
            t = i / segs
            pts.append(cur.copy())
            rads.append(r0 * (1.0 - t) + r1 * t)
            step = length / segs
            bend_x = drift_x + math.sin(t * math.pi * 2.0) * 0.035 + rng.uniform(-0.04, 0.04)
            bend_y = -weeping * (0.18 + 0.82 * t)
            d = (d + Vector((bend_x, bend_y, rng.uniform(-0.015, 0.02)))).normalized()
            nxt = cur + d * step
            # Stop cleanly inside tile margin instead of sliding flat along tile edge!
            if nxt.x < -0.92 or nxt.x > -0.08 or nxt.y < -0.92 or nxt.y > -0.08:
                break
            cur = nxt

        if len(pts) < 2:
            return
        is_twig = depth >= 2
        acc.add_tube(
            pts,
            rads,
            lambda tt, nu, pp, tw=is_twig: birch_stem_col(tt, nu, pp, tw),
            birch_ao,
            roughness=0.80,
            thickness=0.18 if is_twig else 0.06,
            sides=7 if depth == 0 else 5,
        )

        # Fine delicate hoarfrost needles hugging upward edges of winter twigs (never chunky square dots)
        if depth >= 1:
            for k in range(1, len(pts), 2 if depth == 1 else 1):
                if rng.random() < 0.62:
                    p_f = pts[k]
                    t_dir = (pts[min(k + 1, len(pts) - 1)] - pts[max(k - 1, 0)]).normalized()
                    f_dir = (t_dir * 0.45 + Vector((rng.uniform(-0.45, 0.45), rng.uniform(0.30, 0.75), rng.uniform(0.25, 0.65)))).normalized()
                    acc.add_3d_needle(
                        base=p_f,
                        direction=f_dir,
                        up_hint=Vector((0.0, 0.0, 1.0)),
                        length=rng.uniform(0.010, 0.018),
                        half_width=0.0018,
                        half_thick=0.0015,
                        arch=0.001,
                        col_base=(0.76, 0.83, 0.90),
                        col_tip=(0.88, 0.93, 0.98),
                        ao_base=0.72,
                        ao_tip=0.95,
                        roughness=0.74,
                        thickness=0.58,
                    )

        # Delicate drooping winter birch catkins at outer twig tips
        if depth >= 2 and rng.random() < 0.42:
            c_pt = pts[-1]
            c_pts = [c_pt, c_pt + Vector((rng.uniform(-0.006, 0.006), -0.018, -0.003)), c_pt + Vector((rng.uniform(-0.008, 0.008), -0.036, -0.005))]
            c_rads = [0.0025, 0.0048, 0.0018]
            acc.add_tube(c_pts, c_rads, lambda _t, _nu, _p: (0.34, 0.24, 0.16), lambda _t, _nu, _p: 0.65, roughness=0.84, thickness=0.22, sides=5)

        if depth < 3 and len(pts) >= 3:
            n_children = 5 if depth == 0 else (4 if depth == 1 else 2)
            for ci in range(n_children):
                ct = 0.22 + 0.72 * (ci / max(n_children - 1, 1))
                p_idx = min(int(ct * (len(pts) - 1)), len(pts) - 1)
                c_origin = pts[p_idx]
                side_s = -1.0 if (ci % 2 == 0) else 1.0
                ang = side_s * math.radians(rng.uniform(24.0, 46.0))
                rot = Matrix.Rotation(ang, 3, "Z")
                c_dir = (rot @ d).normalized()
                add_birch_branch(
                    start=c_origin,
                    direction=c_dir,
                    length=length * rng.uniform(0.50, 0.68),
                    r0=rads[p_idx] * 0.70,
                    r1=max(0.0016, rads[p_idx] * 0.24),
                    depth=depth + 1,
                    weeping=0.16 if depth >= 1 else 0.02,
                )

    # Primary forked winter birch branch + companion deadwood frost twig well inside Tile (0,1)
    add_birch_branch(Vector((cx - 0.02, -0.90, 0.03)), Vector((0.04, 0.99, 0.03)), length=0.60, r0=0.022, r1=0.004, depth=0, weeping=0.0)
    add_birch_branch(Vector((cx + 0.09, -0.90, 0.022)), Vector((0.26, 0.96, 0.03)), length=0.46, r0=0.013, r1=0.003, depth=1, weeping=0.08)


def build_tile_11_alder_sedge(acc: BotanicalMeshAccumulator, rng: random.Random) -> None:
    """Tile (1, 1) Bottom-Right: X in [0.04, 0.96], Y in [-0.96, -0.04]. Snow-dusted roadside alder & frozen sedge fan."""
    cx = 0.50
    base_y = -0.90

    def alder_col(t: float, n_up: float, _p: Vector) -> tuple[float, float, float]:
        c = lerp_col((0.20, 0.16, 0.13), (0.28, 0.22, 0.17), t)
        if n_up > 0.42:
            c = lerp_col(c, (0.76, 0.83, 0.90), (n_up - 0.42) * 1.1)
        return c

    def alder_ao(t: float, n_up: float, _p: Vector) -> float:
        return clamp01(0.35 + 0.30 * t + 0.22 * max(0.0, n_up))

    # 6 organically crooked roadside alder stems fanning from rootstock with clustered winter catkins/strobiles
    for si in range(6):
        ang = math.radians(-38.0 + si * 15.2 + rng.uniform(-4.0, 4.0))
        slen = rng.uniform(0.46, 0.64)
        pts: list[Vector] = []
        rads: list[float] = []
        wiggle = rng.uniform(-0.048, 0.048)
        curve_bias = rng.uniform(-0.045, 0.045)
        for k in range(11):
            t = k / 10.0
            sx = cx + math.sin(ang) * slen * t + math.sin(t * math.pi * 2.1) * wiggle + curve_bias * (t * t)
            sy = base_y + math.cos(ang) * slen * t
            sz = 0.020 + 0.025 * math.sin(t * math.pi)
            pts.append(Vector((sx, sy, sz)))
            rads.append(0.0105 * (1.0 - 0.76 * t))
        acc.add_tube(pts, rads, alder_col, alder_ao, roughness=0.86, thickness=0.06, sides=5)

        # Gnarled lateral alder twigs + natural drooping winter alder catkins/strobile pairs
        for fk in (3, 6, 8):
            for fside in (-1.0, 1.0):
                if fk == 8 and fside < 0.0:
                    continue
                fang = ang + fside * math.radians(rng.uniform(22.0, 42.0))
                flen = slen * rng.uniform(0.20, 0.30)
                fpts = [
                    pts[fk],
                    pts[fk] + Vector((math.sin(fang) * flen * 0.45 + rng.uniform(-0.014, 0.014), math.cos(fang) * flen * 0.48, 0.008)),
                    pts[fk] + Vector((math.sin(fang) * flen * 0.78 + rng.uniform(-0.010, 0.010), math.cos(fang) * flen * 0.80, 0.011)),
                    pts[fk] + Vector((math.sin(fang) * flen, math.cos(fang) * flen, 0.012)),
                ]
                if any(p.x < 0.07 or p.x > 0.93 or p.y < -0.93 or p.y > -0.07 for p in fpts):
                    continue
                acc.add_tube(fpts, [0.0048, 0.0036, 0.0024, 0.0014], alder_col, alder_ao, roughness=0.85, thickness=0.08, sides=4)
                # Natural tapered tiny winter alder strobiles/catkins hanging off lateral twig forks
                if rng.random() < 0.45:
                    st_base = fpts[2]
                    for sub_k in range(2):
                        s_off = Vector((rng.uniform(-0.012, 0.012), -rng.uniform(0.006, 0.014), 0.003))
                        c_pts = [st_base, st_base + s_off * 0.5, st_base + s_off + Vector((0.0, -0.010, -0.002))]
                        acc.add_tube(c_pts, [0.0018, 0.0042, 0.0020], lambda _t, _nu, _p: (0.24, 0.17, 0.13), lambda _t, _nu, _p: 0.58, roughness=0.86, thickness=0.14, sides=5)

    # 80 arched frozen winter sedge blades fanning cleanly well inside Tile (1,1) (zero edge clipping!)
    for bi in range(80):
        frac = (bi + rng.uniform(0.0, 1.0)) / 80.0
        fan_ang = math.radians(-62.0 + 124.0 * frac)
        # Shorter on extreme flanks so tips never touch tile borders
        edge_taper = 0.65 + 0.35 * math.sin(math.pi * frac)
        blen = rng.uniform(0.28, 0.54) * edge_taper
        b_root = Vector((cx + rng.uniform(-0.08, 0.08), base_y + rng.uniform(-0.01, 0.03), 0.016 + rng.uniform(0.0, 0.032)))

        palette = [
            (0.42, 0.34, 0.21),
            (0.34, 0.28, 0.18),
            (0.26, 0.28, 0.18),
            (0.47, 0.38, 0.24),
        ]
        base_col = jitter_col(palette[bi % len(palette)], rng, 0.03)
        frosted = rng.random() < 0.44
        tip_col = lerp_col(base_col, (0.78, 0.85, 0.91), 0.72 if frosted else 0.20)

        segs = 6
        prev_l = prev_c = prev_r = -1
        blade_w0 = rng.uniform(0.0085, 0.0135)
        arch_dir = math.copysign(1.0, math.sin(fan_ang)) if abs(math.sin(fan_ang)) > 0.15 else (1.0 if bi % 2 == 0 else -1.0)
        for k in range(segs + 1):
            t = k / segs
            cur_ang = fan_ang + arch_dir * (t ** 1.6) * 0.42
            bx = b_root.x + math.sin(cur_ang) * blen * t
            by = b_root.y + math.cos(cur_ang) * blen * t - 0.08 * (t ** 2.2)
            bz = b_root.z + 0.036 * math.sin(t * math.pi * 0.85)

            w = blade_w0 * (1.0 - 0.92 * (t ** 1.2))
            side_v = Vector((math.cos(cur_ang), -math.sin(cur_ang), 0.0)).normalized()
            col = lerp_col(base_col, tip_col, t ** 0.82)
            ao_v = clamp01(0.32 + 0.62 * t)
            rgh = 0.74 if frosted else 0.66
            thk = 0.68 + 0.22 * t

            il = acc.add_vert(Vector((bx, by, bz)) - side_v * w, col, ao_v * 0.92, rgh, thk)
            ic = acc.add_vert(Vector((bx, by, bz + w * 0.45)), col, min(1.0, ao_v * 1.05), rgh, thk)
            ir = acc.add_vert(Vector((bx, by, bz)) + side_v * w, col, ao_v * 0.92, rgh, thk)
            if k > 0:
                acc.add_quad(prev_l, prev_c, ic, il)
                acc.add_quad(prev_c, prev_r, ir, ic)
            prev_l, prev_c, prev_r = il, ic, ir

    # Subtle snow-dusted rootstock cushions nestled among sedge bases
    acc.add_snow_pillow(Vector((cx - 0.05, base_y + 0.07, 0.036)), 0.062, 0.034, 0.018, 0.2, rng)
    acc.add_snow_pillow(Vector((cx + 0.06, base_y + 0.09, 0.034)), 0.055, 0.030, 0.016, -0.35, rng)


def make_atlas_shader_albedo() -> bpy.types.Material:
    mat = bpy.data.materials.new("AtlasPass_Albedo")
    nt = mat.node_tree
    nt.nodes.clear()
    attr = nt.nodes.new("ShaderNodeAttribute")
    attr.attribute_name = "ColAlbedo"
    noise = nt.nodes.new("ShaderNodeTexNoise")
    noise.inputs["Scale"].default_value = 95.0
    noise.inputs["Detail"].default_value = 6.0
    mix = nt.nodes.new("ShaderNodeMix")
    mix.data_type = "RGBA"
    mix.blend_type = "MULTIPLY"
    mix.inputs["Factor"].default_value = 0.14
    ramp = nt.nodes.new("ShaderNodeMapRange")
    ramp.inputs["From Min"].default_value = 0.25
    ramp.inputs["From Max"].default_value = 0.75
    ramp.inputs["To Min"].default_value = 0.78
    ramp.inputs["To Max"].default_value = 1.15
    em = nt.nodes.new("ShaderNodeEmission")
    out = nt.nodes.new("ShaderNodeOutputMaterial")

    nt.links.new(noise.outputs["Fac"], ramp.inputs["Value"])
    nt.links.new(attr.outputs["Color"], mix.inputs["A"])
    nt.links.new(ramp.outputs["Result"], mix.inputs["B"])
    nt.links.new(mix.outputs["Result"], em.inputs["Color"])
    nt.links.new(em.outputs["Emission"], out.inputs["Surface"])
    return mat


def make_atlas_shader_nor_gl() -> bpy.types.Material:
    """World normal -> Camera space -> OpenGL +Y tangent-space [0..1] RGB emission (auto-flips backfaces)."""
    mat = bpy.data.materials.new("AtlasPass_NorGL")
    nt = mat.node_tree
    nt.nodes.clear()
    geo = nt.nodes.new("ShaderNodeNewGeometry")

    # Flip normal if viewed from backfacing side (thin grass blades / cone scales)
    neg = nt.nodes.new("ShaderNodeVectorMath")
    neg.operation = "SCALE"
    neg.inputs["Scale"].default_value = -1.0
    mix_n = nt.nodes.new("ShaderNodeMix")
    mix_n.data_type = "VECTOR"
    nt.links.new(geo.outputs["Normal"], neg.inputs[0])
    nt.links.new(geo.outputs["Backfacing"], mix_n.inputs["Factor"])
    nt.links.new(geo.outputs["Normal"], mix_n.inputs["A"])
    nt.links.new(neg.outputs["Vector"], mix_n.inputs["B"])

    vtrans = nt.nodes.new("ShaderNodeVectorTransform")
    vtrans.vector_type = "NORMAL"
    vtrans.convert_from = "WORLD"
    vtrans.convert_to = "CAMERA"

    sep = nt.nodes.new("ShaderNodeSeparateXYZ")
    max_z = nt.nodes.new("ShaderNodeMath")
    max_z.operation = "MAXIMUM"
    max_z.inputs[1].default_value = 0.12
    boost_z = nt.nodes.new("ShaderNodeMath")
    boost_z.operation = "ADD"
    boost_z.inputs[1].default_value = 0.55
    comb = nt.nodes.new("ShaderNodeCombineXYZ")
    norm = nt.nodes.new("ShaderNodeVectorMath")
    norm.operation = "NORMALIZE"

    mad = nt.nodes.new("ShaderNodeVectorMath")
    mad.operation = "MULTIPLY_ADD"
    mad.inputs[1].default_value = (0.5, 0.5, 0.5)
    mad.inputs[2].default_value = (0.5, 0.5, 0.5)

    em = nt.nodes.new("ShaderNodeEmission")
    out = nt.nodes.new("ShaderNodeOutputMaterial")

    nt.links.new(mix_n.outputs["Result"], vtrans.inputs["Vector"])
    nt.links.new(vtrans.outputs["Vector"], sep.inputs["Vector"])
    nt.links.new(sep.outputs["X"], comb.inputs["X"])
    nt.links.new(sep.outputs["Y"], comb.inputs["Y"])
    nt.links.new(sep.outputs["Z"], max_z.inputs[0])
    nt.links.new(max_z.outputs["Value"], boost_z.inputs[0])
    nt.links.new(boost_z.outputs["Value"], comb.inputs["Z"])
    nt.links.new(comb.outputs["Vector"], norm.inputs[0])
    nt.links.new(norm.outputs["Vector"], mad.inputs[0])
    nt.links.new(mad.outputs["Vector"], em.inputs["Color"])
    nt.links.new(em.outputs["Emission"], out.inputs["Surface"])
    return mat


def make_atlas_shader_arm() -> bpy.types.Material:
    """R = Cavity AO (Geo AO blended with EEVEE AO), G = Roughness, B = Backlight Thickness."""
    mat = bpy.data.materials.new("AtlasPass_ARM")
    nt = mat.node_tree
    nt.nodes.clear()

    attr = nt.nodes.new("ShaderNodeAttribute")
    attr.attribute_name = "ColARM"
    sep = nt.nodes.new("ShaderNodeSeparateColor")

    ao_node = nt.nodes.new("ShaderNodeAmbientOcclusion")
    ao_node.samples = 16
    ao_node.inputs["Distance"].default_value = 0.14

    # Blend geometric AO (62%) with EEVEE cavity AO (38%) for crisp noise-free crevices
    mul_geo = nt.nodes.new("ShaderNodeMath")
    mul_geo.operation = "MULTIPLY"
    mul_geo.inputs[1].default_value = 0.62
    mul_eevee = nt.nodes.new("ShaderNodeMath")
    mul_eevee.operation = "MULTIPLY"
    mul_eevee.inputs[1].default_value = 0.38
    add_ao = nt.nodes.new("ShaderNodeMath")
    add_ao.operation = "ADD"
    add_ao.use_clamp = True

    comb = nt.nodes.new("ShaderNodeCombineColor")
    em = nt.nodes.new("ShaderNodeEmission")
    out = nt.nodes.new("ShaderNodeOutputMaterial")

    nt.links.new(attr.outputs["Color"], sep.inputs["Color"])
    nt.links.new(sep.outputs["Red"], mul_geo.inputs[0])
    nt.links.new(ao_node.outputs["AO"], mul_eevee.inputs[0])
    nt.links.new(mul_geo.outputs["Value"], add_ao.inputs[0])
    nt.links.new(mul_eevee.outputs["Value"], add_ao.inputs[1])

    nt.links.new(add_ao.outputs["Value"], comb.inputs["Red"])
    nt.links.new(sep.outputs["Green"], comb.inputs["Green"])
    nt.links.new(sep.outputs["Blue"], comb.inputs["Blue"])
    nt.links.new(comb.outputs["Color"], em.inputs["Color"])
    nt.links.new(em.outputs["Emission"], out.inputs["Surface"])
    return mat


def run_stage_1a_master_atlas() -> tuple[Path, Path, Path]:
    print("[TAIGA-FORGE] Stage 1A: Building 3D 4-tile sub-Arctic botanical branches...")
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_EEVEE"
    scene.render.resolution_x = ATLAS_RES
    scene.render.resolution_y = ATLAS_RES
    scene.render.resolution_percentage = 100
    scene.render.film_transparent = True
    scene.render.image_settings.file_format = "PNG"
    scene.render.image_settings.color_mode = "RGBA"
    scene.render.image_settings.color_depth = "8"
    if hasattr(scene.eevee, "taa_render_samples"):
        scene.eevee.taa_render_samples = 16

    col = bpy.data.collections.new("TaigaAtlas3D")
    scene.collection.children.link(col)

    rng = random.Random(19840426)
    acc = BotanicalMeshAccumulator()
    build_tile_00_norway_spruce(acc, rng)
    build_tile_10_scots_pine(acc, rng)
    build_tile_01_winter_birch(acc, rng)
    build_tile_11_alder_sedge(acc, rng)
    print(f"[TAIGA-FORGE] Stage 1A 3D botanical geometry: verts={len(acc.verts)} tris={len(acc.faces)}")

    atlas_obj = acc.to_blender_object("TaigaAtlasBranches3D", col)

    # Orthographic camera looking straight down -Z spanning X in [-1, 1], Y in [-1, 1]
    cam_data = bpy.data.cameras.new("AtlasOrthoCam")
    cam_data.type = "ORTHO"
    cam_data.ortho_scale = 2.0
    cam_data.clip_start = 0.1
    cam_data.clip_end = 20.0
    cam_obj = bpy.data.objects.new("AtlasOrthoCam", cam_data)
    col.objects.link(cam_obj)
    cam_obj.location = (0.0, 0.0, 5.0)
    cam_obj.rotation_euler = (0.0, 0.0, 0.0)
    scene.camera = cam_obj

    OUT_DIR.mkdir(parents=True, exist_ok=True)
    tmp_alb = OUT_DIR / "_tmp_atlas_albedo.png"
    tmp_nrm = OUT_DIR / "_tmp_atlas_nor_gl.png"
    tmp_arm = OUT_DIR / "_tmp_atlas_arm.png"
    out_alb = OUT_DIR / "taiga_master_atlas_albedo.png"
    out_nrm = OUT_DIR / "taiga_master_atlas_nor_gl.png"
    out_arm = OUT_DIR / "taiga_master_atlas_arm.png"

    mat_alb = make_atlas_shader_albedo()
    mat_nrm = make_atlas_shader_nor_gl()
    mat_arm = make_atlas_shader_arm()

    # Pass 1: Albedo (Standard sRGB)
    atlas_obj.data.materials.clear()
    atlas_obj.data.materials.append(mat_alb)
    scene.view_settings.view_transform = "Standard"
    scene.view_settings.look = "None"
    scene.view_settings.exposure = 0.0
    scene.render.filepath = str(tmp_alb)
    bpy.ops.render.render(write_still=True)

    # Pass 2: OpenGL Tangent-Space Normal (Raw linear)
    atlas_obj.data.materials.clear()
    atlas_obj.data.materials.append(mat_nrm)
    scene.view_settings.view_transform = "Raw"
    scene.render.filepath = str(tmp_nrm)
    bpy.ops.render.render(write_still=True)

    # Pass 3: ARM (Raw linear)
    atlas_obj.data.materials.clear()
    atlas_obj.data.materials.append(mat_arm)
    scene.view_settings.view_transform = "Raw"
    scene.render.filepath = str(tmp_arm)
    bpy.ops.render.render(write_still=True)

    # 6-Pass RGB edge dilation on all 3 passes using authoritative alpha coverage
    print("[TAIGA-FORGE] Stage 1A: Applying 6-pass RGB edge dilation...")
    alb_arr = load_png_as_float_array(tmp_alb, non_color=False)
    nrm_arr = load_png_as_float_array(tmp_nrm, non_color=True)
    arm_arr = load_png_as_float_array(tmp_arm, non_color=True)

    alpha = alb_arr[..., 3].copy()
    coverage = float(np.mean(alpha > 0.5))
    print(f"[TAIGA-FORGE] Stage 1A atlas alpha coverage (>0.5): {coverage * 100.0:.1f}%")
    if coverage < 0.14 or coverage > 0.85:
        raise RuntimeError(f"Unexpected atlas alpha coverage: {coverage:.3f}")

    alb_dil = dilate_rgb_with_alpha(alb_arr, alpha, passes=6, fallback_rgb=None)
    nrm_dil = dilate_rgb_with_alpha(nrm_arr[..., :3], alpha, passes=6, fallback_rgb=(0.5, 0.5, 1.0))
    arm_dil = dilate_rgb_with_alpha(arm_arr[..., :3], alpha, passes=6, fallback_rgb=(0.75, 0.68, 0.50))

    # Validate OpenGL normal Z hemisphere on opaque pixels
    opaque_nrm = nrm_dil[alpha > 0.7]
    mean_nz = float(np.mean(opaque_nrm[:, 2]))
    print(f"[TAIGA-FORGE] Stage 1A nor_gl opaque mean B(+Z)={mean_nz:.3f} (expect > 0.65)")
    if mean_nz < 0.65:
        raise RuntimeError(f"Invalid nor_gl +Z hemisphere: {mean_nz:.3f}")

    save_float_array_as_png(alb_dil, out_alb, color_mode="RGBA", non_color=False)
    save_float_array_as_png(nrm_dil, out_nrm, color_mode="RGB", non_color=True)
    save_float_array_as_png(arm_dil, out_arm, color_mode="RGB", non_color=True)

    for tmp in (tmp_alb, tmp_nrm, tmp_arm):
        if tmp.exists():
            tmp.unlink()

    write_texture_import_sidecar(out_alb, is_normal=False, has_alpha=True)
    write_texture_import_sidecar(out_nrm, is_normal=True, has_alpha=False)
    write_texture_import_sidecar(out_arm, is_normal=False, has_alpha=False)
    print(f"[TAIGA-FORGE] Stage 1A complete -> {out_alb.name}, {out_nrm.name}, {out_arm.name}")
    return out_alb, out_nrm, out_arm


# =============================================================================
# STAGE 1B — HERO ASSET #1: taiga_spruce_oldgrowth_18m (LOD0, LOD1, LOD2)
# =============================================================================

class TreeMeshBuilder:
    """Explicit triangle mesh builder storing exact UV, linear COLOR_0, and custom split normals."""

    def __init__(self, name: str, material: bpy.types.Material) -> None:
        self.name = name
        self.material = material
        self.verts: list[Vector] = []
        self.faces: list[tuple[int, int, int]] = []
        self.uvs: list[tuple[float, float]] = []       # Per-vertex UVs copied to loops
        self.colors: list[tuple[float, float, float, float]] = []
        self.custom_normals: list[Vector] = []

    def add_vert(
        self,
        pos: Vector,
        uv: tuple[float, float],
        color_rgba: tuple[float, float, float, float],
        normal_hint: Vector | None = None,
    ) -> int:
        idx = len(self.verts)
        self.verts.append(pos.copy())
        self.uvs.append(uv)
        self.colors.append((
            clamp01(color_rgba[0]),
            clamp01(color_rgba[1]),
            clamp01(color_rgba[2]),
            clamp01(color_rgba[3]),
        ))
        self.custom_normals.append(normal_hint.normalized() if normal_hint is not None and normal_hint.length > 1e-6 else Vector((0.0, 0.0, 1.0)))
        return idx

    def add_tri(self, i0: int, i1: int, i2: int) -> None:
        self.faces.append((i0, i1, i2))

    def add_quad(self, i0: int, i1: int, i2: int, i3: int) -> None:
        self.faces.append((i0, i1, i2))
        self.faces.append((i0, i2, i3))

    def to_object(
        self,
        collection: bpy.types.Collection,
        use_custom_normals: bool = False,
        spherize_spine_fn=None,
    ) -> bpy.types.Object:
        me = bpy.data.meshes.new(self.name)
        me.from_pydata([(v.x, v.y, v.z) for v in self.verts], [], self.faces)
        me.update()

        uv_layer = me.uv_layers.new(name="UVMap")
        col_attr = me.color_attributes.new(name="Col", type="FLOAT_COLOR", domain="CORNER")
        me.color_attributes.active_color = col_attr

        me.polygons.foreach_set("use_smooth", [True] * len(me.polygons))

        # Populate loop UVs and linear FLOAT_COLOR COLOR_0
        for poly in me.polygons:
            for li in poly.loop_indices:
                vi = me.loops[li].vertex_index
                uv_layer.data[li].uv = self.uvs[vi]
                col_attr.data[li].color = self.colors[vi]

        if spherize_spine_fn is not None:
            # Blend ~70% radial outward from crown capsule + ~30% local cambered card normal
            loop_normals: list[tuple[float, float, float]] = []
            # First compute smooth geometric face-averaged vertex normals for the card normal component
            v_card_nrm = [Vector((0.0, 0.0, 0.0)) for _ in range(len(self.verts))]
            for poly in me.polygons:
                fn = Vector(poly.normal)
                for li in poly.loop_indices:
                    v_card_nrm[me.loops[li].vertex_index] += fn
            for vi in range(len(v_card_nrm)):
                if v_card_nrm[vi].length > 1e-6:
                    v_card_nrm[vi].normalize()
                else:
                    v_card_nrm[vi] = Vector((0.0, 0.0, 1.0))

            for poly in me.polygons:
                for li in poly.loop_indices:
                    vi = me.loops[li].vertex_index
                    vpos = self.verts[vi]
                    spine_pt, h_ratio = spherize_spine_fn(vpos.z)
                    radial = vpos - spine_pt
                    # Add gentle vertical dome lift near crown apex for cohesive moonlight shading
                    radial.z += 0.35 + 1.15 * (h_ratio ** 1.6)
                    if radial.length < 1e-5:
                        radial = Vector((0.0, 0.0, 1.0))
                    else:
                        radial.normalize()
                    blended = (radial * 0.70 + v_card_nrm[vi] * 0.30).normalized()
                    loop_normals.append((blended.x, blended.y, blended.z))
            me.normals_split_custom_set(loop_normals)
        elif use_custom_normals:
            loop_normals = []
            for poly in me.polygons:
                for li in poly.loop_indices:
                    n = self.custom_normals[me.loops[li].vertex_index]
                    loop_normals.append((n.x, n.y, n.z))
            me.normals_split_custom_set(loop_normals)

        me.materials.append(self.material)
        obj = bpy.data.objects.new(self.name, me)
        collection.objects.link(obj)
        return obj


def trunk_spine(z: float, height: float = TREE_HEIGHT) -> Vector:
    """Crooked sub-Arctic wind-lean trunk centerline (subtle organic S-bend)."""
    t = clamp01(z / height)
    # Prevailing Siberian wind lean (+X slight arc) + subtle mid-trunk natural crook
    x = 0.24 * (t ** 1.65) + 0.14 * math.sin(t * math.pi * 1.45)
    y = -0.14 * (t ** 1.8) + 0.10 * math.sin(t * math.pi * 2.15 + 0.5)
    return Vector((x, y, z))


def trunk_radius_at(z: float, height: float = TREE_HEIGHT) -> float:
    t = clamp01(z / height)
    base_r = 0.285 * ((1.0 - t) ** 0.78) + 0.022
    # Root collar flare below 1.6m
    if z < 1.6:
        flare = ((1.6 - max(z, -0.25)) / 1.85) ** 2.2
        base_r += 0.18 * flare
    return base_r


def add_spruce_trunk_and_roots(
    bark_b: TreeMeshBuilder,
    height: float,
    is_lod1: bool,
    rng: random.Random,
) -> None:
    """Build wind-lean trunk, flared root buttresses with dark snow/needle ground collar, and lower dead stubs."""
    # Trunk Z levels from -0.28m (buried anchor) up to height
    z_levels = (
        [-0.28, 0.0, 0.35, 0.85, 1.55, 2.6, 4.0, 5.8, 7.8, 10.0, 12.2, 14.3, 16.2, 17.5, height]
        if not is_lod1
        else [-0.25, 0.05, 0.9, 2.5, 5.2, 8.6, 12.2, 15.6, height]
    )
    ring_segs = 12 if not is_lod1 else 7
    buttress_angles = [i * (2.0 * math.pi / 5.0) + rng.uniform(-0.22, 0.22) for i in range(5)]

    rings: list[list[int]] = []
    for li, z in enumerate(z_levels):
        t = clamp01(z / height)
        center = trunk_spine(z, height)
        r_base = trunk_radius_at(z, height)
        sway_r = (max(z, 0.0) / height) ** 1.4
        # Dark needle-duff & snow ground collar near z <= 0.65m, ramping up to 0.78 on mid trunk
        ao_trunk = 0.32 + 0.42 * clamp01((z + 0.15) / 1.4) * (0.65 + 0.35 * (1.0 - abs(t - 0.5)))

        ring: list[int] = []
        # Wrap seam vertex (s == ring_segs) so cylindrical UVs tile cleanly without stretching
        for s in range(ring_segs + 1):
            u_frac = s / ring_segs
            ang = u_frac * 2.0 * math.pi
            # Flared organic root buttress lobes below z = 1.65m
            lobe = 0.0
            if z < 1.65:
                flare_w = ((1.65 - max(z, -0.28)) / 1.93) ** 2.1
                for ba in buttress_angles:
                    d_ang = math.atan2(math.sin(ang - ba), math.cos(ang - ba))
                    lobe = max(lobe, math.exp(-(d_ang * d_ang) / 0.16) * 0.34 * flare_w)
            r = r_base + lobe + (0.008 * math.sin(ang * 3.0 + z * 1.1))
            pos = Vector((center.x + math.cos(ang) * r, center.y + math.sin(ang) * r, z))
            # Dark root crevice AO between buttresses at ground collar
            crevice_ao = ao_trunk * (0.76 + 0.24 * clamp01(lobe * 4.0)) if z < 1.2 else ao_trunk
            v_uv = z * 0.45
            ring.append(bark_b.add_vert(pos, (u_frac * 2.0, v_uv), (sway_r, 0.0, 0.5, crevice_ao)))
        rings.append(ring)

    for r_i in range(len(rings) - 1):
        r0 = rings[r_i]
        r1 = rings[r_i + 1]
        for s in range(ring_segs):
            bark_b.add_quad(r0[s], r0[s + 1], r1[s + 1], r1[s])

    # Cap spire apex
    apex_pt = trunk_spine(height + 0.12, height)
    apex_idx = bark_b.add_vert(apex_pt, (0.5, height * 0.45 + 0.05), (1.0, 0.0, 0.5, 0.90))
    top_ring = rings[-1]
    for s in range(ring_segs):
        bark_b.add_tri(top_ring[s], top_ring[s + 1], apex_idx)

    # Lower gnarled dead woody stubs (skirt of broken dry limbs cleanly below green foliage skirt, z = 1.25m..2.65m)
    stub_count = 8 if not is_lod1 else 4
    for si in range(stub_count):
        sz = 1.25 + (si / max(stub_count - 1, 1)) * 1.40 + rng.uniform(-0.08, 0.08)
        s_ang = si * 2.39996 + rng.uniform(-0.35, 0.35)
        s_len = rng.uniform(0.55, 1.05)
        s_center = trunk_spine(sz, height)
        s_dir = Vector((math.cos(s_ang), math.sin(s_ang), -rng.uniform(0.32, 0.52))).normalized()
        s_phase = rng.random()
        add_woody_limb_tube(
            bark_b=bark_b,
            root=s_center + Vector((math.cos(s_ang), math.sin(s_ang), 0.0)) * (trunk_radius_at(sz, height) * 0.65),
            azim=s_ang,
            b_len=s_len,
            t_max=1.0,
            r_base=rng.uniform(0.028, 0.044),
            r_tip=0.008,
            sag=0.14,
            upturn=-0.06,
            droop_slope=s_dir.z,
            height=height,
            branch_phase=s_phase,
            segs=3 if not is_lod1 else 2,
            sides=4 if not is_lod1 else 3,
            g_max=0.65,
        )


def eval_branch_curve(
    root: Vector,
    azim: float,
    length: float,
    t: float,
    sag: float,
    upturn: float,
    droop_slope: float,
) -> Vector:
    """Parabolic snow-load sag curve with subtly upturned Siberian spruce tips."""
    rx = math.cos(azim)
    ry = math.sin(azim)
    dist = length * t
    # Parabolic droop + snow sag belly + classic spruce upturned tip
    dz = droop_slope * dist - sag * math.sin(math.pi * (t ** 0.92)) + upturn * (t ** 2.6)
    return Vector((root.x + rx * dist, root.y + ry * dist, root.z + dz))


def add_woody_limb_tube(
    bark_b: TreeMeshBuilder,
    root: Vector,
    azim: float,
    b_len: float,
    t_max: float,
    r_base: float,
    r_tip: float,
    sag: float,
    upturn: float,
    droop_slope: float,
    height: float,
    branch_phase: float,
    segs: int,
    sides: int,
    g_max: float = 1.0,
    sway_scale: float = 1.0,
) -> None:
    """3D tapered woody primary limb following the EXACT same eval_branch_curve(b_len, bt) as foliage cards."""
    rings: list[list[int]] = []
    side_dir = Vector((-math.sin(azim), math.cos(azim), 0.0))

    for i in range(segs + 1):
        u_seg = i / segs
        bt = u_seg * t_max
        pt = eval_branch_curve(root, azim, b_len, bt, sag, upturn, droop_slope)
        bt_next = min(1.0, bt + 0.04)
        bt_prev = max(0.0, bt - 0.04)
        tang = (eval_branch_curve(root, azim, b_len, bt_next, sag, upturn, droop_slope)
                - eval_branch_curve(root, azim, b_len, bt_prev, sag, upturn, droop_slope)).normalized()
        up_l = tang.cross(side_dir).normalized()
        rad = r_base * ((1.0 - u_seg) ** 0.85) + r_tip * u_seg
        sway_r = clamp01(((max(pt.z, 0.0) / height) ** 1.4) * sway_scale)
        # G = exact branch-normalized bt (matches add_curved_bough_card COLOR.g 1:1!)
        g_val = u_seg * g_max
        ao_v = 0.34 + 0.42 * g_val

        ring: list[int] = []
        for s in range(sides + 1):
            u_f = s / sides
            a = u_f * 2.0 * math.pi
            off = (side_dir * math.cos(a) + up_l * math.sin(a)) * rad
            ring.append(bark_b.add_vert(pt + off, (u_f, bt * b_len * 0.65), (sway_r, g_val, branch_phase, ao_v)))
        rings.append(ring)

    for i in range(segs):
        r0 = rings[i]
        r1 = rings[i + 1]
        for s in range(sides):
            bark_b.add_quad(r0[s], r0[s + 1], r1[s + 1], r1[s])


def tile_uv_bounds(tile: tuple[int, int]) -> tuple[float, float, float, float]:
    """Map Master Botanical Atlas tile (col, row) to safe inset Blender UV bounds (u0, u1, v0, v1)."""
    tc, tr = tile
    u0 = 0.008 + 0.5 * tc
    u1 = 0.492 + 0.5 * tc
    v0 = 0.508 if tr == 0 else 0.008
    v1 = 0.992 if tr == 0 else 0.492
    return u0, u1, v0, v1


def add_curved_bough_card(
    fol_b: TreeMeshBuilder,
    root: Vector,
    azim: float,
    b_len: float,
    t_start: float,
    t_end: float,
    sag: float,
    upturn: float,
    droop_slope: float,
    width: float,
    v_fold_depth: float,
    roll_rad: float,
    height: float,
    branch_phase: float,
    ao_inner: float,
    ao_outer: float,
    long_segs: int,
    z_offset: float = 0.03,
    flip_u: bool = False,
    tile: tuple[int, int] = (0, 0),
    sway_scale: float = 1.0,
) -> None:
    """Cambered V-folded bough card following the exact eval_branch_curve() so woody limbs stay 100% cradled & welded."""
    tu0, tu1, tv0, tv1 = tile_uv_bounds(tile)
    u_left = tu1 if flip_u else tu0
    u_mid = 0.5 * (tu0 + tu1)
    u_right = tu0 if flip_u else tu1

    rows: list[tuple[int, int, int]] = []
    for i in range(long_segs + 1):
        frac = i / long_segs
        bt = t_start + (t_end - t_start) * frac
        spine = eval_branch_curve(root, azim, b_len, bt, sag, upturn, droop_slope) + Vector((0.0, 0.0, z_offset))

        bt_n = min(t_end + 0.04, bt + 0.04)
        bt_p = max(0.0, bt - 0.04)
        fwd = (eval_branch_curve(root, azim, b_len, bt_n, sag, upturn, droop_slope)
               - eval_branch_curve(root, azim, b_len, bt_p, sag, upturn, droop_slope)).normalized()
        up_w = Vector((0.0, 0.0, 1.0))
        side = fwd.cross(up_w)
        if side.length < 1e-5:
            side = Vector((1.0, 0.0, 0.0))
        else:
            side.normalize()
        up = side.cross(fwd).normalized()

        if abs(roll_rad) > 1e-4:
            c_r = math.cos(roll_rad)
            s_r = math.sin(roll_rad)
            side, up = side * c_r + up * s_r, -side * s_r + up * c_r

        wing_w = width * 0.5 * (0.86 + 0.22 * math.sin(math.pi * frac))
        # Gentle organic dome camber (no sharp origami tent crease!)
        v_drop = v_fold_depth * (0.35 + 0.65 * math.sin(math.pi * (frac ** 0.85)))

        v_uv = tv0 + (tv1 - tv0) * frac
        # COLOR.g uses exact branch-normalized bt (matches add_woody_limb_tube 1:1!)
        g_val = clamp01(bt)
        ao_base = ao_inner + (ao_outer - ao_inner) * frac

        p_l = spine - side * wing_w - up * v_drop
        p_c = spine + up * (v_drop * 0.06)
        p_r = spine + side * wing_w - up * v_drop

        sway_l = clamp01(((max(p_l.z, 0.0) / height) ** 1.4) * sway_scale)
        sway_c = clamp01(((max(p_c.z, 0.0) / height) ** 1.4) * sway_scale)
        sway_r = clamp01(((max(p_r.z, 0.0) / height) ** 1.4) * sway_scale)

        il = fol_b.add_vert(p_l, (u_left, v_uv), (sway_l, g_val, branch_phase, ao_base * 0.96))
        ic = fol_b.add_vert(p_c, (u_mid, v_uv), (sway_c, g_val, branch_phase, min(1.0, ao_base * 1.04)))
        ir = fol_b.add_vert(p_r, (u_right, v_uv), (sway_r, g_val, branch_phase, ao_base * 0.96))
        rows.append((il, ic, ir))

    for i in range(long_segs):
        l0, c0, r0 = rows[i]
        l1, c1, r1 = rows[i + 1]
        fol_b.add_quad(l0, c0, c1, l1)
        fol_b.add_quad(c0, r0, r1, c1)


def add_cambered_bough_card(
    fol_b: TreeMeshBuilder,
    origin: Vector,
    forward: Vector,
    length: float,
    width: float,
    v_fold_depth: float,
    camber_arch: float,
    roll_rad: float,
    height: float,
    g_start: float,
    g_end: float,
    branch_phase: float,
    ao_inner: float,
    ao_outer: float,
    long_segs: int,
    flip_u: bool = False,
    tile: tuple[int, int] = (0, 0),
    sway_scale: float = 1.0,
) -> None:
    """Cambered V-folded 3D bough/twig/brush card mapped cleanly to any Master Botanical Atlas tile."""
    fwd = forward.normalized()
    up_w = Vector((0.0, 0.0, 1.0))
    side = fwd.cross(up_w)
    if side.length < 1e-5:
        side = Vector((1.0, 0.0, 0.0))
    else:
        side.normalize()
    up = side.cross(fwd).normalized()

    # Apply subtle organic roll around forward axis so adjacent cards interlock in 3D
    if abs(roll_rad) > 1e-4:
        c_r = math.cos(roll_rad)
        s_r = math.sin(roll_rad)
        side_r = side * c_r + up * s_r
        up_r = -side * s_r + up * c_r
        side, up = side_r, up_r

    tu0, tu1, tv0, tv1 = tile_uv_bounds(tile)
    u_left = tu1 if flip_u else tu0
    u_mid = 0.5 * (tu0 + tu1)
    u_right = tu0 if flip_u else tu1

    rows: list[tuple[int, int, int]] = []
    for i in range(long_segs + 1):
        t = i / long_segs
        # Slight longitudinal snow-camber arch + slight tip upturn
        z_arch = camber_arch * math.sin(math.pi * t) + (0.04 * length) * (t ** 2.4)
        spine = origin + fwd * (length * t) + up * z_arch
        # V-fold wings droop downward relative to central spine -> volumetric from every angle!
        wing_w = width * 0.5 * (0.86 + 0.24 * math.sin(math.pi * t))
        v_drop = v_fold_depth * (0.45 + 0.55 * math.sin(math.pi * (t ** 0.85)))

        v_uv = tv0 + (tv1 - tv0) * t
        g_val = g_start + (g_end - g_start) * t
        ao_base = ao_inner + (ao_outer - ao_inner) * t

        p_l = spine - side * wing_w - up * v_drop
        p_c = spine + up * (v_drop * 0.14)
        p_r = spine + side * wing_w - up * v_drop

        sway_l = clamp01(((max(p_l.z, 0.0) / height) ** 1.4) * sway_scale)
        sway_c = clamp01(((max(p_c.z, 0.0) / height) ** 1.4) * sway_scale)
        sway_r = clamp01(((max(p_r.z, 0.0) / height) ** 1.4) * sway_scale)

        il = fol_b.add_vert(p_l, (u_left, v_uv), (sway_l, g_val, branch_phase, ao_base * 0.96))
        ic = fol_b.add_vert(p_c, (u_mid, v_uv), (sway_c, g_val, branch_phase, min(1.0, ao_base * 1.04)))
        ir = fol_b.add_vert(p_r, (u_right, v_uv), (sway_r, g_val, branch_phase, ao_base * 0.96))
        rows.append((il, ic, ir))

    for i in range(long_segs):
        l0, c0, r0 = rows[i]
        l1, c1, r1 = rows[i + 1]
        fol_b.add_quad(l0, c0, c1, l1)
        fol_b.add_quad(c0, r0, r1, c1)


def build_spruce_lod_geometry(
    col: bpy.types.Collection,
    mat_bark: bpy.types.Material,
    mat_foliage: bpy.types.Material,
    is_lod1: bool,
    seed: int = 841800,
) -> tuple[bpy.types.Object, bpy.types.Object]:
    """Build Hero 18m Old-Growth Siberian Norway Spruce (LOD0 ~3.7k tris or LOD1 ~1.1k tris)."""
    rng = random.Random(seed)
    suffix = "LOD1" if is_lod1 else "LOD0"
    bark_b = TreeMeshBuilder(f"Spruce18m_Bark_{suffix}", mat_bark)
    fol_b = TreeMeshBuilder(f"Spruce18m_Foliage_{suffix}", mat_foliage)

    add_spruce_trunk_and_roots(bark_b, TREE_HEIGHT, is_lod1=is_lod1, rng=rng)

    # Clustered 4-6 branch whorls from z = 2.85m to z = 17.55m (lush shaggy boreal spruce spire)
    num_whorls = 23 if not is_lod1 else 17
    z_min_crown = 2.85
    z_max_crown = 17.55

    for wi in range(num_whorls):
        wt = wi / max(num_whorls - 1, 1)
        # Slightly tighter vertical spacing in upper half so spire stays dense and shaggy all the way to 18m
        z_whorl = z_min_crown + (z_max_crown - z_min_crown) * (wt ** 0.94)
        # Classic boreal old-growth spruce envelope (wide shaggy skirt ~2.9m tapering organically to 0.35m spire)
        if wt < 0.14:
            r_env = 2.35 + 0.58 * (wt / 0.14)
        else:
            u_top = (wt - 0.14) / 0.86
            r_env = 2.93 * ((1.0 - u_top) ** 0.96) + 0.34 * (1.0 - 0.55 * u_top)

        if is_lod1:
            n_branches = 5 if wt < 0.52 else 4
        else:
            n_branches = 6 if wt < 0.42 else (5 if wt < 0.82 else 4)

        whorl_az_offset = wi * 2.39996 + rng.uniform(-0.28, 0.28)

        for bi in range(n_branches):
            b_az = whorl_az_offset + (2.0 * math.pi * bi / n_branches) + rng.uniform(-0.24, 0.24)
            bz = z_whorl + rng.uniform(-0.26, 0.26)
            bz = max(2.65, min(17.65, bz))
            # Subtle organic windward/leeward asymmetry (+X slightly wind-sheared, -X fuller)
            wind_asym = 1.0 - 0.12 * math.cos(b_az)
            b_len = r_env * wind_asym * rng.uniform(0.84, 1.16)
            b_phase = rng.random()

            # Authentic Picea abies parabolic snow sag + hanging curtain droop + upturned tips
            sag = (0.42 * (1.0 - wt) + 0.08) * (b_len / 2.4)
            upturn = (0.30 * (1.0 - wt) + 0.12) * (b_len / 2.4)
            droop_slope = -0.34 * (1.0 - wt) + 0.06 * (wt ** 1.6)

            center = trunk_spine(bz, TREE_HEIGHT)
            t_rad = trunk_radius_at(bz, TREE_HEIGHT)
            b_root = center + Vector((math.cos(b_az), math.sin(b_az), 0.0)) * (t_rad * 0.62)

            # 3D Woody primary limb cradled directly beneath primary curved bough card (same curve & COLOR.g!)
            limb_frac = 0.66
            add_woody = (not is_lod1 and wt < 0.54 and b_len > 1.05) or (is_lod1 and wt < 0.34 and (bi % 2 == 0))
            if add_woody:
                add_woody_limb_tube(
                    bark_b=bark_b,
                    root=b_root,
                    azim=b_az,
                    b_len=b_len,
                    t_max=limb_frac,
                    r_base=max(0.018, 0.044 * (1.0 - 0.65 * wt)),
                    r_tip=0.008,
                    sag=sag,
                    upturn=upturn,
                    droop_slope=droop_slope,
                    height=TREE_HEIGHT,
                    branch_phase=b_phase,
                    segs=3 if not is_lod1 else 2,
                    sides=4 if not is_lod1 else 3,
                    g_max=limb_frac,
                )

            if not is_lod1:
                # Primary curved bough card following the exact branch sag+upturn curve (zero limb air gap!)
                p_start = eval_branch_curve(b_root, b_az, b_len, 0.06, sag, upturn, droop_slope)
                p_end = eval_branch_curve(b_root, b_az, b_len, 1.04, sag, upturn, droop_slope)
                card_len = max(0.58, (p_end - p_start).length)
                card_w = card_len * rng.uniform(0.92, 1.12)
                add_curved_bough_card(
                    fol_b=fol_b,
                    root=b_root,
                    azim=b_az,
                    b_len=b_len,
                    t_start=0.06,
                    t_end=1.04,
                    sag=sag,
                    upturn=upturn,
                    droop_slope=droop_slope,
                    width=card_w,
                    v_fold_depth=card_w * 0.14,
                    roll_rad=rng.uniform(-0.24, 0.24),
                    height=TREE_HEIGHT,
                    branch_phase=b_phase,
                    ao_inner=0.34 + 0.16 * wt,
                    ao_outer=0.86 + 0.14 * wt,
                    long_segs=3 if wt < 0.45 else (2 if wt < 0.78 else 1),
                    z_offset=0.032,
                    flip_u=(bi % 2 == 1),
                )

                # Hanging "comb spruce" vertical-draped side sprays (breaks horizontal layering cleanly!)
                if b_len > 1.12:
                    for side_s in (-1.0, 1.0):
                        t_att = rng.uniform(0.22, 0.42)
                        s_orig = eval_branch_curve(b_root, b_az, b_len, t_att, sag, upturn, droop_slope)
                        s_az = b_az + side_s * math.radians(rng.uniform(26.0, 42.0))
                        s_len = b_len * rng.uniform(0.54, 0.70)
                        s_fwd = Vector((math.cos(s_az), math.sin(s_az), droop_slope - 0.36 + 0.22 * wt)).normalized()
                        add_cambered_bough_card(
                            fol_b=fol_b,
                            origin=s_orig + Vector((0.0, 0.0, 0.02)),
                            forward=s_fwd,
                            length=s_len,
                            width=s_len * rng.uniform(0.88, 1.06),
                            v_fold_depth=s_len * 0.16,
                            camber_arch=s_len * 0.06,
                            roll_rad=side_s * rng.uniform(0.70, 1.12),
                            height=TREE_HEIGHT,
                            g_start=t_att,
                            g_end=min(1.0, t_att + s_len / max(b_len, 0.1)),
                            branch_phase=b_phase,
                            ao_inner=0.38 + 0.16 * wt,
                            ao_outer=0.88 + 0.12 * wt,
                            long_segs=1,
                            flip_u=(side_s < 0.0),
                        )
                else:
                    # Upper-crown shingled vertical-rolled cross-frond (keeps top 6m spire thick and shaggy!)
                    s_orig = eval_branch_curve(b_root, b_az, b_len, 0.08, sag, upturn, droop_slope)
                    s_fwd = Vector((math.cos(b_az), math.sin(b_az), droop_slope - 0.28 + 0.38 * wt)).normalized()
                    add_cambered_bough_card(
                        fol_b=fol_b,
                        origin=s_orig + Vector((0.0, 0.0, 0.10)),
                        forward=s_fwd,
                        length=max(0.55, card_len * 0.92),
                        width=max(0.52, card_w * 0.96),
                        v_fold_depth=max(0.10, card_w * 0.16),
                        camber_arch=card_len * 0.06,
                        roll_rad=(1.0 if bi % 2 == 0 else -1.0) * rng.uniform(0.85, 1.18),
                        height=TREE_HEIGHT,
                        g_start=0.08,
                        g_end=0.98,
                        branch_phase=b_phase,
                        ao_inner=0.44 + 0.18 * wt,
                        ao_outer=0.92,
                        long_segs=1,
                        flip_u=(bi % 2 == 0),
                    )
            else:
                # LOD1 (~1,000-1,250 tris): curved primary card + steeply rolled vertical cross-curtain
                p_start = eval_branch_curve(b_root, b_az, b_len, 0.06, sag, upturn, droop_slope)
                p_end = eval_branch_curve(b_root, b_az, b_len, 1.05, sag, upturn, droop_slope)
                card_len = max(0.66, (p_end - p_start).length * (1.0 + 0.16 * wt))
                card_w = card_len * rng.uniform(1.06, 1.24)
                add_curved_bough_card(
                    fol_b=fol_b,
                    root=b_root,
                    azim=b_az,
                    b_len=b_len * (1.0 + 0.10 * wt),
                    t_start=0.06,
                    t_end=1.05,
                    sag=sag,
                    upturn=upturn,
                    droop_slope=droop_slope,
                    width=card_w,
                    v_fold_depth=card_w * 0.14,
                    roll_rad=rng.uniform(-0.26, 0.26),
                    height=TREE_HEIGHT,
                    branch_phase=b_phase,
                    ao_inner=0.35 + 0.16 * wt,
                    ao_outer=0.88 + 0.12 * wt,
                    long_segs=2 if wt < 0.35 else 1,
                    z_offset=0.03,
                    flip_u=(bi % 2 == 1),
                )
                # Crossed steeply-rolled curtain card on every lower/mid & upper branch (preserves lush spire parity!)
                if b_len > 0.52:
                    s_fwd = Vector((math.cos(b_az), math.sin(b_az), droop_slope - 0.28 + 0.32 * wt)).normalized()
                    add_cambered_bough_card(
                        fol_b=fol_b,
                        origin=p_start + Vector((0.0, 0.0, 0.08)),
                        forward=s_fwd,
                        length=card_len * 0.94,
                        width=card_w * 0.96,
                        v_fold_depth=card_w * 0.14,
                        camber_arch=card_len * 0.05,
                        roll_rad=(1.0 if bi % 2 == 0 else -1.0) * 0.98,
                        height=TREE_HEIGHT,
                        g_start=0.08,
                        g_end=0.98,
                        branch_phase=b_phase,
                        ao_inner=0.40 + 0.15 * wt,
                        ao_outer=0.92,
                        long_segs=1,
                        flip_u=(bi % 2 == 0),
                    )

    # Crown leader spire tuft (4 vertical upturned overlapping bough cards capping 16.6m -> 18.2m apex)
    apex_base = trunk_spine(16.75, TREE_HEIGHT)
    for ai in range(4):
        a_az = ai * (2.0 * math.pi / 4.0) + 0.35
        a_fwd = Vector((math.cos(a_az) * 0.22, math.sin(a_az) * 0.22, 0.97)).normalized()
        add_cambered_bough_card(
            fol_b=fol_b,
            origin=apex_base,
            forward=a_fwd,
            length=1.45,
            width=0.92,
            v_fold_depth=0.22,
            camber_arch=0.06,
            roll_rad=0.0,
            height=TREE_HEIGHT,
            g_start=0.0,
            g_end=0.85,
            branch_phase=0.5,
            ao_inner=0.72,
            ao_outer=1.0,
            long_segs=1,
            flip_u=(ai % 2 == 1),
        )

    def crown_capsule_spine(z: float) -> tuple[Vector, float]:
        zc = max(3.2, min(TREE_HEIGHT, z))
        hr = clamp01((zc - 3.2) / (TREE_HEIGHT - 3.2))
        return trunk_spine(zc, TREE_HEIGHT), hr

    bark_obj = bark_b.to_object(col, use_custom_normals=False, spherize_spine_fn=None)
    fol_obj = fol_b.to_object(col, use_custom_normals=False, spherize_spine_fn=crown_capsule_spine)

    # Run TriangulateNgons (keep_custom_normals=True) per AGENTS.md CAD law
    for obj in (bark_obj, fol_obj):
        bpy.context.view_layer.objects.active = obj
        obj.select_set(True)
        tri = obj.modifiers.new(name="TriangulateNgons", type="TRIANGULATE")
        tri.min_vertices = 5
        tri.keep_custom_normals = True
        bpy.ops.object.convert(target="MESH")
        obj.select_set(False)

    return bark_obj, fol_obj


def make_clean_export_material(name: str, rgba: tuple[float, float, float, float], roughness: float) -> bpy.types.Material:
    mat = bpy.data.materials.new(name=name)
    mat.use_backface_culling = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    if bsdf is not None:
        bsdf.inputs["Base Color"].default_value = rgba
        bsdf.inputs["Metallic"].default_value = 0.0
        bsdf.inputs["Roughness"].default_value = roughness
    return mat


def finalize_mesh_objects(objs: list[bpy.types.Object]) -> None:
    """Run TriangulateNgons (min_vertices=5, keep_custom_normals=True) per AGENTS.md CAD law."""
    for obj in objs:
        bpy.ops.object.select_all(action="DESELECT")
        bpy.context.view_layer.objects.active = obj
        obj.select_set(True)
        tri = obj.modifiers.new(name="TriangulateNgons", type="TRIANGULATE")
        tri.min_vertices = 5
        tri.keep_custom_normals = True
        bpy.ops.object.convert(target="MESH")
        obj.select_set(False)


def add_general_tube(
    builder: TreeMeshBuilder,
    points: list[Vector],
    radii: list[float],
    height: float,
    g_vals: list[float],
    branch_phase: float,
    ao_vals: list[float],
    sides: int = 6,
    u_scale: float = 1.0,
    v_scale: float = 0.48,
    cap_tip: bool = True,
    sway_scale: float = 1.0,
) -> None:
    """Arbitrary 3D tapered bark tube with non-degenerate UVs, linear COLOR_0, and clean polar tip cap."""
    if len(points) < 2:
        return
    rings: list[list[int]] = []
    prev_ref = Vector((0.0, 0.0, 1.0))
    cum_len = 0.0

    for idx, pt in enumerate(points):
        if idx > 0:
            cum_len += (pt - points[idx - 1]).length
        if idx == 0:
            tang = (points[1] - points[0]).normalized()
        elif idx == len(points) - 1:
            tang = (points[-1] - points[-2]).normalized()
        else:
            tang = (points[idx + 1] - points[idx - 1]).normalized()
        if tang.length < 1e-6:
            tang = Vector((0.0, 0.0, 1.0))

        ref = Vector((1.0, 0.0, 0.0)) if abs(tang.dot(prev_ref)) > 0.92 else prev_ref
        right = tang.cross(ref).normalized()
        up = right.cross(tang).normalized()
        prev_ref = up

        rad = radii[idx]
        g_v = g_vals[idx]
        ao_v = ao_vals[idx]
        v_uv = cum_len * v_scale

        ring: list[int] = []
        for s in range(sides + 1):
            u_f = s / sides
            a = u_f * 2.0 * math.pi
            vpos = pt + (right * math.cos(a) + up * math.sin(a)) * rad
            sway_r = clamp01(((max(vpos.z, 0.0) / max(height, 0.1)) ** 1.4) * sway_scale)
            ring.append(builder.add_vert(vpos, (u_f * u_scale, v_uv), (sway_r, g_v, branch_phase, ao_v)))
        rings.append(ring)

    for r_i in range(len(rings) - 1):
        r0 = rings[r_i]
        r1 = rings[r_i + 1]
        for s in range(sides):
            builder.add_quad(r0[s], r0[s + 1], r1[s + 1], r1[s])

    if cap_tip and len(rings) > 0:
        last_pt = points[-1]
        tang_end = (points[-1] - points[-2]).normalized()
        tip_pt = last_pt + tang_end * max(radii[-1] * 0.65, 0.012)
        sway_tip = clamp01(((max(tip_pt.z, 0.0) / max(height, 0.1)) ** 1.4) * sway_scale)
        tip_idx = builder.add_vert(tip_pt, (0.5 * u_scale, cum_len * v_scale + 0.04), (sway_tip, g_vals[-1], branch_phase, ao_vals[-1]))
        top_r = rings[-1]
        for s in range(sides):
            builder.add_tri(top_r[s], top_r[s + 1], tip_idx)


def add_curved_trunk_with_buttresses(
    bark_b: TreeMeshBuilder,
    height: float,
    base_radius: float,
    tip_radius: float,
    flare_height: float,
    flare_amp: float,
    spine_fn,
    z_levels: list[float],
    ring_segs: int,
    rng: random.Random,
    u_tiles: float = 2.0,
    v_scale: float = 0.45,
    cap_apex: bool = True,
    sway_scale: float = 1.0,
    sway_height: float | None = None,
) -> list[list[int]]:
    """General flared-buttress crooked trunk builder with exact COLOR_0 and wrap-seam UVs."""
    buttress_angles = [i * (2.0 * math.pi / 5.0) + rng.uniform(-0.24, 0.24) for i in range(5)]
    rings: list[list[int]] = []
    eff_sway_h = sway_height if sway_height is not None else height

    for z in z_levels:
        t = clamp01(z / height)
        center = spine_fn(z)
        r_base = base_radius * ((1.0 - t) ** 0.78) + tip_radius
        if z < flare_height:
            flare = ((flare_height - max(z, z_levels[0])) / max(flare_height - z_levels[0], 0.1)) ** 2.1
            r_base += flare_amp * 0.55 * flare
        sway_r = clamp01(((max(z, 0.0) / eff_sway_h) ** 1.4) * sway_scale)
        ao_trunk = 0.32 + 0.44 * clamp01((z + 0.15) / 1.35) * (0.68 + 0.32 * (1.0 - abs(t - 0.5)))

        ring: list[int] = []
        for s in range(ring_segs + 1):
            u_frac = s / ring_segs
            ang = u_frac * 2.0 * math.pi
            lobe = 0.0
            if z < flare_height:
                flare_w = ((flare_height - max(z, z_levels[0])) / max(flare_height - z_levels[0], 0.1)) ** 2.1
                for ba in buttress_angles:
                    d_ang = math.atan2(math.sin(ang - ba), math.cos(ang - ba))
                    lobe = max(lobe, math.exp(-(d_ang * d_ang) / 0.17) * flare_amp * flare_w)
            r = r_base + lobe + (0.007 * math.sin(ang * 3.0 + z * 1.25))
            pos = Vector((center.x + math.cos(ang) * r, center.y + math.sin(ang) * r, z))
            crevice_ao = ao_trunk * (0.76 + 0.24 * clamp01(lobe * 4.5)) if z < flare_height * 0.85 else ao_trunk
            ring.append(bark_b.add_vert(pos, (u_frac * u_tiles, z * v_scale), (sway_r, 0.0, 0.5, crevice_ao)))
        rings.append(ring)

    for r_i in range(len(rings) - 1):
        r0 = rings[r_i]
        r1 = rings[r_i + 1]
        for s in range(ring_segs):
            bark_b.add_quad(r0[s], r0[s + 1], r1[s + 1], r1[s])

    if cap_apex and len(rings) > 0:
        apex_pt = spine_fn(height + 0.10)
        sway_apex = clamp01(((max(apex_pt.z, 0.0) / eff_sway_h) ** 1.4) * sway_scale)
        apex_idx = bark_b.add_vert(apex_pt, (0.5 * u_tiles, height * v_scale + 0.05), (sway_apex, 0.0, 0.5, 0.90))
        top_ring = rings[-1]
        for s in range(ring_segs):
            bark_b.add_tri(top_ring[s], top_ring[s + 1], apex_idx)
    return rings


# =============================================================================
# ASSET #2 — taiga_spruce_medium_12m (Asymmetric windward-thinned mid-canopy)
# =============================================================================

def build_spruce_medium_12m(
    col: bpy.types.Collection,
    mat_bark: bpy.types.Material,
    mat_foliage: bpy.types.Material,
    is_lod1: bool,
    seed: int = 841200,
) -> tuple[bpy.types.Object, bpy.types.Object]:
    rng = random.Random(seed)
    h = 12.2
    suffix = "LOD1" if is_lod1 else "LOD0"
    bark_b = TreeMeshBuilder(f"Spruce12m_Bark_Pine_{suffix}", mat_bark)
    fol_b = TreeMeshBuilder(f"Spruce12m_Foliage_{suffix}", mat_foliage)

    def spine12(z: float) -> Vector:
        t = clamp01(z / h)
        # Stronger wind-lean (+X) and organic boreal mid-trunk bow
        return Vector((0.42 * (t ** 1.55) + 0.12 * math.sin(t * math.pi * 1.6),
                       0.16 * math.sin(t * math.pi * 1.9 + 0.8) - 0.10 * (t ** 1.7),
                       z))

    def rad12(z: float) -> float:
        t = clamp01(z / h)
        return 0.195 * ((1.0 - t) ** 0.80) + 0.018

    z_levels = (
        [-0.25, 0.0, 0.32, 0.80, 1.45, 2.4, 3.8, 5.4, 7.2, 9.0, 10.6, 11.6, h]
        if not is_lod1
        else [-0.22, 0.05, 0.85, 2.3, 4.8, 7.6, 10.2, h]
    )
    add_curved_trunk_with_buttresses(
        bark_b, h, base_radius=0.195, tip_radius=0.018, flare_height=1.25, flare_amp=0.22,
        spine_fn=spine12, z_levels=z_levels, ring_segs=10 if not is_lod1 else 6, rng=rng,
    )

    # Lower broken dead woody stubs (1.0m..2.1m)
    for si in range(6 if not is_lod1 else 3):
        sz = 1.05 + si * 0.21 + rng.uniform(-0.05, 0.05)
        s_az = si * 2.39996 + rng.uniform(-0.4, 0.4)
        s_len = rng.uniform(0.45, 0.88)
        s_root = spine12(sz) + Vector((math.cos(s_az), math.sin(s_az), 0.0)) * (rad12(sz) * 0.65)
        add_woody_limb_tube(
            bark_b, s_root, s_az, s_len, 1.0, 0.028, 0.007, 0.12, -0.05, -0.40,
            h, rng.random(), segs=3 if not is_lod1 else 2, sides=4 if not is_lod1 else 3, g_max=0.6,
        )

    num_whorls = 20 if not is_lod1 else 16
    z_min_c, z_max_c = 2.10, 11.90
    for wi in range(num_whorls):
        wt = wi / max(num_whorls - 1, 1)
        z_whorl = z_min_c + (z_max_c - z_min_c) * (wt ** 0.94)
        if wt < 0.16:
            r_env = 1.82 + 0.44 * (wt / 0.16)
        else:
            u_top = (wt - 0.16) / 0.84
            r_env = 2.26 * ((1.0 - u_top) ** 0.95) + 0.28 * (1.0 - 0.55 * u_top)

        n_branches = (6 if wt < 0.45 else (5 if wt < 0.80 else 4)) if not is_lod1 else (5 if wt < 0.55 else 4)
        whorl_az = wi * 2.39996 + rng.uniform(-0.30, 0.30)

        for bi in range(n_branches):
            b_az = whorl_az + (2.0 * math.pi * bi / n_branches) + rng.uniform(-0.26, 0.26)
            # Noticeable windward thinning on -X side (storm-sheared gap)
            windward = -math.cos(b_az)
            if windward > 0.55 and 0.18 < wt < 0.72 and rng.random() < 0.24:
                continue
            bz = max(2.0, min(11.95, z_whorl + rng.uniform(-0.20, 0.20)))
            wind_asym = 1.0 - 0.28 * max(0.0, windward) + 0.12 * max(0.0, -windward)
            b_len = r_env * wind_asym * rng.uniform(0.80, 1.18)
            b_phase = rng.random()
            sag = (0.34 * (1.0 - wt) + 0.06) * (b_len / 1.9)
            upturn = (0.24 * (1.0 - wt) + 0.10) * (b_len / 1.9)
            droop_slope = -0.32 * (1.0 - wt) + 0.08 * (wt ** 1.5)
            b_root = spine12(bz) + Vector((math.cos(b_az), math.sin(b_az), 0.0)) * (rad12(bz) * 0.60)

            limb_frac = 0.64
            if (not is_lod1 and wt < 0.52 and b_len > 0.85) or (is_lod1 and wt < 0.30 and bi % 2 == 0):
                add_woody_limb_tube(
                    bark_b, b_root, b_az, b_len, limb_frac, max(0.015, 0.034 * (1.0 - 0.62 * wt)), 0.007,
                    sag, upturn, droop_slope, h, b_phase,
                    segs=3 if not is_lod1 else 2, sides=4 if not is_lod1 else 3, g_max=limb_frac,
                )

            p_start = eval_branch_curve(b_root, b_az, b_len, 0.06, sag, upturn, droop_slope)
            p_end = eval_branch_curve(b_root, b_az, b_len, 1.04, sag, upturn, droop_slope)
            card_len = max(0.48, (p_end - p_start).length)
            card_w = card_len * (rng.uniform(0.92, 1.12) if not is_lod1 else rng.uniform(1.06, 1.24))

            add_curved_bough_card(
                fol_b, b_root, b_az, b_len, 0.06, 1.04, sag, upturn, droop_slope,
                card_w, card_w * 0.14, rng.uniform(-0.25, 0.25), h, b_phase,
                0.35 + 0.16 * wt, 0.86 + 0.14 * wt,
                long_segs=(3 if wt < 0.45 else (2 if wt < 0.78 else 1)) if not is_lod1 else (2 if wt < 0.35 else 1),
                z_offset=0.028, flip_u=(bi % 2 == 1), tile=(0, 0),
            )

            if not is_lod1:
                if b_len > 0.90:
                    for side_s in (-1.0, 1.0):
                        t_att = rng.uniform(0.24, 0.44)
                        s_orig = eval_branch_curve(b_root, b_az, b_len, t_att, sag, upturn, droop_slope)
                        s_az = b_az + side_s * math.radians(rng.uniform(25.0, 42.0))
                        s_len = b_len * rng.uniform(0.52, 0.68)
                        s_fwd = Vector((math.cos(s_az), math.sin(s_az), droop_slope - 0.32 + 0.22 * wt)).normalized()
                        add_cambered_bough_card(
                            fol_b, s_orig + Vector((0.0, 0.0, 0.02)), s_fwd, s_len, s_len * rng.uniform(0.88, 1.06),
                            s_len * 0.15, s_len * 0.05, side_s * rng.uniform(0.68, 1.12), h,
                            t_att, min(1.0, t_att + s_len / max(b_len, 0.1)), b_phase,
                            0.38 + 0.16 * wt, 0.90, long_segs=1, flip_u=(side_s < 0.0), tile=(0, 0),
                        )
                else:
                    s_orig = eval_branch_curve(b_root, b_az, b_len, 0.08, sag, upturn, droop_slope)
                    s_fwd = Vector((math.cos(b_az), math.sin(b_az), droop_slope - 0.24 + 0.36 * wt)).normalized()
                    add_cambered_bough_card(
                        fol_b, s_orig + Vector((0.0, 0.0, 0.08)), s_fwd, max(0.45, card_len * 0.90),
                        max(0.42, card_w * 0.95), max(0.08, card_w * 0.15), card_len * 0.05,
                        (1.0 if bi % 2 == 0 else -1.0) * rng.uniform(0.85, 1.15), h,
                        0.08, 0.98, b_phase, 0.44 + 0.18 * wt, 0.92, long_segs=1, flip_u=(bi % 2 == 0), tile=(0, 0),
                    )
            elif b_len > 0.45:
                s_fwd = Vector((math.cos(b_az), math.sin(b_az), droop_slope - 0.24 + 0.30 * wt)).normalized()
                add_cambered_bough_card(
                    fol_b, p_start + Vector((0.0, 0.0, 0.07)), s_fwd, card_len * 0.92, card_w * 0.96,
                    card_w * 0.14, card_len * 0.05, (1.0 if bi % 2 == 0 else -1.0) * 0.96, h,
                    0.08, 0.98, b_phase, 0.40 + 0.16 * wt, 0.92, long_segs=1, flip_u=(bi % 2 == 0), tile=(0, 0),
                )

    apex_base = spine12(11.35)
    for ai in range(4):
        a_az = ai * (math.pi * 0.5) + 0.4
        a_fwd = Vector((math.cos(a_az) * 0.22, math.sin(a_az) * 0.22, 0.97)).normalized()
        add_cambered_bough_card(
            fol_b, apex_base, a_fwd, 1.05, 0.72, 0.16, 0.05, 0.0, h,
            0.0, 0.85, 0.5, 0.72, 1.0, long_segs=1, flip_u=(ai % 2 == 1), tile=(0, 0),
        )

    def crown_spine12(z: float) -> tuple[Vector, float]:
        zc = max(2.2, min(h, z))
        return spine12(zc), clamp01((zc - 2.2) / (h - 2.2))

    bark_obj = bark_b.to_object(col)
    fol_obj = fol_b.to_object(col, spherize_spine_fn=crown_spine12)
    finalize_mesh_objects([bark_obj, fol_obj])
    return bark_obj, fol_obj


# =============================================================================
# ASSET #3 — taiga_pine_windscoured_15m (High-crown Scots Pine, Tile (1,0))
# =============================================================================

def build_pine_windscoured_15m(
    col: bpy.types.Collection,
    mat_bark: bpy.types.Material,
    mat_foliage: bpy.types.Material,
    is_lod1: bool,
    seed: int = 841500,
) -> tuple[bpy.types.Object, bpy.types.Object]:
    rng = random.Random(seed)
    h = 15.2
    suffix = "LOD1" if is_lod1 else "LOD0"
    bark_b = TreeMeshBuilder(f"ScotsPine15m_Bark_ScotsPine_{suffix}", mat_bark)
    fol_b = TreeMeshBuilder(f"ScotsPine15m_Foliage_{suffix}", mat_foliage)

    def spine15(z: float) -> Vector:
        t = clamp01(z / h)
        # Tall wind-scoured pine sweep with gentle crook above 7m
        return Vector((0.36 * (t ** 1.45) + 0.18 * math.sin(t * math.pi * 1.55),
                       -0.18 * (t ** 1.6) + 0.14 * math.sin(t * math.pi * 2.2 + 0.4),
                       z))

    def rad15(z: float) -> float:
        t = clamp01(z / h)
        return 0.245 * ((1.0 - t) ** 0.72) + 0.025

    z_levels = (
        [-0.28, 0.0, 0.40, 1.0, 2.0, 3.6, 5.4, 7.2, 8.8, 10.4, 11.8, 13.0, 14.0, 14.8]
        if not is_lod1
        else [-0.24, 0.05, 1.1, 3.4, 6.2, 9.0, 11.6, 13.8, 14.8]
    )
    add_curved_trunk_with_buttresses(
        bark_b, 14.8, base_radius=0.245, tip_radius=0.042, flare_height=1.55, flare_amp=0.28,
        spine_fn=spine15, z_levels=z_levels, ring_segs=11 if not is_lod1 else 7, rng=rng, sway_height=h,
    )

    # Bare lower trunk dead stubs (3.0m .. 7.6m) — hallmark of tall Siberian Pinus sylvestris
    for si in range(8 if not is_lod1 else 4):
        sz = 3.0 + (si / 7.0) * 4.5 + rng.uniform(-0.15, 0.15)
        s_az = si * 2.39996 + rng.uniform(-0.35, 0.35)
        s_len = rng.uniform(0.55, 1.25)
        s_root = spine15(sz) + Vector((math.cos(s_az), math.sin(s_az), 0.0)) * (rad15(sz) * 0.65)
        add_woody_limb_tube(
            bark_b, s_root, s_az, s_len, 1.0, rng.uniform(0.030, 0.048), 0.010,
            0.12, -0.04, -0.25, h, rng.random(),
            segs=3 if not is_lod1 else 2, sides=4 if not is_lod1 else 3, g_max=0.55,
        )

    # High irregular umbrella crown (z = 8.0m .. 14.9m) with thick gnarled limbs & clustered pine tuft clouds!
    limb_specs = [
        # (z, az_deg, length, rise_slope, sag, upturn, tuft_count)
        (8.0,   18.0, 3.45,  0.14, 0.24, 0.52, 6),
        (8.5,  142.0, 3.20,  0.16, 0.22, 0.48, 6),
        (9.0,  262.0, 3.55,  0.12, 0.26, 0.55, 6),
        (9.5,   82.0, 3.05,  0.22, 0.18, 0.46, 5),
        (10.0, 206.0, 3.25,  0.20, 0.20, 0.48, 5),
        (10.5, 326.0, 2.95,  0.24, 0.16, 0.44, 5),
        (11.0,  42.0, 2.85,  0.26, 0.15, 0.43, 5),
        (11.4, 165.0, 2.70,  0.28, 0.14, 0.41, 5),
        (11.9, 284.0, 2.60,  0.30, 0.12, 0.39, 5),
        (12.3, 108.0, 2.40,  0.34, 0.10, 0.36, 5),
        (12.8, 228.0, 2.25,  0.38, 0.09, 0.34, 4),
        (13.2, 345.0, 2.05,  0.42, 0.08, 0.32, 4),
        (13.6,  66.0, 1.90,  0.46, 0.06, 0.30, 4),
        (14.0, 188.0, 1.72,  0.50, 0.05, 0.26, 4),
        (14.3, 298.0, 1.52,  0.54, 0.04, 0.24, 4),
        (14.6, 128.0, 1.38,  0.58, 0.03, 0.22, 3),
    ]

    for li, (lz, az_deg, l_len, rise_s, sag, upturn, n_tufts) in enumerate(limb_specs):
        if is_lod1 and (li in (3, 7, 11, 14)):
            continue
        b_az = math.radians(az_deg + rng.uniform(-14.0, 14.0))
        b_len = l_len * rng.uniform(0.90, 1.12)
        b_phase = rng.random()
        b_root = spine15(lz) + Vector((math.cos(b_az), math.sin(b_az), 0.0)) * (rad15(lz) * 0.55)
        r_b0 = max(0.032, 0.078 * (1.0 - (lz - 8.0) / 9.5))

        # Prominent gnarled reddish-cinnamon pine limbs (signature Scots pine visual!)
        add_woody_limb_tube(
            bark_b, b_root, b_az, b_len, 0.88, r_b0, 0.012,
            sag, upturn, rise_s, h, b_phase,
            segs=5 if not is_lod1 else 3, sides=6 if not is_lod1 else 4, g_max=0.88,
        )

        # Forked secondary woody sub-limb on lower/mid umbrella limbs (LOD0)
        if not is_lod1 and li < 11:
            sub_t = rng.uniform(0.38, 0.56)
            sub_orig = eval_branch_curve(b_root, b_az, b_len, sub_t, sag, upturn, rise_s)
            sub_side = 1.0 if li % 2 == 0 else -1.0
            sub_az = b_az + sub_side * math.radians(rng.uniform(32.0, 48.0))
            sub_len = b_len * rng.uniform(0.45, 0.58)
            sub_pts = [
                sub_orig,
                sub_orig + Vector((math.cos(sub_az) * sub_len * 0.5, math.sin(sub_az) * sub_len * 0.5, sub_len * 0.16)),
                sub_orig + Vector((math.cos(sub_az) * sub_len, math.sin(sub_az) * sub_len, sub_len * 0.34)),
            ]
            add_general_tube(
                bark_b, sub_pts, [r_b0 * 0.52, r_b0 * 0.32, 0.010], h,
                [sub_t, min(1.0, sub_t + 0.25), min(1.0, sub_t + 0.45)], b_phase,
                [0.48, 0.65, 0.82], sides=4, cap_tip=True,
            )
            # Crown tuft cluster on secondary sub-limb tip
            tip_p = sub_pts[-1]
            for ti in range(3):
                t_az = sub_az + (ti - 1) * 0.85 + rng.uniform(-0.2, 0.2)
                t_fwd = Vector((math.cos(t_az), math.sin(t_az), rng.uniform(0.18, 0.55))).normalized()
                add_cambered_bough_card(
                    fol_b, tip_p - t_fwd * 0.22, t_fwd, rng.uniform(1.15, 1.55), rng.uniform(1.15, 1.50),
                    0.22, 0.10, rng.uniform(-0.85, 0.85), h,
                    min(1.0, sub_t + 0.30), 1.0, b_phase, 0.48, 0.96, long_segs=1, flip_u=(ti % 2 == 1), tile=(1, 0),
                )

        # Clustered Scots pine umbrella foliage pads along outer half of each limb (Tile (1,0))
        eff_tufts = n_tufts if not is_lod1 else max(2, n_tufts - 2)
        for ti in range(eff_tufts):
            bt = 0.38 + 0.62 * (ti / max(eff_tufts - 1, 1))
            t_orig = eval_branch_curve(b_root, b_az, b_len, bt, sag, upturn, rise_s)
            # Each tuft pad is a pair of crossed cambered Scots pine needle-tuft cards -> fluffy volumetric pad!
            pad_cards = 3 if (not is_lod1 and ti >= eff_tufts - 2) else (2 if not is_lod1 else 2)
            for ci in range(pad_cards):
                spread_az = b_az + rng.uniform(-0.75, 0.75) + (ci * 0.65 - 0.32)
                pitch_z = rng.uniform(0.10, 0.58)
                t_fwd = Vector((math.cos(spread_az), math.sin(spread_az), pitch_z)).normalized()
                c_len = rng.uniform(1.25, 1.78) * (1.12 if is_lod1 else 1.0)
                c_w = c_len * rng.uniform(0.92, 1.18)
                add_cambered_bough_card(
                    fol_b, t_orig - t_fwd * 0.22 + Vector((0.0, 0.0, 0.06)), t_fwd,
                    c_len, c_w, c_w * 0.16, c_len * 0.09,
                    (0.78 if ci == 1 else (-0.72 if ci == 2 else rng.uniform(-0.35, 0.35))), h,
                    clamp01(min(bt, 0.88)), min(1.0, bt + 0.18), b_phase,
                    0.42 + 0.18 * bt, 0.95, long_segs=2 if (not is_lod1 and ci == 0) else 1,
                    flip_u=((ti + ci) % 2 == 1), tile=(1, 0),
                )

    # Crown flat-topped umbrella cap puffs at 14.5m..15.4m (g_start=0.0 welded 1:1 to trunk apex!)
    cap_center = spine15(14.55)
    for ai in range(6 if not is_lod1 else 4):
        a_az = ai * (2.0 * math.pi / (6 if not is_lod1 else 4)) + 0.2
        a_fwd = Vector((math.cos(a_az) * 0.85, math.sin(a_az) * 0.85, 0.52)).normalized()
        add_cambered_bough_card(
            fol_b, cap_center, a_fwd, 1.65, 1.55, 0.24, 0.14,
            rng.uniform(-0.55, 0.55), h, 0.0, 0.88, 0.5, 0.64, 1.0,
            long_segs=1, flip_u=(ai % 2 == 1), tile=(1, 0),
        )

    def pine_crown_spine(z: float) -> tuple[Vector, float]:
        zc = max(8.2, min(15.2, z))
        return spine15(zc), clamp01((zc - 8.2) / 7.0)

    bark_obj = bark_b.to_object(col)
    fol_obj = fol_b.to_object(col, spherize_spine_fn=pine_crown_spine)
    finalize_mesh_objects([bark_obj, fol_obj])
    return bark_obj, fol_obj


# =============================================================================
# ASSET #4 — taiga_birch_winter_13m (Multi-forked Silver Birch, Tile (0,1))
# =============================================================================

def build_birch_winter_13m(
    col: bpy.types.Collection,
    mat_bark: bpy.types.Material,
    mat_foliage: bpy.types.Material,
    is_lod1: bool,
    seed: int = 841300,
) -> tuple[bpy.types.Object, bpy.types.Object]:
    rng = random.Random(seed)
    h = 13.0
    suffix = "LOD1" if is_lod1 else "LOD0"
    bark_b = TreeMeshBuilder(f"Birch13m_Bark_Birch_{suffix}", mat_bark)
    fol_b = TreeMeshBuilder(f"Birch13m_Foliage_{suffix}", mat_foliage)

    def spine_main(z: float) -> Vector:
        t = clamp01(z / h)
        return Vector((0.32 * (t ** 1.4) + 0.18 * math.sin(t * math.pi * 1.8),
                       0.14 * math.sin(t * math.pi * 2.1 + 0.6) - 0.12 * (t ** 1.5),
                       z))

    # Slender graceful primary trunk up to 12.6m (pale silvery peeling japanese_sycamore bark!)
    z_levels = (
        [-0.25, 0.0, 0.35, 0.90, 1.8, 3.0, 4.4, 5.8, 7.2, 8.6, 10.0, 11.4, 12.5]
        if not is_lod1
        else [-0.22, 0.05, 1.0, 2.8, 5.2, 7.8, 10.4, 12.4]
    )
    add_curved_trunk_with_buttresses(
        bark_b, 12.5, base_radius=0.165, tip_radius=0.018, flare_height=1.10, flare_amp=0.15,
        spine_fn=spine_main, z_levels=z_levels, ring_segs=10 if not is_lod1 else 6, rng=rng, u_tiles=1.5, v_scale=0.55,
        sway_height=h,
    )

    # 3 codominant ascending birch forks (classic multi-forked Betula pendula silhouette!)
    fork_defs = [
        (2.65, 0.45, 10.2, 0.108, 0.016,  1.45, -0.85),
        (4.65, 2.55, 11.4, 0.092, 0.014, -1.35,  0.95),
        (6.40, 4.70, 12.2, 0.076, 0.013,  0.42,  1.25),
    ]
    all_leaders: list[tuple[list[Vector], list[float], float]] = []
    # Add upper portion of main trunk as a leader for limb spawning
    main_pts = [spine_main(3.0 + 9.4 * (i / 10.0)) for i in range(11)]
    main_rads = [0.115 * (1.0 - 0.82 * (i / 10.0)) for i in range(11)]
    all_leaders.append((main_pts, main_rads, 0.5))

    for f_z0, f_phase, f_z1, r0, r1, dx_end, dy_end in fork_defs:
        p0 = spine_main(f_z0)
        segs = 9 if not is_lod1 else 6
        f_pts: list[Vector] = []
        f_rads: list[float] = []
        f_g: list[float] = []
        f_ao: list[float] = []
        for k in range(segs + 1):
            kt = k / segs
            z_k = f_z0 + (f_z1 - f_z0) * kt
            spread = math.sin(kt * math.pi * 0.65)
            px = p0.x + dx_end * spread + 0.14 * math.sin(kt * math.pi * 2.0 + f_phase)
            py = p0.y + dy_end * spread + 0.12 * math.cos(kt * math.pi * 1.7)
            f_pts.append(Vector((px, py, z_k)))
            f_rads.append(r0 * ((1.0 - kt) ** 0.78) + r1 * kt)
            f_g.append(0.28 * (kt ** 1.15))
            f_ao.append(0.55 + 0.35 * kt)
        add_general_tube(bark_b, f_pts, f_rads, h, f_g, f_phase / 6.2831, f_ao, sides=7 if not is_lod1 else 5, u_scale=1.2)
        all_leaders.append((f_pts, f_rads, f_phase / 6.2831))

    # Graceful ascending-then-weeping secondary limbs + delicate winter birch twig fans (Tile (0,1))
    # Every limb on a codominant fork inherits the parent fork's EXACT phase & g_base so wind sway stays 100% welded!
    for l_idx, (l_pts, l_rads, l_phase) in enumerate(all_leaders):
        n_limbs = (11 if l_idx == 0 else 8) if not is_lod1 else (7 if l_idx == 0 else 5)
        for bi in range(n_limbs):
            lt = 0.14 + 0.82 * (bi / max(n_limbs - 1, 1))
            seg_f = lt * (len(l_pts) - 1)
            si = min(int(seg_f), len(l_pts) - 2)
            frac = seg_f - si
            orig = l_pts[si].lerp(l_pts[si + 1], frac)
            r_start = max(0.014, l_rads[si] * 0.62)

            b_az = (bi * 2.39996 + l_idx * 1.9 + rng.uniform(-0.35, 0.35))
            b_len = (2.15 - 0.95 * lt) * rng.uniform(0.82, 1.18)
            # Main trunk (g=0) can assign independent per-limb phase; forks (g>0) MUST share parent l_phase!
            b_phase = ((l_phase + 0.17 * bi) % 1.0) if l_idx == 0 else l_phase
            limb_segs = 4 if not is_lod1 else 2
            limb_pts: list[Vector] = []
            limb_rads: list[float] = []
            limb_g: list[float] = []
            limb_ao: list[float] = []
            g_base = 0.0 if l_idx == 0 else (0.28 * (lt ** 1.15))
            for k in range(limb_segs + 1):
                kt = k / limb_segs
                dist = b_len * kt
                dz = dist * 0.56 - (b_len * 0.28) * (kt ** 2.3)
                lp = orig + Vector((math.cos(b_az) * dist, math.sin(b_az) * dist, dz))
                limb_pts.append(lp)
                limb_rads.append(max(0.006, r_start * (1.0 - 0.78 * kt)))
                limb_g.append(clamp01(g_base + (1.0 - g_base) * kt * 0.72))
                limb_ao.append(0.54 + 0.38 * kt)

            add_general_tube(bark_b, limb_pts, limb_rads, h, limb_g, b_phase, limb_ao, sides=5 if not is_lod1 else 3, u_scale=1.0)

            # Attach delicate frosted winter birch weeping twig sprays (Tile (0,1)) welded 1:1 to limb nodes!
            attach_indices = [limb_segs // 2, limb_segs] if not is_lod1 else [limb_segs]
            for k_att in attach_indices:
                t_orig = limb_pts[k_att]
                g_att = limb_g[k_att]
                spray_count = 2
                for sc in range(spray_count):
                    s_az = b_az + (sc * 2 - 1) * rng.uniform(0.35, 0.78)
                    pitch = rng.uniform(-0.42, 0.22) if k_att == limb_segs else rng.uniform(0.05, 0.42)
                    s_fwd = Vector((math.cos(s_az), math.sin(s_az), pitch)).normalized()
                    c_len = rng.uniform(1.10, 1.65) * (1.18 if is_lod1 else 1.0)
                    c_w = c_len * rng.uniform(0.86, 1.12)
                    add_cambered_bough_card(
                        fol_b, t_orig, s_fwd, c_len, c_w,
                        c_w * 0.16, c_len * 0.08, (sc * 2 - 1) * rng.uniform(0.45, 0.95), h,
                        g_att, min(1.0, g_att + 0.28), b_phase,
                        0.56 + 0.16 * lt, 0.96, long_segs=2 if (not is_lod1 and sc == 0) else 1,
                        flip_u=((bi + sc) % 2 == 1), tile=(0, 1),
                    )

    # Crown delicate winter twig sprays capping each leader apex (exact g_tip & l_phase wind weld!)
    for l_idx, (l_pts, _lr, l_phase) in enumerate(all_leaders):
        top_p = l_pts[-1]
        g_tip = 0.0 if l_idx == 0 else 0.28
        for ai in range(3 if not is_lod1 else 2):
            a_az = ai * (2.0 * math.pi / 3.0) + l_idx * 0.9
            a_fwd = Vector((math.cos(a_az) * 0.52, math.sin(a_az) * 0.52, 0.85)).normalized()
            add_cambered_bough_card(
                fol_b, top_p, a_fwd, 1.35, 1.15, 0.18, 0.06,
                rng.uniform(-0.5, 0.5), h, g_tip, min(1.0, g_tip + 0.58), l_phase, 0.72, 1.0, long_segs=1, flip_u=(ai % 2 == 1), tile=(0, 1),
            )

    def birch_crown_spine(z: float) -> tuple[Vector, float]:
        zc = max(3.5, min(h, z))
        return spine_main(zc), clamp01((zc - 3.5) / (h - 3.5))

    bark_obj = bark_b.to_object(col)
    fol_obj = fol_b.to_object(col, spherize_spine_fn=birch_crown_spine)
    finalize_mesh_objects([bark_obj, fol_obj])
    return bark_obj, fol_obj


# =============================================================================
# ASSET #5 — taiga_spruce_sapling_4m (Low-skirted sub-canopy sightline blocker)
# =============================================================================

def build_spruce_sapling_4m(
    col: bpy.types.Collection,
    mat_bark: bpy.types.Material,
    mat_foliage: bpy.types.Material,
    is_lod1: bool,
    seed: int = 840400,
) -> tuple[bpy.types.Object, bpy.types.Object]:
    rng = random.Random(seed)
    h = 4.2
    suffix = "LOD1" if is_lod1 else "LOD0"
    bark_b = TreeMeshBuilder(f"SpruceSapling4m_Bark_Pine_{suffix}", mat_bark)
    fol_b = TreeMeshBuilder(f"SpruceSapling4m_Foliage_{suffix}", mat_foliage)

    def spine4(z: float) -> Vector:
        t = clamp01(z / h)
        return Vector((0.08 * math.sin(t * math.pi * 1.4), 0.06 * (t ** 1.5), z))

    z_levels = [-0.18, 0.0, 0.55, 1.3, 2.2, 3.2, h] if not is_lod1 else [-0.15, 0.2, 1.5, 3.0, h]
    add_curved_trunk_with_buttresses(
        bark_b, h, base_radius=0.072, tip_radius=0.010, flare_height=0.45, flare_amp=0.055,
        spine_fn=spine4, z_levels=z_levels, ring_segs=7 if not is_lod1 else 5, rng=rng, u_tiles=1.0, v_scale=0.75,
        sway_scale=0.55,
    )

    num_whorls = 14 if not is_lod1 else 10
    z_min_c, z_max_c = 0.46, 3.94
    for wi in range(num_whorls):
        wt = wi / max(num_whorls - 1, 1)
        bz = z_min_c + (z_max_c - z_min_c) * (wt ** 0.92)
        # Wide bushy ground-hugging skirt blocking low sightlines without plunging underground!
        r_env = 1.46 * ((1.0 - wt) ** 0.85) + 0.20
        n_branches = (7 if wt < 0.45 else (6 if wt < 0.78 else 5)) if not is_lod1 else (5 if wt < 0.55 else 4)
        whorl_az = wi * 2.39996 + rng.uniform(-0.25, 0.25)

        for bi in range(n_branches):
            b_az = whorl_az + (2.0 * math.pi * bi / n_branches) + rng.uniform(-0.24, 0.24)
            b_len = r_env * rng.uniform(0.84, 1.16)
            b_phase = rng.random()
            sag = 0.10 * (1.0 - wt) + 0.03
            upturn = 0.14 * (1.0 - wt) + 0.05
            droop = -0.10 * (1.0 - wt) + 0.18 * (wt ** 1.3)
            b_root = spine4(bz) + Vector((math.cos(b_az), math.sin(b_az), 0.0)) * 0.03

            if not is_lod1 and wt < 0.32 and bi % 2 == 0:
                add_woody_limb_tube(
                    bark_b, b_root, b_az, b_len, 0.60, 0.018, 0.005,
                    sag, upturn, droop, h, b_phase, segs=2, sides=4, g_max=0.60, sway_scale=0.55,
                )

            p0 = eval_branch_curve(b_root, b_az, b_len, 0.05, sag, upturn, droop)
            p1 = eval_branch_curve(b_root, b_az, b_len, 1.05, sag, upturn, droop)
            c_len = max(0.32, (p1 - p0).length)
            c_w = c_len * (rng.uniform(0.95, 1.15) if not is_lod1 else 1.22)
            add_curved_bough_card(
                fol_b, b_root, b_az, b_len, 0.05, 1.05, sag, upturn, droop,
                c_w, c_w * 0.14, rng.uniform(-0.28, 0.28), h, b_phase,
                0.38 + 0.18 * wt, 0.88 + 0.12 * wt,
                long_segs=2 if (not is_lod1 and wt < 0.68) else 1, z_offset=0.015, flip_u=(bi % 2 == 1), tile=(0, 0),
                sway_scale=0.55,
            )
            if (not is_lod1 and b_len > 0.34) or (is_lod1 and b_len > 0.65 and bi % 2 == 0):
                s_fwd = Vector((math.cos(b_az), math.sin(b_az), droop - 0.10 + 0.24 * wt)).normalized()
                add_cambered_bough_card(
                    fol_b, p0 + Vector((0.0, 0.0, 0.05)), s_fwd, c_len * 0.90, c_w * 0.92,
                    c_w * 0.14, c_len * 0.05, (1.0 if bi % 2 == 0 else -1.0) * 0.95, h,
                    0.05, 0.96, b_phase, 0.42 + 0.16 * wt, 0.92, long_segs=1, flip_u=(bi % 2 == 0), tile=(0, 0),
                    sway_scale=0.55,
                )

    apex_b = spine4(3.65)
    for ai in range(3):
        a_az = ai * (2.0 * math.pi / 3.0)
        a_fwd = Vector((math.cos(a_az) * 0.20, math.sin(a_az) * 0.20, 0.98)).normalized()
        add_cambered_bough_card(
            fol_b, apex_b, a_fwd, 0.72, 0.52, 0.12, 0.04, 0.0, h,
            0.0, 0.85, 0.5, 0.75, 1.0, long_segs=1, flip_u=(ai % 2 == 1), tile=(0, 0), sway_scale=0.55,
        )

    def sapling_spine(z: float) -> tuple[Vector, float]:
        zc = max(0.3, min(h, z))
        return spine4(zc), clamp01((zc - 0.3) / (h - 0.3))

    bark_obj = bark_b.to_object(col)
    fol_obj = fol_b.to_object(col, spherize_spine_fn=sapling_spine)
    finalize_mesh_objects([bark_obj, fol_obj])
    return bark_obj, fol_obj


# =============================================================================
# ASSET #6 — taiga_dead_snag_11m (Lightning-shattered skeleton, Tile (0,1))
# =============================================================================

def build_dead_snag_11m(
    col: bpy.types.Collection,
    mat_bark: bpy.types.Material,
    mat_foliage: bpy.types.Material,
    is_lod1: bool,
    seed: int = 841100,
) -> tuple[bpy.types.Object, bpy.types.Object]:
    rng = random.Random(seed)
    h = 11.2
    suffix = "LOD1" if is_lod1 else "LOD0"
    bark_b = TreeMeshBuilder(f"DeadSnag11m_Bark_Deadwood_{suffix}", mat_bark)
    fol_b = TreeMeshBuilder(f"DeadSnag11m_Foliage_{suffix}", mat_foliage)

    def spine11(z: float) -> Vector:
        t = clamp01(z / h)
        # Twisted lightning-scarred lean
        return Vector((0.46 * (t ** 1.45) - 0.16 * math.sin(t * math.pi * 1.9),
                       0.22 * (t ** 1.6) + 0.14 * math.sin(t * math.pi * 2.3 + 0.7),
                       z))

    def rad11(z: float) -> float:
        t = clamp01(z / h)
        return 0.22 * ((1.0 - t) ** 0.68) + 0.045

    # Stop main trunk at 9.8m with open jagged lightning-shattered splinter prongs reaching 11.2m!
    z_levels = (
        [-0.25, 0.0, 0.38, 0.95, 1.9, 3.2, 4.8, 6.4, 8.0, 9.2, 9.85]
        if not is_lod1
        else [-0.22, 0.05, 1.1, 3.2, 5.8, 8.2, 9.85]
    )
    add_curved_trunk_with_buttresses(
        bark_b, 9.85, base_radius=0.22, tip_radius=0.058, flare_height=1.35, flare_amp=0.26,
        spine_fn=spine11, z_levels=z_levels, ring_segs=12 if not is_lod1 else 7, rng=rng, sway_scale=0.65,
        sway_height=h,
    )

    # 4 jagged lightning-shattered splinter prongs crowning 9.6m -> 11.2m
    top_base = spine11(9.65)
    prong_specs = [
        (0.25, 1.55, 0.048, 0.008),
        (1.85, 1.25, 0.044, 0.007),
        (3.40, 0.95, 0.038, 0.006),
        (5.05, 0.72, 0.032, 0.006),
    ]
    for p_az, p_h, pr0, pr1 in prong_specs:
        off = Vector((math.cos(p_az) * 0.04, math.sin(p_az) * 0.04, 0.0))
        pts = [
            top_base + off,
            top_base + off * 1.4 + Vector((math.cos(p_az) * 0.10, math.sin(p_az) * 0.10, p_h * 0.55)),
            top_base + off * 1.8 + Vector((math.cos(p_az) * 0.18, math.sin(p_az) * 0.18, p_h)),
        ]
        add_general_tube(
            bark_b, pts, [pr0, pr0 * 0.55, pr1], h, [0.0, 0.05, 0.12], 0.5,
            [0.65, 0.80, 0.92], sides=5 if not is_lod1 else 4, sway_scale=0.65,
        )

    # 18 crooked brittle broken deadwood limbs radiating from 2.0m to 9.5m
    limb_count = 18 if not is_lod1 else 10
    for li in range(limb_count):
        lt = li / max(limb_count - 1, 1)
        lz = 2.00 + 7.45 * lt + rng.uniform(-0.18, 0.18)
        b_az = li * 2.39996 + rng.uniform(-0.42, 0.42)
        b_len = (2.25 - 0.85 * lt) * rng.uniform(0.68, 1.24)
        b_phase = rng.random()
        b_root = spine11(lz) + Vector((math.cos(b_az), math.sin(b_az), 0.0)) * (rad11(lz) * 0.58)
        r0 = max(0.020, 0.054 * (1.0 - 0.52 * lt))

        # Jagged crooked brittle trajectory (knobby bends rather than smooth curves)
        segs = 5 if not is_lod1 else 3
        pts: list[Vector] = [b_root]
        rads: list[float] = [r0]
        gs: list[float] = [0.0]
        aos: list[float] = [0.46]
        cur = b_root.copy()
        pitch = rng.uniform(-0.32, 0.35)
        for k in range(1, segs + 1):
            kt = k / segs
            step = b_len / segs
            ang_j = b_az + rng.uniform(-0.28, 0.28)
            dz = step * (pitch - 0.24 * kt) + rng.uniform(-0.14, 0.14)
            cur = cur + Vector((math.cos(ang_j) * step, math.sin(ang_j) * step, dz))
            pts.append(cur.copy())
            rads.append(max(0.008, r0 * (1.0 - 0.78 * kt)))
            gs.append(kt * 0.70)
            aos.append(0.50 + 0.38 * kt)
        add_general_tube(bark_b, pts, rads, h, gs, b_phase, aos, sides=6 if not is_lod1 else 4, sway_scale=0.65)

        # Brittle broken fork on larger lower/mid dead limbs
        if not is_lod1 and li % 2 == 0 and len(pts) >= 3:
            f_orig = pts[2]
            f_az = b_az + (1.0 if li % 4 == 0 else -1.0) * rng.uniform(0.55, 0.95)
            f_len = b_len * rng.uniform(0.38, 0.56)
            f_pts = [
                f_orig,
                f_orig + Vector((math.cos(f_az) * f_len * 0.5, math.sin(f_az) * f_len * 0.5, rng.uniform(-0.12, 0.24))),
                f_orig + Vector((math.cos(f_az) * f_len, math.sin(f_az) * f_len, rng.uniform(-0.25, 0.35))),
            ]
            add_general_tube(
                bark_b, f_pts, [rads[2] * 0.72, rads[2] * 0.45, 0.007], h,
                [gs[2], min(1.0, gs[2] + 0.18), min(1.0, gs[2] + 0.32)], b_phase,
                [0.58, 0.72, 0.85], sides=4, sway_scale=0.65,
            )

        # Sparse frost-rimed deadwood fine twigs (Tile (0,1)) welded to outer limb ends!
        if (not is_lod1 and li >= 2) or (is_lod1 and li % 2 == 1):
            tip_p = pts[-1]
            t_fwd = (pts[-1] - pts[-2]).normalized()
            add_cambered_bough_card(
                fol_b, tip_p - t_fwd * 0.16, (t_fwd + Vector((0.0, 0.0, rng.uniform(-0.2, 0.25)))).normalized(),
                rng.uniform(0.85, 1.28), rng.uniform(0.75, 1.10), 0.14, 0.05,
                rng.uniform(-0.85, 0.85), h, gs[-1], min(1.0, gs[-1] + 0.25), b_phase,
                0.62, 0.95, long_segs=1, flip_u=(li % 2 == 1), tile=(0, 1), sway_scale=0.65,
            )

    def snag_spine(z: float) -> tuple[Vector, float]:
        zc = max(2.0, min(h, z))
        return spine11(zc), clamp01((zc - 2.0) / (h - 2.0))

    bark_obj = bark_b.to_object(col)
    fol_obj = fol_b.to_object(col, spherize_spine_fn=snag_spine)
    finalize_mesh_objects([bark_obj, fol_obj])
    return bark_obj, fol_obj


# =============================================================================
# ASSET #7 — taiga_fallen_nurselog_8m (Uprooted root-ball + fractured log)
# =============================================================================

def build_fallen_nurselog_8m(
    col: bpy.types.Collection,
    mat_bark: bpy.types.Material,
    mat_foliage: bpy.types.Material,
    seed: int = 840800,
) -> tuple[bpy.types.Object, bpy.types.Object]:
    rng = random.Random(seed)
    bark_b = TreeMeshBuilder("FallenNurseLog8m_Bark_Pine_LOD0", mat_bark)
    fol_b = TreeMeshBuilder("FallenNurseLog8m_Foliage_LOD0", mat_foliage)

    # Horizontal windthrow trunk running along +X from x = -1.1m (root plate) to x = +7.0m (splintered snap)
    x_levels = [-1.10, -0.72, -0.35, 0.10, 0.75, 1.45, 2.25, 3.10, 3.95, 4.80, 5.65, 6.40, 7.00]
    ring_segs = 16
    buttress_angles = [i * (2.0 * math.pi / 6.0) + rng.uniform(-0.2, 0.2) for i in range(6)]
    rings: list[list[int]] = []

    def log_center(x: float) -> Vector:
        t = clamp01((x + 1.1) / 8.05)
        y = 0.22 * math.sin(t * math.pi * 1.45) - 0.08 * t
        # Rests heavily into snow: root end lifted slightly by root ball, mid/tip settled low at z ~0.24..0.34m
        z = 0.44 * (1.0 - t) + 0.21 * t + 0.07 * math.sin(t * math.pi)
        return Vector((x, y, z))

    for xi, x in enumerate(x_levels):
        t = clamp01((x + 1.1) / 8.05)
        c = log_center(x)
        r_base = 0.34 * ((1.0 - t) ** 0.55) + 0.12
        ring: list[int] = []
        for s in range(ring_segs + 1):
            u_f = s / ring_segs
            a = u_f * 2.0 * math.pi
            lobe = 0.0
            if x < 0.35:
                fw = ((0.35 - x) / 1.45) ** 1.8
                for ba in buttress_angles:
                    da = math.atan2(math.sin(a - ba), math.cos(a - ba))
                    lobe = max(lobe, math.exp(-(da * da) / 0.14) * 0.48 * fw)
            # Splintered jagged break on +X tip
            x_jit = rng.uniform(-0.18, 0.24) if xi == len(x_levels) - 1 else 0.0
            r = r_base + lobe + 0.015 * math.sin(a * 4.0 + x * 1.4)
            pos = Vector((c.x + x_jit, c.y + math.cos(a) * r, c.z + math.sin(a) * r))
            # Top ridge gets high AO (catches snow_amount drift pockets!), underside resting on snow is dark
            ao_v = clamp01(0.32 + 0.58 * (0.5 + 0.5 * math.sin(a)))
            ring.append(bark_b.add_vert(pos, (u_f * 2.0, (x + 1.1) * 0.48), (0.0, 0.0, 0.5, ao_v)))
        rings.append(ring)

    for ri in range(len(rings) - 1):
        r0, r1 = rings[ri], rings[ri + 1]
        for s in range(ring_segs):
            # Outward CCW winding along +X cylinder (top ridge normal = +Z -> upward snow drift on log crest!)
            bark_b.add_quad(r0[s], r0[s + 1], r1[s + 1], r1[s])

    # Cap splintered +X end cleanly with outward normal & non-degenerate polar UVs
    end_c = log_center(x_levels[-1]) + Vector((0.18, 0.0, 0.0))
    end_center_idx = bark_b.add_vert(end_c, (0.5, 0.5), (0.0, 0.0, 0.5, 0.65))
    end_ring = rings[-1]
    for s in range(ring_segs):
        bark_b.add_tri(end_ring[s], end_ring[s + 1], end_center_idx)

    # Cap vertical uprooted root-ball disk backing on -X end (outward -X normal)
    back_c = log_center(x_levels[0]) + Vector((-0.34, 0.0, 0.06))
    back_idx = bark_b.add_vert(back_c, (0.5, 0.5), (0.0, 0.0, 0.5, 0.34))
    first_ring = rings[0]
    for s in range(ring_segs):
        bark_b.add_tri(first_ring[s + 1], first_ring[s], back_idx)

    # 14 torn gnarled roots + tangled secondary root tendrils radiating off the vertical uprooted root-ball disk!
    root_origin = log_center(-1.02)
    for ri in range(14):
        ang = ri * (2.0 * math.pi / 14.0) + rng.uniform(-0.16, 0.16)
        r_len = rng.uniform(0.78, 1.42)
        dir_y = math.cos(ang)
        dir_z = math.sin(ang)
        pts: list[Vector] = []
        rads: list[float] = []
        for k in range(5):
            kt = k / 4.0
            rx = root_origin.x - 0.18 * kt - 0.22 * (kt ** 1.8) + rng.uniform(-0.08, 0.08) * kt
            ry = root_origin.y + dir_y * (0.28 + r_len * kt) + rng.uniform(-0.06, 0.06) * kt
            rz = max(-0.16, root_origin.z + dir_z * (0.28 + r_len * kt) + 0.14 * math.sin(kt * math.pi))
            pts.append(Vector((rx, ry, rz)))
            rads.append(max(0.012, 0.098 * (1.0 - 0.82 * kt)))
        add_general_tube(bark_b, pts, rads, 4.0, [0.0] * 5, 0.5, [0.38, 0.46, 0.58, 0.72, 0.80], sides=6, sway_scale=0.0)
        if ri % 2 == 0:
            sub_orig = pts[2]
            s_ang = ang + rng.uniform(-0.45, 0.45)
            s_pts = [
                sub_orig,
                sub_orig + Vector((-0.14, math.cos(s_ang) * 0.34, max(-0.16 - sub_orig.z, math.sin(s_ang) * 0.32))),
                sub_orig + Vector((-0.28, math.cos(s_ang) * 0.62, max(-0.16 - sub_orig.z, math.sin(s_ang) * 0.58))),
            ]
            add_general_tube(bark_b, s_pts, [0.042, 0.024, 0.008], 4.0, [0.0, 0.0, 0.0], 0.5, [0.50, 0.65, 0.80], sides=5, sway_scale=0.0)

    # 8 gnarled short broken deadwood branch stubs along the fallen trunk (authentic thick snapped stubs, not spikes)
    for si in range(8):
        sx = 0.85 + si * 0.72 + rng.uniform(-0.15, 0.15)
        sc = log_center(sx)
        side_y = 1.0 if (si % 2 == 0) else -1.0
        s_len = rng.uniform(0.32, 0.62)
        dy_d = side_y * rng.uniform(0.65, 0.92)
        dz_d = rng.uniform(0.18, 0.58)
        pts = [
            sc + Vector((0.0, side_y * 0.16, 0.06)),
            sc + Vector((0.16, side_y * 0.16 + dy_d * s_len * 0.5, 0.06 + dz_d * s_len * 0.5)),
            sc + Vector((0.30, side_y * 0.16 + dy_d * s_len, 0.06 + dz_d * s_len * 0.85)),
        ]
        add_general_tube(bark_b, pts, [0.065, 0.044, 0.022], 4.0, [0.0, 0.0, 0.0], 0.5, [0.46, 0.65, 0.82], sides=5, sway_scale=0.0)

    # Sparse frozen sedge & alder tufts hugging sheltered sides of the fallen nurse log (Tile (1,1))
    tuft_spots = [(0.4, 0.42), (1.8, -0.38), (3.4, 0.36), (5.1, -0.32)]
    for ti, (tx, ty) in enumerate(tuft_spots):
        tc = log_center(tx)
        base = Vector((tc.x, tc.y + ty, -0.02))
        for ci in range(2):
            az = (math.pi * 0.5 if ty > 0 else -math.pi * 0.5) + (ci * 2 - 1) * 0.55 + rng.uniform(-0.2, 0.2)
            fwd = Vector((math.cos(az) * 0.55, math.sin(az) * 0.55, 0.84)).normalized()
            add_cambered_bough_card(
                fol_b, base, fwd, rng.uniform(0.62, 0.88), rng.uniform(0.68, 0.92),
                0.12, 0.06, rng.uniform(-0.4, 0.4), 2.5,
                0.0, 0.55, rng.random(), 0.42, 0.90, long_segs=1, flip_u=(ci % 2 == 1), tile=(1, 1), sway_scale=0.18,
            )

    def log_tuft_spine(z: float) -> tuple[Vector, float]:
        return Vector((2.5, 0.0, 0.0)), clamp01(z / 1.0)

    bark_obj = bark_b.to_object(col)
    fol_obj = fol_b.to_object(col, spherize_spine_fn=log_tuft_spine)
    finalize_mesh_objects([bark_obj, fol_obj])
    return bark_obj, fol_obj


# =============================================================================
# ASSET #8 — taiga_roadside_brush_cluster (Variants a & b, Tile (1,1))
# =============================================================================

def build_roadside_brush_cluster(
    col: bpy.types.Collection,
    mat_bark: bpy.types.Material,
    mat_foliage: bpy.types.Material,
    variant: str,
    seed: int,
) -> tuple[bpy.types.Object, bpy.types.Object]:
    rng = random.Random(seed)
    is_tall = (variant == "a")
    h_ref = 1.65 if is_tall else 1.15
    bark_b = TreeMeshBuilder(f"RoadsideBrush_{variant}_Bark_Deadwood_LOD0", mat_bark)
    fol_b = TreeMeshBuilder(f"RoadsideBrush_{variant}_Foliage_LOD0", mat_foliage)

    # 6-7 subtle woody central alder stems anchored in snow
    n_stems = 7 if is_tall else 6
    for si in range(n_stems):
        az = si * (2.0 * math.pi / n_stems) + rng.uniform(-0.35, 0.35)
        slen = rng.uniform(0.95, 1.45) if is_tall else rng.uniform(0.65, 0.98)
        lean = rng.uniform(0.28, 0.55) if is_tall else rng.uniform(0.55, 0.85)
        p0 = Vector((math.cos(az) * 0.06, math.sin(az) * 0.06, -0.08))
        p1 = p0 + Vector((math.cos(az) * slen * lean * 0.45, math.sin(az) * slen * lean * 0.45, slen * 0.55))
        p2 = p0 + Vector((math.cos(az) * slen * lean, math.sin(az) * slen * lean, slen * (0.95 if is_tall else 0.72)))
        add_general_tube(
            bark_b, [p0, p1, p2], [0.018, 0.011, 0.004], h_ref,
            [0.0, 0.25, 0.55], rng.random(), [0.36, 0.62, 0.86], sides=4, sway_scale=0.35,
        )

    # Intersecting arched alder + frozen sedge cards (Tile (1,1)) forming volumetric ditch thicket (~300-350 tris)
    n_cards = 22 if is_tall else 20
    for ci in range(n_cards):
        is_inner = ci < (n_cards // 2)
        az = ci * 2.39996 + rng.uniform(-0.22, 0.22)
        r_off = rng.uniform(0.02, 0.22) if is_inner else rng.uniform(0.18, 0.48)
        orig = Vector((math.cos(az) * r_off, math.sin(az) * r_off, -0.05))
        if is_tall:
            pitch = rng.uniform(0.68, 0.94) if is_inner else rng.uniform(0.36, 0.66)
            c_len = rng.uniform(1.05, 1.58) if is_inner else rng.uniform(0.82, 1.22)
            c_w = c_len * rng.uniform(0.76, 1.02)
        else:
            pitch = rng.uniform(0.42, 0.72) if is_inner else rng.uniform(0.20, 0.48)
            c_len = rng.uniform(0.82, 1.18)
            c_w = c_len * rng.uniform(0.92, 1.18)
        horiz = math.sqrt(max(0.04, 1.0 - pitch * pitch))
        fwd = Vector((math.cos(az) * horiz, math.sin(az) * horiz, pitch)).normalized()
        add_cambered_bough_card(
            fol_b, orig, fwd, c_len, c_w, c_w * 0.14, c_len * 0.10,
            rng.uniform(-0.55, 0.55), h_ref,
            0.0, 0.85, rng.random(),
            0.34 if is_inner else 0.44, 0.94,
            long_segs=2, flip_u=(ci % 2 == 1), tile=(1, 1), sway_scale=0.38,
        )

    def brush_dome_spine(z: float) -> tuple[Vector, float]:
        return Vector((0.0, 0.0, 0.0)), clamp01(z / h_ref)

    bark_obj = bark_b.to_object(col)
    fol_obj = fol_b.to_object(col, spherize_spine_fn=brush_dome_spine)
    finalize_mesh_objects([bark_obj, fol_obj])
    return bark_obj, fol_obj


# =============================================================================
# ASSET #9 — taiga_granite_boulder_kit (Variants a & b, Poly Haven tiger_rock)
# =============================================================================

def build_granite_boulder(
    col: bpy.types.Collection,
    mat_rock: bpy.types.Material,
    variant: str,
    seed: int,
) -> bpy.types.Object:
    """Sculpted craggy glacial granite outcrop with planar fractures, buried skirt, and distortion-free box UVs."""
    rng = random.Random(seed)
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=3, radius=1.0)

    # Distinct glacial silhouette per variant
    if variant == "a":
        # Broad low glacially split Siberian granite outcrop (~2.7m x 2.0m x 1.45m)
        scale_v = Vector((1.42, 1.08, 0.82))
        z_lift = 0.44
        planes: list[tuple[Vector, float, float]] = []
        for _ in range(11):
            n = Vector((rng.uniform(-1.0, 1.0), rng.uniform(-1.0, 1.0), rng.uniform(-0.35, 1.0))).normalized()
            d = rng.uniform(0.56, 0.88)
            strength = rng.uniform(0.32, 0.62)
            planes.append((n, d, strength))
    else:
        # Angular craggy fractured glacial monolith boulder with sharp cleavage facets & stepped snow ledge!
        scale_v = Vector((1.16, 0.86, 1.18))
        z_lift = 0.56
        planes = [
            (Vector((0.18, 0.12, 0.97)).normalized(), 0.54, 0.88),   # Slanted glacial top shelf
            (Vector((0.88, 0.34, 0.32)).normalized(), 0.46, 0.82),   # Sharp east cleavage face
            (Vector((-0.82, 0.48, 0.30)).normalized(), 0.48, 0.84),  # Sharp west fracture plane
            (Vector((0.25, -0.92, 0.28)).normalized(), 0.45, 0.80),  # Front chiselled cliff face
            (Vector((-0.30, 0.88, 0.36)).normalized(), 0.48, 0.78),  # Rear undercut face
            (Vector((-0.55, -0.58, 0.60)).normalized(), 0.50, 0.76), # Shoulder bevel
            (Vector((0.62, -0.45, 0.64)).normalized(), 0.52, 0.76),  # Stepped upper facet
            (Vector((0.05, 0.65, 0.75)).normalized(), 0.56, 0.72),   # Back ridge cleave
        ]

    phase_a = rng.uniform(0.0, 6.28)
    phase_b = rng.uniform(0.0, 6.28)

    for v in bm.verts:
        p = v.co.copy()
        # Multi-plane glacial faceting (chisels sharp natural granite cleavage faces!)
        for n, d, st in planes:
            proj = p.dot(n)
            if proj > d:
                p -= n * ((proj - d) * st)
        # Ridged crystalline fracture detail
        ridge = abs(math.sin(p.x * 3.7 + phase_a) * math.cos(p.y * 4.1 + phase_b) + 0.5 * math.sin(p.z * 5.2))
        p *= (0.90 + 0.16 * ridge)
        # Apply outcrop proportions & ground-embedded skirt (-0.26m so zero floating on slopes!)
        p.x *= scale_v.x
        p.y *= scale_v.y
        p.z = p.z * scale_v.z + z_lift
        if p.z < -0.26:
            p.z = -0.26 + (p.z + 0.26) * 0.15
        v.co = p

    # Mild decimation via edge collapse if needed? Subdiv 3 icosphere = 1,280 tris -> too high!
    # Wait: target is ~350-550 tris! Use bmesh.ops.dissolve_degenerate + exact subdiv or custom UV-sphere/subdiv-2 + bevel!
    bm.free()

    # Build clean ~420-500 tri sculpted granite boulder directly on a 16x13 sculpted grid or subdiv-2+bevel!
    # Actually: icosphere subdiv=2 has 320 tris; subdiv=3 has 1,280 tris.
    # Let's build an angular 20x12 sculpted geological cage (20*11*2 = 440 tris exact!) with smooth welded poles!
    rock_b = TreeMeshBuilder(f"GraniteBoulder_{variant}_Rock_Granite_LOD0", mat_rock)
    lat_steps = 11 if variant == "a" else 10
    lon_steps = 20 if variant == "a" else 19

    def eval_rock_pos(theta: float, phi: float) -> Vector:
        # theta in [0, pi] (south to north pole), phi in [0, 2pi]
        p = Vector((math.sin(theta) * math.cos(phi), math.sin(theta) * math.sin(phi), -math.cos(theta)))
        for n, d, st in planes:
            proj = p.dot(n)
            if proj > d:
                p -= n * ((proj - d) * st)
        # Crisp angular granite fracture ridges + stepped horizontal bedding
        r1 = abs(math.sin(p.x * 3.8 + phase_a) * math.cos(p.y * 4.2 + phase_b))
        r2 = math.sin(p.z * 6.5 + p.x * 2.5) * 0.055
        p *= (0.90 + 0.15 * r1 + r2)
        p.x *= scale_v.x
        p.y *= scale_v.y
        p.z = p.z * scale_v.z + z_lift
        if p.z < -0.24:
            p.z = -0.24
        return p

    # Pre-sample positions & compute per-face box-projected UVs (every face gets crisp distortion-free UVs & valid tangents!)
    grid_pts: list[list[Vector]] = []
    for i in range(lat_steps + 1):
        theta = 0.06 + (math.pi - 0.12) * (i / lat_steps)
        row: list[Vector] = []
        for j in range(lon_steps):
            phi = (2.0 * math.pi * j) / lon_steps
            row.append(eval_rock_pos(theta, phi))
        grid_pts.append(row)

    south_pole = eval_rock_pos(0.0, 0.0)
    north_pole = eval_rock_pos(math.pi, 0.0)
    uv_scale = 0.42

    def box_uv(pos: Vector, nrm: Vector) -> tuple[float, float]:
        ax, ay, az = abs(nrm.x), abs(nrm.y), abs(nrm.z)
        if az >= ax and az >= ay:
            return (pos.x * uv_scale, pos.y * uv_scale)
        if ax >= ay:
            return (pos.y * uv_scale, pos.z * uv_scale)
        return (pos.x * uv_scale, pos.z * uv_scale)

    def rock_ao(pos: Vector, nrm: Vector) -> float:
        h_ao = clamp01((pos.z + 0.25) / 1.45)
        return clamp01(0.32 + 0.42 * h_ao + 0.26 * max(0.0, nrm.z))

    def emit_rock_tri(p0: Vector, p1: Vector, p2: Vector) -> None:
        fn = (p1 - p0).cross(p2 - p0)
        if fn.length < 1e-7:
            return
        fn.normalize()
        # Slight per-vertex AO + box-projected non-degenerate UVs
        i0 = rock_b.add_vert(p0, box_uv(p0, fn), (0.0, 0.0, 0.5, rock_ao(p0, fn)))
        i1 = rock_b.add_vert(p1, box_uv(p1, fn), (0.0, 0.0, 0.5, rock_ao(p1, fn)))
        i2 = rock_b.add_vert(p2, box_uv(p2, fn), (0.0, 0.0, 0.5, rock_ao(p2, fn)))
        rock_b.add_tri(i0, i1, i2)

    # Emit quads as triangles with welded-position smooth normals blended with glacial facet crispness
    for i in range(lat_steps):
        for j in range(lon_steps):
            jn = (j + 1) % lon_steps
            p00 = grid_pts[i][j]
            p01 = grid_pts[i][jn]
            p11 = grid_pts[i + 1][jn]
            p10 = grid_pts[i + 1][j]
            emit_rock_tri(p00, p01, p11)
            emit_rock_tri(p00, p11, p10)

    # Cap south & north poles cleanly
    for j in range(lon_steps):
        jn = (j + 1) % lon_steps
        emit_rock_tri(south_pole, grid_pts[0][jn], grid_pts[0][j])
        emit_rock_tri(grid_pts[-1][j], grid_pts[-1][jn], north_pole)

    obj = rock_b.to_object(col)
    # Merge by distance to weld smooth shading edges cleanly? Wait: box UV seams stay intact if we compute weighted normals by position!
    # Compute smooth-creased vertex normals across identical spatial positions (sharp fracture bevels at > 48 deg, smooth inside planes!)
    me = obj.data
    pos_map: dict[tuple[int, int, int], list[int]] = {}
    for vi, v in enumerate(me.vertices):
        key = (round(v.co.x * 1000), round(v.co.y * 1000), round(v.co.z * 1000))
        pos_map.setdefault(key, []).append(vi)

    v_faces: dict[int, list[Vector]] = {}
    for poly in me.polygons:
        fn = Vector(poly.normal)
        for li in poly.loop_indices:
            v_faces.setdefault(me.loops[li].vertex_index, []).append(fn)

    loop_nrms: list[tuple[float, float, float]] = []
    cos_crease = math.cos(math.radians(46.0))
    for poly in me.polygons:
        p_nrm = Vector(poly.normal)
        for li in poly.loop_indices:
            vi = me.loops[li].vertex_index
            vco = me.vertices[vi].co
            key = (round(vco.x * 1000), round(vco.y * 1000), round(vco.z * 1000))
            acc_n = Vector((0.0, 0.0, 0.0))
            for n_vi in pos_map[key]:
                for fn in v_faces.get(n_vi, []):
                    if fn.dot(p_nrm) >= cos_crease:
                        acc_n += fn
            if acc_n.length < 1e-6:
                acc_n = p_nrm
            else:
                acc_n.normalize()
            loop_nrms.append((acc_n.x, acc_n.y, acc_n.z))
    me.normals_split_custom_set(loop_nrms)
    finalize_mesh_objects([obj])
    return obj


# =============================================================================
# ASSET #10 — taiga_cut_stump_kit (Variants a & b, Poly Haven pine_bark)
# =============================================================================

def build_cut_stump(
    col: bpy.types.Collection,
    mat_bark: bpy.types.Material,
    variant: str,
    seed: int,
) -> bpy.types.Object:
    """Splintered felled logging stump with 5 flared root buttresses and beveled/jagged cut top."""
    rng = random.Random(seed)
    stump_b = TreeMeshBuilder(f"CutStump_{variant}_Bark_Pine_LOD0", mat_bark)

    is_sawcut = (variant == "a")
    h_stump = 0.86 if is_sawcut else 1.15
    r_base = 0.36 if is_sawcut else 0.28
    ring_segs = 18
    buttress_angles = [i * (2.0 * math.pi / 5.0) + rng.uniform(-0.22, 0.22) for i in range(5)]
    z_fracs = [-0.26, -0.06, 0.12, 0.34, 0.60, 0.84, 1.0]

    rings: list[list[int]] = []
    top_rim_pts: list[Vector] = []
    for zi, zf in enumerate(z_fracs):
        z_nom = zf * h_stump
        ring: list[int] = []
        for s in range(ring_segs + 1):
            u_f = s / ring_segs
            a = u_f * 2.0 * math.pi
            lobe = 0.0
            if zf < 0.72:
                fw = ((0.72 - zf) / 0.98) ** 1.9
                for ba in buttress_angles:
                    da = math.atan2(math.sin(a - ba), math.cos(a - ba))
                    lobe = max(lobe, math.exp(-(da * da) / 0.16) * (0.34 if is_sawcut else 0.26) * fw)
            r = r_base * (1.0 - 0.12 * max(0.0, zf)) + lobe + 0.012 * math.sin(a * 5.0)
            # Jagged top profile: variant A has a chainsaw felling cut + hinge splinter lip; variant B has jagged storm-snap spikes
            z_cur = z_nom
            if zi == len(z_fracs) - 1:
                if is_sawcut:
                    hinge = max(0.0, math.cos(a - 0.4)) ** 4.0 * 0.16
                    z_cur = h_stump + 0.04 * math.sin(a) + hinge
                else:
                    spike = (0.28 * abs(math.sin(a * 2.5 + 0.5)) + 0.16 * max(0.0, math.cos(a * 4.0)))
                    z_cur = h_stump * 0.82 + spike
            pos = Vector((math.cos(a) * r, math.sin(a) * r, z_cur))
            if zi == len(z_fracs) - 1 and s < ring_segs:
                top_rim_pts.append(pos)
            ao_v = clamp01(0.30 + 0.50 * max(0.0, zf) + 0.15 * clamp01(lobe * 4.0))
            ring.append(stump_b.add_vert(pos, (u_f * 2.0, z_cur * 0.65), (0.0, 0.0, 0.5, ao_v)))
        rings.append(ring)

    for ri in range(len(rings) - 1):
        r0, r1 = rings[ri], rings[ri + 1]
        for s in range(ring_segs):
            stump_b.add_quad(r0[s], r0[s + 1], r1[s + 1], r1[s])

    # Beveled inner cut wood rim + recessed heartwood center with crisp polar UVs (catches snow cleanly!)
    inner_ring: list[int] = []
    outer_top_ring: list[int] = []
    for s in range(ring_segs):
        p_out = top_rim_pts[s]
        a = (s / ring_segs) * 2.0 * math.pi
        uv_out = (0.5 + 0.44 * math.cos(a), 0.5 + 0.44 * math.sin(a))
        uv_in = (0.5 + 0.24 * math.cos(a), 0.5 + 0.24 * math.sin(a))
        p_in = Vector((p_out.x * 0.58, p_out.y * 0.58, p_out.z - (0.015 if is_sawcut else 0.045)))
        outer_top_ring.append(stump_b.add_vert(p_out, uv_out, (0.0, 0.0, 0.5, 0.88)))
        inner_ring.append(stump_b.add_vert(p_in, uv_in, (0.0, 0.0, 0.5, 0.94)))

    center_z = (sum(p.z for p in top_rim_pts) / len(top_rim_pts)) + (0.015 if is_sawcut else -0.05)
    c_idx = stump_b.add_vert(Vector((0.0, 0.0, center_z)), (0.5, 0.5), (0.0, 0.0, 0.5, 0.96))
    for s in range(ring_segs):
        sn = (s + 1) % ring_segs
        stump_b.add_quad(outer_top_ring[s], outer_top_ring[sn], inner_ring[sn], inner_ring[s])
        stump_b.add_tri(inner_ring[s], inner_ring[sn], c_idx)

    obj = stump_b.to_object(col)
    finalize_mesh_objects([obj])
    return obj


# =============================================================================
# SHARED MULTI-SPECIES 2048x2048 LOD2 IMPOSTOR BAKER (5 SPECIES x 4 VIEWS)
# =============================================================================

def make_species_impostor_bake_materials(
    atlas_alb_path: Path,
    atlas_nrm_path: Path,
    atlas_arm_path: Path,
    bark_kind: str,
) -> dict[str, tuple[bpy.types.Material, bpy.types.Material]]:
    """Build Albedo / NorGL / ARM bake material pairs tailored per tree species."""
    if bark_kind == "birch":
        bark_dir = BIRCH_BARK_DIR
        b_prefix = "japanese_sycamore"
    else:
        bark_dir = PINE_BARK_DIR
        b_prefix = "pine_bark"

    bark_diff = bark_dir / f"{b_prefix}_diff_2k.png"
    bark_nrm = bark_dir / f"{b_prefix}_nor_gl_2k.png"
    bark_arm = bark_dir / f"{b_prefix}_arm_2k.png"

    def load_img(p: Path, non_color: bool) -> bpy.types.Image:
        img = bpy.data.images.load(str(p), check_existing=True)
        img.colorspace_settings.name = "Non-Color" if non_color else "sRGB"
        return img

    img_bark_diff = load_img(bark_diff, False)
    img_bark_nrm = load_img(bark_nrm, True)
    img_bark_arm = load_img(bark_arm, True)
    img_fol_alb = load_img(atlas_alb_path, False)
    img_fol_nrm = load_img(atlas_nrm_path, True)
    img_fol_arm = load_img(atlas_arm_path, True)

    def build_pass_mat(name: str, pass_kind: str, is_foliage: bool) -> bpy.types.Material:
        mat = bpy.data.materials.new(name)
        mat.use_backface_culling = False
        nt = mat.node_tree
        nt.nodes.clear()
        out = nt.nodes.new("ShaderNodeOutputMaterial")
        em = nt.nodes.new("ShaderNodeEmission")
        col_attr = nt.nodes.new("ShaderNodeAttribute")
        col_attr.attribute_name = "Col"

        if pass_kind == "albedo":
            tex = nt.nodes.new("ShaderNodeTexImage")
            tex.image = img_fol_alb if is_foliage else img_bark_diff
            src_col = tex.outputs["Color"]

            if not is_foliage and bark_kind == "scots_pine":
                # Blend warm cinnamon upper crown bark above z = 5.5m to match taiga_bark_height.gdshader
                geo = nt.nodes.new("ShaderNodeNewGeometry")
                sep_z = nt.nodes.new("ShaderNodeSeparateXYZ")
                mr = nt.nodes.new("ShaderNodeMapRange")
                mr.inputs["From Min"].default_value = 5.0
                mr.inputs["From Max"].default_value = 9.5
                mr.inputs["To Min"].default_value = 0.0
                mr.inputs["To Max"].default_value = 0.72
                mix_up = nt.nodes.new("ShaderNodeMix")
                mix_up.data_type = "RGBA"
                mix_up.blend_type = "MIX"
                mix_up.inputs["B"].default_value = (0.34, 0.16, 0.08, 1.0)
                nt.links.new(geo.outputs["Position"], sep_z.inputs["Vector"])
                nt.links.new(sep_z.outputs["Z"], mr.inputs["Value"])
                nt.links.new(mr.outputs["Result"], mix_up.inputs["Factor"])
                nt.links.new(src_col, mix_up.inputs["A"])
                src_col = mix_up.outputs["Result"]
            elif not is_foliage and bark_kind == "deadwood":
                # Bleached pale silver-grey dead snag wood
                mix_dw = nt.nodes.new("ShaderNodeMix")
                mix_dw.data_type = "RGBA"
                mix_dw.blend_type = "MIX"
                mix_dw.inputs["Factor"].default_value = 0.62
                mix_dw.inputs["B"].default_value = (0.34, 0.35, 0.36, 1.0)
                nt.links.new(src_col, mix_dw.inputs["A"])
                src_col = mix_dw.outputs["Result"]
            elif not is_foliage and bark_kind == "birch":
                # Bright silvery-white peeling birch bark matching LOD1 taiga_bark_height.gdshader
                mix_bi = nt.nodes.new("ShaderNodeMix")
                mix_bi.data_type = "RGBA"
                mix_bi.blend_type = "MIX"
                mix_bi.inputs["Factor"].default_value = 0.44
                mix_bi.inputs["B"].default_value = (0.88, 0.88, 0.86, 1.0)
                nt.links.new(src_col, mix_bi.inputs["A"])
                src_col = mix_bi.outputs["Result"]

            sep_ao = nt.nodes.new("ShaderNodeMath")
            sep_ao.operation = "MULTIPLY_ADD"
            sep_ao.inputs[1].default_value = 0.34
            sep_ao.inputs[2].default_value = 0.62
            mix_ao = nt.nodes.new("ShaderNodeMix")
            mix_ao.data_type = "RGBA"
            mix_ao.blend_type = "MULTIPLY"
            mix_ao.inputs["Factor"].default_value = 1.0
            nt.links.new(col_attr.outputs["Alpha"], sep_ao.inputs[0])
            nt.links.new(src_col, mix_ao.inputs["A"])
            nt.links.new(sep_ao.outputs["Value"], mix_ao.inputs["B"])
            nt.links.new(mix_ao.outputs["Result"], em.inputs["Color"])
        elif pass_kind == "nor_gl":
            geo = nt.nodes.new("ShaderNodeNewGeometry")
            nrm_map = nt.nodes.new("ShaderNodeNormalMap")
            tex_n = nt.nodes.new("ShaderNodeTexImage")
            tex_n.image = img_fol_nrm if is_foliage else img_bark_nrm
            nrm_map.inputs["Strength"].default_value = 0.85
            nt.links.new(tex_n.outputs["Color"], nrm_map.inputs["Color"])

            neg_n = nt.nodes.new("ShaderNodeVectorMath")
            neg_n.operation = "SCALE"
            neg_n.inputs["Scale"].default_value = -1.0
            mix_bf = nt.nodes.new("ShaderNodeMix")
            mix_bf.data_type = "VECTOR"
            nt.links.new(nrm_map.outputs["Normal"], neg_n.inputs[0])
            nt.links.new(geo.outputs["Backfacing"], mix_bf.inputs["Factor"])
            nt.links.new(nrm_map.outputs["Normal"], mix_bf.inputs["A"])
            nt.links.new(neg_n.outputs["Vector"], mix_bf.inputs["B"])

            vtrans = nt.nodes.new("ShaderNodeVectorTransform")
            vtrans.vector_type = "NORMAL"
            vtrans.convert_from = "WORLD"
            vtrans.convert_to = "CAMERA"
            nt.links.new(mix_bf.outputs["Result"], vtrans.inputs["Vector"])

            sep = nt.nodes.new("ShaderNodeSeparateXYZ")
            max_z = nt.nodes.new("ShaderNodeMath")
            max_z.operation = "MAXIMUM"
            max_z.inputs[1].default_value = 0.12
            boost_z = nt.nodes.new("ShaderNodeMath")
            boost_z.operation = "ADD"
            boost_z.inputs[1].default_value = 0.40
            comb = nt.nodes.new("ShaderNodeCombineXYZ")
            norm = nt.nodes.new("ShaderNodeVectorMath")
            norm.operation = "NORMALIZE"
            mad = nt.nodes.new("ShaderNodeVectorMath")
            mad.operation = "MULTIPLY_ADD"
            mad.inputs[1].default_value = (0.5, 0.5, 0.5)
            mad.inputs[2].default_value = (0.5, 0.5, 0.5)

            nt.links.new(vtrans.outputs["Vector"], sep.inputs["Vector"])
            nt.links.new(sep.outputs["X"], comb.inputs["X"])
            nt.links.new(sep.outputs["Y"], comb.inputs["Y"])
            nt.links.new(sep.outputs["Z"], max_z.inputs[0])
            nt.links.new(max_z.outputs["Value"], boost_z.inputs[0])
            nt.links.new(boost_z.outputs["Value"], comb.inputs["Z"])
            nt.links.new(comb.outputs["Vector"], norm.inputs[0])
            nt.links.new(norm.outputs["Vector"], mad.inputs[0])
            nt.links.new(mad.outputs["Vector"], em.inputs["Color"])
        else:
            tex_a = nt.nodes.new("ShaderNodeTexImage")
            tex_a.image = img_fol_arm if is_foliage else img_bark_arm
            sep_c = nt.nodes.new("ShaderNodeSeparateColor")
            mul_ao = nt.nodes.new("ShaderNodeMath")
            mul_ao.operation = "MULTIPLY"
            comb = nt.nodes.new("ShaderNodeCombineColor")
            nt.links.new(tex_a.outputs["Color"], sep_c.inputs["Color"])
            nt.links.new(sep_c.outputs["Red"], mul_ao.inputs[0])
            nt.links.new(col_attr.outputs["Alpha"], mul_ao.inputs[1])
            nt.links.new(mul_ao.outputs["Value"], comb.inputs["Red"])
            nt.links.new(sep_c.outputs["Green"], comb.inputs["Green"])
            if is_foliage:
                nt.links.new(sep_c.outputs["Blue"], comb.inputs["Blue"])
            else:
                comb.inputs["Blue"].default_value = 0.04
            nt.links.new(comb.outputs["Color"], em.inputs["Color"])

        if is_foliage:
            tex_alpha = nt.nodes.new("ShaderNodeTexImage")
            tex_alpha.image = img_fol_alb
            gt = nt.nodes.new("ShaderNodeMath")
            gt.operation = "GREATER_THAN"
            gt.inputs[1].default_value = 0.36
            transp = nt.nodes.new("ShaderNodeBsdfTransparent")
            mix_s = nt.nodes.new("ShaderNodeMixShader")
            nt.links.new(tex_alpha.outputs["Alpha"], gt.inputs[0])
            nt.links.new(gt.outputs["Value"], mix_s.inputs["Fac"])
            nt.links.new(transp.outputs["BSDF"], mix_s.inputs[1])
            nt.links.new(em.outputs["Emission"], mix_s.inputs[2])
            nt.links.new(mix_s.outputs["Shader"], out.inputs["Surface"])
        else:
            nt.links.new(em.outputs["Emission"], out.inputs["Surface"])
        return mat

    return {
        "albedo": (build_pass_mat(f"ImpBake_{bark_kind}_Bark_Alb", "albedo", False), build_pass_mat(f"ImpBake_{bark_kind}_Fol_Alb", "albedo", True)),
        "nor_gl": (build_pass_mat(f"ImpBake_{bark_kind}_Bark_Nrm", "nor_gl", False), build_pass_mat(f"ImpBake_{bark_kind}_Fol_Nrm", "nor_gl", True)),
        "arm": (build_pass_mat(f"ImpBake_{bark_kind}_Bark_ARM", "arm", False), build_pass_mat(f"ImpBake_{bark_kind}_Fol_ARM", "arm", True)),
    }


def bake_species_into_impostor_atlas(
    bark_obj: bpy.types.Object,
    fol_obj: bpy.types.Object,
    atlas_alb: Path,
    atlas_nrm: Path,
    atlas_arm: Path,
    bark_kind: str,
    card_h: float,
    center_z: float,
    slot_col: int,
    slot_row: int,
    comp_alb: np.ndarray,
    comp_nrm: np.ndarray,
    comp_arm: np.ndarray,
) -> float:
    """Render 4 orthographic views (0/45/90/135 deg) of a species LOD0 with per-view edge dilation into shared 2048x2048 atlas."""
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_EEVEE"
    scene.render.film_transparent = True
    scene.render.image_settings.file_format = "PNG"
    scene.render.image_settings.color_mode = "RGBA"
    scene.render.image_settings.color_depth = "8"
    scene.render.resolution_x = IMPOSTOR_VIEW_W
    scene.render.resolution_y = IMPOSTOR_VIEW_H
    if hasattr(scene.eevee, "taa_render_samples"):
        scene.eevee.taa_render_samples = 16

    card_w = card_h * (IMPOSTOR_VIEW_W / IMPOSTOR_VIEW_H)  # exact 1:2 aspect -> 1:1 world pixel aspect!

    cam_data = bpy.data.cameras.new("MultiImpOrthoCam")
    cam_data.type = "ORTHO"
    cam_data.ortho_scale = card_h
    cam_data.clip_start = 0.5
    cam_data.clip_end = 90.0
    cam_obj = bpy.data.objects.new("MultiImpOrthoCam", cam_data)
    scene.collection.objects.link(cam_obj)
    scene.camera = cam_obj

    orig_bark_mat = bark_obj.data.materials[0]
    orig_fol_mat = fol_obj.data.materials[0]
    bake_mats = make_species_impostor_bake_materials(atlas_alb, atlas_nrm, atlas_arm, bark_kind)
    tmp_shot = OUT_DIR / "_tmp_imp_view.png"

    for vi, az_deg in enumerate((0.0, 45.0, 90.0, 135.0)):
        th = math.radians(az_deg)
        dist = 26.0
        cam_obj.location = (math.sin(th) * dist, -math.cos(th) * dist, center_z)
        cam_obj.rotation_euler = (math.pi * 0.5, 0.0, th)

        view_tiles: dict[str, np.ndarray] = {}
        for pass_kind, is_raw in (("albedo", False), ("nor_gl", True), ("arm", True)):
            mb, mf = bake_mats[pass_kind]
            bark_obj.data.materials[0] = mb
            fol_obj.data.materials[0] = mf
            scene.view_settings.view_transform = "Raw" if is_raw else "Standard"
            scene.view_settings.look = "None"
            scene.render.filepath = str(tmp_shot)
            bpy.ops.render.render(write_still=True)
            view_tiles[pass_kind] = load_png_as_float_array(tmp_shot, non_color=is_raw)

        # Dilate EACH 256x512 view independently before compositing -> ZERO cross-cell bleeding!
        v_alpha = view_tiles["albedo"][..., 3].copy()
        v_alb = dilate_rgb_with_alpha(view_tiles["albedo"], v_alpha, passes=6, fallback_rgb=None)
        v_nrm = dilate_rgb_with_alpha(view_tiles["nor_gl"][..., :3], v_alpha, passes=6, fallback_rgb=(0.5, 0.5, 1.0))
        v_arm = dilate_rgb_with_alpha(view_tiles["arm"][..., :3], v_alpha, passes=6, fallback_rgb=(0.70, 0.72, 0.50))

        dst_x = slot_col * (IMPOSTOR_VIEW_W * 4) + vi * IMPOSTOR_VIEW_W
        dst_y = slot_row * IMPOSTOR_VIEW_H
        comp_alb[dst_y:dst_y + IMPOSTOR_VIEW_H, dst_x:dst_x + IMPOSTOR_VIEW_W, :] = v_alb
        comp_nrm[dst_y:dst_y + IMPOSTOR_VIEW_H, dst_x:dst_x + IMPOSTOR_VIEW_W, :] = v_nrm
        comp_arm[dst_y:dst_y + IMPOSTOR_VIEW_H, dst_x:dst_x + IMPOSTOR_VIEW_W, :] = v_arm

    if tmp_shot.exists():
        tmp_shot.unlink()

    bark_obj.data.materials[0] = orig_bark_mat
    fol_obj.data.materials[0] = orig_fol_mat
    bpy.data.objects.remove(cam_obj, do_unlink=True)
    return card_w


def build_species_lod2_impostor(
    col: bpy.types.Collection,
    name: str,
    mat_impostor: bpy.types.Material,
    card_w: float,
    card_h: float,
    center_z: float,
    tree_h: float,
    slot_col: int,
    slot_row: int,
) -> bpy.types.Object:
    """Build 16-tri 4-plane crossed-card impostor mapped to exact slot (slot_col, slot_row) of 2048x2048 impostor atlas."""
    imp_b = TreeMeshBuilder(name, mat_impostor)
    z0 = center_z - card_h * 0.5
    z1 = center_z + card_h * 0.5
    z_mid = (z0 + z1) * 0.5
    hw = card_w * 0.5

    pad_u = 2.0 / IMPOSTOR_W
    pad_v = 2.0 / IMPOSTOR_H
    v_slot_0 = (slot_row * IMPOSTOR_VIEW_H) / IMPOSTOR_H + pad_v
    v_slot_1 = ((slot_row + 1) * IMPOSTOR_VIEW_H) / IMPOSTOR_H - pad_v
    v_slot_mid = 0.5 * (v_slot_0 + v_slot_1)

    for idx, az_deg in enumerate((0.0, 45.0, 90.0, 135.0)):
        th = math.radians(az_deg)
        right = Vector((math.cos(th), math.sin(th), 0.0))
        front = Vector((math.sin(th), -math.cos(th), 0.0))

        u0 = (slot_col * (IMPOSTOR_VIEW_W * 4) + idx * IMPOSTOR_VIEW_W) / IMPOSTOR_W + pad_u
        u1 = (slot_col * (IMPOSTOR_VIEW_W * 4) + (idx + 1) * IMPOSTOR_VIEW_W) / IMPOSTOR_W - pad_u

        z_rows = [(z0, v_slot_0), (z_mid, v_slot_mid), (z1, v_slot_1)]
        row_ids: list[tuple[int, int]] = []
        for z, v_uv in z_rows:
            h_f = clamp01(z / max(tree_h, 0.1))
            sway_r = clamp01((max(z, 0.0) / max(tree_h, 0.1)) ** 1.4)
            g_imp = 0.22 * h_f
            ao_v = 0.68 + 0.30 * h_f
            pl = -right * hw + Vector((0.0, 0.0, z))
            pr = right * hw + Vector((0.0, 0.0, z))
            il = imp_b.add_vert(pl, (u0, v_uv), (sway_r, g_imp, 0.5, ao_v), front)
            ir = imp_b.add_vert(pr, (u1, v_uv), (sway_r, g_imp, 0.5, ao_v), front)
            row_ids.append((il, ir))

        for r_i in range(2):
            l0, r0 = row_ids[r_i]
            l1, r1 = row_ids[r_i + 1]
            imp_b.add_quad(l0, r0, r1, l1)

    obj = imp_b.to_object(col, use_custom_normals=True, spherize_spine_fn=None)
    finalize_mesh_objects([obj])
    return obj


def export_selected_glb(objs: list[bpy.types.Object], out_path: Path) -> None:
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        o.hide_viewport = False
        o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]

    out_path.parent.mkdir(parents=True, exist_ok=True)
    bpy.ops.export_scene.gltf(
        filepath=str(out_path),
        export_format="GLB",
        use_selection=True,
        export_yup=True,
        export_texcoords=True,
        export_normals=True,
        export_tangents=True,
        export_materials="EXPORT",
        export_vertex_color="ACTIVE",
    )


def verify_glb(glb_path: Path, min_tris: int, max_tris: int) -> dict[str, int]:
    with glb_path.open("rb") as f:
        magic, version, _total_len = struct.unpack("<III", f.read(12))
        if magic != 0x46546C67 or version != 2:
            raise RuntimeError(f"Invalid GLB header in {glb_path}")
        chunk_len, chunk_type = struct.unpack("<II", f.read(8))
        if chunk_type != 0x4E4F534A:
            raise RuntimeError(f"First GLB chunk is not JSON in {glb_path}")
        gltf = json.loads(f.read(chunk_len).decode("utf-8"))

    accessors = gltf.get("accessors", [])
    missing_uv = 0
    missing_tan = 0
    missing_col = 0
    total_tris = 0
    prims = 0
    for mesh in gltf.get("meshes", []):
        for prim in mesh.get("primitives", []):
            prims += 1
            attrs = prim.get("attributes", {})
            if "TEXCOORD_0" not in attrs:
                missing_uv += 1
            if "TANGENT" not in attrs:
                missing_tan += 1
            if "COLOR_0" not in attrs:
                missing_col += 1
            idx_acc = prim.get("indices")
            if idx_acc is not None:
                total_tris += int(accessors[idx_acc]["count"]) // 3
            else:
                pos_acc = attrs["POSITION"]
                total_tris += int(accessors[pos_acc]["count"]) // 3

    double_sided = sum(1 for m in gltf.get("materials", []) if m.get("doubleSided", False))
    stats = {
        "prims": prims,
        "tris": total_tris,
        "missing_uv": missing_uv,
        "missing_tan": missing_tan,
        "missing_col": missing_col,
        "doubleSided": double_sided,
    }
    print(f"[TAIGA-FORGE] VERIFY {glb_path.name}: {stats}")
    if missing_uv != 0 or missing_tan != 0 or missing_col != 0 or double_sided != 0:
        raise RuntimeError(f"GLB validation failed for {glb_path.name}: {stats}")
    if not (min_tris <= total_tris <= max_tris):
        raise RuntimeError(f"Tri budget violation for {glb_path.name}: {total_tris} not in [{min_tris}, {max_tris}]")
    return stats


def run_stage_2_ecosystem_assets(atlas_alb: Path, atlas_nrm: Path, atlas_arm: Path) -> None:
    print("[TAIGA-FORGE] Stage 2: Forging all 10 Taiga Ecosystem Assets + Multi-Species 2048x2048 Impostor Atlas...")
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    col = bpy.data.collections.new("TaigaEcosystemV1")
    scene.collection.children.link(col)

    mat_pine = make_clean_export_material("mat_taiga_bark_pine", (0.24, 0.18, 0.13, 1.0), 0.88)
    mat_scots = make_clean_export_material("mat_taiga_bark_scotspine", (0.34, 0.20, 0.12, 1.0), 0.86)
    mat_birch = make_clean_export_material("mat_taiga_bark_birch", (0.72, 0.72, 0.70, 1.0), 0.78)
    mat_dead = make_clean_export_material("mat_taiga_bark_deadwood", (0.36, 0.36, 0.35, 1.0), 0.90)
    mat_rock = make_clean_export_material("mat_taiga_rock_granite", (0.34, 0.35, 0.36, 1.0), 0.88)
    mat_fol = make_clean_export_material("mat_taiga_foliage", (0.14, 0.24, 0.16, 1.0), 0.64)
    mat_imp = make_clean_export_material("mat_taiga_impostor", (0.16, 0.24, 0.18, 1.0), 0.72)

    # Shared 2048x2048 Multi-Species Impostor Atlas buffers (fallback neutral normal/ARM in unused cells)
    comp_alb = np.zeros((IMPOSTOR_H, IMPOSTOR_W, 4), dtype=np.float32)
    comp_nrm = np.empty((IMPOSTOR_H, IMPOSTOR_W, 3), dtype=np.float32)
    comp_nrm[..., 0] = 0.5
    comp_nrm[..., 1] = 0.5
    comp_nrm[..., 2] = 1.0
    comp_arm = np.empty((IMPOSTOR_H, IMPOSTOR_W, 3), dtype=np.float32)
    comp_arm[..., 0] = 0.75
    comp_arm[..., 1] = 0.72
    comp_arm[..., 2] = 0.35

    def hide_all(objs: list[bpy.types.Object]) -> None:
        for o in objs:
            o.hide_viewport = True
            o.hide_render = True

    summary_lines: list[str] = []

    def forge_tree_with_impostor(
        base_name: str,
        build_fn,
        bark_mat: bpy.types.Material,
        bark_kind: str,
        tree_h: float,
        card_h: float,
        center_z: float,
        slot_col: int,
        slot_row: int,
        lod0_budget: tuple[int, int],
        lod1_budget: tuple[int, int],
        seed: int,
    ) -> None:
        print(f"[TAIGA-FORGE]   Forging {base_name} (LOD0, LOD1, LOD2 -> slot ({slot_col},{slot_row}))...")
        b0, f0 = build_fn(col, bark_mat, mat_fol, is_lod1=False, seed=seed)
        p0 = OUT_DIR / f"{base_name}_lod0.glb"
        export_selected_glb([b0, f0], p0)
        s0 = verify_glb(p0, lod0_budget[0], lod0_budget[1])

        card_w = bake_species_into_impostor_atlas(
            b0, f0, atlas_alb, atlas_nrm, atlas_arm, bark_kind,
            card_h, center_z, slot_col, slot_row, comp_alb, comp_nrm, comp_arm,
        )
        hide_all([b0, f0])

        b1, f1 = build_fn(col, bark_mat, mat_fol, is_lod1=True, seed=seed)
        p1 = OUT_DIR / f"{base_name}_lod1.glb"
        export_selected_glb([b1, f1], p1)
        s1 = verify_glb(p1, lod1_budget[0], lod1_budget[1])
        hide_all([b1, f1])

        imp = build_species_lod2_impostor(
            col, f"{base_name}_Impostor_LOD2", mat_imp, card_w, card_h, center_z, tree_h, slot_col, slot_row
        )
        p2 = OUT_DIR / f"{base_name}_lod2.glb"
        export_selected_glb([imp], p2)
        s2 = verify_glb(p2, 12, 24)
        hide_all([imp])
        summary_lines.append(f"{base_name}: LOD0={s0['tris']} LOD1={s1['tris']} LOD2={s2['tris']} slot=({slot_col},{slot_row})")

    # 1. taiga_spruce_oldgrowth_18m (Phase 1 Hero #1 intact + packed into shared 2048x2048 impostor atlas!)
    forge_tree_with_impostor(
        "taiga_spruce_oldgrowth_18m", build_spruce_lod_geometry, mat_pine, "pine",
        tree_h=18.0, card_h=18.8, center_z=9.1, slot_col=0, slot_row=3,
        lod0_budget=(2500, 4500), lod1_budget=(800, 1400), seed=841800,
    )

    # 2. taiga_spruce_medium_12m
    forge_tree_with_impostor(
        "taiga_spruce_medium_12m", build_spruce_medium_12m, mat_pine, "pine",
        tree_h=12.2, card_h=12.8, center_z=6.1, slot_col=1, slot_row=3,
        lod0_budget=(2200, 3800), lod1_budget=(650, 1300), seed=841200,
    )

    # 3. taiga_pine_windscoured_15m (generous 17.8m x 8.9m card so wide umbrella crown never clips cell border!)
    forge_tree_with_impostor(
        "taiga_pine_windscoured_15m", build_pine_windscoured_15m, mat_scots, "scots_pine",
        tree_h=15.2, card_h=17.8, center_z=8.3, slot_col=0, slot_row=2,
        lod0_budget=(2400, 4000), lod1_budget=(650, 1350), seed=841500,
    )

    # 4. taiga_birch_winter_13m (14.8m x 7.4m card for unclipped weeping twig tips)
    forge_tree_with_impostor(
        "taiga_birch_winter_13m", build_birch_winter_13m, mat_birch, "birch",
        tree_h=13.0, card_h=14.8, center_z=7.0, slot_col=1, slot_row=2,
        lod0_budget=(1900, 3500), lod1_budget=(550, 1200), seed=841300,
    )

    # 5. taiga_spruce_sapling_4m (LOD0 + LOD1 only)
    print("[TAIGA-FORGE]   Forging taiga_spruce_sapling_4m (LOD0, LOD1)...")
    sb0, sf0 = build_spruce_sapling_4m(col, mat_pine, mat_fol, is_lod1=False, seed=840400)
    sp0 = OUT_DIR / "taiga_spruce_sapling_4m_lod0.glb"
    export_selected_glb([sb0, sf0], sp0)
    ss0 = verify_glb(sp0, 800, 1550)
    hide_all([sb0, sf0])

    sb1, sf1 = build_spruce_sapling_4m(col, mat_pine, mat_fol, is_lod1=True, seed=840400)
    sp1 = OUT_DIR / "taiga_spruce_sapling_4m_lod1.glb"
    export_selected_glb([sb1, sf1], sp1)
    ss1 = verify_glb(sp1, 260, 600)
    hide_all([sb1, sf1])
    summary_lines.append(f"taiga_spruce_sapling_4m: LOD0={ss0['tris']} LOD1={ss1['tris']}")

    # 6. taiga_dead_snag_11m (12.8m x 6.4m card so jagged lower limbs stay unclipped)
    forge_tree_with_impostor(
        "taiga_dead_snag_11m", build_dead_snag_11m, mat_dead, "deadwood",
        tree_h=11.2, card_h=12.8, center_z=6.0, slot_col=0, slot_row=1,
        lod0_budget=(900, 1900), lod1_budget=(280, 720), seed=841100,
    )

    # 7. taiga_fallen_nurselog_8m
    print("[TAIGA-FORGE]   Forging taiga_fallen_nurselog_8m (LOD0)...")
    nb0, nf0 = build_fallen_nurselog_8m(col, mat_pine, mat_fol, seed=840800)
    np0 = OUT_DIR / "taiga_fallen_nurselog_8m_lod0.glb"
    export_selected_glb([nb0, nf0], np0)
    ns0 = verify_glb(np0, 1000, 2100)
    hide_all([nb0, nf0])
    summary_lines.append(f"taiga_fallen_nurselog_8m: LOD0={ns0['tris']}")

    # 8. taiga_roadside_brush_cluster (variants a & b)
    for var, vseed in (("a", 840901), ("b", 840902)):
        print(f"[TAIGA-FORGE]   Forging taiga_roadside_brush_cluster_{var} (LOD0)...")
        bb0, bf0 = build_roadside_brush_cluster(col, mat_dead, mat_fol, variant=var, seed=vseed)
        bp0 = OUT_DIR / f"taiga_roadside_brush_cluster_{var}_lod0.glb"
        export_selected_glb([bb0, bf0], bp0)
        bs0 = verify_glb(bp0, 180, 480)
        hide_all([bb0, bf0])
        summary_lines.append(f"taiga_roadside_brush_cluster_{var}: LOD0={bs0['tris']}")

    # 9. taiga_granite_boulder_kit (variants a & b)
    for var, vseed in (("a", 840701), ("b", 840702)):
        print(f"[TAIGA-FORGE]   Forging taiga_granite_boulder_{var} (LOD0)...")
        ro = build_granite_boulder(col, mat_rock, variant=var, seed=vseed)
        rp = OUT_DIR / f"taiga_granite_boulder_{var}_lod0.glb"
        export_selected_glb([ro], rp)
        rs = verify_glb(rp, 280, 620)
        hide_all([ro])
        summary_lines.append(f"taiga_granite_boulder_{var}: LOD0={rs['tris']}")

    # 10. taiga_cut_stump_kit (variants a & b)
    for var, vseed in (("a", 840601), ("b", 840602)):
        print(f"[TAIGA-FORGE]   Forging taiga_cut_stump_{var} (LOD0)...")
        so = build_cut_stump(col, mat_pine, variant=var, seed=vseed)
        sp = OUT_DIR / f"taiga_cut_stump_{var}_lod0.glb"
        export_selected_glb([so], sp)
        ss = verify_glb(sp, 180, 460)
        hide_all([so])
        summary_lines.append(f"taiga_cut_stump_{var}: LOD0={ss['tris']}")

    # Save shared 2048x2048 Multi-Species Impostor Atlas + BasisU sidecars
    # Cap impostor nor_gl and arm VRAM import at 1024px (128x256 per view > 2x screen res at 270m) so total flora atlas VRAM < 21 MB!
    out_imp_alb = OUT_DIR / "taiga_impostor_atlas_albedo.png"
    out_imp_nrm = OUT_DIR / "taiga_impostor_atlas_nor_gl.png"
    out_imp_arm = OUT_DIR / "taiga_impostor_atlas_arm.png"
    save_float_array_as_png(comp_alb, out_imp_alb, color_mode="RGBA", non_color=False)
    save_float_array_as_png(comp_nrm, out_imp_nrm, color_mode="RGB", non_color=True)
    save_float_array_as_png(comp_arm, out_imp_arm, color_mode="RGB", non_color=True)

    write_texture_import_sidecar(out_imp_alb, is_normal=False, has_alpha=True, size_limit=0)
    write_texture_import_sidecar(out_imp_nrm, is_normal=True, has_alpha=False, size_limit=1024)
    write_texture_import_sidecar(out_imp_arm, is_normal=False, has_alpha=False, size_limit=1024)

    # Enforce BasisU VRAM compression (gltf/embedded_image_handling=2) on every .glb.import in OUT_DIR
    for imp_file in OUT_DIR.glob("*.glb.import"):
        txt = imp_file.read_text(encoding="utf-8")
        if "gltf/embedded_image_handling=1" in txt:
            imp_file.write_text(
                txt.replace("gltf/embedded_image_handling=1", "gltf/embedded_image_handling=2"),
                encoding="utf-8",
                newline="\n",
            )

    print("[TAIGA-FORGE] Stage 2 Ecosystem Summary:")
    for line in summary_lines:
        print(f"  - {line}")
    print("[TAIGA-FORGE] Stage 2 complete! All 10 ecosystem assets + shared 2048x2048 impostor atlas verified.")


def main() -> None:
    user_args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    skip_atlas = "--skip-atlas" in user_args

    out_alb = OUT_DIR / "taiga_master_atlas_albedo.png"
    out_nrm = OUT_DIR / "taiga_master_atlas_nor_gl.png"
    out_arm = OUT_DIR / "taiga_master_atlas_arm.png"

    if skip_atlas and out_alb.exists() and out_nrm.exists() and out_arm.exists():
        print("[TAIGA-FORGE] Reusing verified 2048x2048 Master Botanical Atlas (--skip-atlas).")
        atlas_alb, atlas_nrm, atlas_arm = out_alb, out_nrm, out_arm
    else:
        atlas_alb, atlas_nrm, atlas_arm = run_stage_1a_master_atlas()

    run_stage_2_ecosystem_assets(atlas_alb, atlas_nrm, atlas_arm)
    print("[TAIGA-FORGE] ALL PHASE 2 TAIGA ECOSYSTEM ASSETS FORGED & VERIFIED SUCCESSFULLY.")


if __name__ == "__main__":
    main()
