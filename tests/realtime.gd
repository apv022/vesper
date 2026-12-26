extends SceneTree
# Use an empty disposable XDG_DATA_HOME. Never change the game clock, physics
# step or frame limiter. Images are read back only after each timing window.
const SAMPLES=36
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

func sample(g,tag:String,enemy=null):
 var ms=[]
 var draws=[]
 var triangles=[]
 var swings=0
 var hits=0
 var hp=g.you.hp
 var previous_phase=-1.
 var previous=Time.get_ticks_usec()
 var start=g.time
 for i in 600:
  await process_frame
  var now=Time.get_ticks_usec()
  ms.append((now-previous)*.001)
  previous=now
  draws.append(int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
  triangles.append(int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)))
  if enemy!=null:
   if enemy.attack>=0. and previous_phase<0.:swings+=1
   if g.you.hp<hp:hits+=1
   previous_phase=enemy.attack
   hp=g.you.hp
  if ms.size()>=SAMPLES and (enemy==null or (swings>0 and hits>0)):break
  if paused or g.panel!="" or now*1e-6>start_wall+180.:break
 var sorted=ms.duplicate()
 sorted.sort()
 var result={"view":tag,"frames":ms.size(),"median_ms":median(ms),"p95_ms":sorted[ceili(.95*ms.size())-1],
  "median_draws":median(draws),"median_primitives":median(triangles),
  "texture_mib":Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)/1048576.,
  "simulation_seconds":g.time-start,"attacks":swings,"hits":hits,"hp":hp}
 print("RESULT ",JSON.stringify(result))
 print("SAMPLES ",JSON.stringify({"view":tag,"ms":ms,"draws":draws,"primitives":triangles}))
 if paused or g.panel!="" or Engine.time_scale!=1. or ms.size()<SAMPLES or result.median_draws<=0:return false
 if enemy!=null and (swings==0 or hits==0 or hp<=0):return false
 await RenderingServer.frame_post_draw
 return root.get_texture().get_image().save_png(dir+"/"+tag+".png")==OK

var start_wall:=0.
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
 start_wall=Time.get_ticks_usec()*1e-6
 if not await sample(g,"market"):return false

 var b=g.story.brine
 g.screen("")
 g.state.merge({"stage":13,"charter":9,"bow":8,"mute_flash":true},true)
 g.story.sync()
 for name in [b.TITHE,b.GALE]:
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
  f.wait=.3
  start_wall=Time.get_ticks_usec()*1e-6
  if not await sample(g,"tide" if hook else "beacon",f):return false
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
  print("PASS real-time Hall, market, tide and beacon")
  quit()
 else:
  push_error("Real-time sample invalid")
  quit(1)
