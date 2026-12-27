extends RefCounted
# Only adult residents on the roll are eligible. Story combatants keep
# their original lethal/duel rules. Time in the infirmary uses the sun.
const West=preload("res://marches.gd")
const WARDS=["Rose Watch","Ford guild","Choir guild","Weir guild"]
const JOBS=["porter","lamplighter","hawker","watch","scribe","carrier"]
const PEOPLE=[
 ["Ada","Nox","Erin","Ren","Bata","Ors"],
 ["Kelm","Mera","Fenn","Ira","Jori","Ask"],
 ["Pell","Wren","Yor","Fara","Aster","Lio"],
 ["Ruth","Tern","Hale","Zin","Gale","Dun"]]
const LINES=[
 "“Count twice at the scales. A wet sack cheats both of us.”",
 "“The night watch pays for oil by the inch of wick.”",
 "“My sister keeps a stall under the blue lamps. Ask for seed.”",
 "“Steel stays sheathed here. We remember faces.”",
 "“I enter a name for every bed they fill at the infirmary.”",
 "“Follow the banners uphill. The road bends before the bell.”"]
var g
var school=preload("res://watch_school.gd").new()
var night=preload("res://night_book.gd").new()
var silver=preload("res://false_weight.gd").new()
var roll={}
var armed=false
var selected=""
var pulse=0.
var s:
 get:return g.state

func build(game):
 g=game
 for f in g.cast:
  # These three contacts retain campaign dialogue, immunity and save rules.
  # Only registered citizens get a ward and participate in the watch system.
  if f.title in ["Ilan • innkeeper","Nefra • keeper of ink","Teren • glassblower"] and "--classic-folk" not in OS.get_cmdline_user_args():
   f.merge({"host":true,"job":-1,"angry":false,"fear":0.,"duty":""})
   dress(f)
   continue
  if f.title in ["Lieutenant Vey","Captain Rull","Watchman","Bridge guard","Palace sentry","Sela","Olin","Bram","Giles","Daro","Porter","Miller","Pilot","Tavi"]:
   register(f,0,3 if f.role=="Guard" else -1)
  for i in 3:
   if f.title==g.story.markets.MERCHANTS[i] or f.title==g.story.compact.TOWNS[i]+" porter":register(f,i+1,-1)
 for w in 4:
  var v=Vector2(0,8) if w==0 else West.TOWNS[w-1]
  var mid=Vector3(v.x,West.grade(v.x)+.05,v.y)
  for j in 6:
   var side=1 if j%2 else -1
   var lane=(j/2+1)*(.65 if w==0 else 1.06)*side
   var a=mid+Vector3(lane,0,-4.9+j*1.91)
   var b=mid+Vector3(lane,0,5.8*side)
   var f=g.actor(["Citizen","Witch","Citizen","Guard","Witch","Citizen"][j],a,PEOPLE[w][j]+" • "+JOBS[j],PI if side>0 else 0.)
   f.route=[a,b,mid+Vector3(lane,0,-5.4*side)]
   register(f,w,j)
 var coast=g.story.brine
 for row in [[coast.COURIER,1],[coast.FIRE,1],[coast.BOAT,3]]:
  register(g.story.people[row[0]],row[1],-1)
 for town in 2:
  var names=[["Hest","Isla","Dam","Vo","Ona","Perrin"],["Nim","Val","Enid","Ila","Jan","Orla"]][town]
  for j in 6:
   var side=1 if (j+town)%2 else -1
   var x=side*(4.2+.7*(j/2))
   var a=coast.at(town,x,-4.7+1.75*j)
   var person=g.actor(["Citizen","Witch","Citizen","Guard","Witch","Citizen"][j],a,names[j]+" • "+JOBS[j],PI if side>0 else 0.)
   person.route=[a,coast.at(town,x,-6.),coast.at(town,x,2.3)]
   register(person,1+2*town,j)

func stash():
 var routines={}
 for f in roll.values():
  if f.has("route") or f.fear>0.:
   routines[f.title]=[f.turn,f.wait,f.fear]
 s.routines=routines

func register(f,w,job):
 f.counter=0.;f.responses=0
 f.ward=w;f.job=job;f.angry=false;f.fear=0.;f.turn=1;f.duty=""
 dress(f)
 if job==1:
  f.lantern=preload("res://hand_lantern.gd").new()
  f.lantern.build(f,g.city)
 roll[f.title]=f

func dress(f):
 # Replace the named-part costume without changing the gameplay capsule,
 # save identity or the dialog role. The new rig owns all accessories.
 f.rig.free()
 f.erase("cloak")
 f.rig=preload("res://resident.gd").new()
 f.body.add_child(f.rig)
 f.rig.dress(f)
 if f.title=="Lieutenant Vey" and "--classic-vey" not in OS.get_cmdline_user_args():
  load("res://vey/officer.gd").new().equip(f.rig.rig)
 elif f.title!="Lieutenant Vey" and "--classic-folk" not in OS.get_cmdline_user_args():
  load("res://folk/outfit.gd").new().equip(f)

func sync():
 night.setup(self)
 silver.setup(self)
 school.setup(self)
 armed=false;selected=""
 for k in ["charges","standing","beds"]:
  if not s.has(k):s[k]={}
 for f in roll.values():
  if f.hp<=0 and not s.beds.has(f.title):revive(f)
  f.angry=false;f.fear=0.
  if s.get("routines",{}).has(f.title):
   var data=s.routines[f.title]
   f.turn=data[0];f.wait=data[1];f.fear=data[2]

func now():
 return g.climate.solar.day*24.+g.climate.hour

func revive(f):
 f.guard=false;f.dodge=-1.;f.counter=0.
 f.hp=100.;f.hurt=0.;f.wait=0.;f.attack=-1.;f.fear=0.;f.angry=false
 f.body.position=f.home;f.body.velocity=Vector3.ZERO
 f.body.collision_layer=2;f.body.collision_mask=3
 f.pose.reset_motion()
 if f.has("plate"):f.plate.reset()
 s.beds.erase(f.title)

func clear_line(a,b):
 var ray=PhysicsRayQueryParameters3D.create(a+Vector3.UP*1.45,b+Vector3.UP,1)
 return g.get_world_3d().direct_space_state.intersect_ray(ray).is_empty()

func aim():
 selected=""
 if not armed:return null
 var front=Vector3.FORWARD.rotated(Vector3.UP,g.yaw)
 var best=2.55
 for f in roll.values():
  var d=f.body.position-g.you.body.position
  if f.hp>0 and d.length()<best and d.normalized().dot(front)>.48:
   best=d.length();selected=f.title
 return roll.get(selected)

func incident(f):
 var district=WARDS[f.ward]
 var seen=0
 for p in roll.values():
  if p.ward!=f.ward or p.hp<=0 or p.body.position.distance_to(f.body.position)>13.:continue
  if p!=f and not clear_line(p.body.position,f.body.position):continue
  if p!=f:seen+=1
  if p.job==3:p.angry=true
  else:p.fear=8.
 if seen>0:
  s.charges[district]=s.charges.get(district,0)+4
  s.standing[district]=maxi(-10,s.standing.get(district,0)-1)
  for p in roll.values():
   if p.ward==f.ward and p.job==3 and p.hp>0 and p.body.position.distance_to(g.you.body.position)<19.:p.angry=true
  g.say("%d witnesses  ·  %s  ·  %d copper due"%[seen,district,s.charges[district]])
 else:g.say("No witnesses   ·   "+f.title)
 if f.hp<=0:
  f.hp=0.;f.angry=false;f.fear=0.;f.attack=-1.
  f.body.collision_layer=0;f.body.collision_mask=1
  s.beds[f.title]=now()+(3. if s.get("water_law","")=="care" else 6.)
 g.write_save()

func tick(dt):
 school.tick()
 pulse-=dt
 if pulse>0:return
 pulse=.3
 for name in s.beds.keys():
  if now()>=s.beds[name] and roll.has(name):revive(roll[name])
 for f in roll.values():
  if f.hp<=0:continue
  var d=f.body.position.distance_to(g.you.body.position)
  f.fear=maxf(0.,f.fear-.3)
  if d>25:
   if f.angry or f.duty=="Fleeing":
    f.angry=false;f.guard=false;f.dodge=-1.;f.fear=0.;f.attack=-1.;f.body.position=f.home;f.duty=""
   continue
  if f.job==3 and not f.angry and d<11 and s.charges.has(WARDS[f.ward]) and clear_line(f.body.position,g.you.body.position):f.angry=true
  if f.fear>0.:
   var away=f.body.position-g.you.body.position
   away.y=0.
   f.escape=Vector3.ZERO
   for angle in [0.,.79,-.79,1.57,-1.57]:
    var dir=away.normalized().rotated(Vector3.UP,angle)
    if clear_line(f.body.position,f.body.position+dir*1.78):
     f.escape=dir
     break
   continue
  if not f.has("route") or f.angry:continue
  var night_shift=g.climate.hour<6. or g.climate.hour>=19.
  var working=f.job==3 or night_shift==(f.job==1)
  # Ada keeps her market lane. Her hours follow the signed order.
  if f.title=="Ada • porter":
   match s.get("porter_case",""):
    "rotate":working=g.climate.hour>=12. and g.climate.hour<19.
    "wage":working=night_shift
  var break_hour=11+(f.rig.shift%3)
  var resting=working and f.job not in [1,3] and floori(g.climate.hour)==break_hour
  var goal=f.route[f.turn] if working and not resting else f.home
  if working and not resting and goal.distance_to(f.body.position)<.53:
   f.turn=3-f.turn
   f.wait=.5 if f.job==3 else 1.6+f.job*.56
  f.to=goal
  f.duty="Meal break" if resting else ("Lighting the street" if night_shift and f.job==1 else "On patrol" if f.job==3 else "Market shift") if working else "Off duty"

func direction(f):
 var pos=f.body.position
 if f.fear>0.:
  f.duty="Fleeing"
  var away=pos-g.you.body.position
  if away.length()>8 or pos.distance_to(f.home)>11:return Vector3.ZERO
  away.y=0.
  return f.get("escape",away.normalized())*4.1
 if f.wait>0:return Vector3.ZERO
 var dest=f.to if f.has("route") else f.home
 if pos.distance_to(dest)<.39:return Vector3.ZERO
 return pos.direction_to(dest)*1.29

func talk(t):
 if not roll.has(t):return false
 var f=roll[t]
 if f.fear>0 or f.hp<=0:
  g.say("Give them time   ·   "+g.instruction("G","More → Watch")+" for amends")
  return true
 if g.story.vigil.resident(t):return true
 if not f.has("route"):return false
 if f.job==3:school.invite(f);return true
 if silver.talk(t):return true
 if night.talk(t):return true
 if g.story.porter.talk(g.story,t):return true
 var words=LINES[f.job]
 if s.has("pilot") and f.ward==0:
  if f.job==0:words="“I saw the king at the rope. His hands bled like mine.”"
  if f.job==1:words="“Olin keeps the lamps now. I taught him to trim a wick.”" if s.pilot=="guild" else "“We burn the king’s oil now. I keep the first watch.”"
  if f.job==4:words="“I struck the toll from the books myself.”" if s.pilot=="guild" else "“Half the levy goes into lamp oil and guards’ boots.”"
 g.story.page(t,f.duty+"   ·   "+WARDS[f.ward]+"\n"+words+"\n"+g.instruction("G","More → Watch")+"   •   Conduct and restitution")
 return true

func bill():
 var total=0
 for charge in s.charges.values():total+=charge
 return total

func open():
 var lines=[]
 for district in WARDS:lines.append(district+" %d"%s.standing.get(district,0))
 g.story.page("Articles of the watch","   ·   ".join(lines.slice(0,2))+"\n"+"   ·   ".join(lines.slice(2))+"\n%d copper due   ·   %d in care   ·   Injuries heal in %d h\n1   "%[bill(),s.beds.size(),3 if s.get("water_law","")=="care" else 6]+("Sheathe against residents" if armed else "Allow strikes on residents (witnesses call guards)")+"\n2   Pay all fines   ·   Purse %d\n3   Serve 6 h and tend the injured for free"%s.coins+"\n"+("4   " if s.oil<5 else "")+night.label()+"    "+(("5   " if s.oil<5 else "4   ") if s.mint<7 else "")+silver.label(),"watch")

func choice(key):
 if school.choice(key):return true
 if silver.choice(key):return true
 if night.choice(key):return true
 if g.menu!="watch" or key not in [KEY_1,KEY_2,KEY_3]:return false
 school.stop("Practice ended")
 if key==KEY_1:
  armed=not armed;selected="";g.screen("")
  g.say("Residents at risk   ·   Aim before striking" if armed else "Residents protected")
  return true
 if key==KEY_2 and s.coins<bill():
  g.screen("");g.say("Short of copper   ·   Serve a shift instead")
  return true
 if key==KEY_3 and (g.state.duel or g.you.attack>=0):
  g.screen("");g.say("Finish your strike or duel first")
  return true
 if key==KEY_2:s.coins-=bill()
 else:
  g.climate.set_conditions(fmod(g.climate.hour+6.,24.),g.climate.weather)
  if s.oil_law=="Bedside lamps":g.you.hp=100
  for district in s.charges:s.standing[district]=s.standing.get(district,0)+1
 for f in roll.values():
  if f.angry:f.attack=-1.;f.angry=false;f.wait=1.;f.guard=false;f.dodge=-1.
  if key==KEY_3 and (f.hp<100 or f.fear>0 or f.duty=="Fleeing"):revive(f)
 armed=false;selected="";s.charges.clear()
 g.screen("");g.say("Watch dismissed   ·   "+g.story.clock_text());g.write_save()
 return true

# Defend only an observed wind-up. There is a recovery window after a
# shield catch and the next counter cannot start during that window.
func defend(f,dist,dt):
 f.counter=maxf(0.,f.counter-dt)
 if f.dodge>=0:
  f.dodge+=dt/.8
  if f.dodge>=1.:f.dodge=-1.;f.wait=.28
  return
 if f.guard:
  if f.counter<1.62:f.guard=false
  return
 if f.title==school.rival:return
 if f.counter>0 or f.attack>=0 or f.wait>0 or dist>2.36:return
 if g.you.attack<.04 or g.you.attack>.2 or selected!=f.title:return
 if f.body.basis.z.dot(f.body.position.direction_to(g.you.body.position))<.45:return
 f.counter=2.12;f.responses+=1
 if f.responses%2==0 and clear_line(f.body.position,f.body.position-f.body.basis.z*1.56):
  f.dodge=0.
 else:f.guard=true
