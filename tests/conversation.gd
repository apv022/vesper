extends SceneTree
func _initialize():
 var dir=OS.get_environment("XDG_DATA_HOME")
 if not OS.get_user_data_dir().contains("/vesper-test-") or DisplayServer.get_name()=="headless":
  quit(2)
  return
 change_scene_to_file("res://Vesper.tscn")
 await process_frame
 await process_frame
 var g=current_scene
 g.screen("")
 g.time=10.
 g.climate.set_conditions(15.,0)
 for person in ["Sela","Tavi"]:
  var f=g.society.roll[person]
  var angle=.68 if person=="Sela" else -.45
  g.story.shift(f.body.position+Vector3(-.48,.04,.92).rotated(Vector3.UP,angle),angle)
  g.zoom=1.35
  g.tilt=-.14
  g.update_cam()
  for i in 9:await process_frame
  assert(g.target==person)
  g.interact()
  for i in 3:await process_frame
  var rect=g.hud.panel_rect
  var eye=g.cam.unproject_position(f.body.global_position+Vector3.UP*1.67*f.rig.visual.scale.y)
  print(person," eye ",eye," panel ",rect)
  assert(eye.y+18.<rect.position.y)
  if g.mobile:
   for button in g.touch_ui.buttons:
    assert(not rect.intersects(Rect2(button.at-button.extent*.5,button.extent)))
  root.get_texture().get_image().save_png(dir+"/"+person+".png")
  g.screen("")
 quit()
