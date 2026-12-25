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
 g.state.merge({"stage":13,"charter":9,"bow":8,"brine":11,"hearing":"boats","realm":"Heliopolis","verdict":"publish","shelter":"Ash Weir","water":"reed","supply":8,"water_law":"care","vigil":8,"levy":4},true)
 g.story.sync();g.time=10
 var b=g.story.embers
 g.climate.set_conditions(16.95,0)
 for t in ["alarm","pump","pursuit"]:
  if t=="alarm":g.story.shift(Vector3(120,.07,23))
  if t=="pump":g.story.shift(Vector3(120,.07,17.4),-.8)
  if t=="pursuit":
   g.state.levy=6;b.paint()
   g.story.shift(Vector3(119,.07,12),.18)
   g.touch_move=Vector3.FORWARD
  g.tilt=-.23
  for i in 13:await process_frame
  root.get_texture().get_image().save_png(dir+"/"+t+".png")
 quit()
