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
 var hits={}
 var depth=0.
 var shoal=null
 for z in range(200,254):
  for x in range(-765,-694):
   var ray=PhysicsRayQueryParameters3D.create(Vector3(x,40,z),Vector3(x,-1,z),1)
   var result=world.intersect_ray(ray)
   if result and result.collider.is_in_group("headland"):
    hits[result.collider]=true
    continue
   if x< -700 and z>209 and z<244:
    var h=g.kingdom.height_at(x,z)
    depth=maxf(depth,g.kingdom.cove.TIDE-h)
    if shoal==null and h<1.36 and absf(x+724)<4 and absf(z-227)<4:
     shoal=Vector3(x,h+.15,z)
 print("Collision shells hit ",hits.size(),", max sampled depth ",depth)
 if hits.size()!=9 or depth>.82 or shoal==null:
  quit(1)
  return
 g.story.shift(shoal)
 for j in 60:await physics_frame
 print("Player feet on bed ",g.you.body.position)
 if not g.you.body.is_on_floor() or g.you.body.position.y>g.kingdom.cove.TIDE-.35:
  quit(1)
  return
 var start=g.story.brine.at(1,-17,-4)
 g.story.shift(start)
 for j in 210:
  g.touch_move=Vector3.LEFT
  await physics_frame
 print("Waded west from ",start," to ",g.you.body.position)
 if g.you.body.position.x> -703 or g.you.body.position.y>=g.kingdom.cove.TIDE:
  quit(1)
  return
 quit()
