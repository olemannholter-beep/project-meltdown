"""Blender 5.3 Hard-Surface CAD Forge: RBMK-1000 18-Rod Spent Fuel Assembly (TVS).

200+ part beveled industrial CAD assembly modeled to authentic RBMK-1000 2-bundle
18-rod cylindrical TVS geometry (~3.58m length, 79mm outer envelope for 88mm channel bore):
  - Z = 0.0 at top grappling mushroom head; assembly hangs downward along -Z (Godot -Y).
  - Central Zirconium carrier tube (OD 15mm)
  - 18 Zirconium-clad fuel pins in two concentric rings (6 inner @ r=16mm, 12 outer @ r=30mm)
    with machined stainless upper/lower end plugs across both Upper & Lower bundles
  - 10 hollow-ring perforated/radial stainless spacer grids (5 per bundle)
  - Central articulated inter-bundle connector sleeve + 6 guide shoes
  - Bottom conical nosepiece with 4 centering fins

Output: res://assets/models/reactor/rbmk_spent_fuel_assembly.glb
"""

import json
import math
import os
import struct
import bpy
import bmesh
from mathutils import Vector, Euler

OUT_PATH = os.path.abspath(
    os.path.join(os.path.dirname(__file__), "rbmk_spent_fuel_assembly.glb")
)

bpy.ops.wm.read_factory_settings(use_empty=True)
col = bpy.context.scene.collection


def make_mat(name, rgba, metallic=0.80, roughness=0.35, emission=None, emission_strength=0.0):
    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    mat.use_backface_culling = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    if bsdf:
        bsdf.inputs["Base Color"].default_value = rgba
        bsdf.inputs["Metallic"].default_value = metallic
        bsdf.inputs["Roughness"].default_value = roughness
        if emission is not None and "Emission Color" in bsdf.inputs:
            bsdf.inputs["Emission Color"].default_value = emission
            bsdf.inputs["Emission Strength"].default_value = emission_strength
    return mat


MAT_STAINLESS = make_mat(
    "mat_stainless_steel",
    (0.62, 0.66, 0.69, 1.0),
    metallic=0.90,
    roughness=0.28,
)
MAT_DARK_STEEL = make_mat(
    "mat_dark_steel",
    (0.11, 0.12, 0.13, 1.0),
    metallic=0.85,
    roughness=0.42,
)
MAT_CHERENKOV_FUEL = make_mat(
    "mat_cherenkov_fuel",
    (0.18, 0.34, 0.44, 1.0),
    metallic=0.58,
    roughness=0.32,
    emission=(0.14, 0.48, 0.92, 1.0),
    emission_strength=1.4,
)

PART_COUNT = 0


def finalize_obj(obj, mat, bevel_width=0.001, segments=2):
    global PART_COUNT
    PART_COUNT += 1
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


def add_box(name, size, loc, mat, rot=(0.0, 0.0, 0.0), parent=None, bevel=0.0008):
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


def add_cyl(name, radius, depth, loc, mat, rot=(0.0, 0.0, 0.0), verts=24, parent=None, bevel=0.0006):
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


def add_cone(name, r1, r2, depth, loc, mat, rot=(0.0, 0.0, 0.0), verts=32, parent=None, bevel=0.0008):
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
    return finalize_obj(obj, mat, bevel_width=bevel)


def add_hollow_ring(name, r_outer, r_inner, height, z_center, mat, verts=36, parent=None, bevel=0.0006):
    """Creates a crisp manifold hollow cylindrical ring centered at (0, 0, z_center)."""
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    hz = height * 0.5
    top_out = []
    top_in = []
    bot_out = []
    bot_in = []
    for i in range(verts):
        ang = 2.0 * math.pi * float(i) / float(verts)
        ca, sa = math.cos(ang), math.sin(ang)
        top_out.append(bm.verts.new((r_outer * ca, r_outer * sa, z_center + hz)))
        top_in.append(bm.verts.new((r_inner * ca, r_inner * sa, z_center + hz)))
        bot_out.append(bm.verts.new((r_outer * ca, r_outer * sa, z_center - hz)))
        bot_in.append(bm.verts.new((r_inner * ca, r_inner * sa, z_center - hz)))
    for i in range(verts):
        j = (i + 1) % verts
        bm.faces.new((bot_out[i], bot_out[j], top_out[j], top_out[i]))
        bm.faces.new((top_in[i], top_in[j], bot_in[j], bot_in[i]))
        bm.faces.new((top_out[i], top_out[j], top_in[j], top_in[i]))
        bm.faces.new((bot_in[i], bot_in[j], bot_out[j], bot_out[i]))
    bm.normal_update()
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    col.objects.link(obj)
    if parent:
        obj.parent = parent
    return finalize_obj(obj, mat, bevel_width=bevel)


root = bpy.data.objects.new("RBMK_SpentFuelAssembly", None)
col.objects.link(root)

# ============================================================================
# 1. UPPER GRAPPLING MUSHROOM HEAD & STAINLESS SUSPENSION TIE ROD (Z = 0..-0.495)
# ============================================================================
add_cone("Grapple_MushroomDome", 0.032, 0.018, 0.022, (0.0, 0.0, -0.011), MAT_STAINLESS, verts=36, parent=root, bevel=0.0012)
add_cyl("Grapple_MushroomRim", 0.032, 0.022, (0.0, 0.0, -0.033), MAT_STAINLESS, verts=36, parent=root, bevel=0.0012)
add_cyl("Grapple_UndercutNeck", 0.017, 0.056, (0.0, 0.0, -0.072), MAT_DARK_STEEL, verts=32, parent=root, bevel=0.0008)
add_cyl("Grapple_ShoulderCollar", 0.034, 0.038, (0.0, 0.0, -0.119), MAT_STAINLESS, verts=36, parent=root, bevel=0.0012)
add_cyl("Grapple_BayonetRing", 0.037, 0.028, (0.0, 0.0, -0.152), MAT_DARK_STEEL, verts=36, parent=root, bevel=0.0010)
for li in range(4):
    ang = li * math.pi * 0.5
    add_box(
        f"Grapple_LockLug_{li}",
        (0.010, 0.012, 0.024),
        (math.cos(ang) * 0.034, math.sin(ang) * 0.034, -0.152),
        MAT_STAINLESS,
        rot=(0.0, 0.0, ang),
        parent=root,
        bevel=0.0008,
    )

# Suspension tie rod & upper flow-adapter bell
add_cyl("Suspension_TieRod", 0.009, 0.255, (0.0, 0.0, -0.293), MAT_STAINLESS, verts=24, parent=root, bevel=0.0005)
add_cone("Adapter_BellCone", 0.036, 0.015, 0.068, (0.0, 0.0, -0.454), MAT_DARK_STEEL, verts=32, parent=root, bevel=0.0010)
for ri in range(4):
    ang = ri * math.pi * 0.5 + math.pi * 0.25
    add_box(
        f"Adapter_FlowRib_{ri}",
        (0.008, 0.006, 0.064),
        (math.cos(ang) * 0.028, math.sin(ang) * 0.028, -0.456),
        MAT_STAINLESS,
        rot=(0.0, 0.0, ang),
        parent=root,
        bevel=0.0006,
    )
for bi in range(6):
    ang = bi * math.pi / 3.0
    add_cyl(
        f"Adapter_HexBolt_{bi}",
        0.0032,
        0.006,
        (math.cos(ang) * 0.029, math.sin(ang) * 0.029, -0.486),
        MAT_STAINLESS,
        verts=6,
        parent=root,
        bevel=0.0004,
    )

# ============================================================================
# 2. CENTRAL ZIRCONIUM CARRIER TUBE (OD 15mm, Z = -0.48..-3.47)
# ============================================================================
add_cyl("CarrierTube_Central", 0.0075, 2.990, (0.0, 0.0, -1.975), MAT_STAINLESS, verts=24, parent=root, bevel=0.0004)


def build_fuel_bundle(tag, z_top, z_bot):
    """Builds a complete 18-rod RBMK-1000 cylindrical fuel bundle + 5 hollow spacer grids."""
    bundle_len = abs(z_top - z_bot)
    z_mid = 0.5 * (z_top + z_bot)
    plug_h = 0.022
    pin_len = bundle_len - 2.0 * plug_h

    # Upper & lower tube-sheet spider plates
    add_cyl(f"{tag}_TopSpiderPlate", 0.0385, 0.014, (0.0, 0.0, z_top - 0.007), MAT_DARK_STEEL, verts=36, parent=root, bevel=0.0008)
    add_cyl(f"{tag}_BotSpiderPlate", 0.0385, 0.014, (0.0, 0.0, z_bot + 0.007), MAT_DARK_STEEL, verts=36, parent=root, bevel=0.0008)

    # Pin positions: 6 inner @ r = 16mm, 12 outer @ r = 30mm (15 deg staggered)
    pin_coords = []
    for i in range(6):
        ang = i * (2.0 * math.pi / 6.0)
        pin_coords.append((f"In_{i}", 0.016 * math.cos(ang), 0.016 * math.sin(ang)))
    for i in range(12):
        ang = (i + 0.5) * (2.0 * math.pi / 12.0)
        pin_coords.append((f"Out_{i}", 0.030 * math.cos(ang), 0.030 * math.sin(ang)))

    for ptag, px, py in pin_coords:
        add_cyl(
            f"{tag}_FuelPin_{ptag}",
            0.0067,
            pin_len,
            (px, py, z_mid),
            MAT_CHERENKOV_FUEL,
            verts=16,
            parent=root,
            bevel=0.0004,
        )
        add_cyl(
            f"{tag}_TopPlug_{ptag}",
            0.0069,
            plug_h,
            (px, py, z_top - plug_h * 0.5),
            MAT_STAINLESS,
            verts=16,
            parent=root,
            bevel=0.0005,
        )
        add_cyl(
            f"{tag}_BotPlug_{ptag}",
            0.0069,
            plug_h,
            (px, py, z_bot + plug_h * 0.5),
            MAT_STAINLESS,
            verts=16,
            parent=root,
            bevel=0.0005,
        )

    # 5 Hollow-Ring Perforated/Radial Stainless Spacer Grids (OD 79mm -> r = 0.0395m)
    for gi in range(5):
        frac = (float(gi) + 0.65) / 5.3
        gz = z_top - frac * bundle_len
        add_hollow_ring(f"{tag}_SpacerBand_{gi}", 0.0395, 0.0372, 0.034, gz, MAT_STAINLESS, verts=36, parent=root, bevel=0.0005)
        add_hollow_ring(f"{tag}_SpacerHub_{gi}", 0.0102, 0.0076, 0.034, gz, MAT_DARK_STEEL, verts=24, parent=root, bevel=0.0004)
        for vi in range(6):
            vang = (vi + 0.5) * (2.0 * math.pi / 6.0)
            r_vane = 0.0238
            add_box(
                f"{tag}_SpacerVane_{gi}_{vi}",
                (0.027, 0.0022, 0.028),
                (r_vane * math.cos(vang), r_vane * math.sin(vang), gz),
                MAT_STAINLESS,
                rot=(0.0, 0.0, vang),
                parent=root,
                bevel=0.0004,
            )


# Upper Bundle (Z = -0.495 down to -1.965) & Lower Bundle (Z = -2.115 down to -3.455)
build_fuel_bundle("UpperBundle", -0.495, -1.965)

# ============================================================================
# 3. CENTRAL ARTICULATED INTER-BUNDLE CONNECTOR SLEEVE (Z = -1.965..-2.115)
# ============================================================================
add_cyl("InterBundle_CouplingSleeve", 0.023, 0.150, (0.0, 0.0, -2.040), MAT_DARK_STEEL, verts=32, parent=root, bevel=0.0010)
add_cyl("InterBundle_WaistCollar", 0.028, 0.044, (0.0, 0.0, -2.040), MAT_STAINLESS, verts=32, parent=root, bevel=0.0010)
add_cyl("InterBundle_CrossPin", 0.006, 0.060, (0.0, 0.0, -2.040), MAT_STAINLESS, rot=(0.0, math.pi * 0.5, 0.0), verts=16, parent=root, bevel=0.0006)
for si in range(6):
    ang = si * (2.0 * math.pi / 6.0)
    add_box(
        f"InterBundle_GuideShoe_{si}",
        (0.012, 0.010, 0.095),
        (0.032 * math.cos(ang), 0.032 * math.sin(ang), -2.040),
        MAT_STAINLESS,
        rot=(0.0, 0.0, ang),
        parent=root,
        bevel=0.0008,
    )

build_fuel_bundle("LowerBundle", -2.115, -3.455)

# ============================================================================
# 4. BOTTOM CONICAL NOSEPIECE & CENTERING FINS (Z = -3.455..-3.580)
# ============================================================================
add_cyl("Nose_FlowCollar", 0.038, 0.032, (0.0, 0.0, -3.471), MAT_DARK_STEEL, verts=36, parent=root, bevel=0.0010)
add_cone("Nose_ConicalBody", 0.010, 0.037, 0.082, (0.0, 0.0, -3.528), MAT_STAINLESS, verts=36, parent=root, bevel=0.0008)
add_cone("Nose_BulletTip", 0.004, 0.010, 0.016, (0.0, 0.0, -3.575), MAT_DARK_STEEL, verts=24, parent=root, bevel=0.0006)
for fi in range(4):
    ang = fi * math.pi * 0.5
    add_box(
        f"Nose_CenteringFin_{fi}",
        (0.014, 0.005, 0.056),
        (0.032 * math.cos(ang), 0.032 * math.sin(ang), -3.505),
        MAT_STAINLESS,
        rot=(0.0, 0.0, ang),
        parent=root,
        bevel=0.0006,
    )


def apply_modifiers_and_project_box_uvs(cube_size=0.25):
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


def merge_meshes_by_material():
    bpy.context.view_layer.update()
    by_mat = {}
    for obj in list(root.children):
        if obj.type != "MESH":
            continue
        mname = obj.data.materials[0].name if len(obj.data.materials) > 0 and obj.data.materials[0] else "default"
        by_mat.setdefault(mname, []).append(obj)
    for mname, objs in by_mat.items():
        _join_objects(objs, f"TVS_{mname}", root)


def verify_glb_binary(glb_path):
    with open(glb_path, "rb") as f:
        magic, _ver, _length = struct.unpack("<III", f.read(12))
        assert magic == 0x46546C67, f"Invalid glTF magic in {glb_path}"
        clen, _ctype = struct.unpack("<II", f.read(8))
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


apply_modifiers_and_project_box_uvs(cube_size=0.25)
merge_meshes_by_material()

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
print(f"[FORGE] Exported {OUT_PATH} with {PART_COUNT} distinct beveled CAD parts.")
