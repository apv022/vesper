extends SceneTree
# Run with a disposable XDG_DATA_HOME, a rendering driver and -- --touch
# for the Android layout. Output is deliberately outside the project.
func _initialize():
 if not OS.get_user_data_dir().contains("/vesper-test-"):
  quit(2)
  return
 var start=Time.get_ticks_msec()
 change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
 await process_frame
 await process_frame
 var g=current_scene
 print("load ms ",Time.get_ticks_msec()-start)
 var mode="touch" if g.mobile else "desk"
 for a in [["rose",.25,20.3,0.],["salt",-258,66,2.30],["ridge",-386,-60,1.29],["town",-300,91,PI],["mill",-306,109,PI],["bell",-344,-111,0.],["hall",550,4,0.],["map",-522,-108,0.],["guard",-654,-108,-.55],["regalia",0,-9,0.],["crown",0,-9,0.]]:
  var y=g.kingdom.height_at(a[1],a[2]) if a[1]<0 else 0.
  g.screen("")
  g.story.shift(Vector3(a[1],y+.04,a[2]),a[3])
  if a[0]=="mill":g.state.water="mill"
  if a[0]=="map":g.story.map_view()
  if a[0]=="guard":
   g.state.stage=13;g.state.charter=4;g.touch_guard=true
  if a[0] in ["regalia","crown"]:
   g.state.charter=9;g.state.realm="Heliopolis";g.touch_guard=false
   g.story.procession();g.story.transfer_crown()
   g.yaw=PI if a[0]=="crown" else 0.;g.zoom=2.15;g.tilt=-.08
  for i in 5:await process_frame
  start=Time.get_ticks_msec()
  for i in 18:await process_frame
  print(a[0]," fps ",18000./(Time.get_ticks_msec()-start)," primitives ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
  root.get_texture().get_image().save_png(OS.get_environment("XDG_DATA_HOME")+"/"+mode+a[0]+".png")
 quit()
