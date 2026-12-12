"""
Blender 5.3 Headless Botanical Foliage & Texture Forge for Meltdown is Propaganda (Sector 84).
Generates:
  1. 1024x1024 high-detail botanical Siberian spruce/pine bough PBR maps in:
       assets/materials/exterior/foliage/
         - siberian_pine_bough_albedo.png  (RGBA, dilated edge RGB bleed, woody spine + needles + frost)
         - siberian_pine_bough_nor_gl.png  (OpenGL +Y tangent-space normal map)
         - siberian_pine_bough_arm.png     (R=AO, G=Roughness, B=Metallic)
  2. 3 multi-branch, UV/tangent-verified, single-sided GLB assemblies in assets/models/exterior/:
       - siberian_pine_tall.glb     (~17m height, crooked bark trunk + deadwood stubs + 38 3D arched V/cross boughs)
       - siberian_pine_dense.glb    (~14.5m height, low-sweeping dense woodland spruce + 44 3D boughs)
       - siberian_pine_sapling.glb  (~2.4m height, multi-stem organic spruce sapling + 14 3D boughs)

Run:
  "C:/Program Files/Blender Foundation/Blender 5.3/blender.exe" --background --python-exit-code 1 --python assets/models/exterior/forge_taiga_foliage_cad.py
"""

import json
import math
import os
import random
import struct
import numpy as np
import bpy
import bmesh
from mathutils import Vector, Euler, Matrix

SCRIPT_DIR = os.path.abspath(os.path.dirname(__file__))
MODELS_OUT_DIR = SCRIPT_DIR
REPO_ROOT = os.path.abspath(os.path.join(SCRIPT_DIR, "..", "..", ".."))
TEX_OUT_DIR = os.path.join(REPO_ROOT, "assets", "materials", "exterior", "foliage")


def g2b(gx: float, gy: float, gz: float) -> Vector:
    return Vector((gx, -gz, gy))


def save_np_rgba_png(arr_uint8_hwc: np.ndarray, out_path: str, colorspace: str = "sRGB") -> None:
    """Save HxWx4 numpy uint8 (top-to-bottom row order) as PNG via bpy.data.images."""
    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    h, w, c = arr_uint8_hwc.shape
    assert c == 4
    # Blender stores pixels bottom-to-top, normalized 0..1 RGBA float32
    flipped = np.ascontiguousarray(arr_uint8_hwc[::-1, :, :], dtype=np.float32) / 255.0
    img = bpy.data.images.new(os.path.basename(out_path), width=w, height=h, alpha=True, float_buffer=False)
    img.colorspace_settings.name = colorspace
    img.pixels.foreach_set(flipped.ravel())
    img.filepath_raw = out_path
    img.file_format = "PNG"
    bpy.context.scene.render.image_settings.file_format = "PNG"
    bpy.context.scene.render.image_settings.color_mode = "RGBA"
    bpy.context.scene.render.image_settings.color_depth = "8"
    img.save_render(out_path) if False else img.save()
    bpy.data.images.remove(img)


def generate_pine_bough_atlas(sz: int = 1024) -> None:
    """Vectorized botanical pine/spruce spray atlas with dilated RGB bleed, OpenGL nor_gl, and ARM."""
    rng = np.random.default_rng(19840426)

    alpha = np.zeros((sz, sz), dtype=np.float32)
    height = np.zeros((sz, sz), dtype=np.float32)
    ao = np.full((sz, sz), 0.72, dtype=np.float32)
    rough = np.full((sz, sz), 0.76, dtype=np.float32)
    col_r = np.zeros((sz, sz), dtype=np.float32)
    col_g = np.zeros((sz, sz), dtype=np.float32)
    col_b = np.zeros((sz, sz), dtype=np.float32)

    yy, xx = np.mgrid[0:sz, 0:sz].astype(np.float32)
    # Normalized coords: x in [-1, 1], y in [0 (base/bottom) .. 1 (tip/top)]
    nx = (xx / (sz - 1)) * 2.0 - 1.0
    ny = 1.0 - (yy / (sz - 1))

    def paint_segment(x0, y0, x1, y1, w0, w1, r, g, b, h_val, ao_val, rgh_val):
        vx, vy = x1 - x0, y1 - y0
        seg_len2 = vx * vx + vy * vy + 1e-8
        # Tight bounding box around segment to keep generation super fast!
        pad = max(w0, w1) + 0.015
        min_nx = max(-1.0, min(x0, x1) - pad)
        max_nx = min(1.0, max(x0, x1) + pad)
        min_ny = max(0.0, min(y0, y1) - pad)
        max_ny = min(1.0, max(y0, y1) + pad)

        c0 = max(0, int((min_nx + 1.0) * 0.5 * (sz - 1)))
        c1 = min(sz, int((max_nx + 1.0) * 0.5 * (sz - 1)) + 2)
        r0 = max(0, int((1.0 - max_ny) * (sz - 1)))
        r1 = min(sz, int((1.0 - min_ny) * (sz - 1)) + 2)
        if c1 <= c0 or r1 <= r0:
            return

        sx = nx[r0:r1, c0:c1]
        sy = ny[r0:r1, c0:c1]
        t = np.clip(((sx - x0) * vx + (sy - y0) * vy) / seg_len2, 0.0, 1.0)
        px = x0 + t * vx
        py = y0 + t * vy
        dist = np.sqrt((sx - px) ** 2 + (sy - py) ** 2)
        rad = w0 + (w1 - w0) * t
        mask = dist <= rad
        if not np.any(mask):
            return

        cyl_h = np.sqrt(np.clip(1.0 - (dist / (rad + 1e-6)) ** 2, 0.0, 1.0))
        new_h = h_val + cyl_h * 0.25
        # Soft feather on outer 15% of needle radius
        cov = np.clip(1.0 - (dist - rad * 0.72) / (rad * 0.28 + 1e-5), 0.0, 1.0)

        cur_a = alpha[r0:r1, c0:c1]
        write_m = mask & (cov >= cur_a * 0.65)
        alpha[r0:r1, c0:c1] = np.maximum(cur_a, np.where(mask, cov, 0.0))
        height[r0:r1, c0:c1] = np.where(write_m, new_h, height[r0:r1, c0:c1])
        ao[r0:r1, c0:c1] = np.where(write_m, ao_val, ao[r0:r1, c0:c1])
        rough[r0:r1, c0:c1] = np.where(write_m, rgh_val, rough[r0:r1, c0:c1])
        col_r[r0:r1, c0:c1] = np.where(write_m, r, col_r[r0:r1, c0:c1])
        col_g[r0:r1, c0:c1] = np.where(write_m, g, col_g[r0:r1, c0:c1])
        col_b[r0:r1, c0:c1] = np.where(write_m, b, col_b[r0:r1, c0:c1])

    # 1. Build forked secondary twigs along the central bough axis (tapered spruce frond outline inside [0.02..0.95])
    branches = []
    stem_pts = []
    for si in range(10):
        t = si / 9.0
        sx = math.sin(t * 4.5) * 0.018
        sy = 0.01 + t * 0.90
        stem_pts.append((sx, sy, 0.030 * (1.0 - 0.78 * t)))
    for si in range(len(stem_pts) - 1):
        branches.append((stem_pts[si][0], stem_pts[si][1], stem_pts[si + 1][0], stem_pts[si + 1][1], stem_pts[si][2], stem_pts[si + 1][2], 0.35))

    # 6 pairs of distinctly separated side twigs tapering cleanly to a pointed frond apex (leaving real open-air gaps!)
    for ti in range(6):
        frac = 0.14 + (ti / 5.0) * 0.66
        env = math.sin(min(1.0, frac * 1.15) * math.pi)
        span = (0.58 * (1.0 - 0.65 * frac) * (0.45 + 0.55 * env) + 0.08)
        base_x = math.sin(frac * 4.5) * 0.018
        base_y = 0.01 + frac * 0.88
        for side in (-1.0, 1.0):
            ang_up = 0.48 + 0.34 * frac + float(rng.uniform(-0.05, 0.05))
            tx1 = base_x + side * span * math.cos(ang_up * 0.52)
            ty1 = min(0.92, base_y + span * math.sin(ang_up * 0.86))
            w_t0 = 0.014 * (1.0 - 0.50 * frac)
            w_t1 = 0.004
            branches.append((base_x, base_y, tx1, ty1, w_t0, w_t1, 0.30))
            if span > 0.24:
                mx = base_x + (tx1 - base_x) * 0.42
                my = base_y + (ty1 - base_y) * 0.42
                s_len = span * 0.38
                sub_ang = ang_up + 0.46
                branches.append((mx, my, mx + side * s_len * math.cos(sub_ang * 0.48), min(0.93, my + s_len * math.sin(sub_ang * 0.82)), w_t0 * 0.60, 0.003, 0.26))

    # 2. Back/under-needles layer (fine dark-core spruce needles)
    for x0, y0, x1, y1, w0, w1, base_h in branches:
        blen = math.hypot(x1 - x0, y1 - y0)
        n_count = max(18, int(blen * 155))
        b_ang = math.atan2(y1 - y0, x1 - x0)
        for ni in range(n_count):
            t = ni / float(max(n_count - 1, 1))
            ox = x0 + (x1 - x0) * t
            oy = y0 + (y1 - y0) * t
            for side in (-1.0, 1.0):
                n_ang = b_ang + side * float(rng.uniform(0.36, 0.82))
                n_len = float(rng.uniform(0.036, 0.076)) * (0.72 + 0.35 * (1.0 - t * 0.50))
                nx1 = ox + math.cos(n_ang) * n_len
                ny1 = oy + math.sin(n_ang) * n_len
                tone = float(rng.uniform(0.75, 1.18))
                paint_segment(
                    ox, oy, nx1, ny1,
                    0.0046, 0.0014,
                    0.065 * tone, 0.145 * tone, 0.095 * tone,
                    base_h + 0.10 + float(rng.uniform(0.0, 0.12)),
                    0.44 + 0.30 * t,
                    0.76
                )

    # 3. Paint gnarled dark-brown pine twig bark along branches
    for x0, y0, x1, y1, w0, w1, base_h in branches:
        paint_segment(x0, y0, x1, y1, w0, w1, 0.21, 0.14, 0.095, base_h + 0.18, 0.36, 0.90)

    # 4. Top needle sprays + organic snow-frosted needle clusters (coherent spatial patches, not confetti!)
    for x0, y0, x1, y1, w0, w1, base_h in branches:
        blen = math.hypot(x1 - x0, y1 - y0)
        n_count = max(14, int(blen * 130))
        b_ang = math.atan2(y1 - y0, x1 - x0)
        for ni in range(n_count):
            t = ni / float(max(n_count - 1, 1))
            ox = x0 + (x1 - x0) * t
            oy = y0 + (y1 - y0) * t
            side = -1.0 if (ni % 2 == 0) else 1.0
            n_ang = b_ang + side * float(rng.uniform(0.28, 0.70))
            n_len = float(rng.uniform(0.034, 0.070)) * (0.76 + 0.32 * (1.0 - t * 0.45))
            nx1 = ox + math.cos(n_ang) * n_len
            ny1 = oy + math.sin(n_ang) * n_len
            patch_val = 0.5 * math.sin(ox * 13.5 + oy * 9.0) + 0.5 * math.cos(oy * 16.0 - ox * 11.5)
            frost_blend = max(0.0, min(1.0, (patch_val + (oy - 0.35) * 0.45 - 0.25) * 1.4))
            tone = float(rng.uniform(0.88, 1.28))
            nr, ng, nb = 0.092 * tone, 0.195 * tone, 0.125 * tone
            if frost_blend > 0.25:
                nr = nr * (1.0 - frost_blend * 0.72) + 0.62 * (frost_blend * 0.72)
                ng = ng * (1.0 - frost_blend * 0.72) + 0.70 * (frost_blend * 0.72)
                nb = nb * (1.0 - frost_blend * 0.72) + 0.79 * (frost_blend * 0.72)
            paint_segment(
                ox, oy, nx1, ny1,
                0.0044, 0.0013,
                nr, ng, nb,
                base_h + 0.24 + frost_blend * 0.10,
                0.68 + 0.24 * t,
                0.70 - frost_blend * 0.10
            )

    # 5. Dilate RGB color into alpha == 0 pixels (5x 3x3 neighbor dilation) to stop black/white mip fringes!
    cur_a = alpha.copy()
    for _ in range(6):
        valid = cur_a > 0.08
        if np.all(valid):
            break
        # Shift 8 neighbors and pick pixels where neighbor is valid
        r_dil, g_dil, b_dil = col_r.copy(), col_g.copy(), col_b.copy()
        a_dil = cur_a.copy()
        for dy, dx in ((-1, 0), (1, 0), (0, -1), (0, 1), (-1, -1), (-1, 1), (1, -1), (1, 1)):
            nr = np.roll(col_r, shift=(dy, dx), axis=(0, 1))
            ng = np.roll(col_g, shift=(dy, dx), axis=(0, 1))
            nb = np.roll(col_b, shift=(dy, dx), axis=(0, 1))
            na = np.roll(cur_a, shift=(dy, dx), axis=(0, 1))
            take = (~valid) & (na > a_dil)
            r_dil = np.where(take, nr, r_dil)
            g_dil = np.where(take, ng, g_dil)
            b_dil = np.where(take, nb, b_dil)
            a_dil = np.where(take, na * 0.85, a_dil)
        col_r, col_g, col_b, cur_a = r_dil, g_dil, b_dil, a_dil

    # 6. Compute OpenGL Tangent-Space Normal Map (nor_gl: +X right, +Y UP in image = +dy in top-to-bottom? Wait: row increases downward, height increases UP -> dh/dy_gl = (h[row-1] - h[row+1])!)
    dh_dx = (np.roll(height, -1, axis=1) - np.roll(height, 1, axis=1)) * 18.0
    dh_dy_gl = (np.roll(height, 1, axis=0) - np.roll(height, -1, axis=0)) * 18.0
    nz = np.ones_like(dh_dx)
    inv_len = 1.0 / np.sqrt(dh_dx * dh_dx + dh_dy_gl * dh_dy_gl + nz * nz + 1e-8)
    n_r = np.clip((-dh_dx * inv_len) * 0.5 + 0.5, 0.0, 1.0)
    n_g = np.clip((-dh_dy_gl * inv_len) * 0.5 + 0.5, 0.0, 1.0)
    n_b = np.clip((nz * inv_len) * 0.5 + 0.5, 0.0, 1.0)

    # Save 3 RGBA PNGs
    alb_rgba = np.stack([
        np.clip(col_r * 255.0, 0, 255),
        np.clip(col_g * 255.0, 0, 255),
        np.clip(col_b * 255.0, 0, 255),
        np.clip(alpha * 255.0, 0, 255),
    ], axis=-1).astype(np.uint8)
    save_np_rgba_png(alb_rgba, os.path.join(TEX_OUT_DIR, "siberian_pine_bough_albedo.png"), "sRGB")

    nor_rgba = np.stack([
        (n_r * 255.0), (n_g * 255.0), (n_b * 255.0), np.full((sz, sz), 255.0)
    ], axis=-1).astype(np.uint8)
    save_np_rgba_png(nor_rgba, os.path.join(TEX_OUT_DIR, "siberian_pine_bough_nor_gl.png"), "Non-Color")

    arm_rgba = np.stack([
        np.clip(ao * 255.0, 0, 255),
        np.clip(rough * 255.0, 0, 255),
        np.zeros((sz, sz)),
        np.full((sz, sz), 255.0),
    ], axis=-1).astype(np.uint8)
    save_np_rgba_png(arm_rgba, os.path.join(TEX_OUT_DIR, "siberian_pine_bough_arm.png"), "Non-Color")
    print(f"[FORGE-TAIGA] Generated 1024x1024 botanical pine bough maps in {TEX_OUT_DIR}")


def make_mat(name: str, rgba, metallic=0.0, roughness=0.85, alpha=1.0):
    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    mat.use_backface_culling = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    if bsdf:
        bsdf.inputs["Base Color"].default_value = rgba
        bsdf.inputs["Metallic"].default_value = metallic
        bsdf.inputs["Roughness"].default_value = roughness
        if "Alpha" in bsdf.inputs:
            bsdf.inputs["Alpha"].default_value = alpha
    return mat


def add_curved_tube_bmesh(bm: bmesh.types.BMesh, uv_layer, pts, radii, segs=10, uv_scale_u=1.0, uv_scale_v=0.35):
    """Build tapered crooked trunk/stub with cylindrical UVs."""
    rings = []
    cum_len = 0.0
    prev_p = pts[0]
    for pi, p in enumerate(pts):
        if pi > 0:
            cum_len += (p - prev_p).length
        prev_p = p
        if pi == 0:
            tangent = (pts[1] - pts[0]).normalized()
        elif pi == len(pts) - 1:
            tangent = (pts[-1] - pts[-2]).normalized()
        else:
            tangent = (pts[pi + 1] - pts[pi - 1]).normalized()
        ref = Vector((1.0, 0.0, 0.0)) if abs(tangent.x) < 0.85 else Vector((0.0, 1.0, 0.0))
        u_ax = tangent.cross(ref).normalized()
        v_ax = tangent.cross(u_ax).normalized()
        r = radii[pi]
        ring = []
        for si in range(segs):
            ang = 2.0 * math.pi * si / segs
            # Subtle root-flare fluted ridge near base (pi <= 1)
            flute = 1.0 + (0.22 * math.cos(ang * 5.0) if pi == 0 else (0.10 * math.cos(ang * 5.0) if pi == 1 else 0.0))
            pos = p + (u_ax * math.cos(ang) + v_ax * math.sin(ang)) * (r * flute)
            ring.append((bm.verts.new(pos), si / float(segs), cum_len * uv_scale_v))
        rings.append(ring)

    for pi in range(len(rings) - 1):
        r0 = rings[pi]
        r1 = rings[pi + 1]
        for si in range(segs):
            nsi = (si + 1) % segs
            v00, u0, vv0 = r0[si]
            v10, u1, _ = r0[nsi]
            v11, _, vv1 = r1[nsi]
            v01, _, _ = r1[si]
            if nsi == 0:
                u1 = 1.0
            f = bm.faces.new((v00, v10, v11, v01))
            f.smooth = True
            uvs = [(u0 * uv_scale_u, vv0), (u1 * uv_scale_u, vv0), (u1 * uv_scale_u, vv1), (u0 * uv_scale_u, vv1)]
            for lp, uv in zip(f.loops, uvs):
                lp[uv_layer].uv = uv


def add_arched_frond_cluster(bm: bmesh.types.BMesh, uv_layer, origin_g: Vector, yaw_deg: float, pitch_deg: float, length: float, width: float, droop: float):
    """
    Build a 3D V-trough arched bough frond + crossed dorsal frond in Godot coords (converted to Blender via g2b),
    preserving clean [0..1, 0..1] atlas UVs with UV.y = 0 at trunk -> 1 at outer tip.
    """
    rot_m = Euler((0.0, math.radians(yaw_deg), 0.0), "XYZ").to_matrix()
    fwd_g = rot_m @ Vector((math.cos(math.radians(pitch_deg)), math.sin(math.radians(pitch_deg)), 0.0))
    fwd_g.normalize()
    right_g = rot_m @ Vector((0.0, 0.0, 1.0))
    up_g = right_g.cross(fwd_g).normalized()

    steps = 4
    w_half = width * 0.5
    v_fold = width * 0.14  # gentle V-fold depth for 3D volumetric silhouette

    # 1. Main arched V-folded bough canopy (3 ribs: Left edge, Center spine, Right edge)
    left_verts = []
    mid_verts = []
    right_verts = []
    for i in range(steps):
        t = i / float(steps - 1)
        # Parabolic snow-weighted droop along outer length
        arch_y = -droop * (t * t) + 0.12 * math.sin(t * math.pi)
        p_mid = origin_g + fwd_g * (length * t) + up_g * arch_y
        # Slight fan widening in mid-bough
        w_env = math.sin(max(0.18, t) * math.pi * 0.72 + 0.15)
        wl = w_half * w_env
        p_l = p_mid - right_g * wl + up_g * (v_fold * w_env)
        p_r = p_mid + right_g * wl + up_g * (v_fold * w_env)
        left_verts.append((bm.verts.new(g2b(*p_l)), t))
        mid_verts.append((bm.verts.new(g2b(*p_mid)), t))
        right_verts.append((bm.verts.new(g2b(*p_r)), t))

    for i in range(steps - 1):
        vl0, t0 = left_verts[i]
        vm0, _ = mid_verts[i]
        vr0, _ = right_verts[i]
        vl1, t1 = left_verts[i + 1]
        vm1, _ = mid_verts[i + 1]
        vr1, _ = right_verts[i + 1]

        f1 = bm.faces.new((vl0, vm0, vm1, vl1))
        f1.smooth = True
        for lp, uv in zip(f1.loops, [(0.0, t0), (0.5, t0), (0.5, t1), (0.0, t1)]):
            lp[uv_layer].uv = uv

        f2 = bm.faces.new((vm0, vr0, vr1, vm1))
        f2.smooth = True
        for lp, uv in zip(f2.loops, [(0.5, t0), (1.0, t0), (1.0, t1), (0.5, t1)]):
            lp[uv_layer].uv = uv

    # 2. Angled dorsal cross-frond (~50 deg roll around bough spine) so ground AND side views have 3D fullness!
    c_right = (right_g * math.cos(math.radians(52.0)) + up_g * math.sin(math.radians(52.0))).normalized()
    d_left = []
    d_right = []
    for i in range(steps):
        t = i / float(steps - 1)
        arch_y = -droop * (t * t) + 0.12 * math.sin(t * math.pi)
        p_mid = origin_g + fwd_g * (length * t) + up_g * arch_y
        w_env = math.sin(max(0.18, t) * math.pi * 0.72 + 0.15) * 0.78
        d_left.append((bm.verts.new(g2b(*(p_mid - c_right * (w_half * w_env)))), t))
        d_right.append((bm.verts.new(g2b(*(p_mid + c_right * (w_half * w_env)))), t))
    for i in range(steps - 1):
        dl0, t0 = d_left[i]
        dr0, _ = d_right[i]
        dl1, t1 = d_left[i + 1]
        dr1, _ = d_right[i + 1]
        fc = bm.faces.new((dl0, dr0, dr1, dl1))
        fc.smooth = True
        for lp, uv in zip(fc.loops, [(0.0, t0), (1.0, t0), (1.0, t1), (0.0, t1)]):
            lp[uv_layer].uv = uv


def verify_glb(glb_path: str) -> None:
    with open(glb_path, "rb") as f:
        magic, _v, _l = struct.unpack("<III", f.read(12))
        assert magic == 0x46546C67
        clen, _ct = struct.unpack("<II", f.read(8))
        g = json.loads(f.read(clen))
    meshes = g.get("meshes", [])
    mats = g.get("materials", [])
    missing_uv = sum(1 for m in meshes for pr in m.get("primitives", []) if "TEXCOORD_0" not in pr.get("attributes", {}))
    missing_tan = sum(1 for m in meshes for pr in m.get("primitives", []) if "TANGENT" not in pr.get("attributes", {}))
    ds = sum(1 for m in mats if m.get("doubleSided", False))
    assert missing_uv == 0, f"missing_uv={missing_uv} in {glb_path}"
    assert missing_tan == 0, f"missing_tan={missing_tan} in {glb_path}"
    assert ds == 0, f"doubleSided={ds} in {glb_path}"
    tri_total = 0
    for obj in bpy.data.objects:
        if obj.type == "MESH":
            tri_total += len(obj.data.polygons)
    print(f"[VERIFY-PINE-GLB] {os.path.basename(glb_path)}: meshes={len(meshes)} tris={tri_total} missing_uv=0 missing_tan=0 doubleSided=0 mats={[m.get('name','') for m in mats]}")


def build_pine_variant(variant_name: str, out_glb: str, seed: int, height: float, crown_start_y: float, base_r: float, max_bough_r: float, bough_count: int, dead_stubs: int, is_sapling: bool = False):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    col = bpy.context.scene.collection
    root = bpy.data.objects.new(variant_name, None)
    col.objects.link(root)

    mat_bark = make_mat("pine_bark", (0.24, 0.18, 0.14, 1.0), metallic=0.0, roughness=0.92)
    mat_needles = make_mat("pine_needles", (0.14, 0.25, 0.18, 1.0), metallic=0.0, roughness=0.72)

    rng = random.Random(seed)

    # 1. Build Crooked Tapered Trunk + Deadwood Branch Stubs + Primary Woody Limbs
    bm_bark = bmesh.new()
    uv_bark = bm_bark.loops.layers.uv.verify()

    trunk_pts = []
    trunk_rad = []
    t_steps = 8 if not is_sapling else 5
    lean_x = rng.uniform(-0.22, 0.22) if not is_sapling else rng.uniform(-0.14, 0.14)
    lean_z = rng.uniform(-0.22, 0.22) if not is_sapling else rng.uniform(-0.14, 0.14)
    for ti in range(t_steps):
        f = ti / float(t_steps - 1)
        gy = -0.15 + f * (height + 0.15)
        wob_x = math.sin(f * 5.2 + seed) * (0.14 if not is_sapling else 0.06) + lean_x * f
        wob_z = math.cos(f * 4.4 + seed * 0.7) * (0.14 if not is_sapling else 0.06) + lean_z * f
        r = base_r * ((1.0 - 0.88 * f) ** 0.85)
        trunk_pts.append(g2b(wob_x, gy, wob_z))
        trunk_rad.append(max(0.022, r))

    add_curved_tube_bmesh(bm_bark, uv_bark, trunk_pts, trunk_rad, segs=(10 if not is_sapling else 7), uv_scale_u=1.5, uv_scale_v=0.45)

    def sample_trunk(gy: float):
        f = max(0.0, min(1.0, (gy + 0.15) / (height + 0.15)))
        wob_x = math.sin(f * 5.2 + seed) * (0.14 if not is_sapling else 0.06) + lean_x * f
        wob_z = math.cos(f * 4.4 + seed * 0.7) * (0.14 if not is_sapling else 0.06) + lean_z * f
        r = max(0.022, base_r * ((1.0 - 0.88 * f) ** 0.85))
        return wob_x, wob_z, r

    # Lower broken deadwood branch stubs (authentic Siberian spruce lower trunk silhouette!)
    for si in range(dead_stubs):
        sy = rng.uniform(0.9, max(1.1, crown_start_y + 1.2))
        tx, tz, tr = sample_trunk(sy)
        yaw = rng.uniform(0.0, 2.0 * math.pi)
        slen = rng.uniform(0.55, 1.35)
        droop_y = rng.uniform(-0.35, 0.08)
        p0 = g2b(tx, sy, tz)
        p1 = g2b(tx + math.cos(yaw) * slen * 0.55, sy + droop_y * 0.4, tz + math.sin(yaw) * slen * 0.55)
        p2 = g2b(tx + math.cos(yaw) * slen, sy + droop_y, tz + math.sin(yaw) * slen)
        add_curved_tube_bmesh(bm_bark, uv_bark, [p0, p1, p2], [tr * 0.30, tr * 0.20, 0.015], segs=5)

    # 2. Build 3D Golden-Angle Whorl Botanical Fronds + Inner Woody Limb Support
    bm_fol = bmesh.new()
    uv_fol = bm_fol.loops.layers.uv.verify()

    golden_deg = 137.508
    for bi in range(bough_count):
        t = bi / float(max(bough_count - 1, 1))
        gy = crown_start_y + (height - 0.25 - crown_start_y) * (t ** 0.92)
        tx, tz, tr = sample_trunk(gy)
        yaw = (bi * golden_deg + rng.uniform(-16.0, 16.0)) % 360.0

        # Taper frond dimensions upward toward natural uneven spruce spire tip
        env = ((1.0 - t) ** 0.72) * (0.85 + 0.30 * math.sin(t * 17.0 + bi))
        b_len = max(0.55 if is_sapling else 0.95, max_bough_r * env)
        b_wid = b_len * (0.92 if t < 0.7 else 1.05)
        pitch = -18.0 + 36.0 * (t ** 1.35) + rng.uniform(-5.0, 5.0)
        droop = b_len * (0.28 * (1.0 - 0.65 * t))

        off_rad = max(0.01, tr * 0.55)
        yr = math.radians(yaw)
        org = Vector((tx + math.cos(yr) * off_rad, gy, tz - math.sin(yr) * off_rad))
        add_arched_frond_cluster(bm_fol, uv_fol, org, yaw, pitch, b_len, b_wid, droop)

        # Add woody primary limb stub underneath large lower/mid boughs
        if t < 0.65 and not is_sapling and (bi % 2 == 0):
            limb_len = b_len * 0.56
            l_fwd = Vector((math.cos(yr), math.sin(math.radians(pitch)), -math.sin(yr))).normalized()
            p0 = g2b(*org)
            p1 = g2b(*(org + l_fwd * (limb_len * 0.55) + Vector((0.0, -droop * 0.22, 0.0))))
            p2 = g2b(*(org + l_fwd * limb_len + Vector((0.0, -droop * 0.55, 0.0))))
            add_curved_tube_bmesh(bm_bark, uv_bark, [p0, p1, p2], [tr * 0.28, tr * 0.16, 0.018], segs=5)

    # Top crown spire vertical tufts
    top_x, top_z, _ = sample_trunk(height - 0.2)
    for ti in range(3):
        add_arched_frond_cluster(bm_fol, uv_fol, Vector((top_x, height - 0.75 + ti * 0.22, top_z)), ti * 120.0 + seed, 58.0, 0.95 if not is_sapling else 0.55, 0.65 if not is_sapling else 0.42, 0.08)

    bmesh.ops.recalc_face_normals(bm_bark, faces=bm_bark.faces)
    m_bark = bpy.data.meshes.new(f"{variant_name}_bark")
    bm_bark.to_mesh(m_bark)
    bm_bark.free()
    o_bark = bpy.data.objects.new(f"{variant_name}_pine_bark", m_bark)
    o_bark.data.materials.append(mat_bark)
    col.objects.link(o_bark)
    o_bark.parent = root

    bmesh.ops.recalc_face_normals(bm_fol, faces=bm_fol.faces)
    m_fol = bpy.data.meshes.new(f"{variant_name}_foliage")
    bm_fol.to_mesh(m_fol)
    bm_fol.free()
    o_fol = bpy.data.objects.new(f"{variant_name}_pine_needles", m_fol)
    o_fol.data.materials.append(mat_needles)
    col.objects.link(o_fol)
    o_fol.parent = root

    for obj in (o_bark, o_fol):
        tri = obj.modifiers.new(name="Triangulate", type="TRIANGULATE")
        tri.min_vertices = 4
        tri.keep_custom_normals = True
        bpy.ops.object.select_all(action="DESELECT")
        bpy.context.view_layer.objects.active = obj
        obj.select_set(True)
        bpy.ops.object.modifier_apply(modifier=tri.name)

    os.makedirs(os.path.dirname(out_glb), exist_ok=True)
    bpy.ops.export_scene.gltf(
        filepath=out_glb,
        export_format="GLB",
        export_yup=True,
        export_apply=True,
        export_texcoords=True,
        export_normals=True,
        export_tangents=True,
        export_materials="EXPORT",
    )
    verify_glb(out_glb)


def main() -> None:
    generate_pine_bough_atlas(1024)
    build_pine_variant(
        "SiberianPineTall",
        os.path.join(MODELS_OUT_DIR, "siberian_pine_tall.glb"),
        seed=8411, height=16.8, crown_start_y=3.1, base_r=0.34, max_bough_r=3.35, bough_count=38, dead_stubs=10, is_sapling=False,
    )
    build_pine_variant(
        "SiberianPineDense",
        os.path.join(MODELS_OUT_DIR, "siberian_pine_dense.glb"),
        seed=8422, height=14.4, crown_start_y=1.6, base_r=0.31, max_bough_r=3.65, bough_count=44, dead_stubs=7, is_sapling=False,
    )
    build_pine_variant(
        "SiberianPineSapling",
        os.path.join(MODELS_OUT_DIR, "siberian_pine_sapling.glb"),
        seed=8433, height=2.55, crown_start_y=0.32, base_r=0.075, max_bough_r=1.35, bough_count=15, dead_stubs=2, is_sapling=True,
    )
    print("[FORGE-TAIGA] All botanical pine textures & GLBs generated successfully!")


if __name__ == "__main__":
    main()
