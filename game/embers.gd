extends RefCounted
# After the counting house, the former king admits the false wages
# paid for his clandestine retreat. Follow the wax, then the courier.
const IVEN="Iven • Crimson King"
const ADA="Ada • beekeeper"
const SMITH="The orchard smith"
const SIGNS=["A split skep","A wax boot print","A burnt wick"]
const FIRES=["The winter store","The levy papers","The grafting bench"]
const PUMP="Fill the bucket"
const RUNNER="Edda • levy courier"
const CACHE="The hollow plinth"
const ADVOCATE="Moth • prompter"
const ROAD=[Vector2(119,8),Vector2(100,-55),Vector2(83,-92),Vector2(-25,-92)]
const SWORD=["The first deserter","The last deserter"]
const TASK=[
 "Meet Iven beneath the palace arch. Ask what the false wages bought.",
 "Ask Ada at Hart’s Rest who could copy a royal wax seal.",
 "Search east of the inn, around the river crossing and the orchard road for three traces of stolen wax.",
 "Speak to the orchard smith. Get ready to carry water.",
 "Draw water from the pump. Use it at each fire. Save two stores before the third burns. A quick rescue saves all three.",
 "Ask the smith who fled the fire.",
 "Follow Edda north from the orchard. Stay five to eighteen metres behind her. Let her reach the sanctuary.",
 "Speak to Edda at the north fork beneath the sun temple.",
 "Follow the old road west to the Buried Court. Read the hollow plinth.",
 "Put the levy order before Moth at the abandoned press."]
var g
var c:
 get:return g.story
var s:
 get:return g.state
var sparks=[]
var stock=[]
var clues=[]
var runner
var hunters=[]
var runner_clip=""
var pressure=0.
func ground(q):
 return c.reign.ground(q)
func build(game):
 g=game
 var b=g.city
 for i in 3:
  var q=[Vector2(4,107),Vector2(56,103),Vector2(94,89)][i]
  var loc=ground(q)
  c.points[SIGNS[i]]=loc
  b.post(loc+Vector3.UP*.31,.67,.62,"beam",.7,10)
  b.post(loc+Vector3.UP*.69,.48,.15,"iron",.97,10)
  clues.append(c.brine.piece(loc+Vector3.UP*.81,Vector3(.58,.18,.51),"gold"))
  var pad=c.pt([115,125,125][i],[14,14,23][i])
  c.points[FIRES[i]]=pad
  var root=Node3D.new();g.add_child(root)
  root.position=pad+Vector3(-1. if i==0 else 1.,0,0)
  var crate=c.brine.piece(root.position+Vector3.UP*.47,Vector3(1.4,.92,1.48),"oak")
  stock.append(crate)
  for j in 3:
   b.b(root.position+Vector3(0,.49,(j-1)*.56),Vector3(1.49,.96,.081),"iron")
  for j in 5:
   var ware=root.position+Vector3((j-2)*.23,1.04+.046*cos(j),.12*sin(j))
   if i==0:b.post(ware,.16,.29,"berry",.76,7)
   if i==1:b.b(ware,Vector3(.31,.28,1.08),"linen",Vector3(0,.05*j,0))
   if i==2:b.post(ware,.085,.89,"leaf",.3,6,Vector3(.24*j,0,0))
  for j in 3:
   var flame=MeshInstance3D.new()
   flame.mesh=QuadMesh.new();flame.mesh.size=Vector2(1.74,2.74+.41*j)
   flame.material_override=ShaderMaterial.new()
   flame.material_override.shader=preload("res://fire.gdshader")
   flame.position=Vector3((j-1)*.5,1.67+.21*j,.34*sin(j*3.7));flame.cast_shadow=0
   root.add_child(flame)
  var glow=OmniLight3D.new()
  glow.position=Vector3.UP*1.53;glow.omni_range=6.8;glow.light_color=Color("ff9437")
  root.add_child(glow)
  sparks.append(root)
 c.points[PUMP]=c.pt(120,16)
 var well=c.pt(120,15)
 for j in 9:
  var a=j*TAU/9.
  b.b(well+Vector3(.71*sin(a),.36,.71*cos(a)),Vector3(.56,.72,.21),"cut",Vector3(0,a,0))
 var spring=MeshInstance3D.new()
 spring.mesh=CylinderMesh.new()
 spring.mesh.top_radius=.65;spring.mesh.bottom_radius=.65;spring.mesh.height=.12
 spring.material_override=ShaderMaterial.new();spring.material_override.shader=preload("res://water.gdshader")
 spring.position=well+Vector3.UP*.55;g.add_child(spring)
 for side in [-1,1]:
  b.post(well+Vector3(.79*side,1.23,0),.083,2.46,"beam",.86,10)
  for y in [.79,1.85,2.35]:b.post(well+Vector3(.79*side,y,0),.093,.072,"gold",1.,10)
  b.b(well+Vector3(.46*side,2.56,0),Vector3(1.08,.15,1.56),"tile",Vector3(0,0,-side*.42))
 b.post(well+Vector3.UP*1.88,.11,2.19,"oak",1.,12,Vector3(0,0,PI/2))
 for j in range(-4,5):b.post(well+Vector3(j*.068,1.88,0),.152,.06,"linen",1.,12,Vector3(0,0,PI/2))
 b.post(well+Vector3(0,1.58,.14),.026,.7,"linen",1.,8)
 b.post(well+Vector3(0,1.11,.14),.19,.37,"beam",1.17,12)
 for y in [.97,1.23]:b.post(well+Vector3(0,y,.14),.221,.031,"iron",1.,12)
 c.brine.spot(CACHE,c.pt(-159,8))
 runner=preload("res://marketfolk/citizen.gd").new()
 g.add_child(runner)
 runner.setup("Traveler","Noble","None")
 runner.player.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
 runner.hide()
 for i in 2:
  var f=g.actor("Homunculus",c.pt(-29+8*i,-93),SWORD[i],0.)
  f.hp=226;f.brine=true;f.deserter=true
  g.armour(f,false)
  hunters.append(f)

func sync():
 s.merge({"levy":0,"wax":[],"rescued":[],"loss":-1,"bucket":false,"heat":30.,"trail":ROAD[0],"bend":1,"alert":false,"testimony":"","retreat":""})
 paint()
func active():
 return s.get("vigil",0)==8 and s.levy<10
func hostile():
 return s.levy==7 and s.alert
func paint():
 for i in 3:
  clues[i].visible=i not in s.wax
  sparks[i].visible=s.levy==4 and i not in s.rescued
  stock[i].material_override=g.city.mats.iron if i==s.loss else g.city.mats.oak
 if s.levy in [6,7]:
  c.points[RUNNER]=ground(s.trail)
 else:
  c.points.erase(RUNNER);runner.hide()

func goal():
 if s.levy==2:
  for i in 3:
   if i not in s.wax:return c.reign.locate(SIGNS[i])
 if s.levy==4 and s.bucket:
  for i in 3:
   if i not in s.rescued:return c.reign.locate(FIRES[i])
 return c.reign.locate([IVEN,ADA,"",SMITH,PUMP,SMITH,RUNNER,RUNNER,CACHE,ADVOCATE][s.levy])

func journal():
 var clue="Wax   %d / 3"%s.wax.size()
 if s.levy==2:clue+="\nLook at the white river road. A drop of gold on a stump."
 if s.levy==4:clue=fire_text()+"\nThe fruit buys food, the ledger buys evidence, the grafts buy medicine."
 if s.levy>=6:clue="Edda has seen you. Expect two deserters." if s.alert else "Stay out of sight to avoid a fight."
 c.page("III   •   The wax road",TASK[s.levy]+"\n"+clue)
func fire_text():
 return "%s   ·   %d / 3 saved   ·   %d s"%["Full" if s.bucket else "Empty",s.rescued.size(),ceili(s.heat)]
func finish_fire():
 if s.rescued.size()<3:
  for i in 3:
   if not i in s.rescued:s.loss=i
 s.levy=5;s.bucket=false
 if 0 in s.rescued:s.bread+=5
 if 2 in s.rescued:s.draught=true
 paint()
 c.page("Ash on the fruit",("Everyone brings buckets. The last flame dies." if s.loss==-1 else FIRES[s.loss]+" burns before your eyes.")+"\n"+("Five loaves. " if 0 in s.rescued else "")+("The levy papers survive. " if 1 in s.rescued else "")+("A draught." if 2 in s.rescued else "")+"\nThe smith saw someone running north.")
 g.write_save()
func tick(dt):
 if not active():return
 if s.levy==4 and c.pos.distance_to(c.points[PUMP])<30:
  s.heat=maxf(0.,s.heat-dt)
  for i in 3:
   sparks[i].get_child(-1).light_energy=2.5+.44*sin(21.*g.time+i)
  if s.heat<=0. and s.rescued.size()>=2:
   finish_fire()
   return
  if g.ttl<.25:
   g.say(fire_text());g.ttl=.48
 if s.levy not in [6,7]:return
 var here=ground(s.trail)
 var d=c.pos.distance_to(here)
 var running=s.levy==6 and d<18.
 if running:
  if d<4.7 and not s.alert:
   pressure+=dt
   if pressure>.18:g.say("Too close   ·   Fall back");g.ttl=.56
   if pressure>.84:
    s.alert=true;g.say("Edda saw the crown   ·   An ambush awaits")
  else:pressure=0.
  s.trail=s.trail.move_toward(ROAD[s.bend],dt*(4.32 if s.alert else 3.52))
  if s.trail==ROAD[s.bend]:
   s.bend+=1
   if s.bend==ROAD.size():
    s.levy=7
    s.camp=ground(ROAD[2])
    g.say("The courier stops at the fork")
   g.write_save()
 c.points[RUNNER]=ground(s.trail)
 runner.visible=d<37.
 if not runner.visible:return
 runner.position=c.points[RUNNER]
 var next="Run" if running else "Look"
 if runner_clip!=next:
  runner_clip=next;runner.play_clip(next)
 if running:
  var dir=ROAD[mini(s.bend,3)]-s.trail
  if dir.length_squared()>.01:runner.rotation.y=atan2(dir.x,dir.y)
 runner.player.advance(dt*((1.58 if s.alert else 1.29) if running else 1.))

func use(t):
 if t in SIGNS:
  var i=SIGNS.find(t)
  if s.levy==2 and not i in s.wax:
   s.wax.append(i);paint()
   if s.wax.size()==3:s.levy=3
   c.page(t,["The wax is still warm. Cart wheels point east.","A heavy tread in a puddle of honey. The bridge keeper saw\na woman run toward the orchard.","An oil wick pressed into a seal. The orchard bell sounds."][i]+"\n"+TASK[s.levy])
  else:c.page(t,"A few bees are still circling.")
  return true
 if t==PUMP or t in FIRES:
  if s.levy!=4:c.page(t,"The orchard is quiet.")
  elif t==PUMP:s.bucket=true;g.say("Bucket full   ·   Use at a fire");g.ttl=1.
  elif not s.bucket:g.say("Fill the bucket at the pump");g.ttl=1.2
  elif FIRES.find(t) not in s.rescued:
   s.rescued.append(FIRES.find(t));s.bucket=false;paint()
   if s.rescued.size()==3 or (s.heat==0 and s.rescued.size()==2):finish_fire()
   else:g.say("Out   ·   "+fire_text());g.ttl=1.
  return true
 if t==CACHE:
  if s.levy==8:
   s.levy=9
   c.page("An army in the stone","The bronze plate lists every recruit. Their contracts end\nwhen the city returns to its old name. Iven never told them.\nFind Moth west of the mill road. She read the original writ.")
  else:c.page(t,"Wax seals the base of the plinth.")
  return true
 if not active():return false
 if t==IVEN and s.levy==0:
  s.levy=1
  c.page("A king's retreat","“Yes, I bought your hand. I wanted an army to bring me home\nif you failed. Then you gave the kingdom its name back.”\nIven cannot meet your eye. “The seals were made of\norchard wax. Ask the keeper of the hives.”")
 elif t==ADA and s.levy==1:
  s.levy=2
  c.page("Ada • The broken hive",("“The bees you saved have swarmed.”" if s.rescue==3 else "“They broke my hives.”")+"\n“The wax was bound for the army. Follow the gold drops\neast from here, over the bridge and up the orchard road.”")
 elif t==SMITH and s.levy==3:
  s.levy=4;paint();c.camp(c.pt(120,18))
  c.page("Fire in the orchard","Fill a bucket at the pump and use it at each burning stack.\nYou can save two. Reach all three in thirty seconds to save\neverything. The store holds food, the papers prove the levy,\nthe grafting bench holds medicine. The clock pauses in menus.")
 elif t==SMITH and s.levy==5:
  s.levy=6;paint()
  c.page("A figure in the smoke","“The courier carried fire to the orchard. She’s leaving by\nthe north road. Follow her to the one who gave the order.”\nStay five to eighteen metres behind. Close in at the temple.")
 elif t==RUNNER and s.levy==6:g.say("Hold back   ·   Follow her to the temple")
 elif t==RUNNER and s.levy==7:
  if s.alert and (hunters[0].hp>0 or hunters[1].hp>0):c.page(t,"Two deserters stand in your way.")
  else:
   c.page("Edda • The last courier","“I burnt the orders. My brothers were on that list.\nTell the watch my name and they'll hang me.”\n1   Record her confession   ·   Earn watch favour\n2   Let her go   ·   Seek the original contract","edda")
 elif t==ADVOCATE and s.levy==9:
  s.levy=10
  c.page("Moth • The levy ends","“Iven hired them in the name of a kingdom he erased.\nYou restored its name. The old army is yours to dismiss.”\nShe folds the writ. “But who will pay the soldiers?”")
 else:return false
 return true

func choice(k):
 if g.menu!="edda" or k not in [KEY_1,KEY_2]:return false
 s.testimony="confession" if k==KEY_1 else "mercy"
 if k==KEY_1:s.standing["Rose Watch"]=s.standing.get("Rose Watch",0)+2
 s.levy=8;paint()
 c.page("Buried orders","A map in the lining of her sleeve marks the Buried Court.\nSeek the plinth west of the conquest inscription.")
 g.write_save()
 return true
