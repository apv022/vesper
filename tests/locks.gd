extends SceneTree
func _initialize():
 if not OS.get_user_data_dir().contains("/vesper-test-"):
  quit(2)
  return
 change_scene_to_file("res://Vesper.tscn")
 for i in 4:await process_frame
 var g=current_scene
 g.set_physics_process(false)
 var parts={}
 var counts={}
 for f in g.society.roll.values():
  var rig=f.rig.rig
  for name in ["Coil","Brim"]:
   if not rig.has_node(name):continue
   var socket=rig.get_node(name)
   var accessory=socket.get_child(0)
   counts[name]=counts.get(name,0)+1
   assert(accessory.material_override)
   assert(socket.bone_name=="Head")
   assert(accessory.mesh.get_surface_count()==1)
   if parts.has(name):
    assert(parts[name]==accessory.mesh)
    continue
   parts[name]=accessory.mesh
   print(name," triangles ",accessory.mesh.surface_get_array_index_len(0)/3)
   if name=="Coil":
    assert(accessory.get_blend_shape_count()==1)
    for piece in rig.get_children():
     if piece.get_script()!=preload("res://folk/outfit.gd"):continue
     piece.change(true)
     piece.animate(10.)
     var facing=f.body.rotation.y
     f.body.rotation.y+=.9
     piece.animate(10.08)
     var amount=accessory.get_blend_shape_value(0)
     assert(absf(amount)>.05 and absf(amount)<=1.)
     piece.animate(10.08)
     assert(is_equal_approx(amount,accessory.get_blend_shape_value(0)))
     piece.change(false)
     assert(accessory.get_blend_shape_value(0)==0.)
     f.body.rotation.y=facing
     print("PASS follow through, freeze and distance reset ",amount)
   var index=rig.find_bone("Head")
   assert((rig.get_bone_global_rest(index)*accessory.transform).is_equal_approx(Transform3D.IDENTITY))
   f.rig.show()
   for action in ["Idle","Talk","Walk","Attack","Knockdown"]:
    f.rig.play_clip(action)
    f.rig.player.advance(.42)
    for frame in 3:await process_frame
    assert(socket.transform.origin.distance_to(rig.get_bone_global_pose(index).origin)<.002)
 assert(parts.size()==2 and counts["Coil"]==5 and counts["Brim"]==10)
 print("PASS sockets ",counts)
 quit()
