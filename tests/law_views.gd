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
 g.state.merge({"stage":13,"charter":9,"bow":8,"brine":11,"hearing":"boats","realm":"Heliopolis","verdict":"publish","shelter":"Ash Weir","water":"reed","supply":8,"water_law":"care","vigil":8,"levy":10,"muster":4,"mandates":["free","bound","free"]},true)
 g.story.sync();g.time=10
 var c=g.story
 var m=c.muster
 g.climate.set_conditions(15.35,0)
 for t in ["standard","copper","assembly"]:
  if t=="standard":c.shift(c.brine.at(5,0,-6),PI)
  if t=="copper":c.shift(c.brine.at(5,-5,-2.4),PI+.36)
  if t=="assembly":
   g.state.muster=7;m.paint()
   c.shift(c.pt(-4,-4));c.use(m.PIPER);c.choice(KEY_1)
  g.tilt=-.23
  for i in 15:await process_frame
  root.get_texture().get_image().save_png(dir+"/"+t+".png")
 quit()
