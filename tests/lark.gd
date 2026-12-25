extends SceneTree

func _initialize():
 call_deferred("verify")

func verify():
 var rigs=[]
 var players=[]
 for scene in [preload("res://ashcourt/Crimson.glb"),preload("res://lark/Lark.glb")]:
  var model=scene.instantiate()
  root.add_child(model)
  rigs.append(model.find_children("*","Skeleton3D",true,false)[0])
  players.append(model.find_children("*","AnimationPlayer",true,false)[0])
 var original=rigs[0]
 var pilot=rigs[1]
 var ids=[]
 var bind_error=0.
 var motion_error=0.
 assert(original.get_bone_count()==18 and pilot.get_bone_count()==18)
 for i in 18:
  var id=pilot.find_bone(original.get_bone_name(i))
  assert(id>=0)
  ids.append(id)
  var a=original.get_bone_global_rest(i)
  var b=pilot.get_bone_global_rest(id)
  assert(a.basis.is_equal_approx(b.basis))
  bind_error=maxf(bind_error,a.origin.distance_to(b.origin))
 for clip in ["Idle","Attack","Death","Walk","Run","Guard","Hit","Dodge"]:
  for player in players:
   assert(player.has_animation(clip))
   player.play(clip)
   player.advance(0.)
  for i in 61:
   for player in players:
    player.seek(player.current_animation_length*i/60.,true)
   for j in 18:
    var a=original.get_bone_global_pose(j)
    var b=pilot.get_bone_global_pose(ids[j])
    assert(b.is_finite())
    motion_error=maxf(motion_error,a.origin.distance_to(b.origin))
 print("Maximum rest error ",bind_error," m, maximum motion error ",motion_error," m")
 quit(int(bind_error>.0001 or motion_error>.02))
