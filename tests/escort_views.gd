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
 g.climate.set_conditions(16.6,0)
 g.story.shift(t.at(2,0,-3),PI)
 g.tilt=-.33
 t.charge=1.14
 for j in 32:
  await process_frame
  if j in [13,28]:
   root.get_texture().get_image().save_png(dir+("/warning.png" if j==13 else "/strike.png"))
 g.state.brine=11;g.state.exodus=1
 var v=g.story.convoy
 var course=v.EAST[0].direction_to(v.EAST[1])
 g.state.column=v.EAST[0]+course*13
 g.story.shift(v.ground(g.state.column-course*2.1),atan2(-course.x,-course.y))
 g.tilt=-.17
 g.touch_move=Vector3.FORWARD
 for j in 22:await process_frame
 root.get_texture().get_image().save_png(dir+"/escort.png")
 quit()
