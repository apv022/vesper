extends SceneTree
# Fixed 15 Hz renders. Physics stays at project settings. Use a fresh slot.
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
 hall._launch(1,-1)
 for i in 5:await process_frame
 var g=hall.game
 var b=g.story.brine
 g.screen("")
 g.state.merge({"stage":13,"charter":9,"bow":8,"mute_flash":true},true)
 g.story.sync()
 for name in [b.TITHE,b.GALE]:
  var f=b.foes[name]
  var hook=name==b.TITHE
  var tag="tide" if hook else "beacon"
  g.state.brine=4 if hook else 8
  f.rig.recovery=0.;f.wait=.3;f.attack=-1.;f.hurt=0.
  f.body.position=f.home;f.body.rotation.y=PI
  f.body.velocity=Vector3.ZERO
  b.charge=100.
  g.story.shift(f.home+Vector3(0,0,-1.59),PI)
  g.you.hp=100;g.you.energy=100
  g.climate.set_conditions(15.25,0)
  g.zoom=3.92;g.time=20;g.tilt=-.14
  g.story.until=0.;g.ttl=0.
  var sample=0
  var elapsed=[]
  var calls=[]
  var prim=[]
  var last=Time.get_ticks_usec()
  for i in 40:
   await process_frame
   var now=Time.get_ticks_usec()
   if f.attack>=0.:
    elapsed.append((now-last)*.001)
    calls.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
    prim.append(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
   if sample<4 and f.attack>=[.24,f.rig.cue-.09,f.rig.cue,.8][sample]:
    await RenderingServer.frame_post_draw
    print(tag," frame ",sample," phase ",f.attack," hp ",g.you.hp," ",g.hud.state.get("prompt",""))
    if root.get_texture().get_image().save_png(dir+"/"+tag+str(sample)+".png")!=OK:
     quit(1)
     return
    sample+=1
   last=Time.get_ticks_usec()
   if sample==4 and f.attack<0.:break
  if sample!=4 or elapsed.is_empty():
   quit(1)
   return
  calls.sort();prim.sort();elapsed.sort()
  var n=elapsed.size()/2
  print(tag," frames ",elapsed.size()," median ms ",elapsed[n]," calls ",calls[n]," primitives ",prim[n]," final hp ",g.you.hp)
 quit()
