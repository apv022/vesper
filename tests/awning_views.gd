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
 for shot in [["opening",0,0,0.,0.],["cloth",-1.4,15.9,.74,.1],["river",1.6,8.2,-.95,.14]]:
  if shot[0]!="opening":
   g.climate.set_conditions(15.,0,1)
   g.story.shift(Vector3(shot[1],.04,shot[2]),shot[3])
   g.tilt=shot[4]
   g.update_cam()
  for i in 6:await process_frame
  if root.get_texture().get_image().save_png(dir+"/"+shot[0]+".png")!=OK:
   quit(1)
   return
  print(shot[0]," ",g.cam.position," ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
 quit()
