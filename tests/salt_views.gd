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
 for a in [[0,"kilns",0,15,0.],[1,"bay",0,-17,PI],[3,"lift",1,-10,PI],[4,"stair",0,-17,PI],[5,"sleep",0,-17,PI],[2,"storm",-1,-8,PI],[1,"hull",9,1,PI],[3,"cage",0,9,PI],[0,"oven",-8,5,1.57],[4,"atlas",0,-4,PI]]:
  if a[1]=="cage":g.state.brine=5
  g.climate.set_conditions(16.25,0)
  g.story.shift(t.at(a[0],a[2],a[3]),a[4])
  g.tilt=-.07
  if a[1]=="atlas":g.story.map_view()
  for frame in 7:await process_frame
  print(a[1]," ",g.you.body.position," ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
  root.get_texture().get_image().save_png(dir+"/"+a[1]+".png")
 quit()
