"""Export only the armor. The fitting model and its maps stay in the editor."""
from pathlib import Path
import bpy
src=Path(__file__).resolve().parent
bpy.ops.wm.open_mainfile(filepath=str(src/'Sunplate.blend'))
actor=bpy.data.objects['Sunplate']
arm=actor.find_armature()
arm.data.pose_position='REST'
bpy.ops.object.select_all(action='DESELECT')
actor.select_set(True)
arm.select_set(True)
bpy.context.view_layer.objects.active=actor
for name,ratio in [('Sunplate',1.),('SunplateFar',.41)]:
    if ratio<1.:
        mod=actor.modifiers.new("Street","DECIMATE")
        mod.ratio=ratio
        mod.use_collapse_triangulate=True
        bpy.ops.object.modifier_move_to_index(modifier=mod.name,index=0)
        bpy.ops.object.modifier_apply(modifier=mod.name)
        bpy.ops.object.vertex_group_normalize_all(group_select_mode='BONE_DEFORM',lock_active=False)
    bpy.ops.export_scene.gltf(filepath=str(src.parents[1]/'game/regalia'/(name+'.glb')),
        export_format='GLB',use_selection=True,export_skins=True,export_animations=False,
        export_rest_position_armature=True)
