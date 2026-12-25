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
 g.yaw=PI;g.zoom=1.36;g.tilt=-.23
 g.time=10.
 if "circlet" in OS.get_cmdline_user_args():
  g.state.traveller=true;g.state.stage=13;g.state.realm="Heliopolis"
  g.story.transfer_crown()
 for i in 6:await process_frame
 root.get_texture().get_image().save_png(dir+"/play.png")
 g.set_physics_process(false);g.hud.hide()
 g.you.body.rotation.y=0.
 var center=g.you.rig.find_child("Head",true,false).global_position+Vector3.UP*.126
 for index in 5:
  var offset=[Vector3(0,.18,-.48),Vector3(.39,.12,-.3),Vector3(0,.54,-.03),Vector3(-.43,.08,.25),Vector3(0,0,.54)][index]
  g.cam.position=center+offset
  g.cam.look_at(center)
  g.cam.fov=43.
  for frame in 2:await process_frame
  root.get_texture().get_image().save_png(dir+"/angle%d.png"%index)
 quit()
