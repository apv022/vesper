extends SceneTree
func _initialize():
 var dir=OS.get_environment("XDG_DATA_HOME")
 if not OS.get_user_data_dir().contains("/vesper-test-"):
  quit(2)
  return
 change_scene_to_file("res://Vesper.tscn")
 await process_frame
 await process_frame
 var g=current_scene
 var hero=g.you.rig.get_node("Pathfinder")
 g.screen("")
 g.story.shift(Vector3(.25,.04,20.3),0.)
 g.climate.set_conditions(15.,0)
 g.zoom=1.35
 g.yaw=PI
 g.tilt=-.15
 g.update_cam()
 for i in 5:await process_frame
 g.set_physics_process(false)
 g.hud.hide()
 var mesh=hero.display
 print(mesh.get_blend_shape_count())
 assert(mesh.get_blend_shape_count()==2)
 assert(mesh.mesh.get_blend_shape_name(0)=="Blink")
 assert(mesh.mesh.get_blend_shape_name(1)=="Exertion")
 for pose in [["ready",0.,1.20],["rest",.3,.58],["blink",.3,.58],["strain",.3,.58]]:
  g.time=1.347 if pose[0]=="blink" else 1.
  g.you.attack=.28 if pose[0]=="strain" else -1.
  var target=g.you.body.position+Vector3.UP*(1.40 if pose[0]=="ready" else 1.633)
  g.cam.global_position=target+Vector3(0,.02,-pose[2]).rotated(Vector3.UP,pose[1])
  g.cam.look_at(target)
  for i in (9 if pose[0]=="strain" else 3):await process_frame
  print(pose[0]," ",mesh.get_blend_shape_value(0)," ",mesh.get_blend_shape_value(1))
  assert((mesh.get_blend_shape_value(0)>.98)==(pose[0]=="blink"))
  if pose[0]=="strain":assert(mesh.get_blend_shape_value(1)>.79)
  if DisplayServer.get_name()!="headless":
   root.get_texture().get_image().save_png(dir+"/"+pose[0]+".png")
 quit()
