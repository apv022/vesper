extends SceneTree
# Real game, staged royal save. Timing excludes PNG encoding and warmup.
func _initialize():
 var dir=OS.get_environment("XDG_DATA_HOME")
 if not OS.get_user_data_dir().contains("/vesper-test-") or DisplayServer.get_name()=="headless":
  quit(2)
  return
 seed(137)
 change_scene_to_file("res://Vesper.tscn")
 await process_frame
 await process_frame
 var g=current_scene
 g.state.merge({"stage":13,"bow":8,"charter":9,"hearing":"bread","realm":"Heliopolis","brine":8},true)
 g.story.sync()
 g.time=6
 g.story.transfer_crown()
 g.screen("")
 print("DEVICE ",RenderingServer.get_video_adapter_name()," ",root.size," scale ",root.scaling_3d_scale)
 var home=g.you.body.global_position
 for shot in [["town",0,0,0.,3.92,9.25],["shore",-17,0,1.31,3.92,9.25],["port",-14,14,1.05,3.92,16.25],["return",0,0,0.,3.92,9.25],["revisit",-17,0,1.31,3.92,9.25]]:
  g.climate.set_conditions(shot[5],0,1)
  g.story.shift(home if shot[0] in ["town","return"] else g.story.brine.at(1,shot[1],shot[2]),shot[3])
  g.you.body.rotation.y=shot[3]+PI
  g.tilt=-.07
  g.zoom=shot[4]
  var transition=Time.get_ticks_usec()
  for i in 10:await process_frame
  var warm=(Time.get_ticks_usec()-transition)/1000.
  if root.get_texture().get_image().save_png(dir+"/"+shot[0]+".png")!=OK:
   quit(1)
   return
  for i in 4:await process_frame
  var times=[]
  var start=Time.get_ticks_usec()
  for i in 20:
   await process_frame
   var end=Time.get_ticks_usec()
   times.append((end-start)/1000.)
   start=end
  print("SAMPLE ",JSON.stringify({"view":shot[0],"first10_ms":warm,"frame_ms":times,
   "texture":Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED),"buffer":Performance.get_monitor(Performance.RENDER_BUFFER_MEM_USED),
   "loaded":[ResourceLoader.has_cached("res://headland/headland_coastal_cliff_01_diff_2k.jpg"),ResourceLoader.has_cached("res://headland/skerry_coast_rocks_03_diff_1k.jpg"),ResourceLoader.has_cached("res://lighter/lighter_diff.jpg")],
   "primitives":Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),
   "calls":Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
   "static_bytes":OS.get_static_memory_usage(),"camera":str(g.cam.position)}))
 quit()
