extends SceneTree
# Real menu in front of the same staged 3-D view for each sample.
func accept():
 for down in [true,false]:
  var e=InputEventKey.new()
  e.keycode=KEY_ENTER
  e.pressed=down
  root.push_input(e,true)
func _initialize():
 var dir=OS.get_environment("XDG_DATA_HOME")
 if not OS.get_user_data_dir().contains("/vesper-test-") or DisplayServer.get_name()=="headless":
  quit(2)
  return
 seed(137)
 change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
 for i in 4:await process_frame
 var hall=current_scene.get_node("Interface/Menu")
 if hall.latest!=-1 or hall.page!="title":
  quit(2)
  return
 accept()
 await process_frame
 var start=Time.get_ticks_usec()
 accept()
 for i in 12:
  await process_frame
  if hall.page=="play":break
 if hall.page!="play" or hall.archive.slot!=1:
  quit(1)
  return
 var g=hall.game
 print("Load ms ",(Time.get_ticks_usec()-start)/1000.)
 g.story.shift(Vector3(0,.1,14.5))
 g.climate.set_conditions(16.,0)
 g.time=8;g.tilt=-.15
 for i in 10:await process_frame
 var times=[]
 var calls=[]
 var prim=[]
 var previous=Time.get_ticks_usec()
 for i in 36:
  await process_frame
  var now=Time.get_ticks_usec()
  times.append((now-previous)*.001)
  previous=now
  calls.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
  prim.append(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
 print("Frames ms ",times)
 calls.sort();prim.sort();times.sort()
 print("Market median ms ",(times[17]+times[18])*.5," p95 ",times[34]," calls ",calls[18]," primitives ",prim[18]," texture MiB ",Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)/1048576.)
 root.get_texture().get_image().save_png(dir+"/market.png")
 quit()
