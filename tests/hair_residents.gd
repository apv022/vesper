extends SceneTree
func _initialize():
 var dir=OS.get_environment("XDG_DATA_HOME")
 if not OS.get_user_data_dir().contains("/vesper-test-"):
  quit(2)
  return
 change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
 await process_frame
 await process_frame
 var g=current_scene
 g.story.shift(Vector3(-10,.07,44),PI)
 g.climate.set_conditions(15.,0)
 g.set_physics_process(false);g.hud.hide();g.you.rig.hide()
 var seen=[]
 for f in g.society.roll.values():
  var face=""
  for child in f.rig.rig.get_children():
   if str(child.name).begins_with("Face"):face=child.name
  if face in seen or f.job==3:continue
  seen.append(face)
  f.body.position=Vector3(-10,0,44);f.body.rotation.y=0.
  f.rig.show()
  var center=f.body.position+Vector3.UP*1.721*f.rig.visual.scale.y
  g.cam.position=center+Vector3(.29,.19,-.39)
  g.cam.look_at(center);g.cam.fov=42
  for frame in 3:await process_frame
  root.get_texture().get_image().save_png(dir+"/"+face+".png")
  f.rig.hide()
 quit()
