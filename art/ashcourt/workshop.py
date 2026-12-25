"""Run via Blender 4.3.2 background Python, with -- build or -- export DIRECTORY."""
from pathlib import Path
import sys
import bpy

source = Path(__file__).resolve().parent
runtime = source.parents[1] / "game/ashcourt"
args = sys.argv[sys.argv.index('--')+1:]
for name in ['Crimson','Warden']:
    path = str(source / (name+'.blend'))
    if args[0]=='build':
        bpy.ops.wm.read_factory_settings(use_empty=True)
        bpy.context.scene.render.fps = 30
        bpy.ops.import_scene.gltf(filepath=str(runtime / (name+'.glb')),bone_heuristic='BLENDER')
        bpy.ops.file.pack_all()
        bpy.context.preferences.filepaths.save_version = 0
        bpy.ops.wm.save_as_mainfile(filepath=path,compress=True)
    bpy.ops.wm.open_mainfile(filepath=path)
    arm, = [o for o in bpy.context.scene.objects if o.type=='ARMATURE']
    mesh, = [o for o in bpy.context.scene.objects if o.type=='MESH' and o.find_armature()]
    print(name,len(arm.data.bones),len(mesh.data.vertices),[a.name for a in bpy.data.actions])
    assert len(arm.data.bones)==18 and len(bpy.data.actions)==8
    assert sum(bool(i.packed_file) for i in bpy.data.images) == 2
    assert len(mesh.data.materials)==5 and mesh.find_armature()==arm
    if args[0]=='export':
        out = Path(args[1]).resolve()
        out.mkdir(exist_ok=True,parents=True)
        bpy.ops.export_scene.gltf(filepath=str(out/(name+'.glb')),export_format='GLB',
                                  use_visible=True,export_yup=True,export_skins=True,export_animations=True,
                                  export_animation_mode='NLA_TRACKS',export_force_sampling=True,
                                  export_rest_position_armature=True)
