extends SceneTree
# Fixed 24 Hz renders of real controller movement and contact. Locations,
# initial health and stage of day are staged for matching camera comparisons.
func _initialize():
 var folder=OS.get_environment("XDG_DATA_HOME")
 if not OS.get_user_data_dir().contains("/vesper-test-"):
  quit(2)
  return
 change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
 await process_frame
 await process_frame
 var g=current_scene
 g.climate.set_conditions(14.,0)
 g.time=5
 g.story.shift(Vector3(-10,.08,43),PI)
 g.zoom=3.3
 var foe=g.story.people["Reed patrol"]
 if "plate" in OS.get_cmdline_user_args():g.armour(g.you,true)
 var hits=0
 var hp=foe.hp
 for i in 288:
  match i:
   0:g.touch_move=Vector3.FORWARD*.62
   25:g.touch_move=Vector3.FORWARD;g.touch_run=true
   48:g.touch_move=Vector3(-.38,0,-.92)
   56:g.touch_move=Vector3(.42,0,-.89)
   63:g.touch_move=Vector3.FORWARD
   69:g.roll()
   84:g.touch_move=Vector3.ZERO;g.touch_run=false
   94:g.strike()
   118:
    g.story.shift(Vector3(-132,.08,68),.22)
    g.zoom=3.28
    g.touch_guard=true
   170:g.touch_guard=false;g.strike()
   194:g.strike()
   221:g.strike()
   246:
    # Allow a different sentry to land the fatal hit and test recovery.
    g.story.shift(Vector3(-153,.06,20),0.)
    g.you.hp=10
  await process_frame
  if foe.hp!=hp:
   hits+=1;hp=foe.hp
  if i%6==0:print(i," hp ",g.you.hp," foe ",hp," move ",g.you.body.velocity," stamina ",g.you.energy)
  if DisplayServer.get_name()!="headless":
   root.get_texture().get_image().save_png(folder+"/%04d.png"%i)
 print("hits ",hits," recovery ",g.you.body.position)
 quit()
