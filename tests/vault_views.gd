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
 g.state.merge({"stage":13,"charter":9,"bow":8,"brine":11,"hearing":"boats","realm":"Heliopolis","verdict":"publish","shelter":"Ash Weir","water":"reed","supply":5,"bleed":[1,2]},true)
 g.story.sync();g.time=10
 var v=g.story.reign.vault
 for a in [["gauge",0,22,0.],["wheel",-18,13,0.],["flood",0,-6,0.],["map",0,12,0.]]:
  g.story.shift(v.p(a[1],a[2]),a[3]);g.tilt=-.19
  if a[0]=="flood":
   g.state.supply=6;v.boss.hp=270;v.paint();v.clock=1.4
  if a[0]=="map":g.story.map_view()
  for i in 9:await process_frame
  root.get_texture().get_image().save_png(dir+"/"+a[0]+".png")
 quit()
