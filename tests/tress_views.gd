extends SceneTree
# Opening campaign with a temporary profile. Use a fixed 15 Hz capture clock.
func _initialize():
 if not OS.get_user_data_dir().contains("/vesper-test-") or "--pathfinder" not in OS.get_cmdline_user_args():
  quit(2)
  return
 change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
 await process_frame
 await process_frame
 var g=current_scene
 g.screen("")
 g.time=10.
 g.story.shift(Vector3(.25,.04,20.3),0.)
 g.climate.set_conditions(15.,0)
 var out=OS.get_environment("XDG_DATA_HOME")+"/"
 if "--film" in OS.get_cmdline_user_args():
  g.story.shift(Vector3(-10,.07,43),PI)
  g.zoom=1.46
  g.tilt=-.035
  g.update_cam()
  g.touch_run=true
  for i in 54:
   match i:
    3:g.touch_move=Vector3.FORWARD
    15:g.touch_move=Vector3.RIGHT
    23:g.touch_move=Vector3.FORWARD
    30:g.touch_move=Vector3.LEFT
    36:g.touch_move=Vector3.FORWARD
    42:g.touch_move=Vector3.ZERO
   await process_frame
   if root.get_texture().get_image().save_png(out+"%02d.png"%i)!=OK:
    quit(1)
    return
  print("Recorded 54 frames")
 else:
  for v in [["front",2.77,1.35,.02],["street",0.,3.92,-.21],["back",-.54,1.35,.02],["detail",2.77,1.35,.02]]:
   g.yaw=v[1];g.zoom=v[2];g.tilt=v[3]
   g.update_cam()
   if v[0]=="detail":
    g.set_physics_process(false)
    var at=g.you.body.position+Vector3.UP*1.65
    g.cam.position=at+Vector3(0,.04,.54).rotated(Vector3.UP,2.7)
    g.cam.look_at(at)
   for i in 5:await process_frame
   var p=g.you.rig.get_node("Pathfinder")
   print(v[0]," close ",p.display.mesh==p.close)
   root.get_texture().get_image().save_png(out+v[0]+".png")
 quit()
