extends SceneTree
func _initialize():
 if not OS.get_user_data_dir().contains("/vesper-test-"):
  quit(2)
  return
 change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
 await process_frame
 await process_frame
 var menu=current_scene.get_node("Interface/Menu")
 menu._launch(1,-1)
 for i in 5:await process_frame
 var g=menu.game
 g.screen("")
 g.time=10.
 g.story.shift(Vector3(300.,.07,-5.),0.)
 g.climate.set_conditions(15.,0)
 for view in [["traveler",2.77,1.35,.02],["crown",2.77,1.35,.02],["full",PI,3.92,-.19],["back",-.36,2.81,-.23],["strike",2.43,2.87,-.15],["detail",2.77,1.35,.02]]:
  if view[0]=="crown":
   g.state.stage=13
   g.state.realm="Heliopolis"
   g.story.transfer_crown()
  g.yaw=view[1]
  g.zoom=view[2]
  g.tilt=view[3]
  g.update_cam()
  if view[0]=="strike":g.strike()
  if view[0]=="detail":
   g.you.body.rotation.y=PI
   g.story.until=0.
   g.you.attack=-1.
   g.you.plate.reset()
   g.set_physics_process(false)
   var at=g.you.body.position+Vector3.UP*1.646
   g.cam.position=at+Vector3(0,.04,.54).rotated(Vector3.UP,2.7)
   g.cam.look_at(at)
  for i in 5:await process_frame
  var path=OS.get_environment("XDG_DATA_HOME")+"/"+view[0]+".png"
  print(path," ",g.boom," ",g.you.body.position)
  if root.get_texture().get_image().save_png(path)!=OK:
   quit(1)
   return
 quit()
