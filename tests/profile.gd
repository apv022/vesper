extends SceneTree
func _initialize():
 var dir=OS.get_environment("XDG_DATA_HOME")
 if not OS.get_user_data_dir().contains("/vesper-test-"):
  quit(2)
  return
 var start=Time.get_ticks_msec()
 change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
 await process_frame
 await process_frame
 var g=current_scene
 print("Load ms ",Time.get_ticks_msec()-start)
 g.story.shift(Vector3(0,.1,14.5))
 g.climate.set_conditions(16.,0)
 g.time=8;g.tilt=-.15
 for mode in ["market","empty","street","half"]:
  if mode=="empty":
   for f in g.cast:
    if f!=g.you:f.body.hide()
  if mode=="street":
   g.kingdom.hide()
  if mode=="half":
   for f in g.cast:f.body.show()
   g.kingdom.show()
   root.scaling_3d_scale=.45
  for frame in 6:await process_frame
  start=Time.get_ticks_msec()
  for frame in 24:await process_frame
  print(mode," fps ",24000./(Time.get_ticks_msec()-start)," primitives ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)," calls ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," physics ",Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS))
  root.get_texture().get_image().save_png(dir+"/"+mode+".png")
 quit()
