extends SceneTree
# Side by side, same source body, same clock, idle clip, and daylight.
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
 g.story.shift(Vector3(0,.08,14.5))
 g.climate.set_conditions(15.,0)
 g.set_physics_process(false)
 g.hud.hide()
 g.you.rig.hide()
 g.time=2.91
 for f in g.society.roll.values():f.rig.hide()
 for names in [["Tavi","Olin"],["Sela","Yali • dyer"],["Captain Rull","Palace sentry"]]:
  var pair=[g.society.roll[names[0]],g.society.roll[names[1]]]
  for f in pair:
   f.rig.show()
   f.body.rotation.y=.12
   f.rig.play_clip("Idle")
   f.rig.player.advance(.61)
  for angle in [.12,1.21]:
   var close=true
   for f in pair:f.body.rotation.y=angle
   var half=.142 if close else .51
   for i in 2:
    var f=pair[i]
    var y=1.656*(1.-f.rig.visual.scale.y) if close else 0.
    f.body.position=Vector3(half*(2*i-1),y,14.5)
   var center=Vector3(0,1.65 if close else 1.,14.5)
   g.cam.position=center+Vector3(0.,.013,.63 if close else 2.5)
   g.cam.look_at(center)
   g.cam.fov=42. if close else 48.
   for i in 3:await process_frame
   var path=dir+"/"+names[0]+("-front.png" if angle<1. else "-side.png")
   print(path)
   root.get_texture().get_image().save_png(path)
  for f in pair:f.rig.hide()
 quit()
