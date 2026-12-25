extends SceneTree

# Same public entry point, save sandbox and controls for either comparison.
func _initialize():
 var dir=OS.get_environment("XDG_DATA_HOME")
 if not OS.get_user_data_dir().contains("/vesper-test-"):
  quit(2)
  return
 change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
 await process_frame
 await process_frame
 var g=current_scene
 g.state.merge({"stage":13,"bow":8,"charter":9,"hearing":"bread","realm":"Heliopolis","brine":8},true)
 g.story.sync()
 g.time=10
 var t=g.story.brine
 var variant="pilot" if "--coast-pilot" in OS.get_cmdline_user_args() else "base"
 for a in [["shore",-17,0,1.31],["wreck",-14,14,1.05],["morning",-17,0,1.31],["bank",-16,-3,1.67]]:
  g.climate.set_conditions(16.25 if a[0] in ["shore","wreck"] else 9.25,0)
  g.story.shift(t.at(1,a[1],a[2]),a[3])
  for frame in 6:await process_frame
  print(a[0]," ",g.you.body.position," ",g.cam.position," ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
  if root.get_texture().get_image().save_png(dir+"/"+variant+"-"+a[0]+".png")!=OK:
   quit(1)
   return
 quit()
