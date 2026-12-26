extends SceneTree

func enter():
 for state in [true,false]:
  var key=InputEventKey.new()
  key.keycode=KEY_ENTER
  key.pressed=state
  root.push_input(key,true)

func _initialize():
 var dir=OS.get_environment("XDG_DATA_HOME")
 if not OS.get_user_data_dir().contains("/vesper-test-") or DisplayServer.get_name()=="headless" or FileAccess.file_exists("user://vesper-1.cfg"):
  quit(2)
  return
 seed(137)
 change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
 for i in 4:await process_frame
 var menu=current_scene.get_node("Interface/Menu")
 for page in ["title","new"]:
  if menu.page!=page:
   push_error("Expected "+page+", got "+menu.page)
   quit(1)
   return
  menu._select(0)
  enter()
  for i in 8:await process_frame
 if menu.page!="play":
  quit(1)
  return
 var g=menu.game
 print("CAMERA ",root.size," scale ",root.scaling_3d_scale)
 for shot in [["opening",0,0,0.,0.],["weighhouse",-6.5,17.8,1.16,.13],["street",6.3,14.,-1.5,.13],["gate",1.,-9.,-.27,.18]]:
  if shot[0]!="opening":
   g.climate.set_conditions(15.,0,1)
   g.story.shift(Vector3(shot[1],.04,shot[2]),shot[3])
   g.tilt=shot[4]
   g.update_cam()
  for i in 6:await process_frame
  if root.get_texture().get_image().save_png(dir+"/"+shot[0]+".png")!=OK:
   quit(1)
   return
  for i in 3:await process_frame
  var ticks=Time.get_ticks_usec()
  var times=[]
  for i in 12:
   await process_frame
   var end=Time.get_ticks_usec()
   times.append((end-ticks)/1000.)
   ticks=end
  print("SAMPLE ",JSON.stringify({"view":shot[0],"camera":str(g.cam.position),"frames_ms":times,
   "primitives":Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),
   "calls":Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
   "texture":Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)}))
 quit()
