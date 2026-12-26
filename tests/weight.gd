extends SceneTree
# Staged camera, unmodified controller acceleration, gait and strike clocks.
func _initialize():
 if not OS.get_user_data_dir().contains("/vesper-test-"):
  quit(2)
  return
 change_scene_to_file("res://Vesper.tscn")
 await process_frame
 await process_frame
 var g=current_scene
 g.time=10.
 g.climate.set_conditions(15.3,0,1)
 g.story.shift(Vector3(-10,.08,44),PI/2.)
 g.you.body.rotation.y=PI
 g.zoom=2.85
 g.tilt=-.17
 var previous=-1.
 var strike_frames=0
 var dir=OS.get_environment("XDG_DATA_HOME")
 for frame in 60:
  match frame:
   0:g.touch_move=Vector3.RIGHT
   17:g.touch_run=true
   31:g.touch_move=Vector3.ZERO;g.touch_run=false
   39:g.strike()
  await process_frame
  if g.you.attack>=0.:
   if g.you.attack<previous:
    quit(1)
    return
   previous=g.you.attack
   strike_frames+=1
  if DisplayServer.get_name()!="headless":
   if root.get_texture().get_image().save_png(dir+"/%03d.png"%frame)!=OK:
    quit(1)
    return
 print("Strike frames at 24 fps ",strike_frames)
 quit(0 if strike_frames in [15,16] else 1)
