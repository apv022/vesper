"""Build a secondary mesh from the final artist scene without changing it."""
from pathlib import Path

import bpy

root = Path(__file__).resolve().parents[2]
bpy.ops.wm.open_mainfile(filepath=str(root / "art/pathfinder/Wayfarer.blend"))
actor = bpy.data.objects["Wayfarer"]
actor.shape_key_clear()
rig = actor.find_armature()
rig.data.pose_position = "REST"
bpy.context.view_layer.objects.active = actor
# Preserve more detail around the grip, face and cloak edge as they articulate.
priority = actor.vertex_groups.new(name="Reduction")
gilt = {v for f in actor.data.polygons
        if actor.material_slots[f.material_index].name == "Aged brass" for v in f.vertices}
for vertex in actor.data.vertices:
    influences = {actor.vertex_groups[g.group].name for g in vertex.groups if g.weight > .15}
    hand = bool(influences & {"HandL", "HandR"})
    face = "Head" in influences and vertex.co.y < -.045 and vertex.co.z < 1.71
    weight = .96 if face else .98 if hand else 1.
    if vertex.index in gilt:
        weight = .995
    if influences & {"WispL", "WispR", "Tress", "Weave", "Tassel"}:
        weight = .965
    if "Sword" in influences:
        weight = 0.
    priority.add([vertex.index], weight, "REPLACE")
decimate = actor.modifiers.new("Camera distance", 'DECIMATE')
decimate.ratio = .283
decimate.vertex_group = priority.name
decimate.vertex_group_factor = 1.
decimate.use_collapse_triangulate = True
bpy.ops.object.modifier_move_to_index(modifier=decimate.name, index=0)
bpy.ops.object.modifier_apply(modifier=decimate.name)
actor.vertex_groups.remove(actor.vertex_groups["Reduction"])
actor.data.validate()
actor.data.update()
bpy.ops.object.vertex_group_limit_total(group_select_mode='BONE_DEFORM', limit=4)
bpy.ops.object.vertex_group_normalize_all(group_select_mode='BONE_DEFORM', lock_active=False)
for vertex in actor.data.vertices:
    assert 1 <= len(vertex.groups) <= 4
    assert abs(sum(g.weight for g in vertex.groups) - 1.) < .001
# Export material slots only. The runtime reuses Wayfarer's textures, animation
# player and already posed skeleton, including both spring-driven cape joints.
for slot in actor.material_slots:
    slot.material.use_nodes = False
    slot.material.diffuse_color = (1., 1., 1., 1.)
bpy.ops.export_scene.gltf(
    filepath=str(root / "game/pathfinder/WayfarerFar.glb"),
    export_format='GLB', export_skins=True, export_animations=False,
    export_materials="EXPORT", export_rest_position_armature=True,
    use_visible=True,
)
