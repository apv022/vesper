extends SceneTree
func _initialize():
 if not OS.get_user_data_dir().contains("/vesper-test-"):
  quit(2)
  return
 change_scene_to_file("res://Vesper.tscn")
 await process_frame
 await process_frame
 var g=current_scene
 var seen={}
 var count=0
 var looks={}
 for f in g.society.roll.values():
  var rig=f.rig.rig
  if f.title=="Lieutenant Vey":
   assert(rig.has_node("Officer"))
   continue
  var part
  for node in rig.get_children():
   if str(node.name).begins_with("Face"):part=node
  assert(part and rig.has_node("Crate"))
  assert(f.rig.player.has_animation("Talk") and f.rig.player.has_animation("Walk"))
  count+=1
  var look=[part.study,part.dyes.Doublet.albedo_color,part.dyes.Shawl.albedo_color]
  looks[str(look)]=true
  if seen.has(part.study):
   assert(seen[part.study]==part.near_mesh)
   continue
  seen[part.study]=part.near_mesh
  for close in [true,false]:
   part.change(close)
   var mesh=part.mesh
   var skin=part.skin
   assert(skin.get_bind_count()==rig.get_bone_count())
   for i in skin.get_bind_count():
    var bone=rig.find_bone(skin.get_bind_name(i))
    assert(bone>=0)
    assert((rig.get_bone_global_rest(bone)*skin.get_bind_pose(i)).is_equal_approx(Transform3D.IDENTITY))
   var tris=0
   var tip=0.
   for i in mesh.get_surface_count():
    var arrays=mesh.surface_get_arrays(i)
    tris+=mesh.surface_get_array_index_len(i)/3
    var weights=arrays[Mesh.ARRAY_WEIGHTS]
    var bones=arrays[Mesh.ARRAY_BONES]
    var vertices=arrays[Mesh.ARRAY_VERTEX]
    assert(part.get_active_material(i))
    for j in range(0,weights.size(),4):
     var total=weights[j]+weights[j+1]+weights[j+2]+weights[j+3]
     assert(absf(total-1.)<.001)
     assert(vertices[j/4].is_finite())
     if weights[j]>.999 and skin.get_bind_name(bones[j])=="Sword":tip=maxf(tip,vertices[j/4].z)
   print(part.name," close ",close," triangles ",tris," sword ",tip)
   assert(tris<(28000 if close else 6000))
   if f.job==3:assert(absf(tip-.818)<.004)
 assert(seen.size()==5)
 print("Distinct combinations of model, doublet and shawl ",looks.size())
 assert(looks.size()>13)
 var sela=g.society.roll["Sela"]
 g.story.shift(sela.home+Vector3(-.48,.04,.92).rotated(Vector3.UP,.68),.68)
 g.zoom=1.35
 # The camera eases out at 9 per second. Sample after a third of a second.
 for i in 20:await physics_frame
 var costume=sela.rig.rig.get_node("FaceSela")
 assert(costume.mesh==costume.near_mesh)
 g.zoom=3.92
 # The camera eases out at 9 per second. Sample after a third of a second.
 for i in 20:await physics_frame
 assert(costume.mesh==costume.far_mesh)
 print("PASS ",count," citizens, shared meshes, near and far pose binds, Wardrobe and Vey")
 quit()
