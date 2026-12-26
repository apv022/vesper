extends SceneTree

func _initialize():
 if not OS.get_user_data_dir().contains("/vesper-test-"):
  quit(2)
  return
 change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
 await process_frame
 await process_frame
 var g=current_scene
 var facade=g.city.get_node_or_null("Weighhouse")
 var pilot="--rose-pilot" in OS.get_cmdline_user_args()
 if (facade!=null)!=pilot:
  quit(1)
  return
 print("City random state after the build ",g.city.rng.state)
 if not pilot:
  quit()
  return
 var panes=0
 var ranges={"Arcade":78.,"Shutters":43.,"Inlay":22.}
 for mesh in facade.find_children("*","MeshInstance3D",true,false):
  if mesh.visibility_range_end!=ranges.get(mesh.name,-1):
   quit(1)
   return
  for i in mesh.mesh.get_surface_count():
   var m=mesh.get_active_material(i)
   if m==g.city.mats.pane:panes+=1
   print(mesh.name," ",m.resource_name," ",m.resource_path)
 var space=g.get_world_3d().direct_space_state
 var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(-8,1.5,15),Vector3(-11,1.5,15),1))
 if panes!=1 or not hit or absf(hit.position.x+10.33)>.02:
  quit(1)
  return
 print("Weighhouse glass, visibility and wall passed at ",hit.position)
 quit()
