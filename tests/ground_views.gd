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
 g.time=12
 for row in [["ford",-363,30,-422,6],["heath",-30,113,-28,114],["pan",-488,269,-456,252],["high",-468,467,-409,487],["grove",90,18,120,18],["road",-122,-42,-125,-58],["rain",-488,269,-456,252]]:
  var x=row[1];var z=row[2]
  if row[0]=="heath":x=-32
  g.climate.set_conditions(15.3,1 if row[0]=="rain" else 0)
  g.story.shift(Vector3(x,g.kingdom.height_at(x,z)+.12,z),atan2(x-row[3],z-row[4]))
  g.tilt=-.34
  for j in 6:await process_frame
  print(row[0]," ",g.you.body.position," ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
  root.get_texture().get_image().save_png(dir+"/"+row[0]+".png")
 quit()
