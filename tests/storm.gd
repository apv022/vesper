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

 var b=g.story.brine
 g.screen("")
 g.state.merge({"stage":13,"charter":9,"bow":8,"mute_flash":true},true)
 g.story.sync()
 for name in [b.GALE]:
  var f=b.foes[name]
  var hook=name==b.TITHE
  g.state.brine=4 if hook else 8
  f.rig.recovery=0.;f.wait=10.;f.attack=-1.;f.hurt=0.
  f.body.position=f.home;f.body.rotation.y=PI
  f.body.velocity=Vector3.ZERO
  b.charge=100.
  g.story.shift(f.home+Vector3(0,0,-1.59),PI)
  g.you.hp=100;g.you.energy=100
  g.climate.set_conditions(15.25,0)
  g.zoom=3.92;g.time=20.;g.tilt=-.14
  g.story.until=0.;g.ttl=0.
  # Let the camera settle before releasing the live attacker.
  for i in 8:await process_frame
  print("Sun shadow ",g.sun_key.shadow_enabled," scale ",root.scaling_3d_scale)
  var ground=g.kingdom.ground
  var normal=ground.shader
  var flat=Shader.new()
  flat.code="shader_type spatial; void fragment(){ALBEDO=vec3(.7);}"
  var panels=[]
  var columns=[]
  for obj in g.city.get_children():
   if obj is MeshInstance3D and obj.material_override is ShaderMaterial and "thoth/fresco" in obj.material_override.shader.resource_path:panels.append(obj)
   if obj is MultiMeshInstance3D and obj.multimesh.mesh in [g.city.shapes.get("saltReed"),g.city.shapes.get("saltLow")]:columns.append(obj)
  print("Reliefs ",panels.size()," columns ",columns.size())
  if panels.size()!=1 or columns.size()!=1:return false
  g.climate.set_process(false)
  g.you.hp=1000;f.wait=.1
  for variant in ["live","still","flat","no_fog","no_touch","no_stamps","no_paint","no_columns","no_actors","still","live"]:
   g.set_physics_process(variant=="live")
   g.touch_ui.visible=variant!="no_touch"
   g.touch_ui.stamps.visible=variant!="no_stamps"
   g.env.fog_enabled=variant!="no_fog"
   ground.shader=flat if variant=="flat" else normal
   for obj in panels:obj.visible=variant!="no_paint"
   for obj in columns:obj.visible=variant!="no_columns"
   g.you.body.visible=variant!="no_actors"
   f.body.visible=g.you.body.visible
   for i in 5:await process_frame
   var ticks=[]
   var last=Time.get_ticks_usec()
   for i in 20:
    await process_frame
    var now=Time.get_ticks_usec()
    ticks.append((now-last)*.001)
    last=now
   print("STORM ",variant," ms ",median(ticks)," draws ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," primitives ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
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
  print("PASS Storm Keep isolation")
  quit()
 else:
  push_error("Storm Keep probe invalid")
  quit(1)
