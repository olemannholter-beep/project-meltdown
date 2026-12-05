"""Blender 5.3 Hard-Surface CAD Forge: Overhead Bridge Crane (Mostovoy Kran / RBMK-1000).

Spans 22.6m (X = -11.3..+11.3), origin Z = 0.0 at runway rail contact height.
Output: res://assets/models/turbine_hall/overhead_bridge_crane.glb
"""

import json
import math
import os
import struct
import bpy
import bmesh
from mathutils import Vector, Euler

OUT_PATH = os.path.abspath(
    os.path.join(os.path.dirname(__file__), "overhead_bridge_crane.glb")
)

bpy.ops.wm.read_factory_settings(use_empty=True)
col = bpy.context.scene.collection


def make_mat(name, rgba, metallic=0.75, roughness=0.45):
    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    mat.use_backface_culling = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    if bsdf:
        bsdf.inputs["Base Color"].default_value = rgba
        bsdf.inputs["Metallic"].default_value = metallic
        bsdf.inputs["Roughness"].default_value = roughness
    return mat


MAT_HAZARD_YELLOW = make_mat("mat_crane_yellow", (0.76, 0.48, 0.04, 1.0), 0.35, 0.48)
MAT_SOVIET_OLIVE = make_mat("mat_soviet_olive", (0.17, 0.24, 0.20, 1.0), 0.40, 0.50)
MAT_DARK_STEEL = make_mat("mat_dark_steel", (0.09, 0.10, 0.11, 1.0), 0.85, 0.42)
MAT_CAST_IRON = make_mat("mat_cast_iron", (0.06, 0.065, 0.07, 1.0), 0.82, 0.52)
MAT_ALARM_RED = make_mat("mat_alarm_red", (0.68, 0.09, 0.08, 1.0), 0.25, 0.40)
MAT_CABLE_STEEL = make_mat("mat_cable_steel", (0.28, 0.30, 0.32, 1.0), 0.92, 0.35)
MAT_GLASS = make_mat("mat_cab_glass", (0.18, 0.24, 0.22, 1.0), 0.10, 0.18)

PART_COUNT = 0


def finalize_obj(obj, mat, bevel_width=0.008, segments=2):
    global PART_COUNT
    PART_COUNT += 1
    obj.data.materials.append(mat)
    if bevel_width > 0.0:
        bev = obj.modifiers.new(name="Bevel", type="BEVEL")
        bev.width = bevel_width
        bev.segments = segments
        bev.limit_method = "ANGLE"
        bev.angle_limit = math.radians(32.0)
    for poly in obj.data.polygons:
        poly.use_smooth = True
    wn = obj.modifiers.new(name="WeightedNormal", type="WEIGHTED_NORMAL")
    wn.keep_sharp = True
    return obj


def add_box(name, size, loc, mat, rot=(0.0, 0.0, 0.0), parent=None, bevel=0.008):
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.scale(bm, vec=Vector(size), verts=bm.verts)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    col.objects.link(obj)
    obj.location = Vector(loc)
    obj.rotation_euler = Euler(rot, "XYZ")
    if parent:
        obj.parent = parent
    return finalize_obj(obj, mat, bevel_width=bevel)


def add_cyl(name, radius, depth, loc, mat, rot=(0.0, 0.0, 0.0), verts=20, parent=None, bevel=0.004):
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    bmesh.ops.create_cone(
        bm,
        cap_ends=True,
        cap_tris=False,
        segments=verts,
        radius1=radius,
        radius2=radius,
        depth=depth,
    )
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    col.objects.link(obj)
    obj.location = Vector(loc)
    obj.rotation_euler = Euler(rot, "XYZ")
    if parent:
        obj.parent = parent
    return finalize_obj(obj, mat, bevel_width=bevel)


root = bpy.data.objects.new("OverheadBridgeCrane", None)
col.objects.link(root)

SPAN_W = 21.8  # X from -10.9 to +10.9 (end trucks centered at ±10.65)
GIRDER_Y_OFF = 1.25
GIRDER_Z = 1.10

# ============================================================================
# 1. TWIN BOX-GIRDER MAIN BRIDGES + VERTICAL WEB STIFFENERS + TOP TROLLEY RAILS
# ============================================================================
for g_idx, gy in enumerate((-GIRDER_Y_OFF, GIRDER_Y_OFF)):
    # Main welded box girder web
    add_box(f"Bridge_MainGirder_{g_idx}", (SPAN_W, 0.56, 1.08), (0.0, gy, GIRDER_Z), MAT_HAZARD_YELLOW, parent=root, bevel=0.012)
    # Top and bottom wide flange cap plates
    add_box(f"Bridge_TopCap_{g_idx}", (SPAN_W + 0.12, 0.68, 0.075), (0.0, gy, GIRDER_Z + 0.56), MAT_DARK_STEEL, parent=root, bevel=0.008)
    add_box(f"Bridge_BotCap_{g_idx}", (SPAN_W + 0.12, 0.68, 0.075), (0.0, gy, GIRDER_Z - 0.56), MAT_DARK_STEEL, parent=root, bevel=0.008)
    # Trolley steel rail running along top of girder
    add_box(f"Bridge_TrolleyRail_{g_idx}", (SPAN_W - 0.8, 0.10, 0.12), (0.0, gy, GIRDER_Z + 0.66), MAT_CAST_IRON, parent=root, bevel=0.004)

    # 13 Vertical external web stiffener diaphragms per girder (both outer & inner faces)
    for si in range(13):
        sx = -9.6 + si * 1.6
        add_box(f"Bridge_Stiffener_{g_idx}_{si}", (0.08, 0.66, 1.04), (sx, gy, GIRDER_Z), MAT_SOVIET_OLIVE, parent=root, bevel=0.004)

# Upper crane maintenance walkway on front (-Y) girder
WALK_Y = -GIRDER_Y_OFF - 0.64
add_box("Crane_WalkwayDeck", (SPAN_W - 1.2, 0.66, 0.06), (0.0, WALK_Y, GIRDER_Z + 0.30), MAT_DARK_STEEL, parent=root, bevel=0.004)
add_box("Crane_WalkwayKickplate", (SPAN_W - 1.2, 0.03, 0.16), (0.0, WALK_Y - 0.32, GIRDER_Z + 0.40), MAT_HAZARD_YELLOW, parent=root, bevel=0.003)
add_box("Crane_Handrail_Top", (SPAN_W - 1.2, 0.04, 0.04), (0.0, WALK_Y - 0.32, GIRDER_Z + 1.32), MAT_HAZARD_YELLOW, parent=root, bevel=0.003)
add_box("Crane_Handrail_Mid", (SPAN_W - 1.2, 0.035, 0.035), (0.0, WALK_Y - 0.32, GIRDER_Z + 0.84), MAT_HAZARD_YELLOW, parent=root, bevel=0.003)
for pi in range(12):
    px = -9.9 + pi * 1.8
    add_box(f"Crane_WalkPost_{pi}", (0.04, 0.04, 1.04), (px, WALK_Y - 0.32, GIRDER_Z + 0.82), MAT_DARK_STEEL, parent=root, bevel=0.003)
    add_box(f"Crane_WalkKnee_{pi}", (0.06, 0.62, 0.12), (px, WALK_Y + 0.04, GIRDER_Z + 0.22), MAT_DARK_STEEL, parent=root, bevel=0.003)

# ============================================================================
# 2. TWIN WHEELED END-TRUCKS (BOGIES) ON RUNWAY RAILS + DRIVE MOTORS
# ============================================================================
for side_tag, ex in (("West", -10.65), ("East", 10.65)):
    # End-truck main steel box bogie
    add_box(f"EndTruck_Beam_{side_tag}", (0.64, 4.40, 0.62), (ex, 0.0, 0.56), MAT_SOVIET_OLIVE, parent=root, bevel=0.010)
    # Saddle gussets tying girders into end-truck
    for g_idx, gy in enumerate((-GIRDER_Y_OFF, GIRDER_Y_OFF)):
        add_box(f"EndTruck_Saddle_{side_tag}_{g_idx}", (0.90, 0.74, 0.42), (ex, gy, 0.88), MAT_DARK_STEEL, parent=root, bevel=0.006)
    # 2 Double-flanged steel crane wheels per end-truck sitting flush at Z = 0.0 (rail top!)
    for wy_tag, wy in (("South", -1.65), ("North", 1.65)):
        add_cyl(f"EndTruck_Wheel_{side_tag}_{wy_tag}", 0.28, 0.22, (ex, wy, 0.28), MAT_CAST_IRON, rot=(0.0, math.pi * 0.5, 0.0), verts=24, parent=root, bevel=0.004)
        add_cyl(f"EndTruck_WheelFlangeL_{side_tag}_{wy_tag}", 0.33, 0.035, (ex - 0.12, wy, 0.28), MAT_CAST_IRON, rot=(0.0, math.pi * 0.5, 0.0), verts=24, parent=root, bevel=0.002)
        add_cyl(f"EndTruck_WheelFlangeR_{side_tag}_{wy_tag}", 0.33, 0.035, (ex + 0.12, wy, 0.28), MAT_CAST_IRON, rot=(0.0, math.pi * 0.5, 0.0), verts=24, parent=root, bevel=0.002)
        add_box(f"EndTruck_Bumper_{side_tag}_{wy_tag}", (0.34, 0.22, 0.28), (ex, wy + (0.62 if wy > 0 else -0.62), 0.52), MAT_ALARM_RED, parent=root, bevel=0.006)
    # Geared bridge-drive motor + finned stator mounted inboard of end-truck
    motor_x = ex + (0.58 if ex < 0 else -0.58)
    add_cyl(f"EndTruck_Motor_{side_tag}", 0.22, 0.62, (motor_x, 0.0, 0.64), MAT_DARK_STEEL, rot=(math.pi * 0.5, 0, 0), verts=18, parent=root, bevel=0.004)
    add_box(f"EndTruck_Gearbox_{side_tag}", (0.36, 0.38, 0.38), (motor_x, 0.42, 0.60), MAT_CAST_IRON, parent=root, bevel=0.005)

# ============================================================================
# 3. SUSPENDED OPERATOR CONTROL CAB (UNDER WEST END)
# ============================================================================
CAB_X = -7.8
CAB_Z = -0.55
add_box("Cab_FloorChassis", (1.85, 2.05, 0.16), (CAB_X, 0.0, CAB_Z - 0.92), MAT_DARK_STEEL, parent=root, bevel=0.008)
add_box("Cab_Roof", (1.92, 2.12, 0.12), (CAB_X, 0.0, CAB_Z + 0.98), MAT_SOVIET_OLIVE, parent=root, bevel=0.008)
add_box("Cab_LowerWall_Front", (1.82, 0.08, 0.82), (CAB_X, -0.98, CAB_Z - 0.46), MAT_SOVIET_OLIVE, parent=root, bevel=0.005)
add_box("Cab_LowerWall_Back", (1.82, 0.08, 1.80), (CAB_X, 0.98, CAB_Z + 0.02), MAT_SOVIET_OLIVE, parent=root, bevel=0.005)
add_box("Cab_LowerWall_Left", (0.08, 1.96, 0.82), (CAB_X - 0.88, 0.0, CAB_Z - 0.46), MAT_SOVIET_OLIVE, parent=root, bevel=0.005)
add_box("Cab_LowerWall_Right", (0.08, 1.96, 0.82), (CAB_X + 0.88, 0.0, CAB_Z - 0.46), MAT_SOVIET_OLIVE, parent=root, bevel=0.005)
add_box("Cab_WindowGlass_Front", (1.72, 0.03, 0.96), (CAB_X, -0.97, CAB_Z + 0.44), MAT_GLASS, parent=root, bevel=0.002)
add_box("Cab_WindowGlass_Right", (0.03, 1.84, 0.96), (CAB_X + 0.87, 0.0, CAB_Z + 0.44), MAT_GLASS, parent=root, bevel=0.002)
for cx_s in (-0.88, 0.88):
    for cy_s in (-0.98, 0.98):
        add_box(f"Cab_CornerPost_{cx_s:.1f}_{cy_s:.1f}", (0.10, 0.10, 1.88), (CAB_X + cx_s, cy_s, CAB_Z + 0.03), MAT_DARK_STEEL, parent=root, bevel=0.004)
        add_box(f"Cab_SuspensionStrut_{cx_s:.1f}_{cy_s:.1f}", (0.12, 0.12, 0.85), (CAB_X + cx_s, cy_s, CAB_Z + 1.38), MAT_DARK_STEEL, parent=root, bevel=0.004)

# ============================================================================
# 4. HOIST TROLLEY + GROOVED CABLE DRUM + MOTOR + 4 WIRE CABLES + HEAVY HOOK
# ============================================================================
TROLLEY_X = 1.65  # Slightly offset from center for strong silhouette in doorway shot
TROLLEY_Z = GIRDER_Z + 0.96  # ~2.06 above rail

# Trolley welded frame sitting on both girder rails
add_box("Trolley_MainFrame", (2.60, 2.86, 0.34), (TROLLEY_X, 0.0, TROLLEY_Z), MAT_SOVIET_OLIVE, parent=root, bevel=0.008)
for wx in (-0.95, 0.95):
    for wy in (-GIRDER_Y_OFF, GIRDER_Y_OFF):
        add_cyl(f"Trolley_Wheel_{wx:.1f}_{wy:.1f}", 0.20, 0.14, (TROLLEY_X + wx, wy, GIRDER_Z + 0.82), MAT_CAST_IRON, rot=(math.pi * 0.5, 0, 0), verts=18, parent=root, bevel=0.003)

# Grooved wire-rope hoist drum + side bearing pedestals
add_cyl("Trolley_CableDrum", 0.46, 1.56, (TROLLEY_X - 0.15, 0.0, TROLLEY_Z + 0.58), MAT_CAST_IRON, rot=(0.0, math.pi * 0.5, 0.0), verts=28, parent=root, bevel=0.006)
add_cyl("Trolley_DrumFlangeL", 0.58, 0.07, (TROLLEY_X - 0.94, 0.0, TROLLEY_Z + 0.58), MAT_HAZARD_YELLOW, rot=(0.0, math.pi * 0.5, 0.0), verts=28, parent=root, bevel=0.004)
add_cyl("Trolley_DrumFlangeR", 0.58, 0.07, (TROLLEY_X + 0.64, 0.0, TROLLEY_Z + 0.58), MAT_HAZARD_YELLOW, rot=(0.0, math.pi * 0.5, 0.0), verts=28, parent=root, bevel=0.004)

# Heavy Hoist Motor + Cooling Fins + Reducer Gearbox
add_cyl("Trolley_HoistMotor", 0.34, 0.96, (TROLLEY_X + 0.85, -0.58, TROLLEY_Z + 0.54), MAT_DARK_STEEL, rot=(0.0, math.pi * 0.5, 0.0), verts=20, parent=root, bevel=0.005)
add_box("Trolley_GearReducer", (0.52, 1.12, 0.82), (TROLLEY_X + 0.98, 0.0, TROLLEY_Z + 0.56), MAT_CAST_IRON, parent=root, bevel=0.008)
add_box("Trolley_ControlCabinet", (0.72, 0.48, 0.92), (TROLLEY_X - 0.85, 0.82, TROLLEY_Z + 0.62), MAT_SOVIET_OLIVE, parent=root, bevel=0.006)

# 4 Taut Steel Wire-Rope Cables descending to Sheave Block
HOOK_BLOCK_Z = -3.45  # ~6.1m above turbine hall floor (clearly visible in upper-mid view!)
CABLE_TOP_Z = TROLLEY_Z + 0.40
CABLE_LEN = CABLE_TOP_Z - (HOOK_BLOCK_Z + 0.42)
CABLE_MID_Z = (CABLE_TOP_Z + (HOOK_BLOCK_Z + 0.42)) * 0.5
for cx_off in (-0.34, 0.34):
    for cy_off in (-0.18, 0.18):
        add_cyl(
            f"Crane_WireCable_{cx_off:.2f}_{cy_off:.2f}",
            0.020,
            CABLE_LEN,
            (TROLLEY_X - 0.15 + cx_off, cy_off, CABLE_MID_Z),
            MAT_CABLE_STEEL,
            verts=10,
            parent=root,
            bevel=0.0,
        )

# Heavy Sheave Pulley Block + Hazard Side Plates
HX = TROLLEY_X - 0.15
add_box("HookBlock_CoreHousing", (0.92, 0.52, 0.86), (HX, 0.0, HOOK_BLOCK_Z + 0.18), MAT_HAZARD_YELLOW, parent=root, bevel=0.015)
add_box("HookBlock_HazardStripe_1", (0.95, 0.55, 0.12), (HX, 0.0, HOOK_BLOCK_Z + 0.42), MAT_DARK_STEEL, parent=root, bevel=0.004)
add_box("HookBlock_HazardStripe_2", (0.95, 0.55, 0.12), (HX, 0.0, HOOK_BLOCK_Z - 0.06), MAT_DARK_STEEL, parent=root, bevel=0.004)
add_cyl("HookBlock_SheavePin", 0.11, 0.66, (HX, 0.0, HOOK_BLOCK_Z + 0.24), MAT_CAST_IRON, rot=(math.pi * 0.5, 0, 0), verts=18, parent=root, bevel=0.004)
add_cyl("HookBlock_SwivelCollar", 0.17, 0.24, (HX, 0.0, HOOK_BLOCK_Z - 0.36), MAT_CAST_IRON, verts=20, parent=root, bevel=0.005)
add_cyl("HookBlock_Shank", 0.095, 0.36, (HX, 0.0, HOOK_BLOCK_Z - 0.58), MAT_CAST_IRON, verts=16, parent=root, bevel=0.004)

# Heavy Forged Steel Crane Hook (multi-segment curved J-hook built with bmesh sweep)
mesh_hook = bpy.data.meshes.new("Crane_ForgedHook")
bm = bmesh.new()
hook_spine = [
    (0.0, 0.0, -0.72, 0.095),
    (0.04, 0.0, -0.94, 0.110),
    (0.20, 0.0, -1.16, 0.125),
    (0.14, 0.0, -1.42, 0.130),
    (-0.10, 0.0, -1.56, 0.125),
    (-0.34, 0.0, -1.46, 0.110),
    (-0.44, 0.0, -1.24, 0.088),
    (-0.36, 0.0, -1.04, 0.060),
    (-0.26, 0.0, -0.96, 0.038),
]
rings = []
n_sec = 12
for idx, (px, py, pz, rad) in enumerate(hook_spine):
    if idx < len(hook_spine) - 1:
        nx, ny, nz, _ = hook_spine[idx + 1]
        tangent = Vector((nx - px, ny - py, nz - pz)).normalized()
    else:
        bx, by, bz, _ = hook_spine[idx - 1]
        tangent = Vector((px - bx, py - by, pz - bz)).normalized()
    side_y = Vector((0.0, 1.0, 0.0))
    normal_x = side_y.cross(tangent).normalized()
    ring = []
    for s in range(n_sec):
        ang = 2.0 * math.pi * s / n_sec
        pt = Vector((HX + px, py, HOOK_BLOCK_Z + pz)) + normal_x * (math.cos(ang) * rad) + side_y * (math.sin(ang) * rad * 0.72)
        ring.append(bm.verts.new(pt))
    rings.append(ring)

for i in range(len(rings) - 1):
    for s in range(n_sec):
        ns = (s + 1) % n_sec
        bm.faces.new((rings[i][s], rings[i + 1][s], rings[i + 1][ns], rings[i][ns]))
bm.faces.new(list(reversed(rings[0])))
bm.faces.new(rings[-1])
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
bm.to_mesh(mesh_hook)
bm.free()
hook_obj = bpy.data.objects.new("Crane_ForgedHook", mesh_hook)
col.objects.link(hook_obj)
hook_obj.parent = root
finalize_obj(hook_obj, MAT_CAST_IRON, bevel_width=0.0)

# Hook Spring Safety Latch
add_box("Crane_HookSafetyLatch", (0.28, 0.04, 0.045), (HX - 0.15, 0.0, HOOK_BLOCK_Z - 0.90), MAT_ALARM_RED, rot=(0.0, math.radians(24.0), 0.0), parent=root, bevel=0.003)

def apply_modifiers_and_project_box_uvs(cube_size=1.0):
    inv_scale = 1.0 / max(cube_size, 1e-4)
    bpy.context.view_layer.update()
    for obj in list(bpy.data.objects):
        if obj.type != "MESH" or not obj.data.polygons:
            continue
        tri = obj.modifiers.new(name="TriangulateNgons", type="TRIANGULATE")
        tri.min_vertices = 5
        tri.keep_custom_normals = True
        bpy.ops.object.select_all(action="DESELECT")
        bpy.context.view_layer.objects.active = obj
        obj.select_set(True)
        for mod in list(obj.modifiers):
            bpy.ops.object.modifier_apply(modifier=mod.name)
        bm = bmesh.new()
        bm.from_mesh(obj.data)
        uv_layer = bm.loops.layers.uv.verify()
        for face in bm.faces:
            n = face.normal
            ax, ay, az = abs(n.x), abs(n.y), abs(n.z)
            for loop in face.loops:
                co = loop.vert.co
                if ax >= ay and ax >= az:
                    u, v = co.y * inv_scale, co.z * inv_scale
                elif ay >= ax and ay >= az:
                    u, v = co.x * inv_scale, co.z * inv_scale
                else:
                    u, v = co.x * inv_scale, co.y * inv_scale
                loop[uv_layer].uv = (u, v)
        bm.to_mesh(obj.data)
        bm.free()
        obj.data.update()


def _join_objects(objs, target_name, parent_obj):
    if not objs:
        return None
    bpy.context.view_layer.update()
    for o in objs:
        wm = o.matrix_world.copy()
        o.parent = None
        o.matrix_world = wm
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    if len(objs) > 1:
        bpy.ops.object.join()
    joined = bpy.context.view_layer.objects.active
    joined.name = target_name
    wm_final = joined.matrix_world.copy()
    joined.parent = parent_obj
    joined.matrix_world = wm_final
    return joined


def _collect_mesh_descendants(parent_obj):
    out = []
    for ch in parent_obj.children:
        if ch.type == "MESH":
            out.append(ch)
        out.extend(_collect_mesh_descendants(ch))
    return out


def merge_meshes_for_batching():
    bpy.context.view_layer.update()
    all_meshes = _collect_mesh_descendants(root)
    by_mat = {}
    for obj in all_meshes:
        mname = obj.data.materials[0].name if len(obj.data.materials) > 0 and obj.data.materials[0] else "default"
        by_mat.setdefault(mname, []).append(obj)
    for mname, objs in by_mat.items():
        _join_objects(objs, f"Crane_Static_{mname}", root)


def verify_glb_binary(glb_path):
    with open(glb_path, "rb") as f:
        magic, ver, length = struct.unpack("<III", f.read(12))
        assert magic == 0x46546C67, f"Invalid glTF magic in {glb_path}"
        clen, ctype = struct.unpack("<II", f.read(8))
        g = json.loads(f.read(clen))
    meshes = g.get("meshes", [])
    mats = g.get("materials", [])
    missing_uv = 0
    missing_tan = 0
    prim_count = 0
    for m in meshes:
        for pr in m.get("primitives", []):
            prim_count += 1
            attrs = pr.get("attributes", {})
            if "TEXCOORD_0" not in attrs:
                missing_uv += 1
            if "TANGENT" not in attrs:
                missing_tan += 1
    ds_count = sum(1 for m in mats if m.get("doubleSided", False))
    print(
        f"[VERIFY-GLB] {os.path.basename(glb_path)}: meshes={len(meshes)} prims={prim_count} "
        f"missing_uv={missing_uv} missing_tan={missing_tan} mats={len(mats)} doubleSided={ds_count}"
    )
    assert missing_uv == 0, f"Missing TEXCOORD_0 on {missing_uv} primitives!"
    assert missing_tan == 0, f"Missing TANGENT on {missing_tan} primitives!"
    assert ds_count == 0, f"Found {ds_count} doubleSided materials!"


apply_modifiers_and_project_box_uvs(cube_size=1.0)
merge_meshes_for_batching()

os.makedirs(os.path.dirname(OUT_PATH), exist_ok=True)
bpy.ops.export_scene.gltf(
    filepath=OUT_PATH,
    export_format="GLB",
    export_yup=True,
    export_apply=True,
    export_texcoords=True,
    export_normals=True,
    export_tangents=True,
    export_materials="EXPORT",
)
verify_glb_binary(OUT_PATH)
print(f"[FORGE] Exported {OUT_PATH} with {PART_COUNT} distinct CAD parts.")
