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
 g.time=10.
 g.story.shift(Vector3(.25,.04,20.3),0.)
 g.climate.set_conditions(15.,0)
 var tag="pathfinder" if "--pathfinder" in OS.get_cmdline_user_args() else "traveler"
 for v in [["front",PI,2.95,-.15],["close",2.77,1.35,.02],["back",0.,3.92,-.21],["sprint",1.09,3.55,-.18]]:
  g.yaw=v[1];g.zoom=v[2];g.tilt=v[3]
  g.update_cam()
  if v[0]=="sprint":
   g.touch_move=Vector3.FORWARD.rotated(Vector3.UP,-g.yaw)
   g.touch_run=true
  for i in 7:await process_frame
  var path=OS.get_environment("XDG_DATA_HOME")+"/"+tag+"-"+v[0]+".png"
  print(path," ",g.boom," ",g.you.body.velocity.length())
  root.get_texture().get_image().save_png(path)
 quit()
