extends SceneTree
func _initialize():
 if not OS.get_user_data_dir().contains("/vesper-test-"):
  push_error("Run through tests/run.sh for an isolated save.")
  quit(2)
  return
 change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
 await process_frame
 await process_frame
 var g=current_scene
 var t=g.time
 var network=g.kingdom.South.ROAD if "south" in OS.get_cmdline_user_args() else g.kingdom.West.ROUTES
 for route in network:
  if route==g.kingdom.West.ROUTES[6]:print("iron approach")
  var v=route[0]
  g.story.shift(Vector3(v.x,g.kingdom.height_at(v.x,v.y)+.08,v.y))
  for p in route.slice(1):
   var end=g.time+55
   while true:
    var at=g.you.body.position
    var dir=Vector3(p.x-at.x,0,p.y-at.z)
    if dir.length()<1.32:break
    if g.time>end:
     print("stuck ",at," to ",p)
     quit(1)
     return
    g.touch_run=true
    g.touch_move=dir.normalized()
    await physics_frame
  print("route ",route[-1]," at ",g.time)
 quit()
