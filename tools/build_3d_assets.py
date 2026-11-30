"""
Headless Blender 5.2 generator for Bloody Nights modular 3D glTF (.glb) assets.
Run: blender --background --python tools/build_3d_assets.py
Outputs 12 low-poly PBR .glb models into assets/models/.
"""

import math
import os
import bpy

OUT_DIR = "/home/blakie/Work/Bloody-Nights/assets/models"
os.makedirs(OUT_DIR, exist_ok=True)


def reset_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def make_mat(name, color, roughness=0.75, metallic=0.0, emission=None, emission_strength=0.0):
    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    bsdf.inputs["Base Color"].default_value = (*color, 1.0)
    bsdf.inputs["Roughness"].default_value = roughness
    bsdf.inputs["Metallic"].default_value = metallic
    if emission is not None and emission_strength > 0.0:
        bsdf.inputs["Emission Color"].default_value = (*emission, 1.0)
        bsdf.inputs["Emission Strength"].default_value = emission_strength
    return mat


def add_box(name, loc, scale, mat, rot=(0.0, 0.0, 0.0), parent=None):
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=loc, rotation=rot)
    obj = bpy.context.active_object
    obj.name = name
    obj.scale = scale
    obj.data.materials.append(mat)
    if parent:
        obj.parent = parent
    return obj


def add_cyl(name, loc, radius, depth, mat, verts=16, rot=(0.0, 0.0, 0.0), parent=None):
    bpy.ops.mesh.primitive_cylinder_add(vertices=verts, radius=radius, depth=depth, location=loc, rotation=rot)
    obj = bpy.context.active_object
    obj.name = name
    obj.data.materials.append(mat)
    if parent:
        obj.parent = parent
    return obj


def export_glb(filename):
    path = os.path.join(OUT_DIR, filename)
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", export_apply=True)
    print("Exported:", path)


def build_menara_arch():
    reset_scene()
    brick = make_mat("Brick", (0.42, 0.14, 0.12), roughness=0.88)
    plaster = make_mat("Plaster", (0.76, 0.71, 0.63), roughness=0.82)
    brass = make_mat("Brass", (0.72, 0.56, 0.24), roughness=0.45, metallic=0.85)
    # Twin fluted colonial columns with banded plinths
    for sx in (-1.05, 1.05):
        add_box(f"Plinth_{sx}", (sx, 0.0, 0.22), (0.42, 0.42, 0.44), plaster)
        add_cyl(f"Col_{sx}", (sx, 0.0, 1.55), 0.15, 2.30, brick, verts=12)
        add_box(f"Cap_{sx}", (sx, 0.0, 2.75), (0.38, 0.38, 0.16), plaster)
    # Moorish horseshoe arch voussoirs (segmented ring)
    segs = 11
    for i in range(segs):
        t = i / (segs - 1)
        ang = -0.15 * math.pi + t * 1.30 * math.pi
        x = math.cos(ang) * 0.96
        z = 2.55 + math.sin(ang) * 0.72
        m = brick if i % 2 == 0 else plaster
        add_box(f"Voussoir_{i}", (x, 0.0, z), (0.28, 0.32, 0.24), m, rot=(0.0, ang, 0.0))
    # Top cornice & brass crest
    add_box("Cornice", (0.0, 0.0, 3.32), (2.55, 0.44, 0.18), plaster)
    add_box("BrassTrim", (0.0, 0.0, 3.22), (2.48, 0.46, 0.04), brass)
    export_glb("menara_arch.glb")


def build_locker_cabinet():
    reset_scene()
    steel = make_mat("Steel", (0.18, 0.22, 0.24), roughness=0.62, metallic=0.65)
    rust = make_mat("Rust", (0.38, 0.15, 0.09), roughness=0.88, metallic=0.25)
    chrome = make_mat("Chrome", (0.78, 0.80, 0.84), roughness=0.28, metallic=0.92)
    dark = make_mat("Interior", (0.04, 0.05, 0.06), roughness=0.95)
    # Main cabinet shell
    add_box("BackWall", (0.0, -0.26, 1.05), (0.74, 0.04, 2.10), steel)
    add_box("LeftWall", (-0.35, 0.0, 1.05), (0.04, 0.56, 2.10), steel)
    add_box("RightWall", (0.35, 0.0, 1.05), (0.04, 0.56, 2.10), rust)
    add_box("TopCap", (0.0, 0.0, 2.08), (0.76, 0.58, 0.05), steel)
    add_box("BasePlinth", (0.0, 0.0, 0.04), (0.76, 0.58, 0.08), rust)
    add_box("Shelf", (0.0, -0.02, 1.65), (0.68, 0.48, 0.03), dark)
    # Hinged door pivoted at left edge (-0.34, 0.27, 1.05)
    bpy.ops.object.empty_add(type="PLAIN_AXES", location=(-0.34, 0.27, 1.05))
    door_pivot = bpy.context.active_object
    door_pivot.name = "Door"
    add_box("DoorPanel", (0.34, 0.0, 0.0), (0.68, 0.03, 1.98), steel, parent=door_pivot)
    for k in range(5):
        add_box(f"LouverTop_{k}", (0.34, 0.02, 0.78 - k * 0.07), (0.42, 0.015, 0.025), dark, parent=door_pivot)
    for k in range(3):
        add_box(f"LouverBot_{k}", (0.34, 0.02, -0.58 - k * 0.07), (0.42, 0.015, 0.025), dark, parent=door_pivot)
    add_box("Handle", (0.60, 0.035, 0.02), (0.04, 0.04, 0.16), chrome, parent=door_pivot)
    export_glb("locker_cabinet.glb")


def build_exit_double_door():
    reset_scene()
    teak = make_mat("Teak", (0.28, 0.15, 0.09), roughness=0.72)
    frame = make_mat("Frame", (0.16, 0.10, 0.07), roughness=0.80)
    brass = make_mat("Brass", (0.85, 0.68, 0.25), roughness=0.35, metallic=0.88)
    glow = make_mat("ThresholdGlow", (1.0, 0.85, 0.45), roughness=0.2, emission=(1.0, 0.82, 0.35), emission_strength=3.0)
    # Frame posts & lintel
    add_box("PostL", (-0.82, 0.0, 1.35), (0.18, 0.24, 2.70), frame)
    add_box("PostR", (0.82, 0.0, 1.35), (0.18, 0.24, 2.70), frame)
    add_box("Header", (0.0, 0.0, 2.74), (1.84, 0.28, 0.22), frame)
    # Twin carved teak doors
    add_box("LeafL", (-0.37, 0.0, 1.30), (0.68, 0.08, 2.52), teak)
    add_box("LeafR", (0.37, 0.0, 1.30), (0.68, 0.08, 2.52), teak)
    # Glowing light crack between leaves & transom
    add_box("GlowSeam", (0.0, 0.0, 1.30), (0.05, 0.10, 2.50), glow)
    add_box("TransomGlow", (0.0, 0.0, 2.48), (1.36, 0.06, 0.24), glow)
    # Brass ring handles
    add_cyl("RingL", (-0.12, 0.06, 1.15), 0.055, 0.025, brass, verts=12, rot=(math.pi / 2, 0, 0))
    add_cyl("RingR", (0.12, 0.06, 1.15), 0.055, 0.025, brass, verts=12, rot=(math.pi / 2, 0, 0))
    export_glb("exit_double_door.glb")


def build_clock_gear_assembly():
    reset_scene()
    bronze = make_mat("Bronze", (0.52, 0.36, 0.18), roughness=0.48, metallic=0.82)
    iron = make_mat("Iron", (0.15, 0.14, 0.15), roughness=0.75, metallic=0.70)
    dial_glow = make_mat("ClockFace", (0.95, 0.78, 0.58), roughness=0.4, emission=(0.85, 0.45, 0.35), emission_strength=1.4)
    # Backlit translucent 10:13 clock face
    add_cyl("ClockDial", (0.0, -0.35, 2.15), 1.35, 0.06, dial_glow, verts=24, rot=(math.pi / 2, 0, 0))
    # Stopped hands at 10:13
    add_box("HourHand", (-0.28, -0.30, 2.32), (0.68, 0.04, 0.09), iron, rot=(0.0, -0.52, 0.0))
    add_box("MinuteHand", (0.42, -0.29, 2.22), (1.02, 0.04, 0.06), iron, rot=(0.0, 0.18, 0.0))
    # Rotating GearMain
    bpy.ops.object.empty_add(type="PLAIN_AXES", location=(-0.55, 0.15, 1.45))
    g1 = bpy.context.active_object
    g1.name = "GearMain"
    add_cyl("G1Rim", (0.0, 0.0, 0.0), 0.62, 0.10, bronze, verts=18, rot=(math.pi / 2, 0, 0), parent=g1)
    for k in range(12):
        a = k * (2.0 * math.pi / 12.0)
        add_box(f"G1Tooth_{k}", (math.cos(a) * 0.68, 0.0, math.sin(a) * 0.68), (0.14, 0.10, 0.10), bronze, rot=(0.0, a, 0.0), parent=g1)
    # Counter-rotating GearSub
    bpy.ops.object.empty_add(type="PLAIN_AXES", location=(0.48, 0.15, 1.10))
    g2 = bpy.context.active_object
    g2.name = "GearSub"
    add_cyl("G2Rim", (0.0, 0.0, 0.0), 0.42, 0.09, iron, verts=16, rot=(math.pi / 2, 0, 0), parent=g2)
    for k in range(8):
        a = k * (2.0 * math.pi / 8.0)
        add_box(f"G2Tooth_{k}", (math.cos(a) * 0.47, 0.0, math.sin(a) * 0.47), (0.11, 0.09, 0.09), iron, rot=(0.0, a, 0.0), parent=g2)
    # Hanging counterweight & chain
    add_cyl("Chain", (0.95, 0.10, 1.90), 0.025, 2.40, iron, verts=8)
    add_cyl("Weight", (0.95, 0.10, 0.62), 0.12, 0.42, bronze, verts=12)
    export_glb("clock_gear_assembly.glb")


def build_camcorder_viewmodel():
    reset_scene()
    body = make_mat("CamBody", (0.09, 0.10, 0.11), roughness=0.45, metallic=0.35)
    grip = make_mat("RubberGrip", (0.04, 0.04, 0.05), roughness=0.90)
    lens_glass = make_mat("LensGlass", (0.06, 0.16, 0.14), roughness=0.08, metallic=0.90)
    lcd_glow = make_mat("LcdScreen", (0.18, 0.85, 0.48), roughness=0.15, emission=(0.18, 0.90, 0.50), emission_strength=1.8)
    rec_led = make_mat("RecLed", (0.95, 0.12, 0.10), roughness=0.2, emission=(1.0, 0.10, 0.08), emission_strength=4.0)
    add_box("Chassis", (0.0, 0.0, 0.0), (0.11, 0.22, 0.10), body)
    add_box("HandGrip", (0.06, -0.02, -0.01), (0.025, 0.14, 0.07), grip)
    add_cyl("LensBarrel", (0.0, -0.14, 0.0), 0.042, 0.09, body, verts=16, rot=(math.pi / 2, 0, 0))
    add_cyl("LensGlass", (0.0, -0.185, 0.0), 0.036, 0.01, lens_glass, verts=16, rot=(math.pi / 2, 0, 0))
    add_box("TopHandle", (0.0, -0.02, 0.075), (0.04, 0.18, 0.022), body)
    add_box("MicBoom", (0.0, -0.13, 0.075), (0.028, 0.09, 0.028), grip)
    # Articulated flip-out LCD screen on left side
    add_box("LcdBezel", (-0.115, 0.02, 0.005), (0.11, 0.014, 0.075), body, rot=(0.0, 0.0, 0.18))
    add_box("LcdGlass", (-0.115, 0.028, 0.005), (0.095, 0.006, 0.060), lcd_glow, rot=(0.0, 0.0, 0.18))
    add_box("TallyLed", (0.038, -0.112, 0.038), (0.014, 0.014, 0.014), rec_led)
    export_glb("camcorder_viewmodel.glb")


def build_exhibition_vitrine():
    reset_scene()
    wood = make_mat("Mahogany", (0.24, 0.11, 0.08), roughness=0.58)
    brass = make_mat("Brass", (0.82, 0.66, 0.24), roughness=0.35, metallic=0.88)
    velvet = make_mat("CrimsonVelvet", (0.48, 0.06, 0.08), roughness=0.92)
    glass = make_mat("Glass", (0.65, 0.80, 0.82), roughness=0.12, metallic=0.15)
    add_box("Pedestal", (0.0, 0.0, 0.48), (0.85, 0.65, 0.96), wood)
    add_box("VelvetPad", (0.0, 0.0, 0.98), (0.76, 0.56, 0.04), velvet)
    for sx in (-0.38, 0.38):
        for sy in (-0.28, 0.28):
            add_cyl(f"GlassPost_{sx}_{sy}", (sx, sy, 1.36), 0.016, 0.74, brass, verts=8)
    add_box("TopFrame", (0.0, 0.0, 1.74), (0.82, 0.62, 0.035), brass)
    add_box("DisplayArtifact", (0.0, 0.0, 1.18), (0.26, 0.04, 0.34), glass)
    export_glb("exhibition_vitrine.glb")


def build_cafe_furniture():
    reset_scene()
    marble = make_mat("Marble", (0.78, 0.76, 0.70), roughness=0.35)
    iron = make_mat("CastIron", (0.12, 0.13, 0.14), roughness=0.65, metallic=0.75)
    wood = make_mat("Bentwood", (0.30, 0.18, 0.10), roughness=0.68)
    # Marble bistro table
    add_cyl("TableTop", (0.0, 0.0, 0.76), 0.44, 0.04, marble, verts=16)
    add_cyl("TableStem", (0.0, 0.0, 0.38), 0.04, 0.72, iron, verts=10)
    add_cyl("TableBase", (0.0, 0.0, 0.03), 0.28, 0.05, iron, verts=12)
    # Upright chair
    add_cyl("ChairSeat", (-0.62, 0.12, 0.45), 0.20, 0.035, wood, verts=12)
    add_box("ChairBack", (-0.80, 0.12, 0.70), (0.035, 0.36, 0.46), wood)
    for lx in (-0.74, -0.50):
        for ly in (0.0, 0.24):
            add_cyl(f"CLeg_{lx}_{ly}", (lx, ly, 0.22), 0.018, 0.44, wood, verts=6)
    # Overturned chair on floor for horror storytelling
    add_cyl("TippedSeat", (0.68, -0.20, 0.22), 0.20, 0.035, wood, verts=12, rot=(1.35, 0.25, 0.4))
    export_glb("cafe_furniture.glb")


def build_tunnel_cell_bars():
    reset_scene()
    rust = make_mat("RustedIron", (0.28, 0.16, 0.12), roughness=0.84, metallic=0.62)
    pipe = make_mat("Pipe", (0.22, 0.24, 0.22), roughness=0.68, metallic=0.72)
    add_box("TopRail", (0.0, 0.0, 2.40), (1.80, 0.08, 0.08), rust)
    add_box("MidRail", (0.0, 0.0, 1.20), (1.80, 0.08, 0.06), rust)
    add_box("BotRail", (0.0, 0.0, 0.08), (1.80, 0.08, 0.08), rust)
    for k in range(9):
        x = -0.80 + k * 0.20
        add_cyl(f"Bar_{k}", (x, 0.0, 1.24), 0.022, 2.36, rust, verts=8)
    add_cyl("OverheadPipe", (0.0, 0.22, 2.85), 0.08, 2.10, pipe, verts=10, rot=(0.0, math.pi / 2, 0.0))
    export_glb("tunnel_cell_bars.glb")


def build_foundation_formwork():
    reset_scene()
    timber = make_mat("WetTimber", (0.32, 0.22, 0.14), roughness=0.90)
    concrete = make_mat("Concrete", (0.34, 0.34, 0.32), roughness=0.92)
    rebar = make_mat("Rebar", (0.36, 0.14, 0.09), roughness=0.80, metallic=0.75)
    add_box("ConcreteBase", (0.0, 0.0, 0.55), (1.40, 0.55, 1.10), concrete)
    for k in range(4):
        add_box(f"Plank_{k}", (0.0, 0.31, 0.18 + k * 0.26), (1.52, 0.05, 0.22), timber)
    for sx in (-0.65, 0.0, 0.65):
        add_box(f"Brace_{sx}", (sx, 0.42, 0.68), (0.09, 0.12, 1.40), timber, rot=(0.18, 0.0, 0.0))
    for k in range(5):
        add_cyl(f"Rebar_{k}", (-0.50 + k * 0.25, 0.0, 1.48), 0.016, 0.90, rebar, verts=6, rot=(0.08 * (k - 2), 0.06, 0.0))
    export_glb("foundation_formwork.glb")


def build_battery_pack():
    reset_scene()
    shell = make_mat("CellDark", (0.12, 0.14, 0.16), roughness=0.48, metallic=0.25)
    gold = make_mat("GoldBand", (0.88, 0.72, 0.18), roughness=0.35, metallic=0.75)
    led = make_mat("ChargeLed", (0.28, 1.0, 0.55), roughness=0.2, emission=(0.25, 1.0, 0.55), emission_strength=3.5)
    add_box("PackBody", (0.0, 0.0, 0.10), (0.24, 0.34, 0.16), shell)
    add_box("GoldLabel", (0.0, -0.05, 0.185), (0.20, 0.14, 0.012), gold)
    add_box("StatusLed", (0.0, 0.10, 0.186), (0.14, 0.035, 0.015), led)
    export_glb("battery_pack.glb")


def build_ceiling_lantern():
    reset_scene()
    iron = make_mat("WroughtIron", (0.10, 0.10, 0.12), roughness=0.62, metallic=0.80)
    bulb = make_mat("LanternGlow", (1.0, 0.80, 0.42), roughness=0.2, emission=(1.0, 0.76, 0.36), emission_strength=3.2)
    add_cyl("Rod", (0.0, 0.0, -0.35), 0.018, 0.70, iron, verts=8)
    add_cyl("Cap", (0.0, 0.0, -0.72), 0.18, 0.08, iron, verts=6)
    add_cyl("GlassCore", (0.0, 0.0, -0.90), 0.12, 0.28, bulb, verts=6)
    add_cyl("BottomFinial", (0.0, 0.0, -1.08), 0.14, 0.06, iron, verts=6)
    export_glb("ceiling_lantern.glb")


def build_evidence_props():
    reset_scene()
    brass = make_mat("AgedBrass", (0.76, 0.60, 0.24), roughness=0.40, metallic=0.85)
    patina = make_mat("Patina", (0.22, 0.48, 0.40), roughness=0.72, metallic=0.45)
    crimson = make_mat("Vermilion", (0.78, 0.14, 0.12), roughness=0.42)
    dark = make_mat("CassettePlastic", (0.14, 0.15, 0.17), roughness=0.50)
    paper = make_mat("Parchment", (0.86, 0.82, 0.72), roughness=0.85)

    # Child nodes named by archetype so item_inspection.gd can toggle visibility cleanly
    bpy.ops.object.empty_add(type="PLAIN_AXES", location=(0, 0, 0))
    cap = bpy.context.active_object
    cap.name = "PropCapsule"
    add_cyl("CapTube", (0, 0, 0), 0.24, 0.78, brass, verts=18, parent=cap)
    add_cyl("CapRingTop", (0, 0, 0.28), 0.27, 0.07, patina, verts=18, parent=cap)
    add_cyl("CapRingBot", (0, 0, -0.28), 0.27, 0.07, patina, verts=18, parent=cap)

    bpy.ops.object.empty_add(type="PLAIN_AXES", location=(0, 0, 0))
    gear = bpy.context.active_object
    gear.name = "PropGear"
    add_cyl("GearDisk", (0, 0, 0), 0.36, 0.08, brass, verts=18, rot=(math.pi / 2, 0, 0), parent=gear)
    for k in range(10):
        a = k * (2.0 * math.pi / 10.0)
        add_box(f"Tooth_{k}", (math.cos(a) * 0.41, 0.0, math.sin(a) * 0.41), (0.10, 0.08, 0.08), brass, rot=(0.0, a, 0.0), parent=gear)

    bpy.ops.object.empty_add(type="PLAIN_AXES", location=(0, 0, 0))
    tape = bpy.context.active_object
    tape.name = "PropTape"
    add_box("TapeShell", (0, 0, 0), (0.68, 0.10, 0.42), dark, parent=tape)
    add_box("TapeLabel", (0, 0.055, 0.02), (0.54, 0.01, 0.26), paper, parent=tape)
    add_cyl("ReelL", (-0.15, 0.06, 0.02), 0.07, 0.02, crimson, verts=12, rot=(math.pi / 2, 0, 0), parent=tape)
    add_cyl("ReelR", (0.15, 0.06, 0.02), 0.07, 0.02, crimson, verts=12, rot=(math.pi / 2, 0, 0), parent=tape)

    bpy.ops.object.empty_add(type="PLAIN_AXES", location=(0, 0, 0))
    seal = bpy.context.active_object
    seal.name = "PropSeal"
    add_box("SealScroll", (0, 0, 0), (0.60, 0.04, 0.76), paper, parent=seal)
    add_cyl("WaxStamp", (0.16, 0.03, -0.22), 0.11, 0.04, crimson, verts=16, rot=(math.pi / 2, 0, 0), parent=seal)

    bpy.ops.object.empty_add(type="PLAIN_AXES", location=(0, 0, 0))
    photo = bpy.context.active_object
    photo.name = "PropPhoto"
    add_box("FrameOuter", (0, 0, 0), (0.64, 0.06, 0.78), brass, parent=photo)
    add_box("PhotoPaper", (0, 0.032, 0), (0.52, 0.01, 0.64), paper, parent=photo)
    add_box("Silhouette", (0, 0.039, -0.06), (0.16, 0.008, 0.36), dark, parent=photo)

    export_glb("evidence_props.glb")


if __name__ == "__main__":
    build_menara_arch()
    build_locker_cabinet()
    build_exit_double_door()
    build_clock_gear_assembly()
    build_camcorder_viewmodel()
    build_exhibition_vitrine()
    build_cafe_furniture()
    build_tunnel_cell_bars()
    build_foundation_formwork()
    build_battery_pack()
    build_ceiling_lantern()
    build_evidence_props()
    print("All 12 Bloody Nights 3D .glb assets exported successfully.")
