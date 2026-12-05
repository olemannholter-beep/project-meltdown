"""Blender 5.3 Hard-Surface CAD Forge: Elena Biological-Shield Service Tools.

Models 115+ distinct beveled industrial CAD parts split cleanly under two
top-level Blender Empty parent nodes, each with its local origin grounded at Z = 0.0:
  1. ShieldPlugDolly ("Тележка съёма сборок", ~82 parts):
     - Orientation: Length = 0.68m along X (-0.34..+0.34, front at +X, push-handle at -X),
       Width = 0.46m along Y (-0.23..+0.23).
     - Deck top at Z = 0.240m; recessed square plug cradle pocket (0.265m x 0.265m clear
       rubber-lined interior, centered at X = +0.05, Y = 0.0) with cradle floor at Z = 0.255m
       (seated 0.246m shield plug skirt at Z = 0.255m, top flat at Z = 0.310m).
     - Push-bar height at Z = 0.940m.
  2. TBarBayonetWrench ("Ключ-захват", ~36 parts):
     - Local origin at pilot tip Z = 0.000m, shaft extending along +Z to Z = 1.400m.
     - Lower Ø26mm pilot nose + 0.082m x 0.014m transverse bayonet cross-bar,
       reinforced collar, stepped torque-hex sleeve, Ø32mm shaft with depth index grooves,
       welded T-junction gusset block, and 0.46m ribbed handle bar with hazard band.

Output: res://assets/models/reactor_hall/elena_service_tools.glb
"""

import json
import math
import os
import struct
import bpy
import bmesh
from mathutils import Vector, Euler

OUT_PATH = os.path.abspath(
    os.path.join(os.path.dirname(__file__), "elena_service_tools.glb")
)

bpy.ops.wm.read_factory_settings(use_empty=True)
col = bpy.context.scene.collection


def make_mat(name: str, rgba: tuple, metallic: float = 0.65, roughness: float = 0.46):
    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    mat.use_backface_culling = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    if bsdf:
        bsdf.inputs["Base Color"].default_value = rgba
        bsdf.inputs["Metallic"].default_value = metallic
        bsdf.inputs["Roughness"].default_value = roughness
    return mat


MAT_DARK_STEEL = make_mat("mat_dark_steel", (0.09, 0.10, 0.11, 1.0), 0.85, 0.42)
MAT_CAST_IRON = make_mat("mat_cast_iron", (0.06, 0.065, 0.07, 1.0), 0.82, 0.52)
MAT_STAINLESS = make_mat("mat_stainless_steel", (0.58, 0.62, 0.64, 1.0), 0.90, 0.28)
MAT_SOVIET_OLIVE = make_mat("mat_soviet_olive", (0.16, 0.23, 0.19, 1.0), 0.36, 0.48)
MAT_RZM_YELLOW = make_mat("mat_rzm_yellow", (0.72, 0.48, 0.06, 1.0), 0.28, 0.48)
MAT_ALARM_RED = make_mat("mat_alarm_red", (0.64, 0.09, 0.08, 1.0), 0.25, 0.42)
MAT_RUBBER = make_mat("mat_rubber", (0.04, 0.04, 0.04, 1.0), 0.05, 0.85)
MAT_PLAQUE = make_mat("mat_plaque", (0.10, 0.12, 0.11, 1.0), 0.35, 0.72)

PART_COUNTS = {
    "ShieldPlugDolly": 0,
    "TBarBayonetWrench": 0,
}


def finalize_obj(obj, mat, group_key: str, bevel_width: float = 0.004, segments: int = 2):
    PART_COUNTS[group_key] += 1
    obj.data.materials.append(mat)
    if bevel_width > 0.0:
        bev = obj.modifiers.new(name="Bevel", type="BEVEL")
        bev.width = bevel_width
        bev.segments = segments
        bev.limit_method = "ANGLE"
        bev.angle_limit = math.radians(32.0)
        bev.use_clamp_overlap = True
    for poly in obj.data.polygons:
        poly.use_smooth = True
    wn = obj.modifiers.new(name="WeightedNormal", type="WEIGHTED_NORMAL")
    wn.keep_sharp = True
    return obj


def add_box(name, size, loc, mat, group_key, rot=(0.0, 0.0, 0.0), parent=None, bevel=0.004):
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
    return finalize_obj(obj, mat, group_key, bevel_width=bevel)


def add_cyl(name, radius, depth, loc, mat, group_key, rot=(0.0, 0.0, 0.0), verts=24, parent=None, bevel=0.003):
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
    return finalize_obj(obj, mat, group_key, bevel_width=bevel)


def add_cone(name, r1, r2, depth, loc, mat, group_key, rot=(0.0, 0.0, 0.0), verts=24, parent=None, bevel=0.002):
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    bmesh.ops.create_cone(
        bm,
        cap_ends=True,
        cap_tris=False,
        segments=verts,
        radius1=r1,
        radius2=r2,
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
    return finalize_obj(obj, mat, group_key, bevel_width=bevel)


# ============================================================================
# TOP-LEVEL NODE 1: ShieldPlugDolly ("Тележка съёма сборок")
# Grounded at Z = 0.0, Length 0.68m along X (-0.34..+0.34), Width 0.46m along Y (-0.23..+0.23)
# Deck top = Z 0.240m | Cradle floor = Z 0.255m | Seated cap top = Z 0.310m | Push-bar = Z 0.940m
# ============================================================================
dolly_root = bpy.data.objects.new("ShieldPlugDolly", None)
col.objects.link(dolly_root)
dolly_root.location = Vector((0.0, 0.0, 0.0))

DOLLY_L = 0.68
DOLLY_W = 0.46
HX = DOLLY_L * 0.5   # 0.34
HY = DOLLY_W * 0.5   # 0.23
FRAME_BOT_Z = 0.165
DECK_TOP_Z = 0.240
FRAME_H = DECK_TOP_Z - FRAME_BOT_Z  # 0.075
FRAME_MID_Z = (FRAME_BOT_Z + DECK_TOP_Z) * 0.5

# 1A. Welded C-channel perimeter frame (10 parts)
CH_W = 0.044
# Side longitudinal C-channels along X (with top/bottom flanges visually stepped)
for sy_tag, sy in (("Left", -(HY - CH_W * 0.5)), ("Right", +(HY - CH_W * 0.5))):
    add_box(f"Dolly_SideWeb_{sy_tag}", (DOLLY_L, 0.014, FRAME_H - 0.012), (0.0, sy + (0.015 if sy < 0 else -0.015), FRAME_MID_Z), MAT_SOVIET_OLIVE, "ShieldPlugDolly", parent=dolly_root, bevel=0.003)
    add_box(f"Dolly_SideTopFlange_{sy_tag}", (DOLLY_L, CH_W, 0.010), (0.0, sy, DECK_TOP_Z - 0.005), MAT_SOVIET_OLIVE, "ShieldPlugDolly", parent=dolly_root, bevel=0.003)
    add_box(f"Dolly_SideBotFlange_{sy_tag}", (DOLLY_L, CH_W, 0.010), (0.0, sy, FRAME_BOT_Z + 0.005), MAT_SOVIET_OLIVE, "ShieldPlugDolly", parent=dolly_root, bevel=0.003)

# Front (+X) and Rear (-X) end C-channel beams
for sx_tag, sx in (("Rear", -(HX - CH_W * 0.5)), ("Front", +(HX - CH_W * 0.5))):
    add_box(f"Dolly_EndBeam_{sx_tag}", (CH_W, DOLLY_W - 0.004, FRAME_H - 0.002), (sx, 0.0, FRAME_MID_Z), MAT_SOVIET_OLIVE, "ShieldPlugDolly", parent=dolly_root, bevel=0.004)

# 2 Internal structural cross-ribs & 4 welded triangular/rectangular corner gussets (6 parts)
for rx in (-0.15, 0.22):
    add_box(f"Dolly_CrossRib_{rx:.2f}", (0.032, DOLLY_W - 0.088, 0.056), (rx, 0.0, FRAME_MID_Z), MAT_DARK_STEEL, "ShieldPlugDolly", parent=dolly_root, bevel=0.003)

for cx_s in (-1.0, 1.0):
    for cy_s in (-1.0, 1.0):
        add_box(
            f"Dolly_CornerGusset_{cx_s:+.0f}_{cy_s:+.0f}",
            (0.090, 0.090, 0.010),
            (cx_s * (HX - 0.055), cy_s * (HY - 0.055), FRAME_BOT_Z + 0.006),
            MAT_DARK_STEEL,
            "ShieldPlugDolly",
            parent=dolly_root,
            bevel=0.002,
        )

# 1B. Steel Deck Plates framing the recessed square cradle pocket (deck top strictly at Z = 0.240m)
# Cradle center at X = +0.05, Y = 0.0
CRADLE_CX = 0.05
CRADLE_CY = 0.00
POCKET_CLEAR = 0.265
BUMPER_THICK = 0.006
STEEL_INNER = POCKET_CLEAR + 2.0 * BUMPER_THICK  # 0.277m inner steel opening
WALL_THICK = 0.018
STEEL_OUTER = STEEL_INNER + 2.0 * WALL_THICK     # 0.313m outer steel cradle footprint

# Deck plates surrounding the cradle pocket (top at Z = 0.240m, thickness 0.012m)
add_box("Dolly_DeckRear", (0.195, DOLLY_W - 0.084, 0.012), (-0.198, 0.0, DECK_TOP_Z - 0.006), MAT_DARK_STEEL, "ShieldPlugDolly", parent=dolly_root, bevel=0.002)
add_box("Dolly_DeckFront", (0.095, DOLLY_W - 0.084, 0.012), (0.252, 0.0, DECK_TOP_Z - 0.006), MAT_DARK_STEEL, "ShieldPlugDolly", parent=dolly_root, bevel=0.002)
for sy_tag, sy in (("Left", -0.172), ("Right", 0.172)):
    add_box(f"Dolly_DeckSide_{sy_tag}", (0.310, 0.044, 0.012), (CRADLE_CX, sy, DECK_TOP_Z - 0.006), MAT_DARK_STEEL, "ShieldPlugDolly", parent=dolly_root, bevel=0.002)

# 1C. Recessed Square Plug Cradle (cradle floor = Z 0.255m, retention lip top = Z 0.295m)
# Steel cradle pan bottom (Z = 0.220..0.246m) + heavy rubber shock floor pad (Z = 0.246..0.255m -> top Z = 0.255m!)
add_box("Dolly_CradleFloorSteel", (STEEL_OUTER, STEEL_OUTER, 0.026), (CRADLE_CX, CRADLE_CY, 0.233), MAT_DARK_STEEL, "ShieldPlugDolly", parent=dolly_root, bevel=0.003)
add_box("Dolly_CradleFloorRubber", (POCKET_CLEAR - 0.004, POCKET_CLEAR - 0.004, 0.009), (CRADLE_CX, CRADLE_CY, 0.2505), MAT_RUBBER, "ShieldPlugDolly", parent=dolly_root, bevel=0.002)

# 4 Steel retention lip walls rising from Z = 0.238m to Z = 0.295m (height 0.057m)
LIP_TOP_Z = 0.295
LIP_BOT_Z = 0.238
LIP_H = LIP_TOP_Z - LIP_BOT_Z
LIP_MID_Z = (LIP_TOP_Z + LIP_BOT_Z) * 0.5
HALF_WALL_MID = (STEEL_INNER + WALL_THICK) * 0.5  # 0.1475m

add_box("Dolly_CradleWall_Front", (WALL_THICK, STEEL_OUTER, LIP_H), (CRADLE_CX + HALF_WALL_MID, CRADLE_CY, LIP_MID_Z), MAT_RZM_YELLOW, "ShieldPlugDolly", parent=dolly_root, bevel=0.003)
add_box("Dolly_CradleWall_Rear", (WALL_THICK, STEEL_OUTER, LIP_H), (CRADLE_CX - HALF_WALL_MID, CRADLE_CY, LIP_MID_Z), MAT_RZM_YELLOW, "ShieldPlugDolly", parent=dolly_root, bevel=0.003)
add_box("Dolly_CradleWall_Left", (STEEL_INNER, WALL_THICK, LIP_H), (CRADLE_CX, CRADLE_CY - HALF_WALL_MID, LIP_MID_Z), MAT_RZM_YELLOW, "ShieldPlugDolly", parent=dolly_root, bevel=0.003)
add_box("Dolly_CradleWall_Right", (STEEL_INNER, WALL_THICK, LIP_H), (CRADLE_CX, CRADLE_CY + HALF_WALL_MID, LIP_MID_Z), MAT_RZM_YELLOW, "ShieldPlugDolly", parent=dolly_root, bevel=0.003)

# 4 Rubber bumper pads lining interior of the 0.265m x 0.265m pocket
HALF_PAD_MID = (POCKET_CLEAR + BUMPER_THICK) * 0.5  # 0.1355m
PAD_Z = 0.273
PAD_H = 0.036
add_box("Dolly_BumperPad_Front", (BUMPER_THICK, POCKET_CLEAR - 0.012, PAD_H), (CRADLE_CX + HALF_PAD_MID, CRADLE_CY, PAD_Z), MAT_RUBBER, "ShieldPlugDolly", parent=dolly_root, bevel=0.0015)
add_box("Dolly_BumperPad_Rear", (BUMPER_THICK, POCKET_CLEAR - 0.012, PAD_H), (CRADLE_CX - HALF_PAD_MID, CRADLE_CY, PAD_Z), MAT_RUBBER, "ShieldPlugDolly", parent=dolly_root, bevel=0.0015)
add_box("Dolly_BumperPad_Left", (POCKET_CLEAR - 0.012, BUMPER_THICK, PAD_H), (CRADLE_CX, CRADLE_CY - HALF_PAD_MID, PAD_Z), MAT_RUBBER, "ShieldPlugDolly", parent=dolly_root, bevel=0.0015)
add_box("Dolly_BumperPad_Right", (POCKET_CLEAR - 0.012, BUMPER_THICK, PAD_H), (CRADLE_CX, CRADLE_CY + HALF_PAD_MID, PAD_Z), MAT_RUBBER, "ShieldPlugDolly", parent=dolly_root, bevel=0.0015)

# 4 Corner steel angle gussets around cradle + 2 spring-loaded retention latch pins
for cx_s in (-1.0, 1.0):
    for cy_s in (-1.0, 1.0):
        add_box(
            f"Dolly_CradleCornerAngle_{cx_s:+.0f}_{cy_s:+.0f}",
            (0.034, 0.034, LIP_H + 0.004),
            (CRADLE_CX + cx_s * (HALF_WALL_MID + 0.004), CRADLE_CY + cy_s * (HALF_WALL_MID + 0.004), LIP_MID_Z),
            MAT_DARK_STEEL,
            "ShieldPlugDolly",
            parent=dolly_root,
            bevel=0.002,
        )

for l_tag, ly_sign in (("Left", -1.0), ("Right", 1.0)):
    ly_pos = CRADLE_CY + ly_sign * (HALF_WALL_MID + 0.014)
    add_cyl(f"Dolly_LatchHousing_{l_tag}", 0.012, 0.036, (CRADLE_CX, ly_pos, 0.278), MAT_CAST_IRON, "ShieldPlugDolly", rot=(math.pi * 0.5, 0.0, 0.0), verts=12, parent=dolly_root, bevel=0.0015)
    add_cyl(f"Dolly_LatchPin_{l_tag}", 0.006, 0.056, (CRADLE_CX, ly_pos - ly_sign * 0.006, 0.278), MAT_STAINLESS, "ShieldPlugDolly", rot=(math.pi * 0.5, 0.0, 0.0), verts=12, parent=dolly_root, bevel=0.001)
    add_cyl(f"Dolly_LatchKnob_{l_tag}", 0.010, 0.016, (CRADLE_CX, ly_pos + ly_sign * 0.022, 0.278), MAT_ALARM_RED, "ShieldPlugDolly", rot=(math.pi * 0.5, 0.0, 0.0), verts=12, parent=dolly_root, bevel=0.0015)

# Front bumper guard + 4 deck corner lifting/tie-down brackets
add_box("Dolly_FrontBumperBar", (0.020, DOLLY_W - 0.020, 0.044), (HX + 0.010, 0.0, FRAME_MID_Z), MAT_RZM_YELLOW, "ShieldPlugDolly", parent=dolly_root, bevel=0.004)
add_box("Dolly_FrontBumperRubber", (0.016, DOLLY_W - 0.050, 0.028), (HX + 0.022, 0.0, FRAME_MID_Z), MAT_RUBBER, "ShieldPlugDolly", parent=dolly_root, bevel=0.003)
for dx_s in (-1.0, 1.0):
    for dy_s in (-1.0, 1.0):
        add_box(
            f"Dolly_TieDownLug_{dx_s:+.0f}_{dy_s:+.0f}",
            (0.026, 0.020, 0.024),
            (dx_s * (HX - 0.022), dy_s * (HY - 0.022), DECK_TOP_Z + 0.010),
            MAT_CAST_IRON,
            "ShieldPlugDolly",
            parent=dolly_root,
            bevel=0.002,
        )

# 1D. 4 Heavy Flanged Cast-Iron Caster Wheels (32 segs) in swivel forks with axle bolts & hex nuts
# Wheel radius = 0.060m -> center at Z = 0.060m -> bottom strictly grounded at Z = 0.000m!
WHEEL_R = 0.060
WHEEL_W = 0.042
WHEEL_Z = WHEEL_R
CASTER_POSITIONS = [
    ("FL", +0.235, -0.155, 0.0),
    ("FR", +0.235, +0.155, 0.0),
    ("RL", -0.235, -0.155, 0.14),
    ("RR", -0.235, +0.155, -0.14),
]
for c_tag, cx, cy, swivel_yaw in CASTER_POSITIONS:
    # Swivel mounting plate bolted under corner gusset (Z = 0.155..0.165m)
    add_box(f"Dolly_CasterPlate_{c_tag}", (0.088, 0.088, 0.010), (cx, cy, 0.160), MAT_DARK_STEEL, "ShieldPlugDolly", parent=dolly_root, bevel=0.002)
    # Swivel raceway collar (Z = 0.138..0.155m)
    add_cyl(f"Dolly_CasterRace_{c_tag}", 0.032, 0.018, (cx, cy, 0.146), MAT_CAST_IRON, "ShieldPlugDolly", verts=20, parent=dolly_root, bevel=0.002)
    # Swivel fork yoke crown
    trail_off = -0.018
    wx = cx + math.cos(swivel_yaw) * trail_off
    wy = cy + math.sin(swivel_yaw) * trail_off
    add_box(f"Dolly_CasterCrown_{c_tag}", (0.064, 0.072, 0.014), ((cx + wx) * 0.5, (cy + wy) * 0.5, 0.131), MAT_DARK_STEEL, "ShieldPlugDolly", rot=(0.0, 0.0, swivel_yaw), parent=dolly_root, bevel=0.002)
    # Left & Right swivel fork legs
    for leg_s in (-1.0, 1.0):
        ly_off = leg_s * 0.030
        lx_p = wx - math.sin(swivel_yaw) * ly_off
        ly_p = wy + math.cos(swivel_yaw) * ly_off
        add_box(f"Dolly_CasterForkLeg_{c_tag}_{leg_s:+.0f}", (0.044, 0.010, 0.082), (lx_p, ly_p, 0.090), MAT_DARK_STEEL, "ShieldPlugDolly", rot=(0.0, 0.0, swivel_yaw), parent=dolly_root, bevel=0.002)
    # 32-seg Cast-Iron Caster Wheel + Flanged Hub Rim
    w_rot = (math.pi * 0.5, 0.0, swivel_yaw)
    add_cyl(f"Dolly_CasterWheel_{c_tag}", WHEEL_R, WHEEL_W, (wx, wy, WHEEL_Z), MAT_CAST_IRON, "ShieldPlugDolly", rot=w_rot, verts=32, parent=dolly_root, bevel=0.003)
    add_cyl(f"Dolly_CasterHub_{c_tag}", 0.034, WHEEL_W + 0.008, (wx, wy, WHEEL_Z), MAT_DARK_STEEL, "ShieldPlugDolly", rot=w_rot, verts=24, parent=dolly_root, bevel=0.002)
    # Through-axle bolt + hex nut (6-seg)
    add_cyl(f"Dolly_CasterAxleBolt_{c_tag}", 0.008, 0.084, (wx, wy, WHEEL_Z), MAT_STAINLESS, "ShieldPlugDolly", rot=w_rot, verts=8, parent=dolly_root, bevel=0.001)
    nut_off = 0.042
    nx_p = wx - math.sin(swivel_yaw) * nut_off
    ny_p = wy + math.cos(swivel_yaw) * nut_off
    add_cyl(f"Dolly_CasterAxleNut_{c_tag}", 0.012, 0.008, (nx_p, ny_p, WHEEL_Z), MAT_STAINLESS, "ShieldPlugDolly", rot=w_rot, verts=6, parent=dolly_root, bevel=0.001)

# 1E. Angled Tubular Steel Push-Handle (Push-bar height strictly Z = 0.940m)
HANDLE_Y = 0.175
for side_t, hy_val in (("Left", -HANDLE_Y), ("Right", +HANDLE_Y)):
    # Base socket sleeve bolted to rear deck
    add_cyl(f"Dolly_HandleSocket_{side_t}", 0.022, 0.070, (-0.300, hy_val, DECK_TOP_Z + 0.025), MAT_DARK_STEEL, "ShieldPlugDolly", rot=(0.0, -0.18, 0.0), verts=16, parent=dolly_root, bevel=0.002)
    # Lower angled tubular strut (-0.300, Z=0.255 -> -0.375, Z=0.615)
    add_cyl(f"Dolly_HandleLowerTube_{side_t}", 0.015, 0.380, (-0.338, hy_val, 0.435), MAT_SOVIET_OLIVE, "ShieldPlugDolly", rot=(0.0, -0.205, 0.0), verts=18, parent=dolly_root, bevel=0.002)
    # Mid elbow reinforcing collar
    add_cyl(f"Dolly_HandleElbow_{side_t}", 0.019, 0.042, (-0.376, hy_val, 0.618), MAT_DARK_STEEL, "ShieldPlugDolly", rot=(0.0, -0.16, 0.0), verts=16, parent=dolly_root, bevel=0.002)
    # Upper angled tubular strut (-0.376, Z=0.618 -> -0.415, Z=0.940)
    add_cyl(f"Dolly_HandleUpperTube_{side_t}", 0.015, 0.332, (-0.396, hy_val, 0.779), MAT_SOVIET_OLIVE, "ShieldPlugDolly", rot=(0.0, -0.120, 0.0), verts=18, parent=dolly_root, bevel=0.002)
    # Diagonal rear knee brace to frame
    add_cyl(f"Dolly_HandleBrace_{side_t}", 0.011, 0.240, (-0.298, hy_val, 0.340), MAT_DARK_STEEL, "ShieldPlugDolly", rot=(0.0, -0.68, 0.0), verts=14, parent=dolly_root, bevel=0.0015)

# Crossbar stiffener + Top horizontal push-bar at Z = 0.940m
add_cyl("Dolly_HandleCrossbar", 0.013, HANDLE_Y * 2.0, (-0.376, 0.0, 0.618), MAT_SOVIET_OLIVE, "ShieldPlugDolly", rot=(math.pi * 0.5, 0.0, 0.0), verts=16, parent=dolly_root, bevel=0.002)
add_cyl("Dolly_PushBarCore", 0.015, HANDLE_Y * 2.0 + 0.040, (-0.415, 0.0, 0.940), MAT_STAINLESS, "ShieldPlugDolly", rot=(math.pi * 0.5, 0.0, 0.0), verts=20, parent=dolly_root, bevel=0.002)

# Ribbed Bakelite/Rubber grips on Left and Right halves of push-bar + end caps
for side_t, gy_sign in (("Left", -1.0), ("Right", 1.0)):
    gy_c = gy_sign * 0.110
    add_cyl(f"Dolly_PushGripSleeve_{side_t}", 0.0185, 0.110, (-0.415, gy_c, 0.940), MAT_RUBBER, "ShieldPlugDolly", rot=(math.pi * 0.5, 0.0, 0.0), verts=18, parent=dolly_root, bevel=0.0015)
    for ri in range(4):
        ry_rib = gy_c + (ri - 1.5) * 0.024
        add_cyl(f"Dolly_PushGripRib_{side_t}_{ri}", 0.0205, 0.009, (-0.415, ry_rib, 0.940), MAT_RUBBER, "ShieldPlugDolly", rot=(math.pi * 0.5, 0.0, 0.0), verts=18, parent=dolly_root, bevel=0.001)
    add_cyl(f"Dolly_PushEndCap_{side_t}", 0.019, 0.018, (-0.415, gy_sign * 0.198, 0.940), MAT_ALARM_RED, "ShieldPlugDolly", rot=(math.pi * 0.5, 0.0, 0.0), verts=16, parent=dolly_root, bevel=0.002)

# 1F. Front Tool Holster Ring + Riveted Soviet Plaque Backing Plate
# Holster positioned at front-right corner (+X = +0.365, Y = +0.145)
add_box("Dolly_HolsterBracket", (0.045, 0.040, 0.110), (HX + 0.018, 0.145, 0.255), MAT_DARK_STEEL, "ShieldPlugDolly", parent=dolly_root, bevel=0.002)
add_box("Dolly_HolsterCup", (0.056, 0.056, 0.012), (HX + 0.042, 0.145, 0.165), MAT_CAST_IRON, "ShieldPlugDolly", parent=dolly_root, bevel=0.002)
# Octagonal tubular holster ring built from 4 bevelled segments around an open 52mm bore
RING_CX = HX + 0.042
RING_CY = 0.145
RING_CZ = 0.295
RING_R = 0.028
for seg_i in range(4):
    ang = seg_i * math.pi * 0.5
    sx_p = RING_CX + math.cos(ang) * RING_R
    sy_p = RING_CY + math.sin(ang) * RING_R
    add_box(f"Dolly_HolsterRingSeg_{seg_i}", (0.010, 0.056, 0.022), (sx_p, sy_p, RING_CZ), MAT_RZM_YELLOW, "ShieldPlugDolly", rot=(0.0, 0.0, ang), parent=dolly_root, bevel=0.002)

# Riveted Plaque on Left side rail (-Y = -0.234)
add_box("Dolly_PlaquePlate", (0.200, 0.008, 0.052), (0.0, -(HY + 0.004), FRAME_MID_Z), MAT_PLAQUE, "ShieldPlugDolly", parent=dolly_root, bevel=0.0015)
for px_s in (-0.088, 0.088):
    for pz_s in (-0.018, 0.018):
        add_cyl(f"Dolly_PlaqueRivet_{px_s:+.2f}_{pz_s:+.2f}", 0.0035, 0.006, (px_s, -(HY + 0.009), FRAME_MID_Z + pz_s), MAT_STAINLESS, "ShieldPlugDolly", rot=(math.pi * 0.5, 0.0, 0.0), verts=8, parent=dolly_root, bevel=0.0008)


# ============================================================================
# TOP-LEVEL NODE 2: TBarBayonetWrench ("Ключ-захват")
# Local origin at pilot tip Z = 0.000m, shaft extending along +Z to Z = 1.400m
# Offset in GLB scene at X = +0.85m so both tools sit side-by-side cleanly
# ============================================================================
wrench_root = bpy.data.objects.new("TBarBayonetWrench", None)
col.objects.link(wrench_root)
wrench_root.location = Vector((0.85, 0.0, 0.0))

# 2A. Lower Machined Pilot Nose (Ø26mm -> r = 0.013m, Z = 0.000..0.058m)
add_cone("Wrench_PilotChamferTip", 0.009, 0.013, 0.018, (0.0, 0.0, 0.009), MAT_STAINLESS, "TBarBayonetWrench", verts=24, parent=wrench_root, bevel=0.001)
add_cyl("Wrench_PilotNoseBarrel", 0.013, 0.030, (0.0, 0.0, 0.033), MAT_STAINLESS, "TBarBayonetWrench", verts=24, parent=wrench_root, bevel=0.0015)
add_cyl("Wrench_PilotSeatShoulder", 0.016, 0.012, (0.0, 0.0, 0.054), MAT_DARK_STEEL, "TBarBayonetWrench", verts=24, parent=wrench_root, bevel=0.0015)

# 2B. Transverse Bayonet Locking Cross-Bar (0.082m x 0.014m -> fits 0.088m x 0.018m shield cap slot!)
add_box("Wrench_BayonetCrossBar", (0.082, 0.014, 0.018), (0.0, 0.0, 0.072), MAT_STAINLESS, "TBarBayonetWrench", parent=wrench_root, bevel=0.0015)
for bx_s in (-0.036, 0.036):
    add_box(f"Wrench_BayonetLockLug_{bx_s:+.2f}", (0.010, 0.014, 0.008), (bx_s, 0.0, 0.083), MAT_DARK_STEEL, "TBarBayonetWrench", parent=wrench_root, bevel=0.001)
add_cyl("Wrench_BayonetCrossPin", 0.0045, 0.018, (0.0, 0.0, 0.072), MAT_CAST_IRON, "TBarBayonetWrench", rot=(math.pi * 0.5, 0.0, 0.0), verts=12, parent=wrench_root, bevel=0.0008)

# 2C. Welded Reinforcement Collar (Z = 0.088..0.145m)
add_cyl("Wrench_ReinforceCollar", 0.023, 0.052, (0.0, 0.0, 0.114), MAT_CAST_IRON, "TBarBayonetWrench", verts=24, parent=wrench_root, bevel=0.0025)
add_cyl("Wrench_WeldBeadLower", 0.025, 0.009, (0.0, 0.0, 0.090), MAT_DARK_STEEL, "TBarBayonetWrench", verts=24, parent=wrench_root, bevel=0.0015)
add_cyl("Wrench_WeldBeadUpper", 0.025, 0.009, (0.0, 0.0, 0.138), MAT_DARK_STEEL, "TBarBayonetWrench", verts=24, parent=wrench_root, bevel=0.0015)

# 2D. Stepped Torque-Hex Sleeve (Z = 0.145..0.245m)
add_cyl("Wrench_TorqueHexFlangeBot", 0.021, 0.012, (0.0, 0.0, 0.149), MAT_DARK_STEEL, "TBarBayonetWrench", verts=24, parent=wrench_root, bevel=0.0015)
add_cyl("Wrench_TorqueHexSleeve", 0.025, 0.074, (0.0, 0.0, 0.192), MAT_DARK_STEEL, "TBarBayonetWrench", verts=6, parent=wrench_root, bevel=0.002)
add_cyl("Wrench_TorqueHexFlangeTop", 0.021, 0.014, (0.0, 0.0, 0.236), MAT_STAINLESS, "TBarBayonetWrench", verts=24, parent=wrench_root, bevel=0.0015)

# 2E. Main Ø32mm Steel Shaft (r = 0.016m, Z = 0.245..1.345m) + Depth Index Grooves / Collars
add_cyl("Wrench_MainShaftLower", 0.016, 0.300, (0.0, 0.0, 0.393), MAT_DARK_STEEL, "TBarBayonetWrench", verts=24, parent=wrench_root, bevel=0.0015)
add_cyl("Wrench_IndexRing_0", 0.0175, 0.014, (0.0, 0.0, 0.550), MAT_RZM_YELLOW, "TBarBayonetWrench", verts=24, parent=wrench_root, bevel=0.0015)
add_cyl("Wrench_MainShaftMid", 0.016, 0.350, (0.0, 0.0, 0.732), MAT_DARK_STEEL, "TBarBayonetWrench", verts=24, parent=wrench_root, bevel=0.0015)
add_cyl("Wrench_IndexRing_1", 0.0175, 0.014, (0.0, 0.0, 0.914), MAT_STAINLESS, "TBarBayonetWrench", verts=24, parent=wrench_root, bevel=0.0015)
add_cyl("Wrench_MainShaftUpper", 0.016, 0.420, (0.0, 0.0, 1.131), MAT_DARK_STEEL, "TBarBayonetWrench", verts=24, parent=wrench_root, bevel=0.0015)
add_cyl("Wrench_UpperSeatCollar", 0.020, 0.022, (0.0, 0.0, 1.335), MAT_SOVIET_OLIVE, "TBarBayonetWrench", verts=24, parent=wrench_root, bevel=0.002)

# 2F. Welded T-Junction Gusset Block + Side Gussets + Tool Plaque (Z = 1.34..1.40m)
add_box("Wrench_TJunctionBlock", (0.072, 0.040, 0.048), (0.0, 0.0, 1.372), MAT_CAST_IRON, "TBarBayonetWrench", parent=wrench_root, bevel=0.003)
for gx_s in (-1.0, 1.0):
    add_box(f"Wrench_TGussetWing_{gx_s:+.0f}", (0.036, 0.012, 0.032), (gx_s * 0.046, 0.0, 1.356), MAT_SOVIET_OLIVE, "TBarBayonetWrench", rot=(0.0, gx_s * 0.48, 0.0), parent=wrench_root, bevel=0.002)
add_box("Wrench_TPlaque", (0.056, 0.005, 0.026), (0.0, -0.022, 1.372), MAT_PLAQUE, "TBarBayonetWrench", parent=wrench_root, bevel=0.001)

# 2G. 0.46m Horizontal Handle Bar (centered at Z = 1.384m so top of 16mm grips = Z 1.400m!)
HANDLE_BAR_Z = 1.384
add_cyl("Wrench_HandleBarCore", 0.0135, 0.460, (0.0, 0.0, HANDLE_BAR_Z), MAT_STAINLESS, "TBarBayonetWrench", rot=(0.0, math.pi * 0.5, 0.0), verts=24, parent=wrench_root, bevel=0.0015)
# Hazard-yellow center stripe band
add_cyl("Wrench_HandleYellowBand", 0.016, 0.052, (0.0, 0.0, HANDLE_BAR_Z), MAT_RZM_YELLOW, "TBarBayonetWrench", rot=(0.0, math.pi * 0.5, 0.0), verts=24, parent=wrench_root, bevel=0.0015)

# Knurled/ribbed grip sleeves on Left and Right handle arms + rubber end caps
for h_tag, hx_sign in (("Left", -1.0), ("Right", 1.0)):
    # Inner metal grip retaining ferrule
    add_cyl(f"Wrench_GripFerrule_{h_tag}", 0.0165, 0.012, (hx_sign * 0.078, 0.0, HANDLE_BAR_Z), MAT_DARK_STEEL, "TBarBayonetWrench", rot=(0.0, math.pi * 0.5, 0.0), verts=20, parent=wrench_root, bevel=0.0015)
    # Rubber grip sleeve base (radius 0.0155 -> top at 1.3995m)
    add_cyl(f"Wrench_GripSleeve_{h_tag}", 0.0155, 0.130, (hx_sign * 0.149, 0.0, HANDLE_BAR_Z), MAT_RUBBER, "TBarBayonetWrench", rot=(0.0, math.pi * 0.5, 0.0), verts=20, parent=wrench_root, bevel=0.001)
    # 5 Raised knurl/rib grip rings per side
    for ki in range(5):
        kx = hx_sign * (0.102 + ki * 0.023)
        add_cyl(f"Wrench_GripRib_{h_tag}_{ki}", 0.0160, 0.008, (kx, 0.0, HANDLE_BAR_Z), MAT_RUBBER, "TBarBayonetWrench", rot=(0.0, math.pi * 0.5, 0.0), verts=20, parent=wrench_root, bevel=0.001)
    # End cap collar + rubber bumper tip
    add_cyl(f"Wrench_HandleEndCollar_{h_tag}", 0.017, 0.012, (hx_sign * 0.220, 0.0, HANDLE_BAR_Z), MAT_ALARM_RED, "TBarBayonetWrench", rot=(0.0, math.pi * 0.5, 0.0), verts=20, parent=wrench_root, bevel=0.0015)
    add_cyl(f"Wrench_HandleEndCap_{h_tag}", 0.016, 0.010, (hx_sign * 0.231, 0.0, HANDLE_BAR_Z), MAT_RUBBER, "TBarBayonetWrench", rot=(0.0, math.pi * 0.5, 0.0), verts=20, parent=wrench_root, bevel=0.002)


# ============================================================================
# MODIFIERS, BOX UVs, PER-PARENT MATERIAL BATCHING & GLB VERIFICATION
# ============================================================================
def apply_modifiers_and_project_box_uvs(cube_size: float = 1.0) -> None:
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


def _join_objects(objs, target_name: str, parent_obj):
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


def merge_meshes_within_parent(parent_obj, prefix: str) -> None:
    bpy.context.view_layer.update()
    all_meshes = _collect_mesh_descendants(parent_obj)
    by_mat = {}
    for obj in all_meshes:
        mname = obj.data.materials[0].name if len(obj.data.materials) > 0 and obj.data.materials[0] else "default"
        by_mat.setdefault(mname, []).append(obj)
    for mname, objs in by_mat.items():
        _join_objects(objs, f"{prefix}_{mname}", parent_obj)


def verify_glb_binary(glb_path: str) -> None:
    with open(glb_path, "rb") as f:
        magic, _ver, _length = struct.unpack("<III", f.read(12))
        assert magic == 0x46546C67, f"Invalid glTF magic in {glb_path}"
        clen, _ctype = struct.unpack("<II", f.read(8))
        g = json.loads(f.read(clen))
    meshes = g.get("meshes", [])
    mats = g.get("materials", [])
    nodes = g.get("nodes", [])
    scenes = g.get("scenes", [])
    top_node_names = []
    if scenes:
        for idx in scenes[0].get("nodes", []):
            top_node_names.append(nodes[idx].get("name", ""))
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
        f"missing_uv={missing_uv} missing_tan={missing_tan} mats={len(mats)} doubleSided={ds_count} "
        f"top_nodes={top_node_names}"
    )
    assert missing_uv == 0, f"Missing TEXCOORD_0 on {missing_uv} primitives!"
    assert missing_tan == 0, f"Missing TANGENT on {missing_tan} primitives!"
    assert ds_count == 0, f"Found {ds_count} doubleSided materials!"
    assert "ShieldPlugDolly" in top_node_names and "TBarBayonetWrench" in top_node_names, (
        f"Missing required top-level parent nodes! Got {top_node_names}"
    )


apply_modifiers_and_project_box_uvs(cube_size=1.0)
merge_meshes_within_parent(dolly_root, "Dolly_Static")
merge_meshes_within_parent(wrench_root, "Wrench_Static")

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
total_parts = sum(PART_COUNTS.values())
print(
    f"[FORGE] Exported {OUT_PATH} | Total CAD parts={total_parts} "
    f"(ShieldPlugDolly={PART_COUNTS['ShieldPlugDolly']}, TBarBayonetWrench={PART_COUNTS['TBarBayonetWrench']})"
)
print(
    f"[DOLLY-GEOM] Length(X)=0.68m Width(Y)=0.46m DeckTop(Z)=0.240m PushBar(Z)=0.940m "
    f"CradleCenter=({CRADLE_CX:.3f}, {CRADLE_CY:.3f}) CradleFloor(Z)=0.255m SeatedCapTop(Z)=0.310m "
    f"PocketClear={POCKET_CLEAR:.3f}x{POCKET_CLEAR:.3f}m"
)
