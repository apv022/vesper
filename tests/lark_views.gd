extends SceneTree

func _initialize():
 if not OS.get_user_data_dir().contains("/vesper-test-"):
  quit(2)
  return
 change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
 await process_frame
 await process_frame
 var g=current_scene
 g.screen("")
 g.story.shift(Vector3(0,.04,-9),0.)
 g.state.charter=9
 g.state.realm="Heliopolis"
 g.story.procession()
 g.story.transfer_crown()
 g.time=12.;g.story.until=0.
 var tag="lark" if "--lark" in OS.get_cmdline_user_args() else "original"
 var views=[["close",2.99,1.35,.02],["front",PI,3.04,-.18],["rear",0.,3.92,-.24],["stride",1.19,3.35,-.12]]
 if tag=="lark":
  g.low=true
  g.quality()
  views.insert(2,["full",PI,3.04,-.18])
  views.insert(3,["regular",0.,3.92,-.24])
 for view in views:
  if view[0] in ["full","rear"] and tag=="lark":
   g.low=view[0]=="rear"
   g.quality()
  g.yaw=view[1];g.zoom=view[2];g.tilt=view[3]
  g.update_cam()
  if view[0]=="stride":
   g.touch_move=Vector3.FORWARD.rotated(Vector3.UP,-g.yaw);g.touch_run=true
  for i in 10:await process_frame
  var plate=g.you.plate
  if tag=="lark":
   var reduced=plate.lark_renderer.mesh==plate.distant
   print(view[0]," boom ",g.boom," economy ",g.low," reduced ",reduced)
   assert(reduced==(view[0] not in ["close","full"]))
  print(plate.clip)
  assert(g.you.plate.clip==("Run" if view[0]=="stride" else "Idle"))
  assert(g.you.plate.model.scene_file_path==("res://lark/Lark.glb" if tag=="lark" else "res://ashcourt/Crimson.glb"))
  var path=OS.get_environment("XDG_DATA_HOME")+"/"+tag+"-"+view[0]+".png"
  print(path)
  root.get_texture().get_image().save_png(path)
 quit()
