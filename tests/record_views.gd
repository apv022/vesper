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
 var c=g.story
 g.state.merge({"stage":13,"charter":9,"bow":8,"brine":11,"hearing":"boats","realm":"Heliopolis","verdict":"publish","shelter":"Ash Weir","water":"reed","supply":8,"water_law":"care","vigil":8,"levy":10,"muster":8,"constitution":"assembly","settlement":"fleet","trial":"trial","salt_law":"shares","names_law":"public","testimony":"mercy"},true)
 c.sync();g.time=10
 g.climate.set_conditions(14.,0)
 c.shift(c.brine.at(0,3,4))
 g.state.mint=2;g.state.mint_pin=true;g.state.die=8;g.state.weighed=true;g.state.numbered=true
 for i in 12:await process_frame
 for t in ["balance","articles","record","notes"]:
  match t:
   "balance":g.society.silver.scales()
   "articles":g.society.open()
   "record":c.book.archive()
   "notes":c.book.notes()
  for i in 4:await process_frame
  root.get_texture().get_image().save_png(dir+"/"+t+".png")
 quit()
