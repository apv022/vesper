extends SceneTree
func _initialize():
 var dir=OS.get_environment("XDG_DATA_HOME")
 if not OS.get_user_data_dir().contains("/vesper-test-"):
  quit(2)
  return
 change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
 await process_frame
 await process_frame
 var g=current_scene
 var tag="rose" if "--rose-pilot" in OS.get_cmdline_user_args() else "base"
 for a in [["lane",-3,15.45,1.53,9.3,.15],["shop",-7,16.1,1.35,9.3,.11],["gate",-5,20.4,.81,16.3,.15],["dusk",-3,15.45,1.53,18.3,.15]]:
  g.screen("")
  g.story.shift(Vector3(a[1],.04,a[2]),a[3])
  g.climate.set_conditions(a[4],0,1)
  g.tilt=a[5]
  for j in 8:await process_frame
  print(a[0],g.you.body.position,g.cam.position," primitives ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)," calls ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
  if root.get_texture().get_image().save_png(dir+"/"+tag+"-"+a[0]+".png")!=OK:
   quit(1)
   return
 quit()
