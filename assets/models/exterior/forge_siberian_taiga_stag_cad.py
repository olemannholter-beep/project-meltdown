"""Blender 5.3 Headless Sculpt, Cycles PBR Bake & QC Pipeline for 1984 Siberian Taiga Stag.

Pass 4 Heavyweight Siberian Maral Proportions:
  - Deep muscular brisket/ribcage barrel & heavier sloped croup (~280 kg adult stag silhouette)
  - Sturdy, tendon-deep cervid forelegs & hindlegs (ry > rx bone/tendon depth, crisp knees/hocks/fetlocks)
  - Broad proud neck with multi-layered shaggy winter mane & subtle surface FurZone displacement
  - 10-point (5x5) lyre-sweeping fluted/pearled antlers with knobby burrs & per-tip ivory polish
  - Large outward-cupped tulip ears, horizontal-pupil deer eyes, wet black rhinarium & split cloven hooves

Produces:
  - assets/models/exterior/siberian_taiga_stag.glb (single-sided, UV + Tangent + FLOAT_COLOR COLOR_0 verified)
  - Cycles OPTIX bright-clay QC sheet & 4-panel textured beauty QC sheet

Run headless:
  "C:/Program Files/Blender Foundation/Blender 5.3/blender.exe" --background --python-exit-code 1 --python assets/models/exterior/forge_siberian_taiga_stag_cad.py
"""

from __future__ import annotations

import argparse
import math
import os
import sys
import tempfile
import time
from pathlib import Path
from typing import Dict, List, Optional, Sequence, Tuple

import bmesh
import bpy
from bpy_extras import anim_utils
import numpy as np
from mathutils import Euler, Matrix, Vector

SCRIPT_DIR = Path(__file__).resolve().parent
REPO_ROOT = SCRIPT_DIR.parents[2]
TOOLS_DIR = REPO_ROOT / "tools"
if str(TOOLS_DIR) not in sys.path:
    sys.path.insert(0, str(TOOLS_DIR))

from cad_forge_lib import bake_assembly_wear_colors, render_headless_clay_qc, verify_glb_contract

OUT_GLB = REPO_ROOT / "assets" / "models" / "exterior" / "siberian_taiga_stag.glb"
DEFAULT_QC_DIR = Path(
    r"C:\Users\olema\.gemini\antigravity\brain\dc2333a2-d86e-4d13-84f9-5083b5d3bf63"
)

# ---------------------------------------------------------------------------
# Transform Helpers (Symmetric Neutral Bind Pose for Clean Rigging/Animation)
# ---------------------------------------------------------------------------
HEAD_DZ = -0.07
HEAD_PIVOT = Vector((0.0, -0.68, 1.56 + HEAD_DZ))
HEAD_YAW_DEG = 0.0
HEAD_PITCH_DEG = 0.0
HEAD_ROLL_DEG = 0.0
HEAD_ROT_MAT = Euler(
    (math.radians(HEAD_PITCH_DEG), math.radians(HEAD_ROLL_DEG), math.radians(HEAD_YAW_DEG)),
    "XYZ",
).to_matrix()


def head_world_pos(p_local: Sequence[float]) -> Vector:
    """Transform a base head-region point (shifted by HEAD_DZ) into alert posed world space."""
    v = Vector((p_local[0], p_local[1], p_local[2] + HEAD_DZ))
    return HEAD_PIVOT + (HEAD_ROT_MAT @ (v - HEAD_PIVOT))


def head_world_rot(rot_local: Sequence[float]) -> Tuple[float, float, float]:
    """Compose a local Euler rotation with the alert head turn."""
    e_mat = HEAD_ROT_MAT @ Euler(rot_local, "XYZ").to_matrix()
    eu = e_mat.to_euler("XYZ")
    return (eu.x, eu.y, eu.z)


# ---------------------------------------------------------------------------
# Organic Curve & Loft Primitives
# ---------------------------------------------------------------------------
def catmull_rom_chain(pts: Sequence[Sequence[float]], steps_per_seg: int = 8) -> List[Vector]:
    """Evaluate a smooth C1 Catmull-Rom polyline through 3D control points."""
    p = [Vector(pt) for pt in pts]
    if len(p) < 2:
        return p
    ext = [p[0] + (p[0] - p[1])] + p + [p[-1] + (p[-1] - p[-2])]
    out: List[Vector] = []
    for i in range(1, len(ext) - 2):
        p0, p1, p2, p3 = ext[i - 1], ext[i], ext[i + 1], ext[i + 2]
        n_steps = steps_per_seg if i < len(ext) - 3 else steps_per_seg + 1
        for s in range(n_steps):
            t = s / float(steps_per_seg)
            t2 = t * t
            t3 = t2 * t
            v = 0.5 * (
                (2.0 * p1)
                + (-p0 + p2) * t
                + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2
                + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3
            )
            out.append(v)
    return out


def parallel_transport_frames(points: Sequence[Vector]) -> List[Tuple[Vector, Vector, Vector]]:
    """Compute twist-free (tangent, normal, binormal) frames along a polyline."""
    n_pts = len(points)
    tangents: List[Vector] = []
    for i in range(n_pts):
        if i == 0:
            t = (points[1] - points[0]).normalized()
        elif i == n_pts - 1:
            t = (points[-1] - points[-2]).normalized()
        else:
            t = (points[i + 1] - points[i - 1]).normalized()
        tangents.append(t)

    frames: List[Tuple[Vector, Vector, Vector]] = []
    t0 = tangents[0]
    ref = Vector((1.0, 0.0, 0.0)) if abs(t0.x) < 0.85 else Vector((0.0, 1.0, 0.0))
    n0 = t0.cross(ref).normalized()
    b0 = t0.cross(n0).normalized()
    frames.append((t0, n0, b0))

    for i in range(1, n_pts):
        prev_t, prev_n, _ = frames[-1]
        cur_t = tangents[i]
        rot = prev_t.rotation_difference(cur_t)
        cur_n = (rot @ prev_n).normalized()
        cur_b = cur_t.cross(cur_n).normalized()
        frames.append((cur_t, cur_n, cur_b))
    return frames


def build_closed_loft_bmesh(
    rings: Sequence[Sequence[Vector]],
    ring_tip_weights: Optional[Sequence[float]] = None,
    tip_attr_name: Optional[str] = None,
    smooth: bool = True,
) -> bmesh.types.BMesh:
    """Create a closed manifold lofted BMesh from vertex rings, optionally storing a float tip mask."""
    bm = bmesh.new()
    v_rings = [[bm.verts.new(Vector(p)) for p in ring] for ring in rings]
    n_seg = len(v_rings[0])
    for ri in range(len(v_rings) - 1):
        r0, r1 = v_rings[ri], v_rings[ri + 1]
        for si in range(n_seg):
            nsi = (si + 1) % n_seg
            f = bm.faces.new((r0[si], r0[nsi], r1[nsi], r1[si]))
            f.smooth = smooth

    vc_start = bm.verts.new(sum((v.co for v in v_rings[0]), Vector()) / float(n_seg))
    for si in range(n_seg):
        f = bm.faces.new((v_rings[0][(si + 1) % n_seg], v_rings[0][si], vc_start))
        f.smooth = smooth

    vc_end = bm.verts.new(sum((v.co for v in v_rings[-1]), Vector()) / float(n_seg))
    for si in range(n_seg):
        f = bm.faces.new((v_rings[-1][si], v_rings[-1][(si + 1) % n_seg], vc_end))
        f.smooth = smooth

    if tip_attr_name and ring_tip_weights is not None:
        layer = bm.loops.layers.float.new(tip_attr_name)
        v_w = {}
        for ri, r_verts in enumerate(v_rings):
            w = float(ring_tip_weights[ri])
            for v in r_verts:
                v_w[v] = w
        v_w[vc_start] = float(ring_tip_weights[0])
        v_w[vc_end] = float(ring_tip_weights[-1])
        for f in bm.faces:
            for lp in f.loops:
                lp[layer] = v_w.get(lp.vert, 0.0)

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return bm


def set_sharp_by_angle(mesh: bpy.types.Mesh, angle_deg: float = 48.0) -> None:
    """Blender 5.3 weighted/smooth normal marking via BMesh edge angle."""
    bm = bmesh.new()
    bm.from_mesh(mesh)
    thresh = math.radians(angle_deg)
    for f in bm.faces:
        f.smooth = True
    for e in bm.edges:
        if len(e.link_faces) == 2:
            e.smooth = e.calc_face_angle(0.0) <= thresh
        else:
            e.smooth = False
    bm.to_mesh(mesh)
    bm.free()


def apply_all_modifiers(obj: bpy.types.Object) -> None:
    for m in list(obj.modifiers):
        with bpy.context.temp_override(object=obj, active_object=obj, selected_objects=[obj]):
            bpy.ops.object.modifier_apply(modifier=m.name)


# ---------------------------------------------------------------------------
# Shader Graph Helpers (Blender 5.3)
# ---------------------------------------------------------------------------
def _m_op(nt, op, a=None, b=None, clamp=False):
    n = nt.nodes.new("ShaderNodeMath")
    n.operation = op
    n.use_clamp = clamp
    if isinstance(a, (int, float)):
        n.inputs[0].default_value = float(a)
    elif a is not None:
        nt.links.new(a, n.inputs[0])
    if isinstance(b, (int, float)):
        n.inputs[1].default_value = float(b)
    elif b is not None:
        nt.links.new(b, n.inputs[1])
    return n.outputs[0]


def _m_smoothstep(nt, val_sock, from_min: float, from_max: float, to_min: float = 0.0, to_max: float = 1.0):
    mr = nt.nodes.new("ShaderNodeMapRange")
    mr.interpolation_type = "SMOOTHSTEP"
    mr.clamp = True
    mr.inputs["From Min"].default_value = float(from_min)
    mr.inputs["From Max"].default_value = float(from_max)
    mr.inputs["To Min"].default_value = float(to_min)
    mr.inputs["To Max"].default_value = float(to_max)
    nt.links.new(val_sock, mr.inputs["Value"])
    return mr.outputs["Result"]


def _m_ramp(nt, val_sock, stops):
    r = nt.nodes.new("ShaderNodeValToRGB")
    elts = r.color_ramp.elements
    while len(elts) > 2:
        elts.remove(elts[-1])
    elts[0].position, elts[0].color = stops[0][0], stops[0][1]
    elts[1].position, elts[1].color = stops[-1][0], stops[-1][1]
    for pos, col in stops[1:-1]:
        e = elts.new(pos)
        e.color = col
    nt.links.new(val_sock, r.inputs["Fac"])
    return r.outputs["Color"]


def _m_mix_float(nt, fac, a, b):
    n = nt.nodes.new("ShaderNodeMix")
    n.data_type = "FLOAT"
    n.clamp_factor = True
    if isinstance(fac, (int, float)):
        n.inputs["Factor"].default_value = float(fac)
    elif fac is not None:
        nt.links.new(fac, n.inputs["Factor"])
    if isinstance(a, (int, float)):
        n.inputs["A"].default_value = float(a)
    elif a is not None:
        nt.links.new(a, n.inputs["A"])
    if isinstance(b, (int, float)):
        n.inputs["B"].default_value = float(b)
    elif b is not None:
        nt.links.new(b, n.inputs["B"])
    return n.outputs["Result"]


def _m_mix_rgba(nt, fac, a, b):
    n = nt.nodes.new("ShaderNodeMix")
    n.data_type = "RGBA"
    n.clamp_factor = True
    if isinstance(fac, (int, float)):
        n.inputs["Factor"].default_value = float(fac)
    elif fac is not None:
        nt.links.new(fac, n.inputs["Factor"])
    if a is not None:
        nt.links.new(a, n.inputs["A"])
    if b is not None:
        nt.links.new(b, n.inputs["B"])
    return n.outputs["Result"]


def _configure_cycles_bake(scene: bpy.types.Scene) -> str:
    scene.render.engine = "CYCLES"
    prefs = bpy.context.preferences.addons.get("cycles")
    dev_used = "CPU"
    if prefs is not None:
        cp = prefs.preferences
        for backend in ("OPTIX", "CUDA"):
            try:
                cp.compute_device_type = backend
                cp.refresh_devices()
                gpus = [d for d in cp.devices if d.type == backend]
                if gpus:
                    for d in cp.devices:
                        d.use = d.type == backend
                    scene.cycles.device = "GPU"
                    dev_used = backend
                    break
            except Exception:
                continue
    if dev_used == "CPU":
        scene.cycles.device = "CPU"
    scene.cycles.samples = 16
    scene.cycles.use_denoising = False
    scene.render.bake.margin = 6
    scene.render.bake.use_clear = True
    return dev_used


def _bake_pbr_maps(
    scene: bpy.types.Scene,
    target_obj: bpy.types.Object,
    bake_mat: bpy.types.Material,
    prefix: str,
    res: int,
) -> bpy.types.Material:
    """Bake DIFFUSE, OpenGL TANGENT NORMAL, ROUGHNESS, and AO into packed PBR material."""
    target_obj.data.materials.clear()
    target_obj.data.materials.append(bake_mat)

    nt = bake_mat.node_tree
    img_diff = bpy.data.images.new(f"{prefix}_diff", res, res, alpha=False)
    img_norm = bpy.data.images.new(f"{prefix}_nor_gl", res, res, alpha=False)
    img_norm.colorspace_settings.name = "Non-Color"
    img_rgh = bpy.data.images.new(f"{prefix}_rgh", res, res, alpha=False)
    img_rgh.colorspace_settings.name = "Non-Color"
    img_ao = bpy.data.images.new(f"{prefix}_ao", res, res, alpha=False)
    img_ao.colorspace_settings.name = "Non-Color"

    tex_node = nt.nodes.new("ShaderNodeTexImage")
    nt.nodes.active = tex_node

    bpy.ops.object.select_all(action="DESELECT")
    with bpy.context.temp_override(object=target_obj, active_object=target_obj, selected_objects=[target_obj]):
        target_obj.select_set(True)

        tex_node.image = img_diff
        scene.render.bake.use_pass_direct = False
        scene.render.bake.use_pass_indirect = False
        scene.render.bake.use_pass_color = True
        bpy.ops.object.bake(type="DIFFUSE")

        tex_node.image = img_norm
        scene.render.bake.normal_space = "TANGENT"
        scene.render.bake.normal_r = "POS_X"
        scene.render.bake.normal_g = "POS_Y"
        scene.render.bake.normal_b = "POS_Z"
        bpy.ops.object.bake(type="NORMAL")

        tex_node.image = img_rgh
        bpy.ops.object.bake(type="ROUGHNESS")

        tex_node.image = img_ao
        bpy.ops.object.bake(type="AO")

    for im in (img_diff, img_norm, img_rgh, img_ao):
        im.pack()

    mat_out = bpy.data.materials.new(f"{prefix}_pbr")
    mat_out.use_backface_culling = True
    pnt = mat_out.node_tree
    bsdf = pnt.nodes.get("Principled BSDF")
    if bsdf is None:
        pnt.nodes.clear()
        out = pnt.nodes.new("ShaderNodeOutputMaterial")
        bsdf = pnt.nodes.new("ShaderNodeBsdfPrincipled")
        pnt.links.new(bsdf.outputs["BSDF"], out.inputs["Surface"])

    if "Specular IOR Level" in bsdf.inputs:
        bsdf.inputs["Specular IOR Level"].default_value = 0.28

    t_diff = pnt.nodes.new("ShaderNodeTexImage")
    t_diff.image = img_diff
    t_ao = pnt.nodes.new("ShaderNodeTexImage")
    t_ao.image = img_ao
    ao_soft = _m_mix_float(pnt, 0.26, 1.0, t_ao.outputs["Color"])
    mix_ao = pnt.nodes.new("ShaderNodeMix")
    mix_ao.data_type = "RGBA"
    mix_ao.blend_type = "MULTIPLY"
    mix_ao.inputs["Factor"].default_value = 1.0
    pnt.links.new(t_diff.outputs["Color"], mix_ao.inputs["A"])
    pnt.links.new(ao_soft, mix_ao.inputs["B"])
    pnt.links.new(mix_ao.outputs["Result"], bsdf.inputs["Base Color"])

    t_rgh = pnt.nodes.new("ShaderNodeTexImage")
    t_rgh.image = img_rgh
    pnt.links.new(t_rgh.outputs["Color"], bsdf.inputs["Roughness"])

    t_nrm = pnt.nodes.new("ShaderNodeTexImage")
    t_nrm.image = img_norm
    nrm_map = pnt.nodes.new("ShaderNodeNormalMap")
    nrm_map.inputs["Strength"].default_value = 1.0
    pnt.links.new(t_nrm.outputs["Color"], nrm_map.inputs["Color"])
    pnt.links.new(nrm_map.outputs["Normal"], bsdf.inputs["Normal"])

    target_obj.data.materials.clear()
    target_obj.data.materials.append(mat_out)
    bpy.data.materials.remove(bake_mat)
    return mat_out


# ---------------------------------------------------------------------------
# 1. Heavyweight Siberian Maral Core + Shaggy Layered Mane + Cupped Ears
# ---------------------------------------------------------------------------
def build_stag_body_core(scene: bpy.types.Scene) -> bpy.types.Object:
    mb = bpy.data.metaballs.new("StagMetaCore")
    mb.resolution = 0.0088
    mb.threshold = 0.60

    def add_ell(
        pos: Sequence[float],
        rx: float,
        ry: float,
        rz: float,
        rot: Sequence[float] = (0.0, 0.0, 0.0),
        stiff: float = 2.0,
        neg: bool = False,
    ) -> None:
        el = mb.elements.new(type="ELLIPSOID")
        el.co = Vector(pos)
        r_max = max(rx, ry, rz)
        el.radius = r_max * 1.44
        el.size_x = rx / r_max
        el.size_y = ry / r_max
        el.size_z = rz / r_max
        el.stiffness = stiff
        el.use_negative = neg
        if any(rot):
            el.rotation = Euler(rot, "XYZ").to_quaternion()

    def add_capsule(
        p0: Sequence[float],
        p1: Sequence[float],
        r0: float,
        r1: float,
        steps: int = 12,
        sx: float = 1.0,
        sy: float = 1.0,
        sz: float = 1.0,
        rot: Sequence[float] = (0.0, 0.0, 0.0),
        stiff: float = 2.0,
    ) -> None:
        v0, v1 = Vector(p0), Vector(p1)
        for i in range(steps):
            t = i / max(steps - 1, 1)
            p = v0.lerp(v1, t)
            r = r0 + (r1 - r0) * t
            el = mb.elements.new(type="ELLIPSOID")
            el.co = p
            el.radius = r * 1.40
            el.size_x, el.size_y, el.size_z = sx, sy, sz
            el.stiffness = stiff
            if any(rot):
                el.rotation = Euler(rot, "XYZ").to_quaternion()

    def add_tapered_chain(
        pts_radii: Sequence[Tuple[Sequence[float], Sequence[float]]],
        steps_seg: int = 8,
        stiff: float = 2.05,
    ) -> None:
        for idx in range(len(pts_radii) - 1):
            p0, r0 = Vector(pts_radii[idx][0]), Vector(pts_radii[idx][1])
            p1, r1 = Vector(pts_radii[idx + 1][0]), Vector(pts_radii[idx + 1][1])
            for k in range(steps_seg):
                t = k / float(steps_seg)
                pos = p0.lerp(p1, t)
                rad = r0.lerp(r1, t)
                add_ell(pos, rad.x, rad.y, rad.z, stiff=stiff)
        add_ell(pts_radii[-1][0], *pts_radii[-1][1], stiff=stiff)

    # --- Heavyweight Torso: Deep Brisket/Ribcage (belly down to Z ~ 0.68-0.74m) + Broad Croup ---
    add_ell((0.0, -0.44, 0.92), 0.215, 0.24, 0.265, rot=(math.radians(14), 0, 0), stiff=2.1)   # Deep broad brisket
    add_ell((0.0, -0.32, 1.22), 0.175, 0.25, 0.165, rot=(math.radians(-8), 0, 0), stiff=2.1)   # Muscular withers
    add_ell((0.0, -0.10, 1.01), 0.255, 0.30, 0.285, stiff=2.0)                                 # Deep ribcage barrel
    add_ell((0.0, 0.16, 1.04), 0.242, 0.28, 0.260, stiff=2.0)                                  # Full mid-barrel & flank
    add_ell((0.0, 0.40, 1.10), 0.215, 0.24, 0.215, rot=(math.radians(-6), 0, 0), stiff=2.05)   # Broad lumbar loin
    add_ell((0.0, 0.56, 1.10), 0.220, 0.22, 0.205, rot=(math.radians(-20), 0, 0), stiff=2.05)  # Broad sloped croup
    add_ell((0.0, 0.66, 1.02), 0.165, 0.145, 0.155, stiff=2.05)                                # Caudal rump pad
    add_capsule((0.0, 0.73, 1.10), (0.0, 0.79, 0.94), 0.046, 0.022, steps=8, sx=1.15, sy=0.85, stiff=2.2)

    # Subtle flank tuck strictly forward of y=0.33 so femur/stifle remain solidly thick
    add_ell((0.0, 0.24, 0.72), 0.175, 0.135, 0.075, rot=(math.radians(-10), 0, 0), stiff=1.85, neg=True)

    # --- Thick Proud Stag Neck & Multi-Layered Shaggy Winter Mane Silhouette ---
    add_tapered_chain(
        [
            ((0.0, -0.44, 1.04), (0.175, 0.215, 0.215)),
            ((0.0, -0.54, 1.21), (0.148, 0.185, 0.190)),
            ((0.0, -0.63, 1.38), (0.118, 0.148, 0.150)),
            (head_world_pos((0.0, -0.68, 1.58)), (0.105, 0.128, 0.130)),
        ],
        steps_seg=9,
        stiff=2.1,
    )
    # Deep cohesive throat/chest mane core + staggered shaggy winter ruff flowing smoothly into sternum keel
    add_capsule((0.0, -0.42, 0.86), (0.0, -0.58, 1.18), 0.116, 0.096, steps=10, sx=0.88, sy=1.15, sz=1.08, stiff=2.05)
    add_capsule((0.0, -0.58, 1.18), head_world_pos((0.0, -0.69, 1.50)), 0.094, 0.065, steps=10, sx=0.82, sy=1.12, sz=1.08, stiff=2.05)

    for idx in range(6):
        t = idx / 5.0
        pz = 0.90 + t * 0.48
        py = -0.44 - t * 0.23
        base_p = head_world_pos((0.0, py, pz + 0.07)) if pz > 1.22 else Vector((0.0, py, pz))
        for lat_s in (0.0, -1.0, 1.0):
            if idx in (0, 5) and lat_s != 0.0:
                continue
            off_x = lat_s * (0.068 - 0.022 * t)
            r_lock = (0.054 if lat_s == 0.0 else 0.042) - 0.014 * t
            fwd_y = -0.036 if lat_s == 0.0 else -0.022
            drop_y = (fwd_y - 0.010) if idx > 0 else (fwd_y + 0.025)
            add_capsule(
                base_p + Vector((off_x, fwd_y * 0.5, 0.030)),
                base_p + Vector((off_x * 1.10, drop_y, -0.075)),
                r_lock,
                r_lock * 0.55,
                steps=6,
                sx=0.90,
                sy=1.05,
                sz=1.15,
                stiff=2.05,
            )

    # --- Stronger Cervid Head (Broad brow, full cheeks, sturdy nose bridge) ---
    cranium_rot = head_world_rot((math.radians(23), 0.0, 0.0))
    add_ell(head_world_pos((0.0, -0.75, 1.675)), 0.088, 0.106, 0.090, rot=cranium_rot, stiff=2.2)   # Cranium
    add_ell(head_world_pos((0.0, -0.81, 1.668)), 0.078, 0.080, 0.068, rot=cranium_rot, stiff=2.2)   # Broad forehead
    add_ell(head_world_pos((0.0, -0.785, 1.535)), 0.050, 0.050, 0.032, stiff=2.0, neg=True)          # Throat-latch hollow

    for s in (-1.0, 1.0):
        # Antler pedicles
        add_capsule(
            head_world_pos((s * 0.052, -0.75, 1.72)),
            head_world_pos((s * 0.062, -0.745, 1.788)),
            0.038,
            0.036,
            steps=6,
            stiff=2.4,
        )
        # Orbital recesses, preorbital tear pocket, brow ridge, full cheeks, auricular cuffs
        add_ell(head_world_pos((s * 0.077, -0.825, 1.666)), 0.024, 0.026, 0.022, stiff=2.2, neg=True)
        add_ell(head_world_pos((s * 0.068, -0.862, 1.652)), 0.014, 0.016, 0.012, stiff=2.1, neg=True)
        add_ell(head_world_pos((s * 0.065, -0.822, 1.692)), 0.028, 0.038, 0.020, rot=cranium_rot, stiff=2.3)
        add_ell(head_world_pos((s * 0.058, -0.795, 1.604)), 0.052, 0.062, 0.048, rot=cranium_rot, stiff=2.15)
        add_ell(head_world_pos((s * 0.074, -0.708, 1.712)), 0.032, 0.032, 0.028, stiff=2.25)

    # Fuller tapered stag snout & mandible
    add_capsule(
        head_world_pos((0.0, -0.82, 1.650)),
        head_world_pos((0.0, -0.995, 1.572)),
        0.072,
        0.046,
        steps=11,
        sx=0.90,
        sy=1.0,
        sz=0.94,
        rot=head_world_rot((math.radians(22), 0, 0)),
        stiff=2.3,
    )
    add_capsule(
        head_world_pos((0.0, -0.80, 1.594)),
        head_world_pos((0.0, -0.980, 1.538)),
        0.050,
        0.033,
        steps=10,
        sx=0.84,
        sy=1.0,
        sz=0.80,
        rot=head_world_rot((math.radians(20), 0, 0)),
        stiff=2.25,
    )

    # --- Sturdy, Tendon-Deep Cervid Forelegs (Symmetric Neutral Bind Pose) ---
    for s in (-1.0, 1.0):
        dy = 0.0
        add_ell((s * 0.195, -0.34 + dy * 0.15, 1.10), 0.105, 0.145, 0.195, rot=(math.radians(-14), s * math.radians(-5), 0), stiff=2.1)
        add_ell((s * 0.205, -0.20 + dy * 0.10, 1.02), 0.092, 0.165, 0.165, rot=(math.radians(-6), 0, 0), stiff=2.0)
        add_ell((s * 0.180, -0.25 + dy * 0.25, 0.85), 0.090, 0.118, 0.155, rot=(math.radians(10), 0, 0), stiff=2.1)
        add_tapered_chain(
            [
                ((s * 0.168, -0.24 + dy * 0.35, 0.74), (0.076, 0.090, 0.082)),   # Muscular elbow
                ((s * 0.156, -0.28 + dy * 0.62, 0.56), (0.056, 0.068, 0.064)),   # Strong forearm
                ((s * 0.145, -0.30 + dy * 0.90, 0.40), (0.044, 0.052, 0.048)),   # Sturdy carpal knee
                ((s * 0.140, -0.31 + dy * 1.00, 0.25), (0.034, 0.042, 0.040)),   # Tendon-deep cannon
                ((s * 0.140, -0.315 + dy * 1.02, 0.13), (0.040, 0.045, 0.040)),  # Chunky fetlock
                ((s * 0.140, -0.345 + dy * 1.04, 0.055), (0.036, 0.040, 0.036)), # Sturdy pastern
            ],
            steps_seg=8,
            stiff=2.25,
        )

    # --- Sturdy, Muscular Cervid Hindlegs (Symmetric Neutral Bind Pose) ---
    for s in (-1.0, 1.0):
        dy_h = 0.0
        add_ell((s * 0.198, 0.54 + dy_h * 0.20, 1.04), 0.115, 0.170, 0.195, rot=(math.radians(16), 0, 0), stiff=2.1)
        add_ell((s * 0.192, 0.47 + dy_h * 0.26, 0.89), 0.112, 0.168, 0.165, stiff=2.1)
        add_ell((s * 0.184, 0.39 + dy_h * 0.36, 0.79), 0.094, 0.132, 0.138, rot=(math.radians(-16), 0, 0), stiff=2.1)
        add_tapered_chain(
            [
                ((s * 0.178, 0.44 + dy_h * 0.42, 0.88), (0.098, 0.135, 0.120)),   # High thigh bridge
                ((s * 0.170, 0.45 + dy_h * 0.50, 0.74), (0.082, 0.108, 0.094)),   # Stifle / lower thigh
                ((s * 0.158, 0.58 + dy_h * 0.72, 0.59), (0.060, 0.078, 0.066)),   # Muscular gaskin
                ((s * 0.150, 0.67 + dy_h * 0.88, 0.46), (0.046, 0.062, 0.052)),   # Wide angular hock
                ((s * 0.146, 0.625 + dy_h * 0.94, 0.29), (0.036, 0.045, 0.042)),  # Tendon-deep hind cannon
                ((s * 0.144, 0.575 + dy_h * 0.98, 0.13), (0.040, 0.046, 0.040)),  # Chunky fetlock
                ((s * 0.144, 0.542 + dy_h * 1.00, 0.055), (0.036, 0.040, 0.036)), # Sturdy pastern
            ],
            steps_seg=8,
            stiff=2.25,
        )
        add_capsule(
            (s * 0.154, 0.60 + dy_h * 0.72, 0.64),
            (s * 0.150, 0.685 + dy_h * 0.88, 0.47),
            0.028,
            0.032,
            steps=6,
            sx=0.72,
            sy=1.0,
            sz=1.0,
            stiff=2.2,
        )

    mb_obj = bpy.data.objects.new("StagMetaCoreObj", mb)
    scene.collection.objects.link(mb_obj)

    depsgraph = bpy.context.evaluated_depsgraph_get()
    eval_obj = mb_obj.evaluated_get(depsgraph)
    raw_mesh = bpy.data.meshes.new_from_object(eval_obj)
    bpy.data.objects.remove(mb_obj, do_unlink=True)
    bpy.data.metaballs.remove(mb)

    coat_obj = bpy.data.objects.new("StagCoatMesh", raw_mesh)
    scene.collection.objects.link(coat_obj)

    # 1. Voxel Remesh + Light Smooth
    rem = coat_obj.modifiers.new("VoxelRemesh", type="REMESH")
    rem.mode = "VOXEL"
    rem.voxel_size = 0.0085
    rem.use_smooth_shade = True

    sm = coat_obj.modifiers.new("OrganicSmooth", type="SMOOTH")
    sm.factor = 0.42
    sm.iterations = 2
    apply_all_modifiers(coat_obj)

    # 2. Subtle physical winter fur-tuft displacement masked to FurZone (torso/neck/mane/thighs only)
    vg_fur = coat_obj.vertex_groups.new(name="FurZone")
    for v in coat_obj.data.vertices:
        p = v.co
        # Fade in above knee/hock (Z > 0.44), fade out forward on face (Y < -0.68 and Z > 1.42)
        wz = max(0.0, min(1.0, (p.z - 0.42) / 0.14))
        wface = 1.0 - max(0.0, min(1.0, (-p.y - 0.66) / 0.12)) * max(0.0, min(1.0, (p.z - 1.38) / 0.14))
        w = wz * wface
        if w > 0.01:
            vg_fur.add([v.index], w, "REPLACE")

    fur_tex = bpy.data.textures.new("_StagFurClumpTex", type="CLOUDS")
    fur_tex.noise_scale = 0.045
    fur_tex.noise_depth = 3
    disp = coat_obj.modifiers.new("StagFurDisplace", type="DISPLACE")
    disp.texture = fur_tex
    disp.texture_coords = "OBJECT"
    disp.vertex_group = "FurZone"
    disp.strength = 0.0085
    disp.mid_level = 0.5

    dec = coat_obj.modifiers.new("CoatDecimate", type="DECIMATE")
    dec.decimate_type = "COLLAPSE"
    dec.ratio = 0.44
    apply_all_modifiers(coat_obj)
    bpy.data.textures.remove(fur_tex)
    if "FurZone" in coat_obj.vertex_groups:
        coat_obj.vertex_groups.remove(coat_obj.vertex_groups["FurZone"])

    bm_body = bmesh.new()
    bm_body.from_mesh(coat_obj.data)
    cup_b = bm_body.loops.layers.float.new("InnerEarCup")
    for f in bm_body.faces:
        for lp in f.loops:
            lp[cup_b] = 0.0
    bm_body.to_mesh(coat_obj.data)
    bm_body.free()

    # --- Large Cupped Tulip Deer Ears ---
    ear_objs: List[bpy.types.Object] = []
    for s in (-1.0, 1.0):
        ear_base = head_world_pos((s * 0.074, -0.708, 1.712))
        dir_local = Vector((s * 0.72, 0.36, 0.56)).normalized()
        front_local = Vector((s * 0.36, -0.88, 0.30)).normalized()
        ear_dir = (HEAD_ROT_MAT @ dir_local).normalized()
        f_tmp = (HEAD_ROT_MAT @ front_local).normalized()
        ear_front = (f_tmp - ear_dir * f_tmp.dot(ear_dir)).normalized()
        ear_lat = ear_dir.cross(ear_front).normalized()

        ear_stations = [
            (-0.015, 0.026, 0.015, 0.004, 0.000),
            (0.035, 0.044, 0.012, 0.016, 0.004),
            (0.092, 0.052, 0.009, 0.020, 0.008),
            (0.148, 0.043, 0.007, 0.015, 0.010),
            (0.196, 0.023, 0.005, 0.007, 0.006),
            (0.228, 0.007, 0.003, 0.001, 0.000),
        ]
        rings: List[List[Vector]] = []
        ring_is_inner: List[List[float]] = []
        n_ring = 16
        for t_len, w_lat, t_b, cup_d, f_crv in ear_stations:
            ring: List[Vector] = []
            w_vals: List[float] = []
            u_norm = max(0.0, min(1.0, t_len / 0.228))
            for k in range(n_ring):
                ang = 2.0 * math.pi * k / float(n_ring)
                lx = math.cos(ang) * w_lat
                sn = math.sin(ang)
                edge_sq = max(0.0, 1.0 - (lx / max(w_lat, 1e-4)) ** 2)
                if sn >= 0.0:
                    lf = f_crv - cup_d * edge_sq + 0.0025
                    cup_val = edge_sq * (1.0 - 0.35 * u_norm) if 0.08 < u_norm < 0.88 else 0.0
                else:
                    lf = f_crv + sn * t_b - cup_d * 0.45 * edge_sq
                    cup_val = 0.0
                wp = ear_base + ear_dir * t_len + ear_lat * lx + ear_front * lf
                ring.append(wp)
                w_vals.append(cup_val)
            rings.append(ring)
            ring_is_inner.append(w_vals)

        bm_ear = build_closed_loft_bmesh(rings, smooth=True)
        cup_e = bm_ear.loops.layers.float.new("InnerEarCup")
        v_map = {}
        bm_ear.verts.ensure_lookup_table()
        idx_v = 0
        for r_pts, w_row in zip(rings, ring_is_inner):
            for k_idx in range(len(r_pts)):
                v_map[bm_ear.verts[idx_v]] = w_row[k_idx]
                idx_v += 1
        for f in bm_ear.faces:
            for lp in f.loops:
                lp[cup_e] = v_map.get(lp.vert, 0.0)

        me_ear = bpy.data.meshes.new(f"StagEar_{'L' if s > 0 else 'R'}_M")
        bm_ear.to_mesh(me_ear)
        bm_ear.free()
        o_ear = bpy.data.objects.new(f"StagEar_{'L' if s > 0 else 'R'}", me_ear)
        scene.collection.objects.link(o_ear)
        sub = o_ear.modifiers.new("EarSubsurf", type="SUBSURF")
        sub.levels = 2
        sub.render_levels = 2
        apply_all_modifiers(o_ear)
        ear_objs.append(o_ear)

    bpy.ops.object.select_all(action="DESELECT")
    for ob in [coat_obj] + ear_objs:
        ob.select_set(True)
    bpy.context.view_layer.objects.active = coat_obj
    bpy.ops.object.join()

    set_sharp_by_angle(coat_obj.data, 58.0)

    bpy.ops.object.select_all(action="DESELECT")
    with bpy.context.temp_override(object=coat_obj, active_object=coat_obj, selected_objects=[coat_obj]):
        coat_obj.select_set(True)
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.select_all(action="SELECT")
        bpy.ops.uv.smart_project(angle_limit=math.radians(62.0), island_margin=0.008)
        bpy.ops.object.mode_set(mode="OBJECT")

    return coat_obj


# ---------------------------------------------------------------------------
# 2. 10-Point (5x5) Lyre-Curved Fluted & Pearled Branching Antlers
# ---------------------------------------------------------------------------
def _build_antler_branch(
    ctrl_pts: Sequence[Sequence[float]],
    radii_pts: Sequence[float],
    n_seg: int = 24,
    steps_per_seg: int = 6,
    flute_amp: float = 0.095,
    pearl_cutoff: float = 0.72,
    tip_start: float = 0.68,
    seed_offset: float = 0.0,
) -> bmesh.types.BMesh:
    """Build a tapered curved antler beam or tine with longitudinal bone flutes + per-tip ivory mask."""
    spine = catmull_rom_chain(ctrl_pts, steps_per_seg=steps_per_seg)
    n_pts = len(spine)
    frames = parallel_transport_frames(spine)
    radii = np.interp(
        np.linspace(0.0, 1.0, n_pts),
        np.linspace(0.0, 1.0, len(radii_pts)),
        np.array(radii_pts, dtype=np.float64),
    )

    rings: List[List[Vector]] = []
    tip_weights: List[float] = []
    for i, (pt, (t_v, n_v, b_v), rad) in enumerate(zip(spine, frames, radii)):
        u = i / float(max(n_pts - 1, 1))
        rough_w = max(0.0, 1.0 - max(0.0, (u - 0.12) / max(0.05, pearl_cutoff - 0.12)))
        tip_w = max(0.0, min(1.0, (u - tip_start) / max(0.05, 1.0 - tip_start)))
        tip_weights.append(tip_w * tip_w * (3.0 - 2.0 * tip_w))

        ring: List[Vector] = []
        for k in range(n_seg):
            ang = 2.0 * math.pi * k / float(n_seg)
            flute = math.cos(ang * 5.0 + u * 2.5 + seed_offset) * flute_amp * rough_w
            pearl = (
                math.sin(ang * 12.0 + u * 28.0 + seed_offset)
                * math.cos(ang * 7.0 - u * 20.0)
                * 0.075
                * rough_w
            )
            r_eff = max(0.0026, float(rad) * (1.0 + flute + pearl))
            ring.append(pt + (n_v * math.cos(ang) + b_v * math.sin(ang)) * r_eff)
        rings.append(ring)

    return build_closed_loft_bmesh(rings, ring_tip_weights=tip_weights, tip_attr_name="TipMask", smooth=True)


def _build_antler_burr(
    base_pt: Vector,
    axis_dir: Vector,
    radius: float = 0.045,
    height: float = 0.030,
    seed: float = 0.0,
) -> bmesh.types.BMesh:
    """Sculpted knobby coronet burr seated flush on the cranial pedicle."""
    ax = axis_dir.normalized()
    ref = Vector((1.0, 0.0, 0.0)) if abs(ax.x) < 0.85 else Vector((0.0, 1.0, 0.0))
    u_ax = ax.cross(ref).normalized()
    v_ax = ax.cross(u_ax).normalized()
    rings: List[List[Vector]] = []
    n_seg = 30
    prof = [
        (-height * 0.45, 0.68, 0.02),
        (-height * 0.15, 0.96, 0.14),
        (height * 0.10, 1.08, 0.18),
        (height * 0.35, 0.98, 0.13),
        (height * 0.62, 0.72, 0.04),
    ]
    for z_off, r_sc, lobe in prof:
        ring: List[Vector] = []
        for k in range(n_seg):
            ang = 2.0 * math.pi * k / float(n_seg)
            knob = 1.0 + lobe * (0.65 * math.cos(ang * 14.0 + seed) + 0.35 * math.sin(ang * 9.0 - seed))
            r_eff = radius * r_sc * knob
            ring.append(base_pt + ax * z_off + (u_ax * math.cos(ang) + v_ax * math.sin(ang)) * r_eff)
        rings.append(ring)
    return build_closed_loft_bmesh(rings, ring_tip_weights=[0.0] * len(rings), tip_attr_name="TipMask", smooth=True)


def build_stag_antlers(scene: bpy.types.Scene) -> bpy.types.Object:
    """Build heavy, asymmetrical 10-point (5x5) Siberian Maral lyre-curved antlers."""
    part_bms: List[bmesh.types.BMesh] = []

    for s in (-1.0, 1.0):
        asym_h = 1.03 if s > 0 else 0.97
        asym_spread = 1.04 if s < 0 else 0.96
        seed = 0.7 if s > 0 else 2.2

        def ap(x: float, y: float, z: float) -> Vector:
            return head_world_pos((
                s * x * asym_spread,
                y,
                1.78 + (z - 1.78) * asym_h,
            ))

        ped = ap(0.062, -0.745, 1.780)
        beam_pts = [
            ped,
            ap(0.124, -0.665, 1.848),
            ap(0.232, -0.560, 1.970),
            ap(0.326, -0.460, 2.115),
            ap(0.346, -0.420, 2.240),
            ap(0.300, -0.435, 2.325),
            ap(0.240, -0.485, 2.375),
        ]
        beam_r = [0.034, 0.029, 0.024, 0.020, 0.017, 0.012, 0.0052]
        part_bms.append(_build_antler_branch(beam_pts, beam_r, n_seg=26, steps_per_seg=6, flute_amp=0.10, tip_start=0.78, seed_offset=seed))

        burr_dir = (beam_pts[1] - beam_pts[0]).normalized()
        part_bms.append(_build_antler_burr(ped + burr_dir * 0.006, burr_dir, radius=0.045, height=0.030, seed=seed))

        brow_pts = [
            ap(0.074, -0.730, 1.798),
            ap(0.088, -0.842, 1.808),
            ap(0.102, -0.945, 1.862),
            ap(0.106, -0.975, 1.952),
        ]
        part_bms.append(_build_antler_branch(brow_pts, [0.023, 0.0165, 0.0105, 0.0046], n_seg=20, steps_per_seg=5, flute_amp=0.08, tip_start=0.58, seed_offset=seed + 1.0))

        bez_pts = [
            ap(0.124, -0.665, 1.848),
            ap(0.164, -0.785, 1.898),
            ap(0.194, -0.875, 1.982),
            ap(0.188, -0.895, 2.078),
        ]
        part_bms.append(_build_antler_branch(bez_pts, [0.021, 0.0155, 0.0098, 0.0044], n_seg=20, steps_per_seg=5, flute_amp=0.08, tip_start=0.58, seed_offset=seed + 2.0))

        trez_pts = [
            ap(0.234, -0.558, 1.976),
            ap(0.290, -0.665, 2.048),
            ap(0.310, -0.745, 2.158),
            ap(0.282, -0.765, 2.268),
        ]
        part_bms.append(_build_antler_branch(trez_pts, [0.020, 0.0148, 0.0095, 0.0044], n_seg=20, steps_per_seg=5, flute_amp=0.07, tip_start=0.60, seed_offset=seed + 3.0))

        crown_front_pts = [
            ap(0.340, -0.425, 2.225),
            ap(0.342, -0.510, 2.295),
            ap(0.310, -0.565, 2.370),
            ap(0.262, -0.575, 2.420),
        ]
        part_bms.append(_build_antler_branch(crown_front_pts, [0.017, 0.0125, 0.0082, 0.0042], n_seg=18, steps_per_seg=5, flute_amp=0.05, tip_start=0.55, seed_offset=seed + 4.0))

        crown_rear_pts = [
            ap(0.338, -0.422, 2.252),
            ap(0.356, -0.355, 2.315),
            ap(0.340, -0.315, 2.382),
        ]
        part_bms.append(_build_antler_branch(crown_rear_pts, [0.016, 0.0105, 0.0042], n_seg=16, steps_per_seg=4, flute_amp=0.05, tip_start=0.50, seed_offset=seed + 5.0))

    bm_all = bmesh.new()
    for b_p in part_bms:
        me_tmp = bpy.data.meshes.new("_tmp_ant")
        b_p.to_mesh(me_tmp)
        b_p.free()
        bm_all.from_mesh(me_tmp)
        bpy.data.meshes.remove(me_tmp)

    me_ant = bpy.data.meshes.new("StagAntlersMesh_M")
    bm_all.to_mesh(me_ant)
    bm_all.free()
    set_sharp_by_angle(me_ant, 50.0)

    ant_obj = bpy.data.objects.new("StagAntlersMesh", me_ant)
    scene.collection.objects.link(ant_obj)

    bpy.ops.object.select_all(action="DESELECT")
    with bpy.context.temp_override(object=ant_obj, active_object=ant_obj, selected_objects=[ant_obj]):
        ant_obj.select_set(True)
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.select_all(action="SELECT")
        bpy.ops.uv.smart_project(angle_limit=math.radians(60.0), island_margin=0.01)
        bpy.ops.object.mode_set(mode="OBJECT")

    return ant_obj


# ---------------------------------------------------------------------------
# 3. Bold Cloven Hooves, Dewclaws, Horizontal-Pupil Eyes & Wet Black Rhinarium
# ---------------------------------------------------------------------------
def build_hooves_and_details(scene: bpy.types.Scene) -> Tuple[bpy.types.Object, bpy.types.Object, bpy.types.Object]:
    hoof_bms: List[bmesh.types.BMesh] = []
    foot_anchors = [
        (True, -1.0, -0.140, -0.345, -0.315),
        (True, 1.0, 0.140, -0.345, -0.315),
        (False, -1.0, -0.144, 0.542, 0.575),
        (False, 1.0, 0.144, 0.542, 0.575),
    ]

    for _is_fore, _s, fx, py_pas, py_fet in foot_anchors:
        for toe_side in (-1.0, 1.0):
            cx = fx + toe_side * 0.021
            sole_pts = [
                (0.000, (0.0185, 0.028, 0.068)),   # Coronet cuff bedded inside sturdier pastern
                (0.020, (0.0200, 0.035, 0.044)),
                (0.044, (0.0205, 0.043, 0.020)),
                (0.064, (0.0185, 0.045, 0.002)),
            ]
            rings: List[List[Vector]] = []
            for idx_z, (_drop_z, (rx, ry, z_base)) in enumerate(sole_pts):
                ring: List[Vector] = []
                y_fwd = -0.018 - idx_z * 0.011
                x_shift = -toe_side * (0.0035 * (idx_z / 3.0))
                for k in range(14):
                    ang = 2.0 * math.pi * k / 14.0
                    lx = math.cos(ang) * rx
                    if toe_side * lx < 0.0:
                        lx *= 0.45
                    ly = math.sin(ang) * ry
                    if ly < 0.0:
                        ly *= 1.35
                    vz = 0.0 if idx_z == len(sole_pts) - 1 else max(0.0, z_base + (0.009 if idx_z == 0 else 0.0))
                    ring.append(Vector((cx + x_shift + lx, py_pas + y_fwd + ly, vz)))
                rings.append(ring)
            cap_ring = [Vector((v.x, v.y, 0.0)) for v in rings[-1]]
            rings.append(cap_ring)
            hoof_bms.append(build_closed_loft_bmesh(rings, smooth=True))

        # Bold compact rear dewclaws hugging the fetlock back
        for dc_side in (-1.0, 1.0):
            dc_rings: List[List[Vector]] = []
            for dz, dy, dr in [(0.005, 0.010, 0.0115), (-0.005, 0.021, 0.0088), (-0.014, 0.028, 0.0038)]:
                dc_rings.append([
                    Vector((
                        fx + dc_side * 0.018 + math.cos(2.0 * math.pi * k / 8.0) * dr,
                        py_fet + dy,
                        0.125 + dz + math.sin(2.0 * math.pi * k / 8.0) * dr,
                    ))
                    for k in range(8)
                ])
            hoof_bms.append(build_closed_loft_bmesh(dc_rings, smooth=True))

    bm_hoof = bmesh.new()
    for hb in hoof_bms:
        mt = bpy.data.meshes.new("_tmp_h")
        hb.to_mesh(mt)
        hb.free()
        bm_hoof.from_mesh(mt)
        bpy.data.meshes.remove(mt)
    me_hoof = bpy.data.meshes.new("StagHoovesMesh_M")
    bm_hoof.to_mesh(me_hoof)
    bm_hoof.free()
    set_sharp_by_angle(me_hoof, 42.0)
    hoof_obj = bpy.data.objects.new("StagHoovesMesh", me_hoof)
    scene.collection.objects.link(hoof_obj)

    bpy.ops.object.select_all(action="DESELECT")
    with bpy.context.temp_override(object=hoof_obj, active_object=hoof_obj, selected_objects=[hoof_obj]):
        hoof_obj.select_set(True)
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.select_all(action="SELECT")
        bpy.ops.uv.smart_project(angle_limit=math.radians(60.0), island_margin=0.01)
        bpy.ops.object.mode_set(mode="OBJECT")

    # --- Cervid Eyes (horizontal oval deer pupil) + Matched Rotated Eyelid Rims ---
    eye_objs: List[bpy.types.Object] = []
    dark_bms: List[bmesh.types.BMesh] = []
    for s in (-1.0, 1.0):
        r_eye = 0.0175
        bm_e = bmesh.new()
        bmesh.ops.create_uvsphere(bm_e, u_segments=24, v_segments=16, radius=r_eye)
        for f in bm_e.faces:
            f.smooth = True
        uv_e = bm_e.loops.layers.uv.verify()
        for f in bm_e.faces:
            for lp in f.loops:
                co = lp.vert.co
                u_t = (co.y / (2.0 * r_eye)) * -s + 0.5
                v_t = (co.z / (2.0 * r_eye)) + 0.5
                lp[uv_e].uv = (u_t, v_t)
        me_e = bpy.data.meshes.new(f"StagEye_{'L' if s > 0 else 'R'}_M")
        bm_e.to_mesh(me_e)
        bm_e.free()

        eye_loc = head_world_pos((s * 0.066, -0.825, 1.666))
        eye_rot = head_world_rot((0.0, 0.0, s * math.radians(-26.0)))
        eye_mat_w = Matrix.Translation(eye_loc) @ Euler(eye_rot, "XYZ").to_matrix().to_4x4()

        o_e = bpy.data.objects.new(f"StagEye_{'L' if s > 0 else 'R'}", me_e)
        o_e.location = eye_loc
        o_e.rotation_euler = eye_rot
        o_e.scale = (0.86, 1.04, 0.96)
        scene.collection.objects.link(o_e)
        eye_objs.append(o_e)

        up_rings, lo_rings = [], []
        for k in range(7):
            tk = (k - 3) / 3.0
            arch = math.cos(tk * 1.15)
            lx_local = s * (r_eye * 0.72 + 0.0028 * arch)
            ly_local = tk * (r_eye * 0.95)
            up_p = eye_mat_w @ Vector((lx_local, ly_local, r_eye * 0.62 * arch))
            lo_p = eye_mat_w @ Vector((lx_local, ly_local, -r_eye * 0.56 * arch))
            n_out = (eye_mat_w.to_3x3() @ Vector((s, 0.0, 0.0))).normalized()
            up_dir = (eye_mat_w.to_3x3() @ Vector((0.0, 0.0, 1.0))).normalized()
            up_rings.append([
                up_p + n_out * (math.cos(2 * math.pi * i / 8) * 0.0024) + up_dir * (math.sin(2 * math.pi * i / 8) * 0.0024)
                for i in range(8)
            ])
            lo_rings.append([
                lo_p + n_out * (math.cos(2 * math.pi * i / 8) * 0.0021) + up_dir * (math.sin(2 * math.pi * i / 8) * 0.0021)
                for i in range(8)
            ])
        dark_bms.append(build_closed_loft_bmesh(up_rings, smooth=True))
        dark_bms.append(build_closed_loft_bmesh(lo_rings, smooth=True))

    bpy.ops.object.select_all(action="DESELECT")
    for ob in eye_objs:
        ob.select_set(True)
    bpy.context.view_layer.objects.active = eye_objs[0]
    bpy.ops.object.join()
    eyes_obj = bpy.context.view_layer.objects.active
    eyes_obj.name = "StagEyesMesh"
    with bpy.context.temp_override(object=eyes_obj, active_object=eyes_obj, selected_objects=[eyes_obj]):
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)

    # --- Wet Black Rhinarium (nested slightly deeper into snout tip + mouth cleft) ---
    nose_pos = head_world_pos((0.0, -1.028, 1.564))
    nose_rot = head_world_rot((math.radians(22), 0.0, 0.0))
    bm_n = bmesh.new()
    bmesh.ops.create_uvsphere(bm_n, u_segments=24, v_segments=16, radius=0.028)
    bmesh.ops.scale(bm_n, vec=(1.12, 0.76, 0.76), verts=bm_n.verts)
    bmesh.ops.transform(bm_n, matrix=Matrix.Translation(nose_pos) @ Euler(nose_rot, "XYZ").to_matrix().to_4x4(), verts=bm_n.verts)
    for f in bm_n.faces:
        f.smooth = True
    dark_bms.append(bm_n)

    for s in (-1.0, 1.0):
        wing_pos = head_world_pos((s * 0.0195, -1.030, 1.562))
        bm_w = bmesh.new()
        bmesh.ops.create_uvsphere(bm_w, u_segments=16, v_segments=12, radius=0.0145)
        bmesh.ops.scale(bm_w, vec=(0.86, 0.85, 0.88), verts=bm_w.verts)
        bmesh.ops.transform(bm_w, matrix=Matrix.Translation(wing_pos) @ Euler(nose_rot, "XYZ").to_matrix().to_4x4(), verts=bm_w.verts)
        for f in bm_w.faces:
            f.smooth = True
        dark_bms.append(bm_w)

    lip_rings = []
    for t_lip in (0.0, 0.35, 0.70, 1.0):
        lp_c = head_world_pos((0.0, -1.032 + t_lip * 0.078, 1.545 + t_lip * 0.012))
        lip_rings.append([
            lp_c + Vector((math.cos(2 * math.pi * k / 10) * (0.026 + t_lip * 0.009), 0.0, math.sin(2 * math.pi * k / 10) * 0.0062))
            for k in range(10)
        ])
    dark_bms.append(build_closed_loft_bmesh(lip_rings, smooth=True))

    bm_muzzle = bmesh.new()
    for db in dark_bms:
        mt = bpy.data.meshes.new("_tmp_d")
        db.to_mesh(mt)
        db.free()
        bm_muzzle.from_mesh(mt)
        bpy.data.meshes.remove(mt)
    me_muzzle = bpy.data.meshes.new("StagMuzzleMesh_M")
    bm_muzzle.to_mesh(me_muzzle)
    bm_muzzle.free()
    set_sharp_by_angle(me_muzzle, 45.0)
    muzzle_obj = bpy.data.objects.new("StagMuzzleMesh", me_muzzle)
    scene.collection.objects.link(muzzle_obj)

    bpy.ops.object.select_all(action="DESELECT")
    with bpy.context.temp_override(object=muzzle_obj, active_object=muzzle_obj, selected_objects=[muzzle_obj]):
        muzzle_obj.select_set(True)
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.select_all(action="SELECT")
        bpy.ops.uv.smart_project(angle_limit=math.radians(60.0), island_margin=0.01)
        bpy.ops.object.mode_set(mode="OBJECT")

    return hoof_obj, eyes_obj, muzzle_obj


# ---------------------------------------------------------------------------
# 4. Rich Two-Scale Bristly Winter Coat, Per-Tip Antler, Eye, Hoof & Muzzle Shaders
# ---------------------------------------------------------------------------
def build_coat_bake_material() -> bpy.types.Material:
    mat = bpy.data.materials.new("_StagCoatBakeTemp")
    nt = mat.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    bsdf = nt.nodes.new("ShaderNodeBsdfPrincipled")
    bsdf.inputs["Roughness"].default_value = 0.84
    if "Specular IOR Level" in bsdf.inputs:
        bsdf.inputs["Specular IOR Level"].default_value = 0.22
    nt.links.new(bsdf.outputs["BSDF"], out.inputs["Surface"])

    tc = nt.nodes.new("ShaderNodeTexCoord")
    sep = nt.nodes.new("ShaderNodeSeparateXYZ")
    nt.links.new(tc.outputs["Object"], sep.inputs["Vector"])

    # Fine guard hairs + coarse winter ruff clumps stretched along fur flow
    map_fine = nt.nodes.new("ShaderNodeMapping")
    map_fine.inputs["Scale"].default_value = (195.0, 22.0, 150.0)
    nt.links.new(tc.outputs["Object"], map_fine.inputs["Vector"])

    n_fine = nt.nodes.new("ShaderNodeTexNoise")
    n_fine.inputs["Scale"].default_value = 2.6
    n_fine.inputs["Detail"].default_value = 12.0
    n_fine.inputs["Roughness"].default_value = 0.74
    nt.links.new(map_fine.outputs["Vector"], n_fine.inputs["Vector"])

    map_coarse = nt.nodes.new("ShaderNodeMapping")
    map_coarse.inputs["Scale"].default_value = (42.0, 9.0, 32.0)
    nt.links.new(tc.outputs["Object"], map_coarse.inputs["Vector"])

    n_coarse = nt.nodes.new("ShaderNodeTexNoise")
    n_coarse.inputs["Scale"].default_value = 2.4
    n_coarse.inputs["Detail"].default_value = 8.0
    n_coarse.inputs["Roughness"].default_value = 0.68
    nt.links.new(map_coarse.outputs["Vector"], n_coarse.inputs["Vector"])

    n_tuft = nt.nodes.new("ShaderNodeTexNoise")
    n_tuft.inputs["Scale"].default_value = 8.5
    n_tuft.inputs["Detail"].default_value = 8.0
    n_tuft.inputs["Roughness"].default_value = 0.65
    nt.links.new(tc.outputs["Object"], n_tuft.inputs["Vector"])

    hair_f = _m_mix_float(nt, 0.38, n_fine.outputs["Fac"], n_coarse.outputs["Fac"])
    bump_h = _m_mix_float(nt, 0.45, n_fine.outputs["Fac"], n_coarse.outputs["Fac"])
    tuft_f = n_tuft.outputs["Fac"]
    edge_jit = _m_op(nt, "MULTIPLY", _m_op(nt, "SUBTRACT", tuft_f, 0.5), 0.16)

    x_s, y_s, z_s = sep.outputs["X"], sep.outputs["Y"], sep.outputs["Z"]
    ax_s = _m_op(nt, "ABSOLUTE", x_s)
    yj = _m_op(nt, "ADD", y_s, edge_jit)
    zj = _m_op(nt, "ADD", z_s, _m_op(nt, "MULTIPLY", edge_jit, 0.75))

    # Rich Linear Winter Coat Albedos (warm russet-tawny winter brown + deep charcoal-umber mane)
    col_body = _m_ramp(nt, hair_f, [
        (0.18, (0.028, 0.016, 0.009, 1.0)),
        (0.50, (0.088, 0.050, 0.026, 1.0)),
        (0.84, (0.175, 0.108, 0.058, 1.0)),
    ])
    col_mane = _m_ramp(nt, hair_f, [
        (0.20, (0.004, 0.003, 0.0025, 1.0)),
        (0.55, (0.014, 0.009, 0.006, 1.0)),
        (0.85, (0.028, 0.019, 0.013, 1.0)),
    ])
    col_rump = _m_ramp(nt, hair_f, [
        (0.20, (0.30, 0.22, 0.14, 1.0)),
        (0.55, (0.48, 0.38, 0.25, 1.0)),
        (0.86, (0.62, 0.52, 0.37, 1.0)),
    ])
    col_dark_leg = _m_ramp(nt, hair_f, [
        (0.20, (0.017, 0.011, 0.008, 1.0)),
        (0.55, (0.048, 0.033, 0.021, 1.0)),
        (0.85, (0.088, 0.062, 0.040, 1.0)),
    ])
    col_head_taupe = _m_ramp(nt, hair_f, [
        (0.20, (0.024, 0.018, 0.013, 1.0)),
        (0.55, (0.064, 0.047, 0.033, 1.0)),
        (0.85, (0.120, 0.090, 0.063, 1.0)),
    ])

    # Smoothstepped organic zones matched cleanly to lowered HEAD_DZ (-0.07) & deeper belly
    m_mane_y0 = _m_smoothstep(nt, yj, -0.78, -0.64, 0.0, 1.0)
    m_mane_y1 = _m_smoothstep(nt, yj, -0.40, -0.14, 1.0, 0.0)
    m_mane_z0 = _m_smoothstep(nt, zj, 0.64, 0.78, 0.0, 1.0)
    m_mane_z1 = _m_smoothstep(nt, zj, 1.44, 1.62, 1.0, 0.0)
    m_mane = _m_op(nt, "MULTIPLY", _m_op(nt, "MULTIPLY", m_mane_y0, m_mane_y1), _m_op(nt, "MULTIPLY", m_mane_z0, m_mane_z1), clamp=True)

    m_spine_x = _m_smoothstep(nt, ax_s, 0.03, 0.16, 1.0, 0.0)
    m_spine_z = _m_smoothstep(nt, zj, 1.10, 1.28, 0.0, 1.0)
    m_spine = _m_op(nt, "MULTIPLY", m_spine_x, m_spine_z, clamp=True)
    m_dark_cape = _m_op(nt, "MAXIMUM", m_mane, _m_op(nt, "MULTIPLY", m_spine, 0.64), clamp=True)

    m_head_y = _m_smoothstep(nt, yj, -0.70, -0.86, 0.0, 1.0)
    m_head_z = _m_smoothstep(nt, zj, 1.41, 1.55, 0.0, 1.0)
    m_head = _m_op(nt, "MULTIPLY", m_head_y, m_head_z, clamp=True)

    # Dark snout-tip gradient blending seamlessly into wet black rhinarium
    m_muzzle_tip = _m_op(nt, "MULTIPLY", _m_smoothstep(nt, yj, -0.94, -1.03, 0.0, 1.0), _m_smoothstep(nt, zj, 1.45, 1.53, 0.0, 1.0), clamp=True)

    m_legs = _m_smoothstep(nt, zj, 0.25, 0.64, 1.0, 0.0)

    # Caudal cream rump patch with dark rim halo on the thighs
    dx_r = _m_op(nt, "DIVIDE", ax_s, 0.165)
    dz_r = _m_op(nt, "DIVIDE", _m_op(nt, "SUBTRACT", zj, 1.00), 0.20)
    r2_r = _m_op(nt, "ADD", _m_op(nt, "MULTIPLY", dx_r, dx_r), _m_op(nt, "MULTIPLY", dz_r, dz_r))
    m_rump_r = _m_smoothstep(nt, r2_r, 0.62, 1.18, 1.0, 0.0)
    m_rump_y = _m_smoothstep(nt, yj, 0.54, 0.66, 0.0, 1.0)
    m_rump = _m_op(nt, "MULTIPLY", m_rump_r, m_rump_y, clamp=True)
    m_rump_rim = _m_op(
        nt,
        "MULTIPLY",
        _m_op(nt, "MULTIPLY", _m_smoothstep(nt, r2_r, 0.95, 1.45, 0.0, 1.0), _m_smoothstep(nt, r2_r, 1.45, 1.95, 1.0, 0.0)),
        m_rump_y,
        clamp=True,
    )

    m_chin_y = _m_smoothstep(nt, yj, -0.84, -0.96, 0.0, 1.0)
    m_chin_z = _m_smoothstep(nt, zj, 1.43, 1.50, 1.0, 0.0)
    m_chin = _m_op(nt, "MULTIPLY", m_chin_y, m_chin_z, clamp=True)
    attr_cup = nt.nodes.new("ShaderNodeAttribute")
    attr_cup.attribute_name = "InnerEarCup"
    m_cream_accent = _m_op(nt, "MAXIMUM", _m_op(nt, "MULTIPLY", m_chin, 0.55), _m_op(nt, "MULTIPLY", attr_cup.outputs["Fac"], 0.72), clamp=True)

    mix1 = _m_mix_rgba(nt, _m_op(nt, "MULTIPLY", m_dark_cape, 0.94), col_body, col_mane)
    mix1b = _m_mix_rgba(nt, _m_op(nt, "MULTIPLY", m_rump_rim, 0.55), mix1, col_mane)
    mix2 = _m_mix_rgba(nt, _m_op(nt, "MULTIPLY", m_head, 0.85), mix1b, col_head_taupe)
    mix2b = _m_mix_rgba(nt, _m_op(nt, "MULTIPLY", m_muzzle_tip, 0.72), mix2, col_mane)
    mix3 = _m_mix_rgba(nt, _m_op(nt, "MULTIPLY", m_legs, 0.78), mix2b, col_dark_leg)
    mix4 = _m_mix_rgba(nt, _m_op(nt, "MULTIPLY", m_rump, 0.94), mix3, col_rump)
    mix5 = _m_mix_rgba(nt, m_cream_accent, mix4, col_rump)

    nt.links.new(mix5, bsdf.inputs["Base Color"])
    nt.links.new(_m_mix_float(nt, hair_f, 0.74, 0.92), bsdf.inputs["Roughness"])

    bump = nt.nodes.new("ShaderNodeBump")
    bump.inputs["Strength"].default_value = 0.65
    bump.inputs["Distance"].default_value = 0.0050
    nt.links.new(bump_h, bump.inputs["Height"])
    nt.links.new(bump.outputs["Normal"], bsdf.inputs["Normal"])
    return mat


def build_antler_bake_material() -> bpy.types.Material:
    mat = bpy.data.materials.new("_StagAntlerBakeTemp")
    nt = mat.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    bsdf = nt.nodes.new("ShaderNodeBsdfPrincipled")
    if "Specular IOR Level" in bsdf.inputs:
        bsdf.inputs["Specular IOR Level"].default_value = 0.42
    nt.links.new(bsdf.outputs["BSDF"], out.inputs["Surface"])

    tc = nt.nodes.new("ShaderNodeTexCoord")
    sep = nt.nodes.new("ShaderNodeSeparateXYZ")
    nt.links.new(tc.outputs["Object"], sep.inputs["Vector"])

    map_bone = nt.nodes.new("ShaderNodeMapping")
    map_bone.inputs["Scale"].default_value = (18.0, 18.0, 4.5)
    nt.links.new(tc.outputs["Object"], map_bone.inputs["Vector"])

    n_bone = nt.nodes.new("ShaderNodeTexNoise")
    n_bone.inputs["Scale"].default_value = 6.0
    n_bone.inputs["Detail"].default_value = 10.0
    n_bone.inputs["Roughness"].default_value = 0.72
    nt.links.new(map_bone.outputs["Vector"], n_bone.inputs["Vector"])

    attr_tip = nt.nodes.new("ShaderNodeAttribute")
    attr_tip.attribute_name = "TipMask"
    z_t = _m_smoothstep(nt, sep.outputs["Z"], 1.75, 2.31, 0.0, 0.52)
    tip_blend = _m_op(nt, "MAXIMUM", attr_tip.outputs["Fac"], z_t, clamp=True)

    base_mix = _m_ramp(nt, tip_blend, [
        (0.00, (0.048, 0.030, 0.017, 1.0)),
        (0.45, (0.140, 0.095, 0.056, 1.0)),
        (0.76, (0.440, 0.365, 0.255, 1.0)),
        (1.00, (0.680, 0.585, 0.435, 1.0)),
    ])
    var_col = _m_ramp(nt, n_bone.outputs["Fac"], [
        (0.20, (0.72, 0.69, 0.64, 1.0)),
        (0.60, (1.00, 0.98, 0.95, 1.0)),
        (0.85, (1.14, 1.10, 1.04, 1.0)),
    ])
    mul_c = nt.nodes.new("ShaderNodeMix")
    mul_c.data_type = "RGBA"
    mul_c.blend_type = "MULTIPLY"
    mul_c.inputs["Factor"].default_value = 0.60
    nt.links.new(base_mix, mul_c.inputs["A"])
    nt.links.new(var_col, mul_c.inputs["B"])
    nt.links.new(mul_c.outputs["Result"], bsdf.inputs["Base Color"])

    nt.links.new(_m_mix_float(nt, tip_blend, 0.78, 0.26), bsdf.inputs["Roughness"])

    bump = nt.nodes.new("ShaderNodeBump")
    bump.inputs["Strength"].default_value = 0.52
    bump.inputs["Distance"].default_value = 0.0034
    nt.links.new(n_bone.outputs["Fac"], bump.inputs["Height"])
    nt.links.new(bump.outputs["Normal"], bsdf.inputs["Normal"])
    return mat


def build_eye_material() -> bpy.types.Material:
    sz = 256
    yy, xx = np.mgrid[0:sz, 0:sz].astype(np.float32)
    nx = (xx / (sz - 1)) * 2.0 - 1.0
    ny = (yy / (sz - 1)) * 2.0 - 1.0
    er = np.sqrt(nx * nx + ny * ny)
    ang = np.arctan2(ny, nx)
    iris_fib = 0.5 + 0.5 * np.sin(ang * 32.0 + er * 12.0)

    rgb = np.zeros((sz, sz, 3), dtype=np.float32)
    rgb[:, :, 0] = 0.16 + 0.09 * iris_fib
    rgb[:, :, 1] = 0.08 + 0.05 * iris_fib
    rgb[:, :, 2] = 0.025 + 0.015 * iris_fib
    limbal = np.clip((er - 0.62) / 0.18, 0.0, 1.0)
    rgb *= (1.0 - 0.88 * limbal)[..., None]

    pupil_d = (nx / 0.42) ** 4 + (ny / 0.19) ** 4
    rgb[pupil_d < 1.0] = [0.010, 0.009, 0.009]

    img = bpy.data.images.new("stag_eye_iris_256", sz, sz, alpha=False)
    rgba = np.ones((sz, sz, 4), dtype=np.float32)
    rgba[:, :, :3] = rgb[::-1, :, :]
    img.pixels.foreach_set(rgba.ravel())
    img.pack()

    mat = bpy.data.materials.new("stag_eye_pbr")
    mat.use_backface_culling = True
    nt = mat.node_tree
    bsdf = nt.nodes["Principled BSDF"]
    bsdf.inputs["Roughness"].default_value = 0.04
    if "Coat Weight" in bsdf.inputs:
        bsdf.inputs["Coat Weight"].default_value = 0.92
    if "Coat Roughness" in bsdf.inputs:
        bsdf.inputs["Coat Roughness"].default_value = 0.02
    tx = nt.nodes.new("ShaderNodeTexImage")
    tx.image = img
    nt.links.new(tx.outputs["Color"], bsdf.inputs["Base Color"])
    return mat


def build_hoof_bake_material() -> bpy.types.Material:
    mat = bpy.data.materials.new("_StagHoofBakeTemp")
    nt = mat.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    bsdf = nt.nodes.new("ShaderNodeBsdfPrincipled")
    nt.links.new(bsdf.outputs["BSDF"], out.inputs["Surface"])

    tc = nt.nodes.new("ShaderNodeTexCoord")
    n_k = nt.nodes.new("ShaderNodeTexNoise")
    n_k.inputs["Scale"].default_value = 95.0
    n_k.inputs["Detail"].default_value = 8.0
    nt.links.new(tc.outputs["Object"], n_k.inputs["Vector"])

    col = _m_ramp(nt, n_k.outputs["Fac"], [
        (0.25, (0.022, 0.019, 0.017, 1.0)),
        (0.75, (0.058, 0.048, 0.040, 1.0)),
    ])
    nt.links.new(col, bsdf.inputs["Base Color"])
    nt.links.new(_m_mix_float(nt, n_k.outputs["Fac"], 0.52, 0.72), bsdf.inputs["Roughness"])

    bump = nt.nodes.new("ShaderNodeBump")
    bump.inputs["Strength"].default_value = 0.35
    bump.inputs["Distance"].default_value = 0.002
    nt.links.new(n_k.outputs["Fac"], bump.inputs["Height"])
    nt.links.new(bump.outputs["Normal"], bsdf.inputs["Normal"])
    return mat


def build_muzzle_bake_material() -> bpy.types.Material:
    mat = bpy.data.materials.new("_StagMuzzleBakeTemp")
    nt = mat.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    bsdf = nt.nodes.new("ShaderNodeBsdfPrincipled")
    if "Coat Weight" in bsdf.inputs:
        bsdf.inputs["Coat Weight"].default_value = 0.25
    if "Coat Roughness" in bsdf.inputs:
        bsdf.inputs["Coat Roughness"].default_value = 0.26
    nt.links.new(bsdf.outputs["BSDF"], out.inputs["Surface"])

    tc = nt.nodes.new("ShaderNodeTexCoord")
    n_m = nt.nodes.new("ShaderNodeTexNoise")
    n_m.inputs["Scale"].default_value = 280.0
    n_m.inputs["Detail"].default_value = 8.0
    nt.links.new(tc.outputs["Object"], n_m.inputs["Vector"])

    bsdf.inputs["Base Color"].default_value = (0.016, 0.014, 0.014, 1.0)
    bsdf.inputs["Roughness"].default_value = 0.36

    bump = nt.nodes.new("ShaderNodeBump")
    bump.inputs["Strength"].default_value = 0.38
    bump.inputs["Distance"].default_value = 0.0012
    nt.links.new(n_m.outputs["Fac"], bump.inputs["Height"])
    nt.links.new(bump.outputs["Normal"], bsdf.inputs["Normal"])
    return mat


# ---------------------------------------------------------------------------
# 5. Textured 2x2 Beauty QC Contact Sheet Renderer
# ---------------------------------------------------------------------------
def render_beauty_qc_sheet(
    mesh_objects: Sequence[bpy.types.Object],
    out_png_path: Path,
    res: Tuple[int, int] = (1600, 1200),
    samples: int = 32,
) -> dict:
    """Render a 2x2 textured Cycles beauty sheet showing full hooves-to-crown framing."""
    t0 = time.perf_counter()
    orig_scene = bpy.context.scene
    qc_scene = bpy.data.scenes.new("_BeautyQCScene")
    if bpy.context.window:
        bpy.context.window.scene = qc_scene

    world = bpy.data.worlds.new("_BeautyQCWorld")
    qc_scene.world = world
    wnodes = world.node_tree.nodes
    bg = wnodes.get("Background")
    if bg is not None:
        bg.inputs[0].default_value = (0.075, 0.082, 0.090, 1.0)
        bg.inputs[1].default_value = 0.85

    for ob in mesh_objects:
        qc_scene.collection.objects.link(ob)

    cam_data = bpy.data.cameras.new("_BeautyCam")
    cam_data.lens = 54.0
    cam_obj = bpy.data.objects.new("_BeautyCam", cam_data)
    qc_scene.collection.objects.link(cam_obj)
    qc_scene.camera = cam_obj

    pts: List[Vector] = []
    for ob in mesh_objects:
        mw = ob.matrix_world
        for corner in ob.bound_box:
            pts.append(mw @ Vector(corner))
    lo = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
    hi = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
    center = (lo + hi) * 0.5
    radius = max(0.5, (hi - lo).length * 0.5)

    def add_light(name: str, pos: Vector, aim: Vector, energy: float, size: float, col: Tuple[float, float, float]) -> Tuple[bpy.types.Object, bpy.types.Light]:
        ld = bpy.data.lights.new(name=name, type="AREA")
        ld.energy = energy
        ld.size = size
        ld.color = col
        lo_obj = bpy.data.objects.new(name, ld)
        lo_obj.location = pos
        lo_obj.rotation_euler = (aim - pos).to_track_quat("-Z", "Y").to_euler()
        qc_scene.collection.objects.link(lo_obj)
        return lo_obj, ld

    l_scale = (radius * 2.2) ** 2
    lights = [
        add_light("_BKey", center + Vector((-radius * 2.6, -radius * 2.2, radius * 1.9)), center, 130.0 * l_scale, radius * 1.4, (1.0, 0.96, 0.90)),
        add_light("_BFill", center + Vector((radius * 2.6, -radius * 1.8, radius * 0.8)), center, 48.0 * l_scale, radius * 2.4, (0.78, 0.88, 1.0)),
        add_light("_BRim", center + Vector((radius * 0.6, radius * 2.8, radius * 1.7)), center, 95.0 * l_scale, radius * 1.2, (0.95, 0.98, 1.0)),
    ]

    dev = _configure_cycles_bake(qc_scene)
    qc_scene.cycles.samples = samples
    qc_scene.cycles.use_denoising = True
    qc_scene.cycles.max_bounces = 4
    qc_scene.view_settings.view_transform = "AgX"
    qc_scene.view_settings.look = "None"
    qc_scene.view_settings.exposure = 0.0

    tile_w = res[0] // 2
    tile_h = res[1] // 2
    full_w, full_h = tile_w * 2, tile_h * 2
    qc_scene.render.resolution_x = tile_w
    qc_scene.render.resolution_y = tile_h
    qc_scene.render.resolution_percentage = 100
    qc_scene.render.image_settings.file_format = "PNG"
    qc_scene.render.image_settings.color_mode = "RGBA"

    head_macro_center = Vector((0.0, -0.62, 1.78))
    views = [
        (center + Vector((0.0, -0.04, 0.01)), -36.0, 8.0, radius * 3.38, (tile_h, 0)),
        (center + Vector((0.0, -0.04, 0.01)), -89.5, 4.0, radius * 3.30, (tile_h, tile_w)),
        (head_macro_center, -24.0, 8.0, 2.02, (0, 0)),
        (center + Vector((0.0, 0.04, 0.01)), 142.0, 10.0, radius * 3.38, (0, tile_w)),
    ]

    canvas = np.zeros((full_h, full_w, 4), dtype=np.float32)
    tmp_imgs: List[bpy.types.Image] = []
    out_png_path.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="beauty_qc_") as tmp_dir:
        for idx, (tgt, az, el, dist, (y0, x0)) in enumerate(views):
            az_r, el_r = math.radians(az), math.radians(el)
            offset = Vector((
                math.sin(az_r) * math.cos(el_r),
                -math.cos(az_r) * math.cos(el_r),
                math.sin(el_r),
            )) * dist
            cam_obj.location = tgt + offset
            cam_obj.rotation_euler = (tgt - cam_obj.location).to_track_quat("-Z", "Y").to_euler()
            tf = os.path.join(tmp_dir, f"b_{idx}.png")
            qc_scene.render.filepath = tf
            bpy.ops.render.render(write_still=True, scene=qc_scene.name)

            im = bpy.data.images.load(tf)
            tmp_imgs.append(im)
            px = np.empty(tile_w * tile_h * 4, dtype=np.float32)
            im.pixels.foreach_get(px)
            canvas[y0 : y0 + tile_h, x0 : x0 + tile_w, :] = px.reshape((tile_h, tile_w, 4))

    canvas[tile_h - 1 : tile_h + 1, :, :3] = 0.04
    canvas[:, tile_w - 1 : tile_w + 1, :3] = 0.04
    canvas[:, :, 3] = 1.0

    out_img = bpy.data.images.new("_BeautyQCComp", width=full_w, height=full_h, alpha=True)
    tmp_imgs.append(out_img)
    out_img.colorspace_settings.name = "sRGB"
    out_img.pixels.foreach_set(canvas.ravel())
    out_img.filepath_raw = str(out_png_path)
    out_img.file_format = "PNG"
    out_img.save()

    if bpy.context.window and orig_scene is not None:
        bpy.context.window.scene = orig_scene
    for im in tmp_imgs:
        if im.name in bpy.data.images:
            bpy.data.images.remove(im)
    for lo_obj, ld in lights:
        bpy.data.objects.remove(lo_obj, do_unlink=True)
        bpy.data.lights.remove(ld)
    bpy.data.objects.remove(cam_obj, do_unlink=True)
    bpy.data.cameras.remove(cam_data)
    bpy.data.worlds.remove(world)
    bpy.data.scenes.remove(qc_scene)

    return {"ok": True, "path": str(out_png_path), "device": dev, "elapsed_s": round(time.perf_counter() - t0, 3)}


# ---------------------------------------------------------------------------
# 6. Quadruped 28-Bone Rig, Hybrid Skinning & 5 Looping Forest Animations
# ---------------------------------------------------------------------------
def _point_to_segment_dist(p: Vector, a: Vector, b: Vector) -> Tuple[float, float]:
    """Return (closest_distance, normalized_t in [0, 1]) from point p to segment ab."""
    ab = b - a
    len_sq = ab.length_squared
    if len_sq < 1e-10:
        return (p - a).length, 0.0
    t = max(0.0, min(1.0, (p - a).dot(ab) / len_sq))
    proj = a + ab * t
    return (p - proj).length, t


def build_stag_armature(scene: bpy.types.Scene) -> Tuple[bpy.types.Object, Dict[str, Tuple[Vector, Vector]]]:
    """Build anatomical 28-bone quadruped rig with consistent local +X sagittal pitch axes."""
    arm_data = bpy.data.armatures.new("StagArmatureData")
    arm_data.display_type = "STICK"
    arm_obj = bpy.data.objects.new("StagArmature", arm_data)
    scene.collection.objects.link(arm_obj)

    bpy.ops.object.select_all(action="DESELECT")
    bpy.context.view_layer.objects.active = arm_obj
    arm_obj.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT")

    neck_top = head_world_pos((0.0, -0.68, 1.56))
    head_tip = head_world_pos((0.0, -0.99, 1.56))
    ear_l_base = head_world_pos((0.074, -0.708, 1.712))
    ear_r_base = head_world_pos((-0.074, -0.708, 1.712))
    ear_l_dir = (HEAD_ROT_MAT @ Vector((0.72, 0.36, 0.56))).normalized()
    ear_r_dir = (HEAD_ROT_MAT @ Vector((-0.72, 0.36, 0.56))).normalized()

    bone_specs = [
        # (name, head, tail, parent, use_deform, roll_ref)
        ("Root", (0.0, 0.05, 0.0), (0.0, 0.05, 0.30), None, False, "Z"),
        ("Pelvis", (0.0, 0.42, 1.06), (0.0, 0.56, 1.08), "Root", True, "X"),
        ("Spine_01", (0.0, 0.42, 1.06), (0.0, 0.14, 1.06), "Pelvis", True, "X"),
        ("Spine_02", (0.0, 0.14, 1.06), (0.0, -0.14, 1.06), "Spine_01", True, "X"),
        ("Chest", (0.0, -0.14, 1.06), (0.0, -0.44, 1.06), "Spine_02", True, "X"),
        ("Tail_01", (0.0, 0.64, 1.08), (0.0, 0.74, 1.04), "Pelvis", True, "X"),
        ("Tail_02", (0.0, 0.74, 1.04), (0.0, 0.79, 0.94), "Tail_01", True, "X"),
        ("Neck_01", (0.0, -0.44, 1.06), (0.0, -0.57, 1.26), "Chest", True, "X"),
        ("Neck_02", (0.0, -0.57, 1.26), neck_top, "Neck_01", True, "X"),
        ("Head", neck_top, head_tip, "Neck_02", True, "X"),
        ("Ear_L", ear_l_base, ear_l_base + ear_l_dir * 0.21, "Head", True, "Z"),
        ("Ear_R", ear_r_base, ear_r_base + ear_r_dir * 0.21, "Head", True, "Z"),
    ]

    for side, s in (("L", 1.0), ("R", -1.0)):
        bone_specs.extend([
            (f"UpperArm_{side}", (s * 0.190, -0.34, 1.10), (s * 0.168, -0.24, 0.74), "Chest", True, "X"),
            (f"Forearm_{side}", (s * 0.168, -0.24, 0.74), (s * 0.145, -0.30, 0.40), f"UpperArm_{side}", True, "X"),
            (f"FrontCannon_{side}", (s * 0.145, -0.30, 0.40), (s * 0.140, -0.315, 0.13), f"Forearm_{side}", True, "X"),
            (f"FrontHoof_{side}", (s * 0.140, -0.315, 0.13), (s * 0.140, -0.385, 0.01), f"FrontCannon_{side}", True, "X"),
            (f"Thigh_{side}", (s * 0.192, 0.50, 1.04), (s * 0.170, 0.45, 0.74), "Pelvis", True, "X"),
            (f"Gaskin_{side}", (s * 0.170, 0.45, 0.74), (s * 0.150, 0.67, 0.46), f"Thigh_{side}", True, "X"),
            (f"HindCannon_{side}", (s * 0.150, 0.67, 0.46), (s * 0.144, 0.575, 0.13), f"Gaskin_{side}", True, "X"),
            (f"HindHoof_{side}", (s * 0.144, 0.575, 0.13), (s * 0.144, 0.500, 0.01), f"HindCannon_{side}", True, "X"),
        ])

    seg_map: Dict[str, Tuple[Vector, Vector]] = {}
    for b_name, b_head, b_tail, b_parent, is_def, roll_ref in bone_specs:
        eb = arm_data.edit_bones.new(b_name)
        hv, tv = Vector(b_head), Vector(b_tail)
        eb.head = hv
        eb.tail = tv
        eb.use_deform = is_def
        if b_parent is not None:
            eb.parent = arm_data.edit_bones[b_parent]
        if roll_ref == "X":
            up = Vector((1.0, 0.0, 0.0)).cross(eb.y_axis)
            if up.length < 1e-4:
                up = Vector((0.0, 0.0, 1.0))
            eb.align_roll(up)
        else:
            eb.align_roll(Vector((0.0, 0.0, 1.0)))
        if is_def:
            seg_map[b_name] = (hv, tv)

    bpy.ops.object.mode_set(mode="OBJECT")
    return arm_obj, seg_map


def _add_armature_modifier(mesh_obj: bpy.types.Object, arm_obj: bpy.types.Object) -> None:
    mesh_obj.parent = arm_obj
    mesh_obj.matrix_parent_inverse = Matrix.Identity(4)
    mod = mesh_obj.modifiers.new("StagArmatureDeform", type="ARMATURE")
    mod.object = arm_obj
    mod.use_vertex_groups = True


def _cleanup_zero_and_normalize(mesh_obj: bpy.types.Object, limit: int = 4) -> None:
    bpy.ops.object.select_all(action="DESELECT")
    with bpy.context.temp_override(object=mesh_obj, active_object=mesh_obj, selected_objects=[mesh_obj]):
        mesh_obj.select_set(True)
        bpy.ops.object.vertex_group_limit_total(group_select_mode="ALL", limit=limit)
        bpy.ops.object.vertex_group_normalize_all(group_select_mode="ALL", lock_active=False)


def skin_stag_meshes(
    arm_obj: bpy.types.Object,
    seg_map: Dict[str, Tuple[Vector, Vector]],
    coat_obj: bpy.types.Object,
    antler_obj: bpy.types.Object,
    hoof_obj: bpy.types.Object,
    eyes_obj: bpy.types.Object,
    muzzle_obj: bpy.types.Object,
) -> dict:
    """Apply clean rigid + bone-heat hybrid skinning with post-skin weight hygiene."""
    # 1. Rigid sub-meshes locked cleanly to Head
    for rigid_ob in (antler_obj, eyes_obj, muzzle_obj):
        rigid_ob.vertex_groups.clear()
        vg_h = rigid_ob.vertex_groups.new(name="Head")
        all_idx = [v.index for v in rigid_ob.data.vertices]
        if all_idx:
            vg_h.add(all_idx, 1.0, "REPLACE")
        _add_armature_modifier(rigid_ob, arm_obj)

    # 2. Hooves & Dewclaws mapped cleanly by quadrant to exact foot/cannon bones
    hoof_obj.vertex_groups.clear()
    hoof_vgs = {
        b_n: hoof_obj.vertex_groups.new(name=b_n)
        for b_n in ("FrontHoof_L", "FrontHoof_R", "HindHoof_L", "HindHoof_R", "FrontCannon_L", "FrontCannon_R", "HindCannon_L", "HindCannon_R")
    }
    for v in hoof_obj.data.vertices:
        side = "L" if v.co.x > 0.0 else "R"
        region = "Front" if v.co.y < 0.1 else "Hind"
        hb = f"{region}Hoof_{side}"
        cb = f"{region}Cannon_{side}"
        if v.co.z > 0.095:
            # Rear dewclaws move cleanly with fetlock joint
            hoof_vgs[cb].add([v.index], 0.55, "REPLACE")
            hoof_vgs[hb].add([v.index], 0.45, "REPLACE")
        else:
            hoof_vgs[hb].add([v.index], 1.0, "REPLACE")
    _add_armature_modifier(hoof_obj, arm_obj)

    # 3. Deformable StagCoatMesh: Bone Heat + Weight Hygiene
    coat_obj.vertex_groups.clear()
    bpy.ops.object.select_all(action="DESELECT")
    coat_obj.select_set(True)
    arm_obj.select_set(True)
    bpy.context.view_layer.objects.active = arm_obj
    heat_ok = True
    try:
        bpy.ops.object.parent_set(type="ARMATURE_AUTO")
    except RuntimeError as exc:
        print(f"[STAG-RIG] ARMATURE_AUTO fallback triggered: {exc}")
        heat_ok = False
        bpy.ops.object.parent_set(type="ARMATURE_NAME")

    # Ensure vertex groups exist for all deform bones
    vg_by_name: Dict[str, bpy.types.VertexGroup] = {
        b_n: (coat_obj.vertex_groups.get(b_n) or coat_obj.vertex_groups.new(name=b_n))
        for b_n in seg_map.keys()
    }
    idx_to_name = {vg.index: vg.name for vg in coat_obj.vertex_groups}

    ear_l_seg = seg_map["Ear_L"]
    ear_r_seg = seg_map["Ear_R"]
    leg_l_bones = {"UpperArm_L", "Forearm_L", "FrontCannon_L", "FrontHoof_L", "Thigh_L", "Gaskin_L", "HindCannon_L", "HindHoof_L"}
    leg_r_bones = {"UpperArm_R", "Forearm_R", "FrontCannon_R", "FrontHoof_R", "Thigh_R", "Gaskin_R", "HindCannon_R", "HindHoof_R"}
    non_leg_bones = {"Pelvis", "Spine_01", "Spine_02", "Chest", "Neck_01", "Neck_02", "Head", "Ear_L", "Ear_R", "Tail_01", "Tail_02"}

    rescued_verts = 0
    for v in coat_obj.data.vertices:
        p = v.co
        weights: Dict[str, float] = {}
        for g in v.groups:
            bn = idx_to_name.get(g.group)
            if bn in vg_by_name and g.weight > 1e-4:
                weights[bn] = g.weight

        # Strict Ear Isolation & Root Blend
        d_el, t_el = _point_to_segment_dist(p, ear_l_seg[0], ear_l_seg[1])
        d_er, t_er = _point_to_segment_dist(p, ear_r_seg[0], ear_r_seg[1])
        if p.x > 0.072 and p.z > ear_l_seg[0].z - 0.015 and d_el < 0.075:
            ew = max(0.0, min(1.0, (t_el - 0.05) / 0.28))
            weights = {"Ear_L": ew, "Head": 1.0 - ew} if ew > 0.01 else {"Head": 1.0}
        elif p.x < -0.072 and p.z > ear_r_seg[0].z - 0.015 and d_er < 0.075:
            ew = max(0.0, min(1.0, (t_er - 0.05) / 0.28))
            weights = {"Ear_R": ew, "Head": 1.0 - ew} if ew > 0.01 else {"Head": 1.0}
        else:
            # Never let Ear_L/Ear_R pull cranial/neck skin
            weights.pop("Ear_L", None)
            weights.pop("Ear_R", None)

        # Protect Chest/Brisket from Neck/Head spillover (smooth feather z in [0.98, 1.16])
        if p.z < 1.16:
            neck_keep = max(0.0, min(1.0, (p.z - 0.98) / 0.18))
            moved = 0.0
            for nb in ("Neck_01", "Neck_02", "Head"):
                if nb in weights:
                    old_w = weights[nb]
                    keep_w = old_w * neck_keep
                    moved += old_w - keep_w
                    if keep_w > 1e-4:
                        weights[nb] = keep_w
                    else:
                        weights.pop(nb, None)
            if moved > 1e-4:
                weights["Chest"] = weights.get("Chest", 0.0) + moved

        # Keep center brisket/belly (|X| <= 0.11, Z >= 0.64) smoothly on torso; only force leg isolation on true limbs
        is_limb_vert = (p.z < 0.64) or (p.z < 0.82 and abs(p.x) > 0.11)
        if is_limb_vert:
            for bn in list(weights.keys()):
                if bn in non_leg_bones:
                    weights.pop(bn, None)
                elif p.x > 0.02 and bn in leg_r_bones:
                    weights.pop(bn, None)
                elif p.x < -0.02 and bn in leg_l_bones:
                    weights.pop(bn, None)

        # Zero-Weight Rescue (nearest 2 deform bones by capsule distance)
        tot = sum(weights.values())
        if tot < 0.01 or not heat_ok:
            rescued_verts += 1
            dists: List[Tuple[float, str]] = []
            for bn, (sa, sb) in seg_map.items():
                if bn in ("Ear_L", "Ear_R"):
                    continue
                if p.z < 0.98 and bn in ("Neck_01", "Neck_02", "Head"):
                    continue
                if is_limb_vert and bn in non_leg_bones:
                    continue
                if p.x > 0.02 and bn in leg_r_bones:
                    continue
                if p.x < -0.02 and bn in leg_l_bones:
                    continue
                d, _ = _point_to_segment_dist(p, sa, sb)
                dists.append((d, bn))
            dists.sort(key=lambda x: x[0])
            weights = {}
            for d, bn in dists[:2]:
                weights[bn] = 1.0 / ((d + 0.015) ** 2)
            tot = sum(weights.values())

        # Rewrite top 4 normalized weights
        top4 = sorted(weights.items(), key=lambda kv: kv[1], reverse=True)[:4]
        norm_sum = sum(w for _, w in top4)
        for bn in vg_by_name:
            vg_by_name[bn].remove([v.index])
        if norm_sum > 1e-6:
            for bn, w in top4:
                vg_by_name[bn].add([v.index], w / norm_sum, "REPLACE")
        else:
            vg_by_name["Pelvis"].add([v.index], 1.0, "REPLACE")

    _cleanup_zero_and_normalize(coat_obj, limit=4)
    return {"heat_ok": heat_ok, "rescued_verts": rescued_verts}


def create_stag_animations(arm_obj: bpy.types.Object, scene: bpy.types.Scene) -> List[str]:
    """Author 5 seamless looping 24 FPS quadruped animations as NLA strips."""
    scene.render.fps = 24
    arm_obj.animation_data_create()
    for pb in arm_obj.pose.bones:
        pb.rotation_mode = "XYZ"

    def reset_pose() -> None:
        for pb in arm_obj.pose.bones:
            pb.location = (0.0, 0.0, 0.0)
            pb.rotation_euler = (0.0, 0.0, 0.0)
            pb.scale = (1.0, 1.0, 1.0)

    def push_clip(name: str, frames: Sequence[int], pose_at_u) -> None:
        act = bpy.data.actions.new(name)
        arm_obj.animation_data.action = act
        f_end = frames[-1]
        for f in frames:
            u = (f - 1) / float(max(f_end - 1, 1))
            reset_pose()
            rot_map, loc_map = pose_at_u(u)
            for bn, eu_deg in rot_map.items():
                pb = arm_obj.pose.bones.get(bn)
                if pb is not None:
                    pb.rotation_euler = tuple(math.radians(a) for a in eu_deg)
                    pb.keyframe_insert(data_path="rotation_euler", frame=f)
            for bn, lv in loc_map.items():
                pb = arm_obj.pose.bones.get(bn)
                if pb is not None:
                    pb.location = lv
                    pb.keyframe_insert(data_path="location", frame=f)

        cb = anim_utils.action_ensure_channelbag_for_slot(act, arm_obj.animation_data.action_slot)
        for fc in cb.fcurves:
            for kp in fc.keyframe_points:
                kp.interpolation = "BEZIER"
                kp.handle_left_type = "AUTO_CLAMPED"
                kp.handle_right_type = "AUTO_CLAMPED"
        act.use_frame_range = True
        act.frame_start = 1
        act.frame_end = f_end

        trk = arm_obj.animation_data.nla_tracks.new()
        trk.name = name
        trk.mute = False
        trk.strips.new(name, 1, act)
        arm_obj.animation_data.action = None

    # 1. Idle_Alert (120 frames = 5.0 s): Breathing, watchful slow head turn, ear swivels, tail flick
    def pose_idle_alert(u: float) -> Tuple[Dict[str, Tuple[float, float, float]], Dict[str, Tuple[float, float, float]]]:
        t = 2.0 * math.pi * u
        breath = math.sin(2.0 * t)
        scan = math.sin(t)
        ear_swiv_l = 10.0 * math.sin(2.0 * t + 0.4)
        ear_swiv_r = 9.0 * math.cos(2.0 * t - 0.3)
        tail_f = 12.0 * math.pow(max(0.0, math.sin(t - 0.6)), 3.0)
        rots = {
            "Pelvis": (0.0, 1.2 * scan, 0.0),
            "Spine_02": (-1.4 * breath, 0.0, 0.0),
            "Chest": (-1.6 * breath, 0.0, -1.5 * scan),
            "Neck_01": (-1.5 + 1.2 * breath, 0.0, -4.5 * scan),
            "Neck_02": (-2.0, 0.0, -5.5 * scan),
            "Head": (-2.5 + 2.5 * math.sin(t + 0.8), 1.5 * scan, -8.5 * scan),
            "Ear_L": (4.0 * math.sin(2.0 * t), 0.0, ear_swiv_l),
            "Ear_R": (4.0 * math.cos(2.0 * t), 0.0, -ear_swiv_r),
            "Tail_01": (-tail_f, 0.0, 4.0 * math.sin(3.0 * t)),
            "Tail_02": (-tail_f * 0.6, 0.0, 5.0 * math.sin(3.0 * t)),
        }
        return rots, {"Pelvis": (0.008 * scan, 0.0, 0.0)}

    # 2. Idle_Graze (144 frames = 6.0 s): Smoothly arch neck & head down to ground, nibble, return
    def pose_idle_graze(u: float) -> Tuple[Dict[str, Tuple[float, float, float]], Dict[str, Tuple[float, float, float]]]:
        t = 2.0 * math.pi * u
        # Envelope stays at 1.0 during middle grazing phase (u in ~0.22..0.78)
        env = max(0.0, min(1.0, (1.0 - math.cos(t)) * 0.72))
        nibble = env * math.sin(6.0 * t)
        sway = env * math.sin(2.0 * t)
        rots = {
            "Pelvis": (1.5 * env, 0.0, 0.0),
            "Spine_02": (3.0 * env, 0.0, 0.0),
            "Chest": (5.5 * env, 0.0, 0.0),
            "Neck_01": (44.0 * env + 1.8 * nibble, 0.0, 3.0 * sway),
            "Neck_02": (36.0 * env + 2.2 * nibble, 0.0, 4.0 * sway),
            "Head": (12.0 * env + 4.0 * nibble, 0.0, 5.5 * sway),
            "Ear_L": (-6.0 * env + 4.0 * math.sin(3.0 * t), 0.0, 6.0 * env),
            "Ear_R": (-6.0 * env + 4.0 * math.cos(3.0 * t), 0.0, -6.0 * env),
            "UpperArm_L": (4.0 * env, 0.0, 0.0),
            "UpperArm_R": (-3.0 * env, 0.0, 0.0),
            "Forearm_L": (-4.0 * env, 0.0, 0.0),
            "Forearm_R": (3.0 * env, 0.0, 0.0),
            "Tail_01": (-5.0 * math.sin(2.0 * t), 0.0, 5.0 * math.sin(t)),
        }
        return rots, {"Pelvis": (0.0, 0.0, -0.015 * env)}

    # 3. Look_Startled (72 frames = 3.0 s): Crisp head snap & ear pin, cautious scan back
    def pose_look_startled(u: float) -> Tuple[Dict[str, Tuple[float, float, float]], Dict[str, Tuple[float, float, float]]]:
        t = 2.0 * math.pi * u
        snap = max(0.0, math.sin(t * 0.5)) * math.exp(-2.2 * max(0.0, u - 0.18)) * 1.45
        snap = min(1.0, snap * math.sin(min(1.0, u * 4.5) * math.pi * 0.5))
        rots = {
            "Pelvis": (-2.0 * snap, 0.0, 0.0),
            "Chest": (-4.0 * snap, 0.0, -4.0 * snap),
            "Neck_01": (-7.0 * snap, 0.0, -9.0 * snap),
            "Neck_02": (-6.0 * snap, 0.0, -10.0 * snap),
            "Head": (-5.0 * snap, -3.0 * snap, -14.0 * snap),
            "Ear_L": (-8.0 * snap, 0.0, -12.0 * snap),
            "Ear_R": (-8.0 * snap, 0.0, 14.0 * snap),
            "Tail_01": (-16.0 * snap, 0.0, 0.0),
        }
        return rots, {"Pelvis": (0.014 * snap, 0.018 * snap, 0.012 * snap)}

    # Helper for leg cycle (phase p in [0, 1): 0 = planted vertical -> back stance -> forward swing)
    def foreleg_angles(p: float, stride_scale: float, lift_scale: float) -> Dict[str, Tuple[float, float, float]]:
        th = 2.0 * math.pi * p
        swing = -math.sin(th)            # -X swings forward (-Y), +X pushes back (+Y)
        lift = max(0.0, math.sin(th))    # High during forward swing (th in 0..pi)
        u_x = stride_scale * (-15.0 * swing - 6.0 * lift)
        f_x = stride_scale * (-8.0 * swing) + lift_scale * (22.0 * lift)
        c_x = lift_scale * (38.0 * math.pow(lift, 0.85))  # +X bends front knee backward cleanly
        h_x = -0.35 * (u_x + f_x + c_x)
        return {
            "UpperArm": (u_x, 0.0, 0.0),
            "Forearm": (f_x, 0.0, 0.0),
            "FrontCannon": (c_x, 0.0, 0.0),
            "FrontHoof": (h_x, 0.0, 0.0),
        }

    def hindleg_angles(p: float, stride_scale: float, lift_scale: float) -> Dict[str, Tuple[float, float, float]]:
        th = 2.0 * math.pi * p
        swing = -math.sin(th)
        lift = max(0.0, math.sin(th))
        t_x = stride_scale * (-14.0 * swing - 5.0 * lift)
        g_x = stride_scale * (-7.0 * swing) + lift_scale * (16.0 * lift)
        c_x = -lift_scale * (30.0 * math.pow(lift, 0.85)) # -X pulls hind cannon forward cleanly
        h_x = -0.35 * (t_x + g_x + c_x)
        return {
            "Thigh": (t_x, 0.0, 0.0),
            "Gaskin": (g_x, 0.0, 0.0),
            "HindCannon": (c_x, 0.0, 0.0),
            "HindHoof": (h_x, 0.0, 0.0),
        }

    # 4. Walk (36 frames = 1.5 s): 4-beat lateral sequence (LH=0.00, LF=0.25, RH=0.50, RF=0.75)
    def pose_walk(u: float) -> Tuple[Dict[str, Tuple[float, float, float]], Dict[str, Tuple[float, float, float]]]:
        t = 2.0 * math.pi * u
        bob = math.cos(2.0 * t)
        rots: Dict[str, Tuple[float, float, float]] = {
            "Pelvis": (1.5 * math.sin(2.0 * t), 2.5 * math.sin(t), 2.0 * math.cos(t)),
            "Spine_01": (0.0, 0.0, -2.5 * math.cos(t)),
            "Spine_02": (1.8 * bob, 0.0, 2.0 * math.cos(t)),
            "Chest": (1.5 * bob, 0.0, -2.0 * math.cos(t)),
            "Neck_01": (4.0 * bob + 4.0, 0.0, 0.0),
            "Neck_02": (-3.0 * bob + 2.0, 0.0, 0.0),
            "Head": (-2.5 * bob - 2.0, 0.0, 0.0),
            "Ear_L": (3.0 * bob, 0.0, 4.0 * math.sin(t)),
            "Ear_R": (3.0 * bob, 0.0, -4.0 * math.sin(t)),
            "Tail_01": (-5.0 + 3.0 * bob, 0.0, 6.0 * math.sin(t)),
        }
        for side, p_f, p_h in (("L", (u + 0.25) % 1.0, u % 1.0), ("R", (u + 0.75) % 1.0, (u + 0.50) % 1.0)):
            for k, v in foreleg_angles(p_f, 0.90, 0.85).items():
                rots[f"{k}_{side}"] = v
            for k, v in hindleg_angles(p_h, 0.90, 0.85).items():
                rots[f"{k}_{side}"] = v
        return rots, {"Pelvis": (0.012 * math.sin(t), 0.0, -0.022 * bob)}

    # 5. Trot (24 frames = 1.0 s): Crisp 2-beat diagonal pairs (LF+RH=0.00, RF+LH=0.50)
    def pose_trot(u: float) -> Tuple[Dict[str, Tuple[float, float, float]], Dict[str, Tuple[float, float, float]]]:
        t = 2.0 * math.pi * u
        bob = math.cos(2.0 * t)
        rots: Dict[str, Tuple[float, float, float]] = {
            "Pelvis": (3.0 * bob, 1.5 * math.sin(t), 1.5 * math.cos(t)),
            "Spine_01": (2.0 * bob, 0.0, -1.5 * math.cos(t)),
            "Spine_02": (2.5 * bob, 0.0, 0.0),
            "Chest": (2.5 * bob + 1.5, 0.0, 1.5 * math.cos(t)),
            "Neck_01": (5.0 + 4.0 * bob, 0.0, 0.0),
            "Neck_02": (2.0 - 3.0 * bob, 0.0, 0.0),
            "Head": (-5.0 - 2.5 * bob, 0.0, 0.0),
            "Ear_L": (4.0 * bob, 0.0, -6.0),
            "Ear_R": (4.0 * bob, 0.0, 6.0),
            "Tail_01": (-18.0 + 6.0 * bob, 0.0, 4.0 * math.sin(t)),
            "Tail_02": (-10.0 + 5.0 * bob, 0.0, 4.0 * math.sin(t)),
        }
        for side, p_f, p_h in (("L", u % 1.0, (u + 0.50) % 1.0), ("R", (u + 0.50) % 1.0, u % 1.0)):
            for k, v in foreleg_angles(p_f, 1.15, 1.35).items():
                rots[f"{k}_{side}"] = v
            for k, v in hindleg_angles(p_h, 1.15, 1.35).items():
                rots[f"{k}_{side}"] = v
        return rots, {"Pelvis": (0.0, 0.0, -0.045 * bob)}

    push_clip("Idle_Alert", list(range(1, 121, 10)) + [120], pose_idle_alert)
    push_clip("Idle_Graze", [1, 18, 36, 54, 72, 90, 108, 126, 144], pose_idle_graze)
    push_clip("Look_Startled", [1, 9, 18, 28, 42, 58, 72], pose_look_startled)
    push_clip("Walk", list(range(1, 37, 3)) + [36], pose_walk)
    push_clip("Trot", list(range(1, 25, 2)) + [24], pose_trot)

    reset_pose()
    bpy.context.view_layer.update()
    return [trk.name for trk in arm_obj.animation_data.nla_tracks]


def render_animation_qc_sheet(
    arm_obj: bpy.types.Object,
    mesh_objects: Sequence[bpy.types.Object],
    out_png_path: Path,
    res: Tuple[int, int] = (1600, 1200),
    samples: int = 28,
) -> dict:
    """Render a 2x2 Cycles contact sheet inspecting live posed frames of Idle_Alert, Idle_Graze, Walk, and Trot."""
    t0 = time.perf_counter()
    orig_scene = bpy.context.scene
    qc_scene = bpy.data.scenes.new("_AnimQCScene")
    if bpy.context.window:
        bpy.context.window.scene = qc_scene

    world = bpy.data.worlds.new("_AnimQCWorld")
    qc_scene.world = world
    bg = world.node_tree.nodes.get("Background")
    if bg is not None:
        bg.inputs[0].default_value = (0.075, 0.082, 0.090, 1.0)
        bg.inputs[1].default_value = 0.85

    qc_scene.collection.objects.link(arm_obj)
    for ob in mesh_objects:
        qc_scene.collection.objects.link(ob)

    cam_data = bpy.data.cameras.new("_AnimCam")
    cam_data.lens = 54.0
    cam_obj = bpy.data.objects.new("_AnimCam", cam_data)
    qc_scene.collection.objects.link(cam_obj)
    qc_scene.camera = cam_obj

    center = Vector((0.0, -0.15, 1.15))
    radius = 1.45
    l_scale = (radius * 2.2) ** 2

    def add_light(name: str, pos: Vector, aim: Vector, energy: float, size: float, col: Tuple[float, float, float]) -> Tuple[bpy.types.Object, bpy.types.Light]:
        ld = bpy.data.lights.new(name=name, type="AREA")
        ld.energy = energy
        ld.size = size
        ld.color = col
        lo_obj = bpy.data.objects.new(name, ld)
        lo_obj.location = pos
        lo_obj.rotation_euler = (aim - pos).to_track_quat("-Z", "Y").to_euler()
        qc_scene.collection.objects.link(lo_obj)
        return lo_obj, ld

    lights = [
        add_light("_AKey", center + Vector((-radius * 2.6, -radius * 2.2, radius * 1.9)), center, 130.0 * l_scale, radius * 1.4, (1.0, 0.96, 0.90)),
        add_light("_AFill", center + Vector((radius * 2.6, -radius * 1.8, radius * 0.8)), center, 48.0 * l_scale, radius * 2.4, (0.78, 0.88, 1.0)),
        add_light("_ARim", center + Vector((radius * 0.6, radius * 2.8, radius * 1.7)), center, 95.0 * l_scale, radius * 1.2, (0.95, 0.98, 1.0)),
    ]

    dev = _configure_cycles_bake(qc_scene)
    qc_scene.cycles.samples = samples
    qc_scene.cycles.use_denoising = True
    qc_scene.cycles.max_bounces = 4
    qc_scene.view_settings.view_transform = "AgX"
    qc_scene.view_settings.look = "None"

    tile_w = res[0] // 2
    tile_h = res[1] // 2
    full_w, full_h = tile_w * 2, tile_h * 2
    qc_scene.render.resolution_x = tile_w
    qc_scene.render.resolution_y = tile_h
    qc_scene.render.resolution_percentage = 100
    qc_scene.render.image_settings.file_format = "PNG"
    qc_scene.render.image_settings.color_mode = "RGBA"

    shots = [
        # (clip_name, frame, az_deg, el_deg, dist, placement_yx)
        ("Idle_Alert", 32, -36.0, 9.0, 5.15, (tile_h, 0)),
        ("Idle_Graze", 72, -78.0, 7.0, 5.45, (tile_h, tile_w)),
        ("Walk", 10, -76.0, 6.0, 5.15, (0, 0)),
        ("Trot", 7, -64.0, 8.0, 5.20, (0, tile_w)),
    ]

    canvas = np.zeros((full_h, full_w, 4), dtype=np.float32)
    tmp_imgs: List[bpy.types.Image] = []
    out_png_path.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="anim_qc_") as tmp_dir:
        for idx, (clip_n, frame_n, az, el, dist, (y0, x0)) in enumerate(shots):
            for trk in arm_obj.animation_data.nla_tracks:
                trk.mute = (trk.name != clip_n)
            qc_scene.frame_set(frame_n)
            bpy.context.view_layer.update()

            az_r, el_r = math.radians(az), math.radians(el)
            offset = Vector((
                math.sin(az_r) * math.cos(el_r),
                -math.cos(az_r) * math.cos(el_r),
                math.sin(el_r),
            )) * dist
            cam_obj.location = center + offset
            cam_obj.rotation_euler = (center - cam_obj.location).to_track_quat("-Z", "Y").to_euler()
            tf = os.path.join(tmp_dir, f"a_{idx}.png")
            qc_scene.render.filepath = tf
            bpy.ops.render.render(write_still=True, scene=qc_scene.name)

            im = bpy.data.images.load(tf)
            tmp_imgs.append(im)
            px = np.empty(tile_w * tile_h * 4, dtype=np.float32)
            im.pixels.foreach_get(px)
            canvas[y0 : y0 + tile_h, x0 : x0 + tile_w, :] = px.reshape((tile_h, tile_w, 4))

    # Restore all NLA tracks active & pose back to neutral rest before export
    for trk in arm_obj.animation_data.nla_tracks:
        trk.mute = False
    for pb in arm_obj.pose.bones:
        pb.location = (0.0, 0.0, 0.0)
        pb.rotation_euler = (0.0, 0.0, 0.0)
        pb.scale = (1.0, 1.0, 1.0)
    orig_scene.frame_set(1)

    canvas[tile_h - 1 : tile_h + 1, :, :3] = 0.04
    canvas[:, tile_w - 1 : tile_w + 1, :3] = 0.04
    canvas[:, :, 3] = 1.0

    out_img = bpy.data.images.new("_AnimQCComp", width=full_w, height=full_h, alpha=True)
    tmp_imgs.append(out_img)
    out_img.colorspace_settings.name = "sRGB"
    out_img.pixels.foreach_set(canvas.ravel())
    out_img.filepath_raw = str(out_png_path)
    out_img.file_format = "PNG"
    out_img.save()

    if bpy.context.window and orig_scene is not None:
        bpy.context.window.scene = orig_scene
    for im in tmp_imgs:
        if im.name in bpy.data.images:
            bpy.data.images.remove(im)
    for lo_obj, ld in lights:
        bpy.data.objects.remove(lo_obj, do_unlink=True)
        bpy.data.lights.remove(ld)
    bpy.data.objects.remove(cam_obj, do_unlink=True)
    bpy.data.cameras.remove(cam_data)
    bpy.data.worlds.remove(world)
    bpy.data.scenes.remove(qc_scene)

    return {"ok": True, "path": str(out_png_path), "device": dev, "elapsed_s": round(time.perf_counter() - t0, 3)}


# ---------------------------------------------------------------------------
# 7. Build Assembly, Bake PBR + COLOR_0, Rig & Animate, QC Sheets & Export GLB
# ---------------------------------------------------------------------------
def build_and_export(out_glb: Path = OUT_GLB, qc_dir: Optional[Path] = DEFAULT_QC_DIR) -> dict:
    t_start = time.perf_counter()
    bpy.ops.wm.read_homefile(use_empty=True)
    scene = bpy.context.scene
    scene.unit_settings.system = "METRIC"
    scene.unit_settings.scale_length = 1.0

    coat_obj = build_stag_body_core(scene)
    antler_obj = build_stag_antlers(scene)
    hoof_obj, eyes_obj, muzzle_obj = build_hooves_and_details(scene)

    dev_bake = _configure_cycles_bake(scene)
    print(f"[STAG-CAD] Cycles bake device: {dev_bake}")

    _bake_pbr_maps(scene, coat_obj, build_coat_bake_material(), "stag_coat", 2048)
    _bake_pbr_maps(scene, antler_obj, build_antler_bake_material(), "stag_antler", 1024)
    _bake_pbr_maps(scene, hoof_obj, build_hoof_bake_material(), "stag_hoof", 512)
    _bake_pbr_maps(scene, muzzle_obj, build_muzzle_bake_material(), "stag_muzzle", 512)

    for ob, attr_n in ((coat_obj, "InnerEarCup"), (antler_obj, "TipMask")):
        if attr_n in ob.data.attributes:
            ob.data.attributes.remove(ob.data.attributes[attr_n])

    mat_eye = build_eye_material()
    eyes_obj.data.materials.clear()
    eyes_obj.data.materials.append(mat_eye)

    all_meshes = [coat_obj, antler_obj, hoof_obj, eyes_obj, muzzle_obj]
    min_z = min((ob.matrix_world @ Vector(c)).z for ob in all_meshes for c in ob.bound_box)
    if abs(min_z) > 1e-4:
        for ob in all_meshes:
            ob.location.z -= min_z
        bpy.context.view_layer.update()

    # Apply transforms cleanly before Triangulate / COLOR_0 / Armature skinning
    tri_total = 0
    for ob in all_meshes:
        bpy.ops.object.select_all(action="DESELECT")
        with bpy.context.temp_override(object=ob, active_object=ob, selected_objects=[ob]):
            ob.select_set(True)
            bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
        tri_mod = ob.modifiers.new("Triangulate", type="TRIANGULATE")
        tri_mod.min_vertices = 4
        tri_mod.keep_custom_normals = True
        apply_all_modifiers(ob)
        tri_total += len(ob.data.polygons)

    wear_stats = bake_assembly_wear_colors(all_meshes, ao_samples=16, ao_distance=0.07)

    # Rig & skin onto 28-bone quadruped StagArmature + author 5 looping NLA animations
    arm_obj, seg_map = build_stag_armature(scene)
    skin_stats = skin_stag_meshes(arm_obj, seg_map, coat_obj, antler_obj, hoof_obj, eyes_obj, muzzle_obj)
    clip_names = create_stag_animations(arm_obj, scene)
    print(f"[STAG-RIG] bones={len(arm_obj.data.bones)} skin={skin_stats} clips={clip_names}")

    if qc_dir is not None:
        clay_path = qc_dir / "siberian_taiga_stag_clay_qc.png"
        beauty_path = qc_dir / "siberian_taiga_stag_beauty_qc.png"
        anim_path = qc_dir / "siberian_taiga_stag_anim_qc.png"
        clay_res = render_headless_clay_qc(all_meshes, clay_path, res=(1600, 1200), samples=32, use_gpu=True)
        beauty_res = render_beauty_qc_sheet(all_meshes, beauty_path, res=(1600, 1200), samples=32)
        anim_res = render_animation_qc_sheet(arm_obj, all_meshes, anim_path, res=(1600, 1200), samples=28)
        print(f"[STAG-CAD] Clay QC: {clay_res}")
        print(f"[STAG-CAD] Beauty QC: {beauty_res}")
        print(f"[STAG-CAD] Anim QC: {anim_res}")

    out_glb.parent.mkdir(parents=True, exist_ok=True)
    bpy.ops.export_scene.gltf(
        filepath=str(out_glb),
        export_format="GLB",
        export_yup=True,
        export_apply=False,
        export_skins=True,
        export_def_bones=False,
        export_animations=True,
        export_animation_mode="NLA_TRACKS",
        export_nla_strips=True,
        export_anim_slide_to_zero=True,
        export_reset_pose_bones=True,
        export_texcoords=True,
        export_normals=True,
        export_tangents=True,
        export_vertex_color="ACTIVE",
        export_all_vertex_colors=True,
        export_materials="EXPORT",
        export_image_format="AUTO",
    )

    contract = verify_glb_contract(str(out_glb), require_color0=True, strict=True)
    elapsed = round(time.perf_counter() - t_start, 2)
    print(f"[STAG-CAD-OK] tris={tri_total} bones={len(arm_obj.data.bones)} clips={clip_names} wear={wear_stats} contract={contract} total_s={elapsed}")
    return {"tris": tri_total, "bones": len(arm_obj.data.bones), "clips": clip_names, "wear": wear_stats, "contract": contract, "elapsed_s": elapsed}


def _main() -> None:
    argv = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else []
    parser = argparse.ArgumentParser(description="Forge 1984 Siberian Taiga Stag GLB")
    parser.add_argument("--out", default=str(OUT_GLB))
    parser.add_argument("--qc-dir", default=str(DEFAULT_QC_DIR))
    parser.add_argument("--skip-qc", action="store_true")
    args = parser.parse_args(argv)
    build_and_export(Path(args.out), None if args.skip_qc else Path(args.qc_dir))


if __name__ == "__main__":
    _main()
