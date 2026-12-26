extends "res://breakwater/champion.gd"
# One physics clock drives both the visible weapon and its active volume.
var cue=0.
var reach=0.
var thickness=0.
var spent=false
var blade=-1
var old_tip=Vector3.ZERO
var tip=Vector3.ZERO
var grip=Vector3.ZERO
var clip="Idle"
var recovery=0.
var interrupted=false
var phase=-1.

func equip(f,role,helmet=""):
 f.rig.free()
 f.rig=self
 f.duelist=true
 f.body.add_child(self)
 setup(role,helmet)
 var hook=role=="Tide"
 cue=.55 if hook else .58
 reach=.933 if hook else 1.365
 thickness=.24 if hook else .127
 blade=rig.find_bone("Sword")
 player.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
 player.advance(0.)
 var shape=f.body.get_child(0)
 shape.shape.radius=.49 if hook else .425
 shape.shape.height=2.14 if hook else 2.23
 shape.position.y=shape.shape.height*.5

func swing(f,prev,dt):
 if prev==0. or clip!=signature:
  clip=signature;spent=false;recovery=0.;interrupted=false
  player.speed_scale=1.
  perform(clip,player.get_animation(clip).length/f.swing_time)
 player.advance(dt)
 phase=f.attack
 var tr=rig.global_transform*rig.get_bone_global_pose(blade)
 old_tip=tip;grip=tr.origin
 tip=tr*Vector3(0,0,reach)
 if prev==0.:old_tip=tip

func contact_open():
 return not spent and phase>=cue and phase<=cue+.095

func crosses(target):
 if not contact_open():return false
 var at=target.body.position
 var feet=at+Vector3.UP*.32
 var head=at+Vector3.UP*1.45
 # Shaft plus swept end cap. A sidestep outside the spear lane misses.
 for segment in [[grip,tip],[old_tip,tip]]:
  var pair=Geometry3D.get_closest_points_between_segments(segment[0],segment[1],feet,head)
  if pair[0].distance_to(pair[1])<.32+thickness:
   var ray=PhysicsRayQueryParameters3D.create(global_position+Vector3.UP*1.35,pair[1],1)
   if not get_world_3d().direct_space_state.intersect_ray(ray).is_empty():return false
   spent=true
   return true
 return false

func stagger(f,parried):
 f.attack=-1.;spent=true;interrupted=true
 recovery=.7 if parried else .9
 f.wait=maxf(f.wait,recovery)
 clip="GuardBreak" if parried else "Stagger"
 player.speed_scale=1.
 perform(clip)

func animate(f,dt,speed):
 if f.attack>=0 and f.hp>0:return
 var next="Idle"
 var rate=1.
 if f.hp<=0:next="Death"
 elif recovery>0:
  recovery-=dt
  player.advance(dt)
  return
 elif speed>(.10 if clip in ["Walk","Run"] else .18):
  # Keep gait phase through a stride, including brief deceleration at contact.
  next="Run" if speed>(1.66 if clip=="Run" else 2.05) else "Walk"
  rate=speed/(visual.scale.x*(2.966 if next=="Run" else .932))
 elif f.wait<=0 and f.body.position.distance_squared_to(f.home)<.16:next="Guard"
 if next!=clip:
  clip=next
  perform(next)
 if player.is_playing():
  player.speed_scale=rate
  player.advance(dt)
