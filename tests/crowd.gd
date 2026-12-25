extends SceneTree
func key(g,k):
 var ev=InputEventKey.new()
 ev.pressed=true;ev.keycode=k;g._input(ev)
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
 print("load ",Time.get_ticks_msec()-start)
 var mode="touch" if g.mobile else "desk"
 g.story.shift(Vector3(0,.1,14.5))
 g.tilt=-.15
 for i in 125:
  if i==31:key(g,KEY_G)
  if i==34:
   key(g,KEY_1)
   g.story.shift(g.society.roll.Sela.home+Vector3(-.78,0,1.07),-.63)
   g.tilt=-.18
  if i==42:key(g,KEY_Z)
  if i==90:g.touch_guard=true
  if i==10:start=Time.get_ticks_msec()
  await process_frame
  if "capture" in OS.get_cmdline_user_args():root.get_texture().get_image().save_png(dir+"/%04d.png"%i)
  if i==30:print("fps ",20000./(Time.get_ticks_msec()-start)," triangles+ ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
  if i in [30,33,48,52,71,89,119]:
   print(i," ",g.you.hp," ",g.society.bill()," ",g.society.roll.Sela.hp)
   root.get_texture().get_image().save_png(dir+"/"+mode+str(i)+".png")
 quit()
