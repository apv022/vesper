extends SceneTree

func _initialize():
 var dir=OS.get_environment("XDG_DATA_HOME")
 if not OS.get_user_data_dir().contains("/vesper-test-"):
  quit(2)
  return
 change_scene_to_file("res://Vesper.tscn")
 await process_frame
 await process_frame
 var g=current_scene
 g.screen("")
 g.time=10.
 g.climate.set_conditions(15.,0)
 g.story.shift(Vector3(0,.1,14.5))
 g.zoom=3.92
 g.tilt=-.16
 g.update_cam()
 Input.action_press("ui_up")
 Input.parse_input_event(key_event(true))
 for i in 23:await process_frame
 print("Walk ",g.you.body.position)
 root.get_texture().get_image().save_png(dir+"/walk.png")
 Input.parse_input_event(key_event(false))
 Input.action_release("ui_up")
 for person in ["Sela","Tavi","Bram","Olin"]:
  var f=g.society.roll[person]
  var angle={"Sela":.68,"Tavi":-.45}.get(person,f.body.rotation.y)
  g.story.shift(f.body.position+Vector3(-.48,.04,.92).rotated(Vector3.UP,angle),angle)
  g.zoom=1.35
  g.tilt=-.14
  g.update_cam()
  for i in 9:await process_frame
  print("Target ",g.target," vs ",person," at ",g.cam.position.distance_to(f.body.position+Vector3.UP*1.35))
  root.get_texture().get_image().save_png(dir+"/"+person+".png")
  if person in ["Sela","Tavi"]:
   assert(g.target==person)
   g.interact()
   await process_frame
   await process_frame
   root.get_texture().get_image().save_png(dir+"/"+person+"Talk.png")
   g.screen("")
  g.set_physics_process(false)
  g.cam.position=f.body.position+Vector3.UP*1.72*f.rig.visual.scale.y+Vector3(0,0,.57).rotated(Vector3.UP,f.body.rotation.y+.22)
  g.cam.look_at(f.body.position+Vector3.UP*1.62*f.rig.visual.scale.y)
  for i in 3:await process_frame
  root.get_texture().get_image().save_png(dir+"/"+person+"Close.png")
  g.set_physics_process(true)
 quit()

func key_event(pressed):
 var key=InputEventKey.new()
 key.physical_keycode=KEY_W
 key.keycode=KEY_W
 key.pressed=pressed
 return key
