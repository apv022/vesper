extends SceneTree
# Compare both skins before checking camera hysteresis on an animated skeleton.
func _initialize():
 call_deferred("verify")

func verify():
 if "--lark" not in OS.get_cmdline_user_args():
  quit(2)
  return
 var camera=Camera3D.new()
 root.add_child(camera)
 camera.current=true
 camera.fov=68
 var body=CharacterBody3D.new()
 root.add_child(body)
 var plate=preload("res://plate.gd").new(body,true)
 var other=preload("res://lark/LarkFar.glb").instantiate()
 var far_renderer=other.find_children("*","MeshInstance3D",true,false)[0]
 var far_rig=other.find_children("*","Skeleton3D",true,false)[0]
 var near_skin=plate.lark_renderer.skin
 var far_skin=far_renderer.skin
 assert(near_skin.get_bind_count()==18 and far_skin.get_bind_count()==18)
 for i in 18:
  var bone=near_skin.get_bind_name(i)
  assert(bone==far_skin.get_bind_name(i))
  assert(near_skin.get_bind_pose(i).is_equal_approx(far_skin.get_bind_pose(i)))
  var near_rest=plate.bones.get_bone_global_rest(plate.bones.find_bone(bone))
  var far_rest=far_rig.get_bone_global_rest(far_rig.find_bone(bone))
  assert(near_rest.is_equal_approx(far_rest))
 other.free()
 var triangles=[0,0]
 for i in plate.portrait.get_surface_count():
  assert(plate.portrait.surface_get_material(i)==plate.distant.surface_get_material(i))
  triangles[0]+=plate.portrait.surface_get_array_index_len(i)/3
  triangles[1]+=plate.distant.surface_get_array_index_len(i)/3
  var arrays=plate.distant.surface_get_arrays(i)
  var weights=arrays[Mesh.ARRAY_WEIGHTS]
  var joints=arrays[Mesh.ARRAY_BONES]
  assert(weights.size()==arrays[Mesh.ARRAY_VERTEX].size()*4)
  for v in range(0,weights.size(),4):
   var total=0.
   for j in 4:
    assert(joints[v+j]<18)
    total+=weights[v+j]
   assert(absf(total-1.)<.001)
 print("Imported triangles ",triangles)
 assert(triangles[1]<triangles[0]*.35)
 plate.player.play("Run")
 plate.player.advance(.18)
 plate.drape(Vector2(.22,.3),Vector2(.1,.17))
 var original=[]
 for i in 18:original.append(plate.bones.get_bone_global_pose(i))
 for economy in [false,true]:
  root.scaling_3d_scale=.68 if economy else 1.
  root.mesh_lod_threshold=3.5 if economy else 1.
  var mid=2.55 if economy else 3.35
  for step in [[1.35,false],[mid+.1,false],[3.74,true],[mid-.1,true],[1.8,false]]:
   camera.position=Vector3(0,1.52,step[0])
   plate.update_lark()
   assert((plate.lark_renderer.mesh==plate.distant)==step[1])
   for i in 18:assert(original[i].is_equal_approx(plate.bones.get_bone_global_pose(i)))
  if DisplayServer.get_name()!="headless":
   camera.position=Vector3(0,1.52,3.74)
   for mesh in [plate.portrait,plate.distant]:
    plate.lark_renderer.mesh=mesh
    for i in 4:await process_frame
    print("Economy ",economy," reduced ",mesh==plate.distant," viewport primitives ",root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME))
 plate.clear_drape()
 for bone in ["Mantle","Hem"]:
  var idx=plate.bones.find_bone(bone)
  assert(not original[idx].is_equal_approx(plate.bones.get_bone_global_pose(idx)))
 print("Bind order, normalized weights, animated pose, cape and camera transitions passed")
 quit()
