extends RefCounted
# All dimensions are relative to the centre of the gate.
var r
var c:
 get:return r.c
var s:
 get:return r.s
var g:
 get:return r.g
var bars
var collider
var boss
var wheels=[]
var levels=[]
var lanes=[]
var clock=3.
var direction=0
var warning=false
func p(x,z,y=.05):
 return Vector3(780+x,y,z)
func build(reign):
 r=reign
 var city=g.city
 var entrance=r.ground(Vector2(-522,-116))
 c.points[r.BASIN]=entrance;c.points[r.EXIT]=p(0,25)
 c.portals[r.BASIN]=[p(0,22),0.]
 c.portals[r.EXIT]=[entrance+Vector3(0,0,2.6),PI]
 city.b(entrance,Vector3(4,.17,3),"iron")
 for i in range(-4,5):city.b(entrance+Vector3(i*.42,.11,0),Vector3(.14,.1,3.1),"gold")
 for side in [-1,1]:
  city.post(entrance+Vector3(side*2,2,0),.4,4,"cut",.7)
  city.post(entrance+Vector3(side*2,4,0),.48,.33,"lit")
 city.solid(p(0,0,-.41),Vector3(56,.82,56),"road")
 city.b(p(0,0,9.4),Vector3(57,1,57),"cut")
 for side in [-1,1]:
  city.solid(p(27*side,0,4.5),Vector3(2,9,56),"grey")
  city.solid(p(0,27*side,4.5),Vector3(56,9,2),"grey")
  city.solid(p(15*side,0,4.5),Vector3(24,9,1),"cut")
  city.solid(p(10*side,12,3.5),Vector3(1.5,7,14),"wall")
  for j in range(-3,4):
   for axis in [Vector3(side*24.8,0,j*7),Vector3(j*7,0,side*24.8)]:
    if j==0 and axis.z>0:continue
    var root=p(0,0,0)+axis
    city.solid(root+Vector3.UP*4.5,Vector3(1.46,9,1.46))
    city.post(root+Vector3.UP*4.5,.81,9,"sandstone",.73)
    for h in [.38,3.46,7.6]:city.post(root+Vector3.UP*h,.94,.18,"gold")
    city.post(root+Vector3.UP*3,.87,.65,"lit")
  for j in 3:
   var plaque=p(side*(6+j*7),-25.66,4.)
   city.b(plaque,Vector3(3.2,6,.21),"sea")
   for n in range(-2,3):
    city.b(plaque+Vector3(n*.48,0,.21),Vector3(.27,4.4-absf(n)*1.63,.18),"gold")
  for j in range(-2,3):
   var pipe=p(10*side,12+j*2.4,5.)
   city.post(pipe,1.2,1.94,"iron",1.,14,Vector3(0,0,PI/2))
   city.post(pipe,1.,2.01,"gold",1.,14,Vector3(0,0,PI/2))
   city.post(pipe,.82,2.04,"cut",1.,14,Vector3(0,0,PI/2))
   for n in range(-2,3):
    city.b(pipe+Vector3(0,0,n*.3),Vector3(2.1,1.58-absf(n)*.18,.11),"iron")
  for i in 4:
   var x=side*(4+i*5.5)
   city.b(p(x,0,8),Vector3(.48,.59,52),"beam")
   city.post(p(x,0,6.5),.23,52,"iron",1.,9,Vector3(PI/2,0,0))
   for z in [-20,-10,0,10,20]:city.post(p(x,z,6.5),.29,.2,"gold",1.,10,Vector3(PI/2,0,0))
  for z in [-21,-13,-5,4,20]:
   city.b(p(side*14,z,.012),Vector3(23,.025,.22),"gold")
  for z in [-15,12]:
   var lamp=OmniLight3D.new()
   lamp.position=p(11*side,z,4.2);lamp.omni_range=21.;lamp.light_energy=4.8
   lamp.light_color=Color("ffd29a") if side<0 else Color("83ccda")
   lamp.distance_fade_enabled=true;lamp.distance_fade_begin=35.;lamp.distance_fade_length=10.
   g.add_child(lamp)
  var q=p(19*side,10)
  var index=0 if side<0 else 1
  c.points[r.HANDS[index]]=q
  city.post(q+Vector3.UP*.69,.52,1.44,"cut",.7)
  var wheel=MeshInstance3D.new()
  wheel.mesh=TorusMesh.new();wheel.mesh.inner_radius=.92;wheel.mesh.outer_radius=1.1
  wheel.mesh.rings=20;wheel.mesh.ring_segments=6
  wheel.position=q+Vector3.UP*1.45
  wheel.material_override=city.mats.gold if side<0 else city.mats.hMint
  g.add_child(wheel);wheels.append(wheel)
  for j in 4:
   var spoke=c.brine.piece(Vector3.ZERO,Vector3(2.04,.12,.12),"beam")
   spoke.rotation.y=j*PI/4;spoke.reparent(wheel,false)
  var handle=c.brine.piece(Vector3(0,.24,1),Vector3(.13,.49,.16),"lit")
  handle.reparent(wheel,false)
  var lamps=[]
  for j in 4:
   var l=c.brine.piece(p(3.86*side,.63,1+j*.9),Vector3(1,.68,.32),"iron")
   lamps.append(l)
   city.b(p(side*10,10+j*1.3,2.4),Vector3(1.76,.3,.29),"gold")
  levels.append(lamps)
 city.b(p(0,0,7.8),Vector3(7,2.44,1.43),"wall")
 bars=Node3D.new();g.add_child(bars);bars.position=p(0,0,0)
 for i in range(-5,6):
  var rail=c.brine.piece(Vector3(.54*i,3.3,0),Vector3(.23,6.6,.4),"iron")
  rail.reparent(bars,false)
 collider=city.solid(p(0,0,3.3),Vector3(6,6.6,.62))
 c.brine.spot(r.HATCH,p(0,17))
 c.brine.spot(r.CORE,p(0,-22))
 boss=g.actor("Homunculus",p(0,-15),r.NAME,0)
 boss.hp=765;boss.deep=true;boss.brine=true
 g.armour(boss,false);boss.rig.scale*=1.27
 for i in 2:
  var stripe=c.brine.piece(p(0,-13),Vector3(50,.024,4),"flame")
  stripe.material_override=ShaderMaterial.new()
  stripe.material_override.shader=preload("res://flood.gdshader")
  stripe.cast_shadow=0;stripe.hide();lanes.append(stripe)

func want():
 return [2,3] if s.water=="mill" else [3,2]
func reading():
 return "Ochre %d / %d     ·     Verdigris %d / %d\nEach wheel fills its own side. Overflow empties it and drains one opposite."%[s.bleed[0],want()[0],s.bleed[1],want()[1]]
func paint():
 bars.position.y=6.65 if s.supply>=6 else 0.
 collider.position.y=bars.position.y+3.3
 for i in 2:
  wheels[i].rotation.y=s.bleed[i]*PI*.5
  for j in 4:
   levels[i][j].material_override=g.city.mats.lit if j<s.bleed[i] else g.city.mats.iron
func use(t):
 if t==r.HATCH:
  if s.supply==4:s.supply=5
  if s.supply in [5,6] and s.slates.size()==3 and not s.truce and boss.hp>0:
   c.page(t,"Three death warrants, one living person. The keeper waits.\n1   Read the names aloud and annul the contract\n2   Keep the evidence and face the keeper","annul")
  else:c.page(t,reading()+"\nWalk round the ends of the walls to reach the wheels.\nThree burial slates can stop the Keeper.")
 elif t in r.HANDS:
  if s.supply==5:
   var i=r.HANDS.find(t)
   s.bleed[i]=(s.bleed[i]+1)%4
   if s.bleed[i]==0:s.bleed[1-i]=maxi(0,s.bleed[1-i]-1)
   g.sound("bfh1_metal_hit_02")
   if s.bleed==want():
    s.supply=6;c.camp(p(0,4))
    c.page("The bars lift","The smell of iron fills the gallery.\n"+("The Keeper has set down his blade." if s.truce else "The Keeper turns. Leave the lit channels before they flood."))
   else:g.say(reading().get_slice("\n",0))
   paint()
  else:c.page(t,"Read the gauge first." if s.supply==4 else "The water runs clear.")
 elif t==r.CORE:
  if s.supply==6 and (s.truce or boss.hp<=0):
   s.supply=7
   c.page("A tongue of glass","The heart pipe spits out a bell clapper. Names are etched\ninto the glass. The machine was keeping a census.\nGo back to Sen. Only one clean pipe has survived.")
  else:c.page(t,"The Keeper holds the heart pipe." if s.supply==6 else "A steady beat. Nothing more.")
 return true
func choice(k):
 if g.menu!="annul" or k not in [KEY_1,KEY_2]:return false
 if k==KEY_1:
  s.truce=true;boss.attack=-1.;boss.body.position=p(7,-21);reset()
  c.page("One life","Three slates fall to pieces. The Keeper kneels.\n“Then I shall count only the living.”\n"+reading())
 else:c.page(r.HATCH,reading())
 g.write_save();return true
func hostile():
 return s.supply==6 and not s.truce and c.pos.x>740 and c.pos.z<0
func reset():
 for lane in lanes:lane.hide()
 warning=false;clock=3.
func tick(dt):
 if not hostile() or boss.hp<=0:
  if warning:reset()
  return
 clock-=dt
 if not warning and clock<1.42:
  warning=true;direction=1-direction
  for i in 2:
   var lane=lanes[i]
   lane.visible=i==direction or boss.hp<365
   lane.rotation.y=i*PI*.5
   lane.position=p(0,c.pos.z,.055) if i==0 else p(c.pos.x,-13,.055)
   if i==1:lane.scale.x=.5
  g.say("Flood   ·   Roll or leave the marked lanes")
 if warning:
  for lane in lanes:
   if lane.visible:lane.material_override.set_shader_parameter("remaining",clampf(clock/1.42,0.,1.))
 if clock<=0:
  var hit=(lanes[0].visible and absf(lanes[0].position.z-c.pos.z)<2.) or (lanes[1].visible and absf(lanes[1].position.x-c.pos.x)<2.)
  reset();clock=3.61 if boss.hp>365 else 2.89
  boss.attack=-1.;boss.wait=1.35
  if hit and g.you.dodge<0:
   g.you.hp-=22;g.you.hurt=1.
   if g.you.hp<=0:g.respawn()
