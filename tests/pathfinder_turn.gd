extends SceneTree
# Matched 3 s turn and halt. Run at 12 Hz with a disposable profile.
func _initialize():
 if not OS.get_user_data_dir().contains("/vesper-test-"):
  quit(2)
  return
 change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
 await process_frame
 await process_frame
 var g=current_scene
 g.screen("")
 g.time=10.
 g.story.shift(Vector3(-10,.07,43),PI)
 g.climate.set_conditions(15.,0)
 g.zoom=3.25
 g.tilt=-.16
 g.update_cam()
 g.touch_run=true
 var tag="pathfinder" if "--pathfinder" in OS.get_cmdline_user_args() else "traveler"
 for i in 36:
  match i:
   3:g.touch_move=Vector3.FORWARD
   12:g.touch_move=Vector3.RIGHT
   17:g.touch_move=Vector3.LEFT
   23:g.touch_move=Vector3.ZERO
   27:g.strike()
  await process_frame
  var path=OS.get_environment("XDG_DATA_HOME")+"/%s%02d.png"%[tag,i]
  if root.get_texture().get_image().save_png(path)!=OK:
   quit(1)
   return
 print("Recorded ",tag," 36 frames")
 quit()
