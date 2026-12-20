"""Assembly-wide FLOAT_COLOR (COLOR_0) wear, contact AO, and drip-seed baker for Blender 5.3.

Bakes linear per-corner vertex attributes (COLOR_0 -> COLOR.rgb in Godot shaders):
  - COLOR.r : Signed convex dihedral edge mask (drives red-oxide primer / bare steel chipping)
  - COLOR.g : Multi-part BVH raycast contact & crevice AO (1.0 open, 0.0 occluded under bolts/bezels)
  - COLOR.b : Concave seam & downward-lip drip seed (anchors vertical oil/soot streaks)
"""

import math
import time
from typing import Iterable, List, Optional, Sequence, Tuple

import bmesh
import bpy
from mathutils import Vector
from mathutils.bvhtree import BVHTree


def _fibonacci_hemisphere(samples: int) -> List[Vector]:
    """Deterministic unit hemisphere directions around +Z."""
    dirs = []
    golden = math.pi * (3.0 - math.sqrt(5.0))
    for i in range(samples):
        z = (i + 0.5) / float(samples)
        r = math.sqrt(max(0.0, 1.0 - z * z))
        phi = golden * i
        dirs.append(Vector((math.cos(phi) * r, math.sin(phi) * r, z)).normalized())
    return dirs


def _tangent_frame(n: Vector) -> Tuple[Vector, Vector, Vector]:
    up = n.normalized()
    ref = Vector((1.0, 0.0, 0.0)) if abs(up.z) > 0.92 else Vector((0.0, 0.0, 1.0))
    t = ref.cross(up).normalized()
    b = up.cross(t).normalized()
    return t, b, up


def _build_combined_bvh(mesh_objects: Sequence[bpy.types.Object]) -> BVHTree:
    """Build a single world-space BVHTree across all assembly mesh parts."""
    all_verts: List[Vector] = []
    all_tris: List[Tuple[int, int, int]] = []
    depsgraph = bpy.context.evaluated_depsgraph_get()

    for ob in mesh_objects:
        bm = bmesh.new()
        bm.from_object(ob, depsgraph)
        bm.transform(ob.matrix_world)
        if ob.matrix_world.determinant() < 0.0:
            bmesh.ops.reverse_faces(bm, faces=bm.faces[:])
        bmesh.ops.triangulate(bm, faces=bm.faces[:])
        bm.verts.ensure_lookup_table()
        bm.faces.ensure_lookup_table()

        base_idx = len(all_verts)
        all_verts.extend(v.co.copy() for v in bm.verts)
        for f in bm.faces:
            if len(f.verts) == 3:
                all_tris.append((
                    base_idx + f.verts[0].index,
                    base_idx + f.verts[1].index,
                    base_idx + f.verts[2].index,
                ))
        bm.free()

    return BVHTree.FromPolygons(all_verts, all_tris, all_triangles=True)


def bake_assembly_wear_colors(
    mesh_objects: Optional[Iterable[bpy.types.Object]] = None,
    attr_name: str = "Col",
    edge_angle_deg: float = 26.0,
    ao_samples: int = 24,
    ao_distance: float = 0.08,
    drip_bias: float = 0.40,
    use_float_color: bool = True,
) -> dict:
    """Bake linear FLOAT_COLOR (COLOR_0) wear attributes across an assembly in Blender 5.3."""
    t0 = time.perf_counter()
    if mesh_objects is None:
        targets = [o for o in bpy.context.scene.objects if o.type == "MESH" and len(o.data.polygons) > 0]
    else:
        targets = [o for o in mesh_objects if o is not None and o.type == "MESH" and len(o.data.polygons) > 0]

    if not targets:
        raise ValueError("bake_assembly_wear_colors: no non-empty MESH objects supplied")

    bpy.context.view_layer.update()
    bvh = _build_combined_bvh(targets)
    hemi = _fibonacci_hemisphere(max(4, int(ao_samples)))
    inv_samples = 1.0 / float(len(hemi))
    ray_eps = max(0.0004, ao_distance * 0.015)

    data_type = "FLOAT_COLOR" if use_float_color else "BYTE_COLOR"
    total_corners = 0
    r_sum = 0.0
    g_sum = 0.0
    b_sum = 0.0

    for ob in targets:
        me = ob.data
        mw = ob.matrix_world
        nrm_mat = mw.to_3x3().inverted_safe().transposed()

        bm = bmesh.new()
        bm.from_mesh(me)
        bm.verts.ensure_lookup_table()
        bm.edges.ensure_lookup_table()
        bm.faces.ensure_lookup_table()
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)

        n_verts = len(bm.verts)
        convex_v = [0.0] * n_verts
        concave_v = [0.0] * n_verts

        # 1. Signed dihedral edge curvature (convex -> R, concave -> B seam)
        for edge in bm.edges:
            if len(edge.link_faces) != 2:
                continue
            f0, f1 = edge.link_faces[0], edge.link_faces[1]
            ang_deg = math.degrees(f0.normal.angle(f1.normal, 0.0))
            if ang_deg < edge_angle_deg * 0.5:
                continue

            c0 = f0.calc_center_median()
            c1 = f1.calc_center_median()
            is_convex = (c1 - c0).dot(f0.normal) < -1e-6
            strength = min(1.0, max(0.0, (ang_deg - edge_angle_deg * 0.45) / max(15.0, 90.0 - edge_angle_deg * 0.45)))

            for v in edge.verts:
                vi = v.index
                if is_convex:
                    if strength > convex_v[vi]:
                        convex_v[vi] = strength
                else:
                    if strength > concave_v[vi]:
                        concave_v[vi] = strength

        # 2. Multi-part world-space BVH contact & crevice AO per vertex
        ao_v = [1.0] * n_verts
        down_v = [0.0] * n_verts
        for v in bm.verts:
            vi = v.index
            w_pos = mw @ v.co
            w_nrm = (nrm_mat @ v.normal).normalized()
            if w_nrm.length_squared < 1e-8:
                w_nrm = Vector((0.0, 0.0, 1.0))

            t_ax, b_ax, n_ax = _tangent_frame(w_nrm)
            origin = w_pos + n_ax * ray_eps
            occ = 0.0
            for d in hemi:
                ray_dir = (t_ax * d.x + b_ax * d.y + n_ax * d.z).normalized()
                hit_loc, _hn, _hi, hit_dist = bvh.ray_cast(origin, ray_dir, ao_distance)
                if hit_loc is not None:
                    occ += 1.0 - min(1.0, hit_dist / ao_distance) * 0.65

            ao_v[vi] = max(0.0, min(1.0, 1.0 - occ * inv_samples * 1.35))
            down_v[vi] = max(0.0, -w_nrm.z)

        bm.free()

        # 3. Assign CORNER attribute & activate for glTF COLOR_0 export
        existing = me.color_attributes.get(attr_name)
        if existing is not None:
            me.color_attributes.remove(existing)
        attr = me.color_attributes.new(name=attr_name, type=data_type, domain="CORNER")
        me.color_attributes.active_color = attr
        me.color_attributes.render_color_index = list(me.color_attributes).index(attr)

        n_loops = len(me.loops)
        flat = [1.0] * (n_loops * 4)
        for li, loop in enumerate(me.loops):
            vi = loop.vertex_index
            r = convex_v[vi]
            g = ao_v[vi]
            b = min(1.0, (1.0 - g) * 0.55 + concave_v[vi] * 0.55 + down_v[vi] * drip_bias * (1.0 - g * 0.4))
            base = li * 4
            flat[base] = r
            flat[base + 1] = g
            flat[base + 2] = b
            flat[base + 3] = 1.0
            r_sum += r
            g_sum += g
            b_sum += b

        attr.data.foreach_set("color", flat)
        total_corners += n_loops
        me.update()

    elapsed = time.perf_counter() - t0
    inv_c = 1.0 / float(max(1, total_corners))
    return {
        "ok": True,
        "objects_baked": len(targets),
        "total_corners": total_corners,
        "attr_name": attr_name,
        "data_type": data_type,
        "r_mean": round(r_sum * inv_c, 4),
        "g_mean": round(g_sum * inv_c, 4),
        "b_mean": round(b_sum * inv_c, 4),
        "elapsed_s": round(elapsed, 3),
    }
