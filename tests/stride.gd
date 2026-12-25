extends SceneTree

# Ground-relative foot travel during stance on a flat, unobstructed road.
# Run identically against the old and the new main scene to catch skating.
func _initialize():
 if not OS.get_user_data_dir().contains("/vesper-test-"):
  quit(2)
  return
 change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
 await process_frame
 await process_frame
 var g=current_scene
 var actor=g.you
 var leg=actor.rig.find_child("ShinL",true,false)
 for running in [false,true]:
  g.story.shift(Vector3(-10,.07,44),PI)
  g.touch_move=Vector3.FORWARD
  g.touch_run=running
  var last=Vector3.ZERO
  var slip=[]
  var worst=0.
  for frame in 330:
   await physics_frame
   var heel=leg.to_global(Vector3(0,-.51,-.09))
   var toe=leg.to_global(Vector3(0,-.51,.2))
   var phase=fposmod(actor.stride,TAU)
   if frame>45 and phase>.48 and phase<2.52:
    worst=maxf(worst,-minf(heel.y,toe.y))
    var delta=heel-last
    slip.append(Vector2(delta.x,delta.z).length()*60.)
   last=heel
  slip.sort()
  print("sprint ",running," samples ",slip.size()," median sliding m/s ",slip[slip.size()/2]," max penetration m ",worst)
 quit()
