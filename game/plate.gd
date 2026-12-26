extends RefCounted
# Manual animation time is driven from the controller, including collision
# slowdown. Pausing the dialogue freezes the exact pose and crossfade.
var model: Node3D
var player: AnimationPlayer
var bones: Skeleton3D
var clip := ""
var impact_age := 1.
var old_hurt := 0.
var phase := 0.
var guard_weight := 0.
var upper := {}
var last_action := -1.

# One skinned renderer. Swapping geometry keeps all animation and cape state.
var lark_renderer: MeshInstance3D
var portrait: ArrayMesh
var distant: ArrayMesh

func _init(body:CharacterBody3D,royal:bool):
 var scene=preload("res://ashcourt/Crimson.glb") if royal else preload("res://ashcourt/Warden.glb")
 var lark=royal and "--lark" in OS.get_cmdline_user_args()
 if lark:
  scene=load("res://lark/Lark.glb")
 model=scene.instantiate()
 body.add_child(model)
 if lark:setup_lark()
 player=model.find_children("*","AnimationPlayer",true,false)[0]
 bones=model.find_children("*","Skeleton3D",true,false)[0]
 player.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
 for name in ["Idle","Walk","Run","Guard"]:
  player.get_animation(name).loop_mode=Animation.LOOP_LINEAR
 # Cache the blade and arms for a moving block, leaving the legs in gait.
 player.play("Guard");player.advance(0.)
 for part in ["ArmL","ArmR","ForearmL","ForearmR","HandL","HandR","Sword"]:
  var id=bones.find_bone(part)
  upper[id]=bones.get_bone_pose_rotation(id)
 reset()

func setup_lark():
 lark_renderer=model.find_children("*","MeshInstance3D",true,false)[0]
 portrait=lark_renderer.mesh
 var other=load("res://lark/LarkFar.glb").instantiate()
 distant=other.find_children("*","MeshInstance3D",true,false)[0].mesh
 other.free()
 for i in portrait.get_surface_count():
  distant.surface_set_material(i,portrait.surface_get_material(i))

func update_lark():
 var viewport=model.get_viewport()
 var camera=viewport.get_camera_3d()
 if not camera:return
 # Use the actual retracted camera, including the over-the-shoulder offset.
 var pivot=model.global_position+Vector3.UP*1.52
 var economy=viewport.scaling_3d_scale<.9
 var threshold=2.55 if economy else 3.35
 # Leave a dead band to prevent oscillation while the player runs.
 threshold+=.16 if lark_renderer.mesh==portrait else -.16
 var desired=distant if camera.global_position.distance_to(pivot)>threshold else portrait
 if lark_renderer.mesh!=desired:lark_renderer.mesh=desired

func reset():
 clear_drape()
 clip="Idle";impact_age=1.;old_hurt=0.;phase=0.;last_action=-1.;guard_weight=0.
 player.stop();player.play(clip);player.advance(0.)

func update(f,dt:float,speed:float):
 if lark_renderer:update_lark()
 clear_drape()
 impact_age+=dt
 if f.hurt>old_hurt:impact_age=0.
 old_hurt=f.hurt
 var name="Idle"
 var rate=1.
 var position=-1.
 if f.hp<=0:name="Death"
 elif f.dodge>=0:
  name="Dodge";position=f.dodge
 elif f.attack>=0:
  name="Attack";position=f.attack
 elif impact_age<.32:
  name="Hit";rate=1.48
 elif not f.body.is_on_floor():
  name="Run";position=.405
 elif speed>.17:
  name="Run" if speed>(1.55 if clip=="Run" else 1.88) else "Walk"
  rate=speed/(2.91 if name=="Run" else .93)
 elif f.guard:name="Guard"
 var moving=name in ["Walk","Run"] and position<0.
 var blend=.045 if name in ["Hit","Attack","Dodge"] else .115
 var restart=position>=0. and position<last_action and name!="Run"
 if name!=clip or restart:
  if restart:player.stop()
  player.play(name,blend)
  if moving:player.seek(phase*player.current_animation_length,true)
  clip=name
 last_action=position
 if position>=0.:
  # Match authored shot phase to game time even for the faster boss phase.
  var span=player.current_animation_length
  var target=position*span
  var gap=target-player.current_animation_position
  if gap<0. or gap>dt*3.:
   player.seek(target,true)
   player.advance(0.)
  else:player.advance(gap)
 elif name!="Death" or player.is_playing():
  player.advance(dt*rate)
 if moving:phase=player.current_animation_position/player.current_animation_length
 guard_weight=move_toward(guard_weight,1. if f.guard and moving else 0.,dt*12.)
 if guard_weight>0. and moving:
  for id in upper:
   bones.set_bone_pose_rotation(id,bones.get_bone_pose_rotation(id).slerp(upper[id],guard_weight))

# Layer inertial offsets over the current baked poses. Restore them
# before the next blend so the spring never accumulates in a bone.
var base_drape={}
func clear_drape():
 for id in base_drape:bones.set_bone_pose_rotation(id,base_drape[id])
 base_drape.clear()

func drape(pitch,hem):
 for label in ["Mantle","Hem"]:
  var id=bones.find_bone(label)
  if id<0:continue
  var q=bones.get_bone_pose_rotation(id)
  base_drape[id]=q
  var bend=pitch*.55 if label=="Mantle" else hem-pitch*.33
  var parent=bones.get_bone_global_pose(bones.get_bone_parent(id)).basis.orthonormalized()
  var offset=Basis.from_euler(Vector3(bend.x*.54,0,bend.y))
  bones.set_bone_pose_rotation(id,(parent.inverse()*offset*parent).get_rotation_quaternion()*q)
