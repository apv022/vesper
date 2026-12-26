"""Export street or close mesh. Style mode replaces the editable close study."""
from pathlib import Path

import bpy,sys,json,struct
mode=sys.argv[-1]
assert mode in ("far","near","style")
far=mode=="far"
name=sys.argv[-2]

root = Path(__file__).resolve().parents[2]
bpy.ops.wm.open_mainfile(filepath=str(root / ("art/folk/"+name+".blend")))
actor = bpy.data.objects[name]
rig = actor.find_armature()
rig.data.pose_position = "REST"
bpy.context.view_layer.objects.active = actor
original=actor
styled=bpy.data.objects.get(name+"Close")
if mode=="near" and styled:
    actor=styled
    original.hide_set(True)
    styled.hide_set(False)
else:
    if styled:
        if mode=="style":
            bpy.data.objects.remove(styled,do_unlink=True)
        else:
            styled.hide_set(True)
    original.hide_set(False)
    if not far:
        actor=original.copy()
        actor.data=original.data.copy()
        actor.name=name+"Close"
        bpy.context.collection.objects.link(actor)
        original.hide_set(True)
    bpy.context.view_layer.objects.active=actor
    actor.shape_key_clear()
    # Preserve more detail around the grip, face and helmet rim as they articulate.
    priority = actor.vertex_groups.new(name="Reduction")
    gilt = {v for f in actor.data.polygons
            if actor.material_slots[f.material_index].name == "Brass" for v in f.vertices}
    for vertex in actor.data.vertices:
        influences = {actor.vertex_groups[g.group].name for g in vertex.groups if g.weight > .15}
        hand = bool(influences & {"HandL", "HandR"})
        face = "Head" in influences and vertex.co.y < -.045 and vertex.co.z < 1.71
        weight = .96 if face else .98 if hand else 1.
        if vertex.index in gilt:
            weight = .995
        if "Sword" in influences:
            weight = 0.
        priority.add([vertex.index], weight, "REPLACE")
    decimate = actor.modifiers.new("Camera distance", 'DECIMATE')
    decimate.ratio = .111 if far else .52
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
    if not far:
        sys.dont_write_bytecode=True
        sys.path.insert(0,str(root/"art/folk"))
        from expression import dress, expressions
        dress(actor,name)
        expressions(actor,name)
        rig.data.pose_position="POSE"
        bpy.context.preferences.filepaths.save_version=0
        bpy.ops.wm.save_as_mainfile(filepath=str(root/"art/folk"/(name+".blend")),compress=True)
        rig.data.pose_position="REST"
for vertex in actor.data.vertices:
    assert 1 <= len(vertex.groups) <= 4
    assert abs(sum(g.weight for g in vertex.groups) - 1.) < .001
# Export material slots only. The runtime reuses the near model's textures, animation
# player and already posed skeleton and grip joints.
if far:
    for slot in actor.material_slots:
        slot.material.use_nodes = False
        slot.material.diffuse_color = (1., 1., 1., 1.)
file=root / "game/folk" / (name+("Far.glb" if far else ".glb"))
bpy.ops.export_scene.gltf(
    filepath=str(file),
    export_format='GLB', export_skins=True, export_animations=False,
    export_materials="EXPORT", export_rest_position_armature=True,
    use_visible=True,export_morph=True,export_morph_normal=True,export_try_sparse_sk=True,
)
if not far:
    # 4.3 may lose the constant tint when exporting a MixRGB multiplier.
    raw=file.read_bytes()
    offset=20+struct.unpack_from('<I',raw,12)[0]
    gltf=json.loads(raw[20:offset])
    for m in gltf['materials']:
        node=bpy.data.materials[m['name']].node_tree.nodes['Principled BSDF']
        m['pbrMetallicRoughness']['baseColorFactor']=list(node.inputs['Base Color'].default_value)
    payload=json.dumps(gltf,separators=(',',':')).encode()
    payload+=b' '*(-len(payload)%4)
    size=20+len(payload)+len(raw)-offset
    file.write_bytes(struct.pack('<4sIII4s',b'glTF',2,size,len(payload),b'JSON')+payload+raw[offset:])
