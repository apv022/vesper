extends SceneTree
# Run at 24 Hz with the real main scene in a throwaway profile.
func _initialize():
 if not OS.get_user_data_dir().contains("/vesper-test-") or "--pathfinder" not in OS.get_cmdline_user_args():
  quit(2)
  return
 change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
 await process_frame
 await process_frame
 var g=current_scene
 var actor=g.you
 var skin=actor.rig.get_node("Pathfinder")
 var skeleton=skin.rig
 var other=preload("res://pathfinder/WayfarerFar.glb").instantiate()
 var far_renderer=other.find_children("*","MeshInstance3D",true,false)[0]
 var far_rig=other.find_children("*","Skeleton3D",true,false)[0]
 var triangles=[]
 for mesh in [skin.close,skin.far]:
  var count=0
  var attached={"Tress":0,"Weave":0,"Tassel":0,"WispL":0,"WispR":0}
  for i in mesh.get_surface_count():
   var arrays=mesh.surface_get_arrays(i)
   count+=mesh.surface_get_array_index_len(i)/3
   var bones=arrays[Mesh.ARRAY_BONES]
   var weights=arrays[Mesh.ARRAY_WEIGHTS]
   for v in range(0,weights.size(),4):
    var total=weights[v]+weights[v+1]+weights[v+2]+weights[v+3]
    assert(absf(total-1.)<.001)
    var key=skin.display.skin.get_bind_name(bones[v])
    if key in attached:attached[key]+=1
  print("Weighted hair ",attached)
  for n in attached.values():assert(n>8)
  triangles.append(count)
 print("Triangles ",triangles)
 assert(triangles[1]<triangles[0]*.4)
 assert(skeleton.get_bone_count()==23 and far_rig.get_bone_count()==23)
 for i in 23:
  assert(far_renderer.skin.get_bind_name(i)==skin.display.skin.get_bind_name(i))
  assert(far_renderer.skin.get_bind_pose(i).is_equal_approx(skin.display.skin.get_bind_pose(i)))
  assert(far_rig.get_bone_global_rest(i).is_equal_approx(skeleton.get_bone_global_rest(i)))
 other.free()
 g.story.shift(Vector3(-10,.07,43),PI)
 g.time=7.
 g.zoom=1.35
 g.screen("")
 var swing=0.
 var hair=0.
 var tip_error=0.
 var delay=0.
 var flutter=0.
 var minimum_depth=INF
 var settled=0.
 var strike=false
 var rolled=false
 var near=false
 var far=false
 for i in 154:
  match i:
   10:g.zoom=3.92;g.touch_move=Vector3.FORWARD;g.touch_run=true
   27:g.touch_move=Vector3.RIGHT
   41:g.touch_move=Vector3.LEFT
   52:g.touch_move=Vector3.ZERO;g.touch_run=false
   57:g.roll()
   82:g.touch_guard=true
   95:g.touch_guard=false;g.strike()
  await process_frame
  if not skin.is_visible_in_tree():continue
  # Observe the controller and adapter at the same point in the frame.
  skin._process(0.)
  near=near or skin.display.mesh==skin.close
  far=far or skin.display.mesh==skin.far
  for j in 23:assert(skeleton.get_bone_global_pose(j).is_finite())
  var rendered=skeleton.global_basis*skeleton.get_bone_global_pose(skin.ids.Sword).basis.z
  var driver=skin.sources.Sword.global_basis*skin.BLADE_AXIS.normalized()
  tip_error=maxf(tip_error,driver.distance_to(rendered))
  swing=maxf(swing,skeleton.get_bone_pose_rotation(skin.ids.Hem).angle_to(skeleton.get_bone_rest(skin.ids.Hem).basis.get_rotation_quaternion()))
  hair=maxf(hair,skeleton.get_bone_pose_rotation(skin.ids.Tress).angle_to(skeleton.get_bone_rest(skin.ids.Tress).basis.get_rotation_quaternion()))
  delay=maxf(delay,skin.angles[0].distance_to(skin.angles[2]))
  flutter=maxf(flutter,skin.wisp.length())
  var weave=skeleton.get_bone_global_pose(skin.ids.Weave).origin
  minimum_depth=minf(minimum_depth,-weave.z)
  if i>142:settled=maxf(settled,skin.angles[2].length())
  if actor.attack>0:strike=true
  if actor.dodge>0:rolled=true
 print("Lag ",delay," wisp ",flutter," middle depth ",minimum_depth," settled ",settled)
 assert(delay>.08 and flutter>.05 and minimum_depth>.16 and settled<.15)
 print("Near ",near," far ",far," attack ",strike," dodge ",rolled," blade direction error ",tip_error," hem ",swing," braid ",hair)
 assert(near and far and strike and rolled and swing>.1 and hair>.1 and tip_error<.001)
 g.state.stage=13
 g.state.realm="Heliopolis"
 g.story.transfer_crown()
 await process_frame
 assert(not skin.is_visible_in_tree())
 g.armour(actor,true,false)
 await process_frame
 assert(skin.is_visible_in_tree())
 print("Royal swap and traveler return passed")
 quit()
