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
 g.state.merge({"stage":13,"bow":8,"charter":9,"hearing":"bread","realm":"Heliopolis","brine":8},true)
 g.story.sync()
 g.time=10
 var t=g.story.brine
 g.story.transfer_crown()
 g.screen("")
 for a in [["port",-14,14,1.05,3.92],["hull",-9,9,1.23,3.92],["fleet",1,5,1.62,3.92],["claim",4,8,-1.53,3.92]]:
  if a[0]=="claim":
   g.state.cargo="fleet"
   t.sync()
  g.climate.set_conditions(16.25 if a[0]=="port" else 9.25,0,1)
  g.story.shift(t.at(1,a[1],a[2]),a[3])
  g.you.body.rotation.y=a[3]+PI
  g.tilt=-.07
  g.zoom=a[4]
  for frame in 10:await process_frame
  print(a[0]," ",g.you.body.position," ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)," ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
  if root.get_texture().get_image().save_png(dir+"/"+a[0]+".png")!=OK:
   quit(1)
   return
 quit()
