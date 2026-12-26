extends SceneTree

func _initialize():
 if not OS.get_user_data_dir().contains("/vesper-test-") or "--coast-pilot" not in OS.get_cmdline_user_args():
  quit(2)
  return
 change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
 await process_frame
 await process_frame
 var g=current_scene
 var world=g.get_world_3d().direct_space_state
 var hulls=get_nodes_in_group("wreck_hulls")
 if hulls.size()!=2:
  quit(1)
  return
 for body in hulls:
  var frame=body.global_transform
  for row in [[Vector3(-4,1,0),Vector3(-.5,1,0)],[Vector3(0,3,1.9),Vector3(0,-.5,1.9)],[Vector3(2,3,0),Vector3(-2,3,0)]]:
   var hit=world.intersect_ray(PhysicsRayQueryParameters3D.create(frame*row[0],frame*row[1],1))
   print("Hull ",frame.origin," probe ",row[0]," hit ",hit.get("position"))
   if hit.get("collider")!=body:
    quit(1)
    return
 var quest=g.story.brine
 for cargo in ["","fleet","safe"]:
  g.state.cargo=cargo
  quest.sync()
  if quest.mast.visible!=(cargo!="") or quest.mast.material_override!=(g.city.mats.sea if cargo=="fleet" else g.city.mats.wine):
   quit(1)
   return
 print("Both hulls, decks, masts and three ownership states passed")
 quit()
