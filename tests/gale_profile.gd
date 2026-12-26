extends SceneTree
func _initialize():
 if not OS.get_user_data_dir().contains("/vesper-test-"):
  quit(2)
  return
 change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
 for i in 4:await process_frame
 var hall=current_scene.get_node("Interface/Menu")
 if hall.latest!=-1:
  quit(2)
  return
 hall._launch(1,-1)
 for i in 9:await process_frame
 var g=hall.game
 var b=g.story.brine
 g.screen("")
 g.state.merge({"stage":13,"charter":9,"bow":8,"mute_flash":true,"brine":8},true)
 g.story.sync()
 var f=b.foes[b.GALE]
 g.story.shift(f.home+Vector3(0,.05,-1.75),PI)
 g.climate.set_conditions(15.25,0)
 print("At Gale ",g.you.body.position," foe ",f.home," saved ",g.write_save())
 quit()
