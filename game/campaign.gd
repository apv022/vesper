extends RefCounted
# All campaign decisions are serializable data in the journey save.
var g
var s:Dictionary:
 get:return g.state
var pos:Vector3:
 get:return g.you.body.position
var points={}
var people={}
var portals={}
var markets=preload("res://markets.gd").new()
var inquiry=preload("res://third_bow.gd").new()
var brine=preload("res://brine.gd").new()
var convoy=preload("res://returning.gd").new()
var reign=preload("res://reign.gd").new()
var vigil=preload("res://vigil.gd").new()
var embers=preload("res://embers.gd").new()
var porter=preload("res://jackal/porter.gd").new()
var crossing=preload("res://jackal/crossing.gd").new()
var cubit=preload("res://cubit.gd").new()
var muster=preload("res://muster.gd").new()
var book=preload("res://chronicle.gd").new()
var compact=preload("res://compact.gd").new()
var queen
var temple
var stone
var mirrors=[]
var rays=[]
var symbols=[]
var light
var over
var combat_near=false
var caption=""
var until=0.
var zone=""
var qtimer=0.
var qspot
var qmark
var flags=[]
var occupied=[]
var roads=[]
var glow
var landmarks=[]
var map
var ends=false
var map_open=false
var steps=[
"Meet Lieutenant Vey beside the market fire.",
"Get Daro’s testimony from the silk stalls across the river.",
"Return the double seal to Vey at Rose Market.",
"Leave by the south arch. Visit the inn at Hart’s Rest.",
"Follow the west road over the lake. Consult the archivist.",
"Follow the northern road to the Buried Court. Read its stele.",
"Cross Thunder Ridge. Complete the trials of the rising sun.",
"Go east, then south. Work the sun glass in the orchard shop.",
"Return through East Gate. Enter the palace and find Meret.",
"Make the Stone at the furnace in the west wing.",
"Face the Black Queen with the Stone in the throne hall.",
"Take the Stone to Iven on the dais. Break her hold.",
"Walk to the palace doors. Open them to the people.",
"The king lives. Visit the people whose lives you changed."
]
func pt(x,z,y=.04):return Vector3(x,y,z)
func actor(role,name,x,z,a=0.):
 var f=g.actor(role,pt(x,z),name,a)
 people[name]=f
 return f
func doorway(key,x,z,to,leave,back):
 points[key]=pt(x,z)
 portals[key]=[to,0.]
 var tag="Leave "+leave
 points[tag]=pt(to.x,6 if to.x!=300 else 22)
 portals[tag]=[back,PI]
func init(game):
 g=game
 compact.init(self)
 inquiry.build(g)
 markets.build(g)
 brine.build(g)
 convoy.build(g)
 reign.build(g)
 vigil.build(g)
 embers.build(g)
 muster.build(g)
 s.merge({"camp":g.START,"ink":false,"pledge":"","mirror":[0,0,0],"hearth":0,"ritual":0,"hush":false,"hark":false,"secret":false,"omen":false,"spared":false,"letters":0,"smith":false,"archive":false,"seal":false,"lake":false,"relief":false,"hp_table":{},"sky":false,"forge":false,"duel":false,"ledger":false,"stone":false,"rescue":0})
 doorway("Hart’s Rest inn",-10,115,pt(400,4),"the inn",pt(-10,112.65))
 doorway("Archive of Thoth",-120,130,pt(450,4),"the archive",pt(-120,127.65))
 doorway("Orchard workshop",120,28,pt(500,4),"the workshop",pt(120,25.55))
 doorway("Palace doors",0,-26,pt(300,19),"the palace",pt(0,-23))
 actor("Citizen","Ilan • innkeeper",402,-1,-.54)
 actor("Witch","Nefra • keeper of ink",452,-1,-.63)
 actor("Citizen","Teren • glassblower",502,-1,-.6)
 actor("Witch","Ada • beekeeper",-13,104,.78)
 actor("Citizen","Sen • reed cutter",-117,121,-1.7)
 actor("Guard","The orchard smith",116,19,1.4)
 actor("Guard","The last outrider",-111,-73,-.6)
 actor("Citizen","Scribe of the oar",-28,-100,.85)
 actor("Guard","Keeper of Hours",308,10,-1.64)
 actor("Citizen","The Purple Piper",292,10,1.61)
 actor("Witch","Dame Orra",318,-3,.4)
 actor("Hush","Hush",296,8,1.56)
 actor("Hark","Hark",304,8,-1.5)
 actor("Meret","Meret • Fire Witch",282,-3,1.4)
 actor("King","Iven • Crimson King",303,-14,-.25)
 queen=actor("Queen","Ysabet • Black Queen",300,-10)
 queen.hp=270.
 for x in [296,304]:actor("Guard","Guard of the "+("ink" if x==296 else "wax"),x,15)
 for r in [["Quarry patrol",-34,111],["Reed patrol",-132,65],["Warden of the Cut",-153,18],["The salt captain",-128,4],["The snow guard",-112,-71],["Mirror hunter",71,-91],["Orchard patrol",103,-45],["The last bailiff",87,19]]:
  var enemy=actor("Homunculus",r[0],r[1],r[2])
  if r[0] in ["Warden of the Cut","The salt captain"]:enemy.hp=148.
 points.merge({"Read the conquest stele":pt(-155,3),"Draw the sun":pt(-25,-115.5),"The furnace":pt(281,-6),"The sealed ledger":pt(319,-6),"The ochre playbill":pt(323,-1),"Polish the glass":pt(500,-2)})
 for v in [[-10,105],[-120,120],[-155,10],[-112,-75],[-25,-98],[120,18]]:
  var p=pt(v[0],v[1])
  landmarks.append(p)
 # The sculpture's centre is just behind its basin. The approach faces north.
 var city=g.city
 temple=load("res://models/Temple.glb").instantiate()
 temple.position=pt(-25,-117,.055);g.add_child(temple)
 city.solid(pt(-25,-118,-.098),Vector3(26,.28,36))
 for k in [-1,1]:
  city.solid(pt(-25+k*9.99,-118,3),Vector3(1.43,6,33))
  for z in [-106,-112,-118,-130,-134]:
   city.solid(pt(-25+k*(5.95 if z> -129 else 4.87),z,2),Vector3(2.48,4,2.48))
  city.solid(pt(-25+7.84*k,-125,6),Vector3(9.42,12,4.1))
  for z in [-107.2,-113.2,-120.45,-128.1]:city.solid(pt(-25+k*2.11,z,.56),Vector3(.51,1.12,.51))
 city.solid(pt(-25,-117.75,1.69),Vector3(2.93,3.46,2.93))
 city.solid(pt(-25,-135.6,.73),Vector3(24,1.46,.56),"wall")
 light=OmniLight3D.new();g.add_child(light);light.position=pt(-25,-117,3)
 light.light_color=Color("ffbd55");light.omni_range=10
 for i in 3:
  var a=[pt(-28,-103.5),pt(-22,-108.6),pt(-28,-114.7)][i]
  var key=["I   •   Dawn mirror","II   •   Zenith mirror","III   •   Dusk mirror"][i]
  points[key]=a;symbols.append(key)
  city.post(a+Vector3.UP*.59,.26,1.13,"cut",.64)
  city.solid(a+Vector3.UP*.79,Vector3(.56,1.72,.52))
  city.post(a+Vector3.UP*1.1,.39,.1,"gold")
  var frame=Node3D.new();g.add_child(frame);frame.position=a+Vector3.UP*1.62
  for edge in [0,1]:
   var rim=MeshInstance3D.new();rim.mesh=TorusMesh.new();rim.mesh.inner_radius=.475-.116*edge;rim.mesh.outer_radius=.56-.16*edge;rim.mesh.rings=32;rim.mesh.ring_segments=5
   rim.position=Vector3(0,0,.056);rim.rotation.x=PI/2;rim.material_override=city.mats.gold if edge==0 else city.mats.iron
   frame.add_child(rim)

  var disc=MeshInstance3D.new();disc.mesh=CylinderMesh.new()
  disc.mesh.top_radius=.52;disc.mesh.bottom_radius=.52;disc.mesh.height=.088
  disc.rotation.x=PI*.5;disc.material_override=city.mats.gold
  frame.add_child(disc);mirrors.append(frame)
  var beam=MeshInstance3D.new();beam.mesh=BoxMesh.new()
  beam.material_override=city.mats.lit;beam.cast_shadow=0;g.add_child(beam);rays.append(beam)
  for j in i+1:city.post(a+Vector3((j-i*.5)*.12,.85,.215),.033,.28,"lit",1.,8)
 stone=load("res://models/Stone.glb").instantiate();g.add_child(stone)
 stone.position=pt(281,-6,1.63);stone.scale=Vector3.ONE*7
 var ring=MeshInstance3D.new();ring.mesh=TorusMesh.new();ring.mesh.inner_radius=2.28;ring.mesh.outer_radius=2.4;ring.mesh.rings=48;ring.mesh.ring_segments=6
 ring.material_override=city.mats.flame;ring.cast_shadow=0;g.add_child(ring);qmark=ring;qmark.hide()
 for x in [296,304]:
  var cloth=MeshInstance3D.new();cloth.mesh=BoxMesh.new();cloth.mesh.size=Vector3(1.4,4.3,.09);cloth.position=pt(x,4.7,4.55);g.add_child(cloth);cloth.material_override=city.mats.wine;flags.append(cloth)
 for p in [pt(-10,32,4.4),pt(70,18,4.4),pt(-10,115,2.45),pt(-120,130,2.45),pt(120,28,2.45),pt(0,-26.15,3.1)]:
  var sun=MeshInstance3D.new();sun.mesh=CylinderMesh.new();sun.mesh.top_radius=.33;sun.mesh.bottom_radius=.38;sun.mesh.height=.08;sun.material_override=city.mats.lit;sun.position=p;sun.rotation.x=PI/2
  if p.x>69 and p.z==18:sun.rotation.y=PI/2
  g.add_child(sun)
func hostile(f):
 if f.has("muster"):return muster.hostile()
 if f.has("deserter"):return embers.hostile()
 if f.has("printer"):return vigil.hostile()
 if f.has("deep"):return reign.vault.hostile()
 if f.has("tally"):return convoy.hostile(f)
 if f.has("brine"):return brine.hostile(f)
 if f.has("ward"):return f.angry or f.title==g.society.school.rival
 if f.title in inquiry.HOUNDS:return inquiry.hostile(f)
 if f.title in compact.guards:return compact.hostile(f)
 if f.role=="Queen":return s.duel and s.stage==10
 return f.role=="Homunculus" and s.stage<12
func power():return g.climate.solar.bonus()+advanced_attack()+37+int(s.smith)*15+int(s.stage>=7)*8+int(s.stage>=10)*11
func stash():
 g.society.stash()
 var table={}
 for f in g.cast:
  if f!=g.you:table[f.title]=[f.hp,f.body.position,f.to,f.body.rotation.y]
 s.hp_table=table
 s.endurance=g.you.energy
func sync():
 compact.sync()
 inquiry.sync()
 markets.sync()
 brine.sync()
 convoy.sync()
 reign.sync()
 vigil.sync()
 embers.sync()
 muster.sync()
 book.setup(self)
 if s.duel:qtimer=2.2
 for f in g.cast:
  if s.hp_table.has(f.title):
   var t=s.hp_table[f.title];f.hp=t[0];f.body.position=t[1];f.to=t[2];f.body.rotation.y=t[3]
   if f.hp<=0:f.body.collision_layer=0;f.body.collision_mask=1
 g.society.sync()
 g.you.energy=s.get("endurance",100.)
 if s.stage>=11:retire_queen()
 if s.stage>=12:liberate()
 if s.stage==13:procession()
 if crowned():transfer_crown()
 if s["pass"]:g.gate.position.y=6.6
 update_sun()
func update_sun():
 for i in 3:
  var m=mirrors[i];var idx=s.mirror[i]
  var lit=idx==[1,2,3][i]
  m.get_child(-1).material_override=g.city.mats.lit if lit else g.city.mats.gold
  m.rotation.y=(idx-1)*.68
  var dest=m.position+[Vector3(0,-1,2),Vector3(6,.4,-5.1),Vector3(-6,.4,-6.1),Vector3(3,.75,-3.05)][idx]
  if lit:dest=pt(-25,-117.75,2.45)
  var beam=rays[i];beam.position=(m.position+dest)/2;beam.look_at(dest,Vector3.UP)
  beam.mesh.size=Vector3(.037,.037,m.position.distance_to(dest))
  beam.visible=idx!=0
 light.light_energy=5 if s.mirror==[1,2,3] else .65
func camp(p):
 s.camp=p
 g.you.hp=100;g.you.energy=100
func shift(p,facing=0.):
 g.buffered_strike=0.;g.you.pose.reset_motion();g.mantle.reset()
 g.you.body.position=p;g.you.body.velocity=Vector3.ZERO;g.yaw=facing;g.tilt=-.1;g.you.body.rotation.y=facing+PI
 g.you.attack=-1.;g.you.dodge=-1.;g.update_cam()
func recover(heal):
 if s.duel:
  s.duel=false;queen.hp=270;queen.body.position=queen.home;queen.attack=-1.
 qmark.hide();qtimer=0.
 if heal:
  for f in g.cast:
   if hostile(f) and f.hp>0:f.body.position=f.home;f.attack=-1.
func subdue():
 s.stage=11;s.duel=false;s.spared=false
 retire_queen()
 page("The crown falls","Ysabet drops the black signet. The guards close around her.\nIven’s hand keeps signing the same empty order.\nPut the Stone to the wax before he signs again.")
 g.write_save()
func retire_queen():
 queen.body.position=pt(308,-12);queen.hp=1;queen.attack=-1.;queen.wait=0;queen.body.velocity=Vector3.ZERO
 qmark.hide()
func liberate():
 for f in g.cast:
  if f.role=="Homunculus" and not f.has("brine") and f.title not in compact.guards and f.title not in inquiry.HOUNDS:
   f.attack=-1.;f.body.velocity=Vector3.ZERO
   if f.hp>0:
    var blade=f.rig.find_child("Blade",true,false)
    if blade:blade.hide()
 for cloth in flags:cloth.material_override=g.city.mats.gold
func page(title,txt,menu=""):
 g.screen(title+"\n"+txt+("\n"+g.instruction("E   Continue","Tap Continue") if menu=="" else ""))
 g.menu=menu
func area():
 return caption if g.time<until else ""
func focus_at(p,current,r):
 for tag in points:
  if tag==muster.SUMMONS and s.muster>=4:continue
  if tag in muster.STAKES and (s.muster!=4 or muster.STAKES.find(tag) in s.cut):continue
  var d=p.distance_to(points[tag])
  var reach=2.55 if tag in ["Draw the sun","Palace doors"] else 2.03
  if d<reach and (current==null or d<r):
   current=tag;r=d
 return crossing.focus(self,p,current,r)


func use(t):
 if crossing.use(self,t):return true
 if cubit.use(self,t):return true
 if muster.use(t):return true
 if embers.use(t):return true
 if vigil.use(t):return true
 if reign.use(t):return true
 if convoy.use(t):return true
 if brine.use(t):return true
 if markets.use(t):return true
 if inquiry.use(t):return true
 if compact.use(t):return true
 if shrines.has(t):pray(t);return true
 if portals.has(t):
  if t=="Palace doors" and s.stage<3:
   page("The guard’s writ","No entry without the double seal. Speak with Vey.");return true
  if t=="Leave the palace" and s.duel:
   recover(false)
  if t=="Leave the palace" and s.stage==12:
   s.stage=13;g.sound("sign",-5)
   g.climate.set_conditions(6.85,0)
   procession()
   page("Vesper   •   The first free morning","Iven opens the gates himself. The ink runs off his hands.\n"+("The press prints your evidence. Ysabet faces the city." if s.spared else "The guard leads Ysabet out, stripped of her seal.")+"\nThe homunculi lay down their blades.\n"+("The old families read their names aloud at the gate." if s.pledge=="names" else "The lake ferries carry the displaced families home.")+"\nMeet Iven beneath the arch. He has summoned the court.")
  var data=portals[t]
  shift(data[0],data[1]);camp(data[0]);g.sound("bfh1_wood_hit_01",-16)
  if s.stage==13 and t=="Leave the palace":
   g.climate._indoors=false;g.climate._paint()
  return true
 if t in symbols:
  var i=symbols.find(t)
  s.mirror[i]=(s.mirror[i]+1)%4
  g.sound("bfh1_metal_hit_02",-11);update_sun()
  g.say(["Dawn","Zenith","Dusk"][i]+"   ·   "+["Veiled","I","II","III"][s.mirror[i]]+("   •   The altar catches light" if rays[i].visible and s.mirror[i]==i+1 else "   •   "+g.instruction("E to turn","Tap Use to turn")))
  return true
 match t:
  "Palace sentry":
   if crowned():page("King’s Guard","Long live the King of Heliopolis!");return true
   page("King’s Guard","The writ admits you. Take the doors beneath the gold sun." if s.stage>=3 else "A royal edict bears two marks. Vey needs a witness.")
  "Lieutenant Vey":
   if s.stage<3:return false
   if crowned():page(t,"Your Majesty. We changed the watchword this morning.\nHeliopolis. My father taught it to me in secret.")
   elif s.stage>=12:page(t,"Iven ate with the kitchen boys. First time in seven years.\nNobody needed a pass this morning.")
   else:page(t,steps[s.stage]+"\nThe south road starts behind the first market fire.")
  "Ilan • innkeeper":
   if s.stage==3:
    s.stage=4;s.letters=1
    page("A letter folded into bread","“The king signed away our village. My mother swears\nhe was already under the Black Queen’s hand.\nThe lake archive keeps the original. Take her letter west.”\nA fresh loaf and a bed for the road.")
    s.bread+=1
   elif s.stage>=12:page(t,"The families are back. I need another table.")
   else:page(t,"Beds are free in the Year of the Fox.\nThe archive is west, the glassmakers east.")
   camp(pt(400,3))
  "Nefra • keeper of ink":
   if s.stage==4:
    page("Whose names survive?","“Thoth counts the hours the king has forgotten.\nHis earliest conquest is carved north of the lake.\nPrint the families’ names, or protect their hiding places?”\n1   Name the displaced     2   Hide them in cipher","names")
   elif s.stage>=13:page(t,"I have set the names in type. Families are already writing back." if s.pledge=="names" else "No one has broken the cipher. They reached the boats safely.")
   elif s.pledge!="":page(t,"The conquered court lies north of here.\nFollow the dry channel to the gold stele.")
   else:page(t,"Bring the innkeeper’s letter. I open no one else’s mail.")
   camp(pt(450,3))
  "Read the conquest stele":
   if s.stage==5:
    s.stage=6;s.ink=true
    g.sound("sign",-8)
    page("The Buried Court","Under Iven’s victory list, your chisel uncovers a name.\nHELIOPOLIS. The kingdom he conquered and struck from the maps.\nIven’s first decree gave water to both armies.\nYsabet’s seal covers the channel with an order to burn it.\nA fox turns east beneath a boat. Three strokes of sun.\nDawn takes one. Zenith takes two. Dusk takes three.")
   else:page("Two hands in one decree","Heliopolis. Iven conquered this kingdom and erased its name.\nOne stroke at dawn, two at noon, three at dusk.")
  "Scribe of the oar":
   page("House of the First Oar","“Ra asks for witnesses. Walk from dawn to dusk.\n"+g.instruction("Turn each mirror with E","Tap Use at each mirror")+" until its ray reaches the basin.\nRead the strokes on the stand. One, then two, then three.\nThe light is a gift. No one here is a sacrifice.”")
   camp(pt(-25,-98))
  "Draw the sun":
   if s.stage<6:page("An unread inscription","The vessel holds a word in the hand of Thoth.\nRead the conquered city’s stele first.")
   elif s.mirror!=[1,2,3]:page("The dark vessel","Stand by the three mirrors along the aisle. "+g.instruction("Press E to turn.","Tap Use to turn.")+"\nDawn I   ·   Zenith II   ·   Dusk III")
   elif s.stage==6:
    s.stage=7;s.sky=true;g.sound("sign",-5)
    page("The Eye opens","A hand of light touches the black ink on your palm.\nYour shadow pulls a river out of the empty bowl.\nThe mark becomes gold. The orchard glassworker can bind it.\nSolar tincture   ·   Your blade now strikes harder.")
   else:page("Ra’s sanctuary","Three rays cross the still water. Your reflection stands free.")
  "Teren • glassblower":
   if s.stage==7:
    s.forge=true
    page(t,"“Look through the top of this lens. Now the bottom.\nOne turns the city on its head. The second stands it up.\nPolish them both here. Mind the edges.”")
   else:page(t,"“Ra’s tincture needs a lens before you can work it.\nThe court furnace would boil it away in a heartbeat.”")
  "Polish the glass":
   if s.stage==7 and s.forge:
    s.stage=8;page("A matched pair","In the glass above, you see the king signing.\nIn the glass below, Ysabet moves his wrist.\nReturn west. Enter the palace and find the Fire Witch.")
   else:page("The grinding wheel","Teren guards the lenses. Bring the tincture of Ra.")
  "Ada • beekeeper":
   if s.rescue==0:
    s.rescue=1;page("Smoke among the hives","“My brother Sen went west to cut reeds. He fears the road.\nAsk him what became of our bees. I’ll pay for news.”")
   elif s.rescue==2:
    s.rescue=3;s.coins+=18;s.bread+=3
    page("A hive in exile","“A whole colony on a raft? Leave it to my brother.”\nAda sends three honey loaves to your pack and pays 18 copper.\nThe orchard smith can sharpen your blade.")
   elif s.rescue==3:page(t,"Sen is bringing the bees home by water. Listen at the bridge.")
   else:page(t,"Sen lives by the lake archive. Ask him about the bees.")
  "Sen • reed cutter":
   if s.rescue==1:
    s.rescue=2;page("A hive in exile","“I lashed the hives to the reed beds before the flood.\nTell Ada I’m waiting for the first gentle wind.”")
   else:page(t,"“A man can live on reeds and fish. Bees are harder.”")
  "The orchard smith":
   if s.smith:page(t,"“It’ll hold an edge through the palace gates.”")
   elif s.coins<12:page(t,"A new edge costs 12 copper. Ada needs a messenger.")
   else:page("The orchard smith","A hard edge for a hard road.   +15 attack\n1   Pay 12 copper     "+g.instruction("E   Keep the coin","Close   Keep the coin"),"smith")
  "The last outrider":
   camp(pt(-112,-75))
   page(t,"“My horse heard water under the ridge.\nFollow the cut east until the boat hangs in the sky.”")
  "Hush","Hark":
   if s.stage>=13:
    page(t,"The crowd applauds. A yellow thread unwinds from an empty seat." if s.secret else "The play is over. Someone is still moving behind the screen.");return true
   if t=="Hush":s.hush=true
   else:s.hark=true
   page(t,("“The Queen has banned every joke she understands.\nLuckily she never learned to read music.”" if t=="Hush" else "“We bow twice. Listen for the third pair of feet.\nA yellow sleeve once brushed my face behind the curtain.”")+"\n"+("Both jesters leave a space between them. Look in the east study." if s.hush and s.hark else "Ask the other jester."))
  "The ochre playbill":
   if s.hush and s.hark:
    s.secret=true
    page("A part without a name","Between two inked names a third has been cut away.\nA scrap of yellow wool is caught in the hinge.\nWas someone playing the silence? The paper gives no answer.\nThe witnesses will hear your case.")
   else:page("A silent part","There are three places to bow. Ask both jesters why.")
  "The sealed ledger":
   s.ledger=true;page("The Queen’s private book","Payments to the watch for taking orders behind a screen.\nThe same order appears beside the names of the homunculi.\nThe Black Queen rules through the hand of a living man.")
  "Meret • Fire Witch":
   if s.stage==8:
    s.stage=9;page("Meret   •   The fire has a memory","“First blacken the ink of the buried city. Wash it white.\nLet sunlight turn it yellow. Only then feed it red flame.\nYou hold the ingredients. Work the furnace beside me.”")
   elif s.stage==9:page("The great work","Ink, water, sunlight, fire. In that order.")
   else:page(t,"“If the Stone is yours, decide for yourself where it belongs.\nI have tended this fire for forty years. I will wait.”")
  "The furnace":
   if s.stage!=9:page("Fire under glass","Ask Meret to teach you once you carry the matched lenses.")
   else:furnace()
  "Ysabet • Black Queen":
   if s.stage==10:
    var can=s.secret and s.ledger
    page("The Black Queen","“He still has his pulse. Why would he need his will?”\nBreak the signet to end her command.\n1   Challenge Ysabet\n"+("2   Call the jesters and present the ledger" if can else "Evidence may turn the court against her.   "+g.instruction("E   Withdraw","Tap Close to withdraw")),"trial")
   elif s.stage>=11:page("Under guard","Ysabet turns her ringless hand. No one moves.")
   else:page("Ysabet   •   Black Queen","“I sign nothing. Show me one decree in my own name.”")
  "Iven • Crimson King":
   if s.stage==11:
    s.stage=12;g.sound("sign",-6);liberate()
    page("A king’s own hand","The Stone draws the Queen’s wax out of the king’s palm.\nHis hand shakes. He holds it out, empty.\n“Will you walk with me? I want to hear the square.”\nTake the south doors. The city is waiting.")
   elif s.stage==13:
    if not crowned():
     page("The last act of the Crimson King","Iven takes off his crown.\n“I conquered the old kingdom. I had its name cut from every stone.\nThe Queen had no hold on me then. That was my hand.”\nVey lowers his sword. One by one, the court kneels to you.\nA shaft of sunlight falls across the letters on your rubbing.\n\n"+g.instruction("E   Take the crown and restore the name     Esc   Step back","Tap Continue to take the crown or Cancel to step back."),"coronation")
    elif not s.has("hearing"):council()
    else:page("Iven",("“The first free boat ran with three passengers and a pig.”" if s.hearing=="boats" else "“I spent the morning grinding flour. My hands have blisters.”"))
   elif s.stage>=12:page("Iven","“In the morning I will stand trial for what bears my name.”")
   else:page("The living king","His lips ask you to leave. His fingers draw a fox in the dust.")
  "The Purple Piper":page(t,"“Two voices stop together. Why do I still hear a third?”")
  "Keeper of Hours":page(t,"“The court heard the King’s voice every day.\nThe orders came from behind the Queen’s screen.”")
  "Dame Orra":page(t,"“Gold keeps a scar. Hold the ledger against the light.”")
  "Guard of the ink","Guard of the wax":page(t,"“Show the court two witnesses and the private accounts.”")
  _:
   if t.begins_with("Queen’s hand") or people.has(t):
    page("A free citizen","“I can hear my own thoughts again. The road is open.”")
   else:return false
 return true
func furnace():
 page("The great work   ·   "+str(s.ritual)+"/4",["A sealed vessel waits.","The matter is black.","The ash is washed white.","The glass fills with yellow light."][s.ritual]+"\n1   Sunlight      2   Water      3   Flame      4   Ink\nChoose the next operation. "+g.instruction("E pauses the work.","Tap Close to pause."),"brew")
func choice(k):
 if book.choice(k):return true
 if porter.choice(self,k):return true
 if crossing.choice(self,k):return true
 if cubit.choice(self,k):return true
 if muster.choice(k):return true
 if embers.choice(k):return true
 if vigil.choice(k):return true
 if reign.choice(k):return true
 if convoy.choice(k):return true
 if brine.choice(k):return true
 if g.menu in ["dress","both"] and k==KEY_1 and crowned():
  s.traveller=not s.get("traveller",false)
  g.armour(g.you,true,not s.traveller)
  g.screen("");g.write_save()
  return true
 if markets.choice(k):return true
 if inquiry.choice(k):return true
 if compact.choice(k):return true
 if g.menu=="coronation" and k in [KEY_E,KEY_ENTER] and not crowned():
  s.realm="Heliopolis"
  transfer_crown()
  g.sound("sign",-5)
  page("Crimson King of Heliopolis","You lift the crown. The square falls quiet.\n“I give this land back the name it bore before the conquest.\nFrom this day, our kingdom shall be called Heliopolis.”\n\nAn old woman by the ovens says it first.\nBy the time the echo reaches the river, everyone is saying it.\n\n"+g.instruction("E   ","Tap Continue   ·   ")+("Return to the square" if s.has("hearing") else "Issue your first decree"),"proclaimed")
  g.write_save();return true
 if g.menu=="proclaimed" and k in [KEY_E,KEY_ENTER]:
  if s.has("hearing"):g.screen("")
  else:council()
  return true
 if g.menu=="hearing" and k in [KEY_1,KEY_2]:
  s.hearing="boats" if k==KEY_1 else "bread"
  if k==KEY_1:s.fare=true
  page("Your first decree   •   Heliopolis","The ferries will sail at the king’s expense." if k==KEY_1 else "Tavi now sells a loaf for a single copper.")
  g.write_save();return true
 if g.menu=="prayer" and k in [KEY_1,KEY_2]:
  s.blessing=shrines[prayer][2 if k==KEY_1 else 3].get_slice(" ",0)
  g.screen("");g.sound("sign",-10);g.say("Blessing   ·   "+blessing());g.write_save()
  return true
 if g.menu=="brew" and k in [KEY_1,KEY_2,KEY_3,KEY_4]:
  if k==[KEY_4,KEY_2,KEY_1,KEY_3][s.ritual]:
   s.ritual+=1;g.sound("bfh1_metal_hit_02",-14)
   if s.ritual==4:
    s.stage=10;s.stone=true;g.sound("sign",-6)
    page("The Philosopher’s Stone","A red crystal rises from the crucible.\nIt holds a single image of the king’s hand, unbound.\nConfront Ysabet. A ledger and the jesters can avert a duel.")
   else:furnace()
  else:
   s.ritual=0;page("The glass cools","The materials settle back into their bowls. Nothing is lost.\nBlack ink, clear water, sunlight, red flame. Try again.")
 elif g.menu=="trial" and k==KEY_1:
  g.screen("");s.duel=true;qtimer=2.2;queen.wait=.4;camp(pt(300,3));g.say("Break the signet   ·   Leave the red circles")
 elif g.menu=="trial" and k==KEY_2 and s.ledger and s.secret:
  s.spared=true;s.stage=11;retire_queen()
  page("A joke the whole court understood","Hush reads the order. Hark repeats it in Ysabet’s voice.\nThe guards compare the private ledger. They seize her ring.\nA third bow falls on an empty tile. Go to Iven.")
 elif g.menu=="names" and k in [KEY_1,KEY_2]:
  s.pledge="names" if k==KEY_1 else "cipher";s.stage=5
  page("The archive opens",("The press rolls. Families will reclaim their names." if k==KEY_1 else "The ledger folds into a cipher. The refugees stay hidden.")+"\nTravel north to the stele. Read beneath the royal inscription.")
 elif g.menu=="smith" and k==KEY_1 and s.coins>=12:
  s.coins-=12;s.smith=true;g.screen("");g.say("Tempered sword   ·   +15 attack")
 else:return false
 g.write_save();return true

func muster_locator():
 return [muster.CHAIR,points[muster.CHAIR]]
func goal():
 if muster.active():return muster.goal()
 if s.get("porter_case")=="heard" and pos.x<250:return [porter.BATA,g.society.roll[porter.BATA].body.position]
 if crossing.open(s) and pos.x<250:return crossing.goal(self)
 if cubit.open(s) and pos.x<250:return cubit.goal(self)
 if s.muster==8 and pos.x<250:return muster_locator()
 if embers.active():return embers.goal()
 if vigil.active():return vigil.goal()
 if pos.x>843:return [vigil.EXIT,points[vigil.EXIT]]
 if reign.active():return reign.goal()
 if pos.x>735:return [reign.EXIT,points[reign.EXIT]]
 if convoy.active() and pos.x<250:return convoy.goal()
 if brine.active():return brine.goal()
 if inquiry.active():return inquiry.goal()
 var stage=s.stage
 if pos.x>525 or (compact.active() and pos.x<250):return compact.goal()
 if stage==13 and pos.x<250 and (not crowned() or not s.has("hearing")):return ["First decree" if crowned() else "Meet Iven",people["Iven • Crimson King"].body.position]
 var destination=["","","","Hart’s Rest inn","Archive of Thoth","Read the conquest stele","Draw the sun","Orchard workshop","Palace doors","The furnace","Ysabet • Black Queen","Iven • Crimson King","Leave the palace","Lieutenant Vey"][stage]
 if pos.x>250:
  if pos.x<350:
   if stage==8:destination="Meret • Fire Witch"
   elif stage<8 or stage==13:destination="Leave the palace"
  elif pos.x<425:destination="Ilan • innkeeper" if stage==3 else "Leave the inn"
  elif pos.x<475:destination="Nefra • keeper of ink" if stage==4 else "Leave the archive"
  else:destination=("Polish the glass" if s.forge else "Teren • glassblower") if stage==7 else "Leave the workshop"
 elif stage==3 and pos.z<32 and pos.x>-24 and pos.x<69 and pos.z>-30:return ["South gate",pt(-10,33)]
 elif stage==6:
  for i in 3:
   if s.mirror[i]!=i+1:
    destination=symbols[i];break
 elif stage>=8 and stage<13:destination="Palace doors"
 if destination=="Lieutenant Vey":return ["Rose Market",pt(-2,14.7)]
 if people.has(destination):return [destination.split(" •")[0],people[destination].body.position]
 return [destination.replace("Read the conquest stele","Buried Court"),points[destination]]
func items():
 var extra="\n"+markets.journal()
 if s.parcel in range(1,7):
  g.menu="dispatch"
  extra+="\n1   "+("Follow the crown" if markets.tracking() else "Follow the parcel")
 var a=[]
 if crowned():
  a.append("Royal crown")
  var both=g.menu=="dispatch"
  g.menu="both" if both else "dress"
  if both:extra=extra.replace("1   Follow","2   Follow")
  extra+="\n1   "+("Wear the royal armour" if s.get("traveller",false) else "Wear the travelling cloak")
 if s.letters:a.append("Ilan’s letter")
 if s.ink:a.append("Stele ink")
 if s.sky:a.append("Solar tincture")
 if s.stage>=8:a.append("Matched lenses")
 if s.get("sun_edge",false):a.append("Black glass")
 if s.stone:a.append("Philosopher’s Stone")
 return "\n"+("Tempered" if s.smith else "Iron")+" sword   ·   "+str(power())+" attack   ·   Blessing   "+blessing()+"\n"+"   ·   ".join(a.slice(0,3))+"\n"+"   ·   ".join(a.slice(3))+extra
func clock_text():
 var h=g.climate.hour
 return "%02d:%02d   ·   "%[int(h),int(fmod(h,1.)*60)]+["Clear","Rain","Thunderstorm"][g.climate.weather]
func journal():
 if g.society.silver.tracking():g.society.silver.journal();return
 if g.society.night.tracking():g.society.night.journal();return
 if markets.tracking():
  page("The winter light",markets.journal()+"\nCarry the parcel to the striped stall.\n"+g.instruction("I   Open your pack after closing to change the compass.","Use Pack to change the compass."))
  return
 if s.get("porter_case")=="heard":porter.journal(self);return
 if crossing.open(s):crossing.journal(self);return
 if cubit.open(s):cubit.journal(self);return
 if muster.active():muster.journal();return
 if embers.active():embers.journal();return
 if vigil.active():vigil.journal();return
 if reign.active():reign.journal();return
 if convoy.active():convoy.journal();return
 if brine.active():brine.journal();return
 if inquiry.active():inquiry.journal();return
 if compact.active():compact.journal();return
 var hint={0:g.instruction("H   Controls      M   Roads      T   Wait six hours","More for controls and rest   ·   Map for roads"),1:"The south bridge has no lock. The north bridge has a winch.",2:"Bring the cloth back to Rose Market.",3:"Look for a sun over the door on the south side of the village.",4:"The lake bridge runs west from Hart’s Rest.",5:"Keep west at the bend above the reeds.",6:"Dawn I   ·   Zenith II   ·   Dusk III. "+g.instruction("Turn each mirror with E","Tap Use at each mirror")+".",7:"Take the high road east to the orchards, then turn south.",8:"Pass the two jesters, then turn left.",9:"Black ink, white water, yellow sun, red flame.",10:"A ledger and playbill in the east may spare blood. Ask both jesters.",11:"The Stone draws out the wax.",12:"Take the southern doors.",13:"Hush and Hark still leave the third bow empty."}
 var task=steps[s.stage]
 if s.stage==13:
  task="Speak to Iven by the palace arch to accept the crown."
  if crowned():
   task="You rule Heliopolis. Meet Iven to issue your first decree."
   if s.has("hearing"):task="King of Heliopolis   ·   "+("Free ferries" if s.hearing=="boats" else "Bread for one copper")
  if s.bow==8:hint[13]="The third bow   ·   "+("Public record" if s.verdict=="publish" else "Royal pardon")
  else:hint[13]="Iven struck the name Heliopolis from the map after his conquest."
 var text=task+"\n"+hint[s.stage]+"\n\n"+["Sela needs a courier near Vey.","Bring a live toad from the west quay to Sela.","Return to Sela at Rose Market.","Sela has her toad."][s.witch]+"\n"+["Ada keeps bees near the inn.","Ask Sen by the archive about Ada’s bees.","Carry Sen’s news back to Ada.","Ada’s bees are safe."][s.rescue]
 if s.stage>=8:text+="\nLedger "+("found" if s.ledger else "missing")+"   ·   Third bow "+("witnessed" if s.secret else "unknown")
 page("Day "+str(g.climate.solar.day)+"   ·   "+clock_text()+"   "+g.climate.solar.title(),text)
func map_view():
 if not g.atlas:return
 g.screen(" ");g.menu="map";g.atlas.show()
func wait_hours():
 if combat_near or s.duel:g.say("Find shelter from the fight first");return
 g.climate.set_conditions(fmod(g.climate.hour+6.,24.),g.climate.weather)
 g.say(clock_text());g.write_save()
func tick(dt):
 crossing.tick(self,dt)
 brine.tick(dt)
 convoy.tick(dt)
 reign.tick(dt)
 vigil.tick(dt)
 embers.tick(dt)
 muster.tick(dt)
 markets.tick()
 compact.tick()
 if blessing()=="Tide" and pos.x<250 and g.climate.weather>0 and not combat_near:
  g.you.hp=minf(100.,g.you.hp+dt*1.8)
 temple.visible=pos.distance_squared_to(temple.position)<13225
 light.visible=temple.visible
 stone.visible=s.stage==9 and pos.x>250
 if stone.visible:stone.rotation.y+=dt
 for i in landmarks.size():
  if pos.distance_squared_to(landmarks[i])<25 and zone!=str(i):
   zone=str(i);caption=["Hart’s Rest","Lake of Thoth","The Buried Court","Thunder Ridge","Sanctuary of Ra","Glass Orchard"][i];until=g.time+3.6
   if not combat_near:s.camp=landmarks[i]
 if s.duel:
  qtimer-=dt
  if qtimer<1.25 and not qmark.visible:
   qspot=pos;qmark.position=qspot+Vector3(0,.06,0);qmark.show();g.sound("scrape-2",-12)
  if qtimer<=0:
   qtimer=4.5;qmark.hide();g.sound("bfh1_metal_hit_04")
   if pos.distance_to(qspot)<2.4 and g.you.dodge<0:
    g.you.hp-=18;g.you.hurt=1.
    if g.you.hp<=0:g.respawn()
const shrines={
 "Sobek & Thoth":["The drowned toll","Sobek waits below the ferry. On the bank, Thoth records\na name the toll keeper insists he never heard.","Tide   ·   Recover health in the rain","Silver   ·   Tavi charges two copper for bread"],
 "Anubis & Osiris":["The feather on the scale","Anubis tends the balance in the court of Osiris.\nOn the empty bank, a green shoot splits the paving stones.","Feather   ·   Rolling costs less stamina","Harvest   ·   Bread restores all health"],
 "Horus & Ra":["The eye of the hawk","The falcon keeps watch over the pass. When Ra climbs\nabove the cliffs, every shield turns to fire.","Watch   ·   Guard for half the cost","Summer   ·   +12 attack in daylight"],
 "Seth & Isis":["A wing struck by lightning","Seth tears a sail from the mast. Beneath the wings of Isis,\nthe youngest sailor makes it home on foot.","Bolt   ·   +20 attack during storms","Wings   ·   Sprint faster outside combat"]
}
var prayer=""
func pray(t):
 prayer=t
 var a=shrines[t]
 page(a[0],a[1]+"\nOnly one blessing travels with you.\n1   "+a[2]+"\n2   "+a[3]+"\n"+g.instruction("E   Keep your present blessing","Tap Close to keep your present blessing"),"prayer")
func blessing():
 return s.get("blessing","None")
func advanced_attack():
 if not g.climate:return 0
 if blessing()=="Summer" and g.climate.hour>=6 and g.climate.hour<18:return 12
 if blessing()=="Bolt" and g.climate.weather==2:return 20
 return 0
func price():
 if s.standing.get("Rose Watch",0)<0:return 4
 if s.get("water_law","")=="grain":return 1
 if s.standing.get("Rose Watch",0)>0:return 1
 if s.get("hearing","")=="bread":return 1
 return 2 if blessing()=="Silver" else 3
func procession():
 for part in [["Iven • Crimson King",1.32,-15],["Hush",-2.3,-10],["Hark",2.75,-10],["The Purple Piper",-2.6,-7],["Keeper of Hours",2.7,-7]]:
  var f=people[part[0]]
  f.body.position=pt(part[1],part[2]);f.body.velocity=Vector3.ZERO
  f.body.rotation.y=PI if part[0].begins_with("Iven") else (1.5 if part[1]<0 else -1.5)



func crowned():
 return s.get("realm","")=="Heliopolis"
func council():
 page("Heliopolis   •   Your first decree","The keeper of the purse opens a ledger on the palace steps.\n“Your Majesty, the treasury will cover one of these.”\n1   Pay the boatmen. Free the crossing.\n2   Fill the public ovens. Cut the price of bread.\n"+g.instruction("E   Decide later","Tap Close to decide later"),"hearing")
func transfer_crown():
 var heir=g.you.get("base_model",g.you.rig).find_child("Head",true,false)
 if heir.has_node("RoyalCrown"):return
 var former=people["Iven • Crimson King"].rig.find_child("Head",true,false)
 # The last five material surfaces of Iven’s sculpt form the removable circlet.
 var skin=ArrayMesh.new()
 var gold=ArrayMesh.new()
 var source=former.mesh
 for i in source.get_surface_count():
  var dst=gold if i>=8 else skin
  dst.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,source.surface_get_arrays(i))
  dst.surface_set_material(dst.get_surface_count()-1,source.surface_get_material(i))
 former.mesh=skin
 var crown=MeshInstance3D.new()
 crown.name="RoyalCrown";crown.mesh=gold
 crown.scale=Vector3(1.13,1.,1.12);crown.position=Vector3(0,.028,0)
 heir.add_child(crown)
 preload("res://regalia.gd").mantle(g.you)
 g.mantle.fit(g.you.cloak)
 g.armour(g.you,true,not s.get("traveller",false))
 caption="Heliopolis";until=g.time+4.
