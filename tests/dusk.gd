extends SceneTree
func _initialize():
 if not OS.get_user_data_dir().contains("/vesper-test-"):
  quit(2)
  return
 change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
 await process_frame
 await process_frame
 var g=current_scene
 var f=g.society.roll["Nox • lamplighter"]
 var awning="awning" in OS.get_cmdline_user_args()
 if awning:g.story.shift(f.home+Vector3(2.24,.04,1.38),.52)
 else:g.story.shift(f.home+Vector3(1.56,.04,-2.03),PI)
 g.zoom=2.14 if awning else 1.92;g.tilt=-.19
 g.time=7
 for h in [21.,22.,9.]:
  g.climate.set_conditions(h,0)
  if h==22.:g.state.oil_law="Full measure"
  for frame in 23:await process_frame
  print(h," ",f.duty," ",f.lantern.visible," ",f.lantern.light.light_energy," ",f.lantern.global_position)
  if awning and g.boom>1.36:push_error("View clipped stall");quit(1);return
  if f.lantern.visible!=(h>18.) or h==22. and f.lantern.light.light_energy<1.2:
   quit(1)
   return
  if DisplayServer.get_name()!="headless":root.get_texture().get_image().save_png(OS.get_environment("XDG_DATA_HOME")+"/dusk%d.png"%h)
 quit()
