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
 g.story.shift(Vector3(-10,.07,44),PI)
 g.climate.set_conditions(15.,0)
 g.set_physics_process(false)
 g.hud.hide()
 g.you.rig.hide()
 var seen=[]
 for f in g.society.roll.values():
  var face=""
  for child in f.rig.rig.get_children():
   if str(child.name).begins_with("Face"):face="Face"+child.study
  if face in seen or face.is_empty():continue
  seen.append(face)
  f.body.position=Vector3(-10,0,44)
  f.body.rotation.y=0.
  f.rig.show()
  f.rig.play_clip("Idle")
  f.rig.player.advance(.85)
  for v in [["front",1.15,Vector3(.43,.16,1.67)],["side",1.51,Vector3(.55,.056,.55)],["back",1.28,Vector3(-.51,.15,-1.15)]]:
   var center=f.body.position+Vector3.UP*v[1]*f.rig.visual.scale.y
   g.cam.position=center+v[2]
   g.cam.look_at(center)
   g.cam.fov=51
   for frame in 3:await process_frame
   root.get_texture().get_image().save_png(dir+"/"+face+"-"+v[0]+".png")
  f.rig.hide()
 quit()
