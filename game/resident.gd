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
 set_process(false)

func animate(f,dt,speed,near):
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
  play_clip(action)
  state=action
  if action=="Attack":player.seek(f.attack,true)
  elif action in ["Idle","Look","Talk","Rest"]:player.seek(shift*.19,true)
 if action=="Knockdown" and player.current_animation_position>=.96:return
 player.advance(dt*rate)
