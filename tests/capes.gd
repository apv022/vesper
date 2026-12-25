extends SceneTree
# Compare the cloth response in a matched pair of sprints.
func _initialize():
 var dir=OS.get_environment("XDG_DATA_HOME")
 if not OS.get_user_data_dir().contains("/vesper-test-"):
  quit(2)
  return
 change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
 await process_frame
 await process_frame
 var g=current_scene
 g.climate.set_conditions(14.,0)
 g.time=8
 g.zoom=2.92
 var failures=0
 for suit in 2:
  if suit:
   g.state.stage=13;g.state.realm="Heliopolis"
   g.story.transfer_crown()
  g.story.shift(Vector3(-10,.07,43),PI)
  g.you.body.rotation.y=0.
  g.touch_move=Vector3.ZERO
  g.touch_run=true
  g.tilt=-.14
  var lift=0.
  var lateral=0.
  var lag=0.
  for i in 112:
   match i:
    10:g.touch_move=Vector3.FORWARD
    33:g.touch_move=Vector3(.78,0,-.625)
    44:g.touch_move=Vector3(-.73,0,-.68)
    54:g.touch_move=Vector3.FORWARD
    67:g.touch_move=Vector3.ZERO
   await process_frame
   lift=maxf(lift,g.mantle.hem.x)
   lateral=maxf(lateral,absf(g.mantle.hem.y))
   lag=maxf(lag,g.mantle.hem.distance_to(g.mantle.pitch))
   if DisplayServer.get_name()!="headless":
    root.get_texture().get_image().save_png(dir+"/%04d.png"%(i+suit*112))
  print(suit," lift ",lift," lateral ",lateral," lag ",lag," settled ",g.mantle.hem)
  if lift<.16 or lateral<.11 or lag<.05 or g.mantle.hem.length()>.105:failures+=1
 quit(failures)
