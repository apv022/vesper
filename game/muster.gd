extends RefCounted
# Three constitutions for the same army. No single lost item or earlier
# decree locks out the armistice. Evidence can substitute for payment.
const FOUNDER="Nim • bell founder"
const MILL="Tala • miller"
const JUDGE="Oss • lock keeper"
const ARI="Ari • salvage captain"
const REGENT="Iven • Crimson King"
const PIPER="The Purple Piper"
const OATHS=[MILL,JUDGE,ARI]
const WARDS=["Ford guild","Weir guild","Choir guild"]
const BEACON="The signal drum"
const SUMMONS="Raise the white standard"
const STAKES=["The copper tether","The bone tether"]
const PARLEY="The soldiers’ bench"
const CHAMPION="The Empty Standard"
const CHAIR="The seat of petitions"
const TASK=[
 "Meet Nim in the Choir loft. Ask how to bring the old army home.",
 "Win mandates from Tala in the Measure, Oss in the Council of Ash and Ari at Wreck Bay. Any order.",
 "Ari needs a signal. Find the drum at Chain Lift. Repeat its call in reverse.",
 "Meet the levy at Sleepers. Raise the standard and present all three mandates.",
 "Cut the copper and bone tethers at Sleepers. They restore the enemy. Defeat the Empty Standard.",
 "Meet the soldiers at the bench in Sleepers and choose the terms of release.",
 "Tell Iven the terms beneath the palace arch.",
 "Have the Purple Piper read the law in Rose Market."]
var g
var c:
 get:return g.story
var s:
 get:return g.state
var tethers=[]
var ropes=[]
var boss
var flag
var emblems=[]
var measure=0.
var drum=[]
func build(game):
 g=game
 var b=g.city
 var salt=c.brine
 salt.spot(BEACON,salt.at(3,5,-4))
 salt.spot(SUMMONS,salt.at(5,0,-8))
 salt.spot(PARLEY,salt.at(5,0,9))
 var staff=c.points[SUMMONS]+Vector3(1.5,0,0)
 b.post(staff+Vector3.UP*3.4,.09,6.8,"iron",.88)
 b.post(staff+Vector3.UP*6.81,.23,.6,"gold",.04,10)
 flag=salt.piece(staff+Vector3(1.48,5.5,0),Vector3(3.,1.77,.056),"linen")
 for side in [-1,1]:
  var root=salt.at(5,side*6,1)
  c.points[STAKES[int(side>0)]]=root
  b.post(root+Vector3.UP*1.21,.22,2.42,"beam",.83,10)
  for n in 3:b.post(root+Vector3.UP*(.54+n*.71),.26,.21,"gold" if side<0 else "linen",1.,10)
  tethers.append(salt.piece(root+Vector3.UP*2.42,Vector3(.4,.68,.43),"lit"))
  var link=salt.piece(root,Vector3(.07,.07,1.),"lit")
  link.cast_shadow=0;ropes.append(link)
  var bench=salt.at(5,side*3,10)
  for z in [-.7,.7]:
   b.post(bench+Vector3(0,.25,z),.27,.5,"cut",.88)
  b.b(bench+Vector3.UP*.55,Vector3(.78,.15,2.72),"oak")
 for i in 3:
  var p=c.points[BEACON]+Vector3(i-1,0,-1.)
  b.post(p+Vector3.UP*1.2,.12,2.4,"beam",.84)
  var disc=MeshInstance3D.new()
  disc.mesh=CylinderMesh.new();disc.mesh.top_radius=.45;disc.mesh.bottom_radius=.45
  disc.mesh.height=.14;disc.mesh.radial_segments=20
  disc.rotation.x=PI/2;disc.position=p+Vector3.UP*(1.3+i*.28)
  g.add_child(disc);drum.append(disc)
  var pole=salt.at(5,(i-1)*3,12)
  b.post(pole+Vector3.UP*2.65,.083,5.3,"beam")
  emblems.append(salt.piece(pole+Vector3(.77,4,0),Vector3(1.58,2.,.066),"sea"))
 boss=g.actor("Homunculus",salt.at(5,0,4),CHAMPION,PI)
 boss.muster=true;boss.brine=true;boss.hp=854
 preload("res://duelist.gd").new().equip(boss,"Tide","BeaconHelm")

func sync():
 s.merge({"muster":0,"mandates":["","",""],"drums":0,"cut":[],"settlement":"","trial":"","constitution":"","reward_day":-1})
 paint()
func active():
 return s.levy==10 and s.muster<8

func paint():
 flag.visible=s.muster>=4
 flag.material_override=g.city.mats.wine if s.settlement=="crown" else g.city.mats.linen
 for i in 3:
  drum[i].material_override=g.city.mats.lit if i<s.drums else g.city.mats.gold
  emblems[i].visible=s.mandates[i]!=""
  emblems[i].material_override=g.city.mats.sea if s.mandates[i]=="free" else g.city.mats.wine
 for i in 2:
  tethers[i].visible=s.muster==4 and i not in s.cut
  ropes[i].hide()
 var engaged=s.muster==4 and boss.hp>0
 boss.body.visible=engaged
 boss.body.collision_layer=2 if engaged else 0
 if s.muster==8:c.points[CHAIR]=c.pt(-4,-7)

func hostile():
 return s.muster==4
func goal():
 var t=[FOUNDER,"",BEACON,SUMMONS,STAKES[0],PARLEY,REGENT,PIPER][s.muster]
 if s.muster==1:
  var nearest=INF
  for i in 3:
   if s.mandates[i]!="":continue
   var dest=c.reign.locate(OATHS[i])
   var d=c.pos.distance_to(dest[1])
   if d<nearest:nearest=d;t=OATHS[i]
 if s.muster==4:
  if boss.hp<=0:return c.reign.locate(PARLEY)
  if s.cut.size()==2 and c.pos.x<250:return [CHAMPION,boss.body.position]
  if 0 in s.cut:t=STAKES[1]
 return c.reign.locate(t)

func journal():
 var line=[]
 for i in 3:line.append(["Mill","Weir","Bay"][i]+"   "+(s.mandates[i] if s.mandates[i]!="" else "open"))
 c.page("IV   •   The empty standard",TASK[s.muster]+"\n"+"    ".join(line)+"\nThree freely given mandates can end the war without blood.\n"+("Chain Lift calls high, low, middle." if s.muster==2 else "A blue flag marks a free mandate."))

func tick(dt):
 if not hostile():return
 if boss.hp<=0:
  s.muster=5;paint();g.write_save()
  return
 if c.pos.distance_squared_to(boss.home)>900:
  for rope in ropes:rope.hide()
  return
 var end=boss.body.position+Vector3.UP*1.39
 for i in 2:
  if i in s.cut:continue
  var start=tethers[i].position
  var rope=ropes[i]
  rope.show();rope.position=start.lerp(end,.5)
  rope.look_at(end,Vector3.UP)
  rope.scale.z=start.distance_to(end)
 measure+=dt
 if measure>=1.5:
  measure=0.
  if s.cut.size()<2:
   boss.hp=minf(854.,boss.hp+float(2-s.cut.size())*18.)
   g.say("Tethers restore the Standard   ·   Cut them with "+g.instruction("E","Use"));g.ttl=1.25
func mandate(i,free):
 s.mandates[i]="free" if free else "bound"
 var ward=WARDS[i]
 s.standing[ward]=clampi(s.standing.get(ward,0)+(1 if free else -2),-10,10)
 s.muster=1 if "" in s.mandates else 3
 paint()
 c.page("A free voice" if free else "The royal seal",(ward+" standing   "+("+1" if free else "−2"))+"\n"+TASK[s.muster])

func use(t):
 if t==CHAIR:
  var today=g.climate.solar.day
  if s.reward_day==today:c.page(t,"You have heard today’s petitions.")
  else:
   s.reward_day=today
   var extra=int(s.get("river_order","")=="cutters")
   s.bread+=extra
   if s.constitution=="assembly":
    s.bread+=2;g.you.hp=100
    c.page(t,"The assembly shares a meal. %d loaves for the road.\nHealth restored. Come back tomorrow."%(2+extra))
   elif s.get("river_order","")=="crossing":
    c.page(t,"The levy pays for the boats. The crossing is free.")
   else:
    s.coins+=6
    c.page(t,"Your steward brings six copper and %d loaves.\nCome back tomorrow."%extra)
   g.write_save()
  return true
 if not active():
  if t==PARLEY or t==SUMMONS or t==BEACON or t in STAKES:
   c.page(t,"The levy has gone home." if s.muster==8 else "A strip of linen tied in a soldier's knot.")
   return true
  return false
 if t==FOUNDER and s.muster==0:
  s.muster=1
  c.page("Nim • Three throats","“Tala fed the soldiers. Oss holds their deeds. Ari can carry\nthem home. They’ll heed all three, if you let them speak.”\nCollect their mandates. A forced signature costs standing\nand rules out an armistice.")
 elif t in OATHS and s.muster==1:
  var i=OATHS.find(t)
  if s.mandates[i]!="":journal()
  elif i==0:
   c.page("Tala • Bread for the road","“My people have waited two winters. The levy eats first.”\n"+("The public ovens can cover the cost." if s.hearing=="bread" or s.water_law=="grain" else "Bring four loaves for the soldiers.")+"\n1   Feed the levy     2   Requisition the mill","millvote")
  elif i==1:
   c.page("Oss • Arrears","“If the wages are owed, where is the record?”\n"+("The payroll or Edda’s testimony will suffice." if 1 in s.rescued or s.testimony=="confession" else "Lost payroll   ·   Pay the missing sixteen copper.")+"\n1   Settle fairly     2   Cancel their debts to the army by force","weirvote")
  else:
   c.page("Ari • A fleet of lanterns","“My pilots obey only the signal from Chain Lift.\nGo to the drum and answer its call backwards.”\n1   Rally the pilots     2   Seize the ships","bayvote")
 elif t==BEACON and s.muster==2:drums()
 elif t==SUMMONS and s.muster==3:
  if s.mandates.count("free")==3:
   c.page("An unbroken seal","Three blue flags. A soldier’s hand hovers over the drum.\n1   Read the release aloud     2   Challenge the Standard","parley")
  else:battle()
 elif t in STAKES and s.muster==4:
  var i=STAKES.find(t)
  if not i in s.cut:
   s.cut.append(i);paint();boss.rig.stagger(boss,false)
   g.write_save()
   g.say("Tether cut   ·   %d / 2"%s.cut.size())
 elif t==PARLEY and s.muster==5:
  c.page("A veteran's question","“I have worn this coat since my father died. What do I\nwear tomorrow?” Her daughter offers her a fishing net.\n1   Fund the fishers and free the levy   ·   Free ferries\n2   Keep a paid guard   ·   A stronger shield","veterans")
 elif t==REGENT and s.muster==6:
  c.page("The former king","Iven sets down his spade. “You have the writ. If you spare\nme again they will think the crown answers to nobody.”\n"+("Moth's story is already public." if s.verdict=="publish" else "Moth has your pardon. Now he asks for judgment.")+"\n1   Put him on trial     2   Sentence him to work the fields","judgment")
 elif t==PIPER and s.muster==7:
  c.page("A law for the Crimson King","“The old law let him hire an army with a stolen hand.\nWho will witness your signature?”\n1   Give each town a voice   ·   Daily meal and care\n2   Keep the royal seal   ·   Daily levy income","constitution")
 elif t==SUMMONS or t==BEACON or t==PARLEY or t in STAKES:journal()
 else:return false
 return true
func drums():
 c.page("The signal drum   ·   %d / 3"%s.drums,"Three calls sound. High, low, middle. Answer in reverse.\n1   Low     2   Middle     3   High","drums")
func battle():
 s.muster=4
 boss.body.position=boss.home;boss.wait=1.
 c.camp(c.brine.at(5,0,-12))
 s.bread+=4
 paint()
 c.page("The Empty Standard","The armour stands up without a man inside.\nCut both glowing tethers to stop its repairs.\nFour loaves   ·   Sleepers is now your refuge.")

func choice(k):
 if g.menu=="drums" and k in [KEY_1,KEY_2,KEY_3]:
  g.sound("bfh1_metal_hit_02")
  if k!=[KEY_2,KEY_1,KEY_3][s.drums]:
   s.drums=0;c.page("A warning from the pilots","The wrong note. Try the reverse order.")
  else:
   s.drums+=1
   if s.drums==3:mandate(2,true)
   else:drums()
  paint()
 elif k not in [KEY_1,KEY_2]:return false
 elif g.menu=="millvote":
  var cost=0 if s.hearing=="bread" or s.water_law=="grain" else 4
  if k==KEY_1 and s.bread<cost:c.page("Four loaves","Tavi sells bread on Rose Market. Return when you have four.")
  else:
   if k==KEY_1:s.bread-=cost
   mandate(0,k==KEY_1)
 elif g.menu=="weirvote":
  var cost=0 if 1 in s.rescued or s.testimony=="confession" else 16
  if k==KEY_1 and s.coins<cost:c.page("Sixteen copper","Come back with the arrears or take the writ by force.")
  else:
   if k==KEY_1:s.coins-=cost
   mandate(1,k==KEY_1)
 elif g.menu=="bayvote":
  if k==KEY_2:mandate(2,false)
  else:s.muster=2;journal()
 elif g.menu=="parley":
  if k==KEY_1:s.muster=5;paint();c.page("Three blue flags","The collective voice drowns out the order to fight.\nMeet the soldiers at the bench.")
  else:battle()
 elif g.menu=="veterans":
  s.settlement="fleet" if k==KEY_1 else "crown";s.muster=6
  if k==KEY_1:s.fare=true
  paint()
  c.page("A new coat","The quartermaster cuts the red coats into sailcloth." if k==KEY_1 else "The guard swears to teach every recruit the shield.\nBlocking costs less stamina.")
 elif g.menu=="judgment":
  s.trial="trial" if k==KEY_1 else "service";s.muster=7
  s.standing["Rose Watch" if k==KEY_1 else "Ford guild"]=s.standing.get("Rose Watch" if k==KEY_1 else "Ford guild",0)+2
  c.page("Witnesses","The old king gives the keeper his keys.\nTell the Purple Piper which law shall bind his successor.")
 elif g.menu=="constitution":
  s.constitution="assembly" if k==KEY_1 else "seal";s.muster=8;paint()
  c.page("The Crimson King • Heliopolis",("Four towns add their marks. Your name comes last." if k==KEY_1 else "The seal bites into warm wax. No other name stands beside it.")+"\n"+("Iven walks to court unarmed." if s.trial=="trial" else "At dawn Iven joins the harvest.")+"\n"+("Red sails close the river." if s.settlement=="fleet" else "A paid guard changes at the arch.")+"\nVisit the seat of petitions beside the Piper each day.")
 else:return false
 g.write_save();return true
