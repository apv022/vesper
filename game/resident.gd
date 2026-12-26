extends "res://marketfolk/citizen.gd"
# World motion owns translation and time. Never let a background animation
# advance during a menu or let a fallen resident stand before discharge.
const WEAR=[
 ["Traveler","Priest","Merchant","Guard","Scholar","Mason"],
 ["Mason","Scholar","Noble","Guard","Merchant","Traveler"],
 ["Merchant","Traveler","Priest","Guard","Scholar","Mason"],
 ["Traveler","Noble","Merchant","Guard","Priest","Mason"]]
const LOCAL={"Leda • salt courier":"Traveler","Ner • kiln tender":"Mason","Ari • salvage captain":"Bandit","Sela":"Noble","Bram":"Mason","Tavi":"Merchant","Daro":"Merchant","Giles":"Scholar","Pilot":"Traveler","Olin":"Priest","Miller":"Mason","Porter":"Traveler"}
var state=""
var startle=0.
var last_hit=0.
var recovering=false
var shift=0
var steering:AnimationTree
var last_heading := INF
var head_index := -1
var head_pose := Quaternion.IDENTITY
var facing_lag := 0.
var glance := 0.
var blend_time := 0.
var blend_length := .16
var previous_pose: Array[Quaternion] = []
var previous_hips := Vector3.ZERO

func dress(f):
 shift=absi(f.title.hash())%8
 var suit=WEAR[f.ward][f.job] if f.job>=0 else LOCAL.get(f.title,"Merchant")
 var face=ROLES[shift]
 if f.job==3:face=["Guard","Merchant","Scholar","Priest"][shift%4]
 if f.title=="Sela":face="Noble"
 var gear=suit
 if f.job in [0,1]:gear="None"
 if f.job==5:gear="Traveler"
 # The large buns and sculpted curls need an open crown. Never pair
 # them with the mesh of a closed turban, cap or helmet.
 if face in ["Noble","Traveler","Mason"] and gear not in ["None","Noble"]:
  if f.job==5:face=["Guard","Bandit","Merchant","Priest"][shift%4]
  else:gear="None"
 setup(suit,face,gear,SCALE[ROLES.find(suit)]*(.975+.007*shift))
 player.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
 player.advance(0.)
 head_index=rig.find_bone("Head")
 head_pose=rig.get_bone_pose_rotation(head_index)
 previous_pose.resize(rig.get_bone_count())
 set_process(false)

# The controller turns the capsule toward a visitor or a route. Let the head
# lead while the shoulders follow. Never rotate a guard away from a strike.
func _follow(f,dt,speed):
 var heading:float=f.body.rotation.y
 var delta:=angle_difference(last_heading,heading) if is_finite(last_heading) else 0.
 last_heading=heading
 if f.hp<=0 or f.guard or f.attack>=0 or f.dodge>=0:
  facing_lag=0.
  glance=0.
 else:
  var delay:=lerpf(9.,20.,smoothstep(.05,2.,speed))
  facing_lag=clampf((facing_lag-delta)*exp(-delay*dt),-.32,.32)
  var aim:=clampf(-facing_lag*1.48,-.46,.46)
  glance=lerpf(glance,aim,1.-exp(-34.*dt))
 visual.rotation.y=facing_lag

# The walk blend tree and the authored reaction clips use different players.
# Capture only that boundary, then release the old pose in real seconds.
func _crossing(target:String):
 if state==target or (target!="Walk" and state!="Walk"):return
 blend_length=.065 if target in ["Attack","Dodge","Flinch","Knockdown"] else .145
 blend_time=blend_length
 previous_hips=rig.get_bone_pose_position(0)
 for i in previous_pose.size():previous_pose[i]=rig.get_bone_pose_rotation(i)

func animate(f,dt,speed,near):
 _follow(f,dt,speed)
 rig.set_bone_pose_rotation(head_index,head_pose)
 _advance(f,dt,speed,near)
 if blend_time>0.:
  blend_time=maxf(0.,blend_time-dt)
  var amount:=smoothstep(0.,blend_length,blend_time)
  for i in previous_pose.size():
   rig.set_bone_pose_rotation(i,rig.get_bone_pose_rotation(i).slerp(previous_pose[i],amount))
  rig.set_bone_pose_position(0,rig.get_bone_pose_position(0).lerp(previous_hips,amount))
 head_pose=rig.get_bone_pose_rotation(head_index)
 if absf(glance)>.001:
  rig.set_bone_pose_rotation(head_index,Quaternion(Vector3.UP,glance)*head_pose)

func _advance(f,dt,speed,near):
 if f.hurt>last_hit:startle=.37
 last_hit=f.hurt
 startle=maxf(0.,startle-dt)
 if f.hp>0 and state=="Knockdown":
  recovering=true
  state="Rising"
  player.seek(1.,true)
 if recovering and (not player.is_playing() or speed>.35 or f.attack>=0 or f.hp<=0):recovering=false
 if recovering:
  player.advance(dt)
  return
 var action="Idle"
 var rate=1.
 if f.hp<=0:action="Knockdown"
 elif f.dodge>=0:action="Dodge"
 elif f.guard:action="Guard"
 elif f.attack>=0:action="Attack";rate=1./f.get("swing_time",1.35)
 elif startle>0.:action="Flinch"
 elif f.fear>0.:action="Flee" if speed>.3 else "Look";rate=maxf(.8,speed/3.46)
 elif speed>1.72:action="Run";rate=speed/(2.966*visual.scale.y)
 elif speed>.14:
  var local=f.body.basis.transposed()*f.body.velocity
  var dir=Vector2(local.x,local.z)
  _crossing("Walk")
  steer_walk(dir)
  if not steering:
   steering=visual.get_node("Steering")
   steering.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
  var stride=(.932*absf(dir.y)+.522*absf(dir.x))/maxf(.01,absf(dir.x)+absf(dir.y))
  steering.advance(dt*speed/(stride*visual.scale.y))
  state="Walk"
  return
 elif f.angry:action="Idle"
 elif near:action="Talk" if f.job!=3 else "Look"
 elif f.duty in ["Off duty","Meal break"]:action="Rest"
 elif f.job==0:action="Carry"
 elif f.job==5 and role=="Mason":action="Work"
 elif f.job==2:action="Talk"
 elif f.job in [1,3,4]:action="Look"
 if state!=action:
  _crossing(action)
  play_clip(action)
  state=action
  if action=="Attack":player.seek(f.attack,true)
  elif action in ["Idle","Look","Talk","Rest"]:player.seek(shift*.19,true)
 if action=="Knockdown" and player.current_animation_position>=.96:return
 player.advance(dt*rate)
