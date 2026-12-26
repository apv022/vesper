extends SceneTree
func _initialize():
 if not OS.get_user_data_dir().contains("/vesper-test-"):
  quit(2)
  return
 change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
 await process_frame
 await process_frame
 var g=current_scene
 var f=g.society.roll["Lieutenant Vey"]
 g.screen("")
 g.time=10.
 g.climate.set_conditions(15.,0)
 var tag="officer" if "--vey" in OS.get_cmdline_user_args() else "guard"
 for view in [["street",.28,2.05,3.92],["talk",.28,1.06,1.35],["profile",1.08,1.2,1.5],["detail",.44,1.,1.35]]:
  var angle=view[1]
  g.zoom=view[3]
  var offset=Vector3(-.76,.04,view[2]).rotated(Vector3.UP,angle)
  g.story.shift(f.home+offset,angle)
  g.tilt=-.19
  g.update_cam()
  if view[0]=="detail":
   g.set_physics_process(false)
   g.cam.position=f.body.position+Vector3.UP*1.73+Vector3(0,0,.74).rotated(Vector3.UP,angle)
   g.cam.look_at(f.body.position+Vector3.UP*1.66)
  for i in 6:await process_frame
  var path=OS.get_environment("XDG_DATA_HOME")+"/"+tag+"-"+view[0]+".png"
  print(path," distance ",g.cam.global_position.distance_to(f.body.global_position+Vector3.UP*1.35)," target ",g.target)
  root.get_texture().get_image().save_png(path)
 g.set_physics_process(true)
 g.story.shift(f.home+Vector3(-.45,.04,1.13),.28)
 g.zoom=1.35
 g.update_cam()
 f.angry=true
 f.wait=0.
 for i in 15:await process_frame
 print("Strike ",f.rig.state," ",f.attack)
 assert(f.rig.state=="Attack")
 root.get_texture().get_image().save_png(OS.get_environment("XDG_DATA_HOME")+"/"+tag+"-strike.png")
 quit()
