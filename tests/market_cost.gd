extends SceneTree
# Diagnostic switches in a disposable game only. Use realtime.gd for the live comparison.

var dir=OS.get_environment("XDG_DATA_HOME")

func accept():
 for down in [true,false]:
  var e=InputEventKey.new()
  e.keycode=KEY_ENTER
  e.pressed=down
  root.push_input(e,true)

func median(values):
 var sorted=values.duplicate()
 sorted.sort()
 var mid=sorted.size()/2
 return (sorted[mid]+sorted[(sorted.size()-1)/2])*.5

func run():
 seed(137)
 change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
 for i in 4:await process_frame
 var hall=current_scene.get_node("Interface/Menu")
 if hall.latest!=-1 or hall.page!="title" or hall.rows[0].text!="New Game":return false
 accept()
 await process_frame
 if hall.page!="new" or not hall.rows[0].text.begins_with("Slot 1"):return false
 var start=Time.get_ticks_usec()
 accept()
 for i in 20:
  await process_frame
  if hall.page=="play":break
 if hall.page!="play" or hall.archive.slot!=1:return false
 var g=hall.game
 print("Hall to play ms ",(Time.get_ticks_usec()-start)*.001," device ",RenderingServer.get_video_adapter_name(),
  " viewport ",root.size," scale ",root.scaling_3d_scale," time_scale ",Engine.time_scale," physics ",Engine.physics_ticks_per_second)
 g.story.shift(Vector3(0,.1,14.5))
 g.climate.set_conditions(16.,0)
 g.time=8.;g.tilt=-.15
 for i in 10:await process_frame

 var ground=g.kingdom.ground
 var normal=ground.shader
 var flat=Shader.new()
 flat.code="shader_type spatial; void fragment(){ALBEDO=vec3(.7);}"
 for variant in ["live","still","flat","no_city","no_ui","still","live"]:
  g.set_physics_process(variant=="live")
  g.touch_ui.visible=variant!="no_ui"
  g.city.visible=variant!="no_city"
  ground.shader=flat if variant=="flat" else normal
  for i in 5:await process_frame
  var ticks=[]
  var last=Time.get_ticks_usec()
  for i in 20:
   await process_frame
   var now=Time.get_ticks_usec()
   ticks.append((now-last)*.001)
   last=now
  print("MARKET ",variant," ms ",median(ticks)," draws ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," primitives ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
 return true
func _initialize():
 if not OS.get_user_data_dir().contains("/vesper-test-") or dir.is_empty() or DisplayServer.get_name()=="headless" or Engine.time_scale!=1.:
  quit(2)
  return
 for flag in OS.get_cmdline_args():
  if flag.begins_with("--fixed-fps") or flag.begins_with("--time-scale"):
   quit(2)
   return
 for file in ["court1.cfg","vesper-1.cfg","vesper-2.cfg","vesper-3.cfg","hall-settings.cfg"]:
  if FileAccess.file_exists("user://"+file):
   quit(2)
   return
 if await run():
  print("PASS Market isolation")
  quit()
 else:
  push_error("Market probe invalid")
  quit(1)
