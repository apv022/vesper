"""Blender 4.3.2 background entry point. See README for build and export commands."""
from pathlib import Path
import sys
import bpy

source = Path(__file__).resolve().parent
runtime = source.parents[1]/'game/breakwater'
args = sys.argv[sys.argv.index('--')+1:]
path = str(source/'Breakwater.blend')
if args[0]=='build':
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.scene.render.fps = 30
    bpy.ops.import_scene.gltf(filepath=str(runtime/'Breakwater.glb'),bone_heuristic='BLENDER')
    bpy.ops.file.pack_all()
    arm, = [o for o in bpy.context.scene.objects if o.type=='ARMATURE']
    arm.show_in_front = True
    arm.data.display_type = 'STICK'
    for obj in bpy.context.scene.objects:
        if obj.type=='MESH' and obj.find_armature():
            obj.hide_set(not obj.name.startswith("Tide"))
            obj.hide_render = not obj.name.startswith("Tide")
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=path,compress=True)
bpy.ops.wm.open_mainfile(filepath=path)
arm, = [o for o in bpy.context.scene.objects if o.type=='ARMATURE']
modules = [o for o in bpy.context.scene.objects if o.type=='MESH' and o.find_armature()==arm]
assert len(modules)==8 and len(arm.data.bones)==22 and len(bpy.data.actions)==19
assert any(i.packed_file for i in bpy.data.images)
for obj in modules:
    assert all(abs(sum(g.weight for g in v.groups)-1)<.0001 for v in obj.data.vertices)
    if obj.name.endswith(("Weave","Plate")):
        count = sum(sum(g.weight>.001 for g in v.groups)>1 for v in obj.data.vertices)
        print(obj.name, count, 'blended vertices')
        assert count>300
if args[0]=='export':
    for obj in modules:
        obj.hide_set(False)
        obj.hide_render = False
    bpy.ops.export_scene.gltf(filepath=str(Path(args[1]).resolve()),export_format='GLB',
                              use_visible=True,export_yup=True,export_skins=True,export_animations=True,
                              export_animation_mode='NLA_TRACKS',export_force_sampling=True,
                              export_rest_position_armature=True)
