extends RefCounted
const Basin=preload("res://saltreach.gd")
const COURIER="Leda • salt courier"
const FIRE="Ner • kiln tender"
const BOAT="Ari • salvage captain"
const CENSUS="The salt census"
const CRANK="Lift the cages"
const SPINDLE="Wind the pennants"
const SEAL="The drowned seal"
const COURT="The open bench"
const LOCKS=["The lead shackle","The middle shackle","The last shackle"]
const CACHE=["A red float","A glass float","A pitch float"]
const TITHE="The Collector"
const GALE="Gale of the Ninth"
const BAILIFFS=["Keel breaker","The keel’s shadow"]
const TASK=[
 "Speak to Leda on the north side of Saffron Ford.",
 "Find Ner at Whitekiln. Take the southern fork from the mill road.",
 "Read the census cut into the stones at Sleepers.",
 "Question Ari in Wreck Bay about the missing ferry.",
 "Raise the cages at Chain Lift. The Collector holds the brake.",
 "Release three crews. Work from the lightest load to the heaviest.",
 "Return to Ari at Wreck Bay and decide who owns the ship.",
 "Carry the flag orders to Wind Stair and set the pennants.",
 "Cross the south ridge to Storm Keep. Defeat Gale and take the seal.",
 "Take the drowned seal to the council in Ash Weir.",
 "Hear the verdict at the open bench at Whitekiln."]
var g
var c:
 get:return g.story
var s:
 get:return g.state
var sites={}
var foes={}
var cages=[]
var lines=[]
var crews=[]
var vanes=[]
var marker
var countdown
var bolt
var afterglow=0.
var charge=0.
var warning=false
var last=-1
var mast
var plaque

func at(i,x,z):
 return Basin.foot(Basin.SITES[i])+Vector3(x,.05,z)

func spot(t,p):
 sites[t]=p;c.points[t]=p
 var city=g.city
 city.post(p+Vector3.UP*.54,.39,1.11,"cut",.77,8)
 city.post(p+Vector3.UP*1.12,.46,.09,"gold",.93)
 city.post(p+Vector3.UP*1.23,.22,.16,"lit",.54,6)

func piece(p,size,key):
 var m=MeshInstance3D.new()
 m.mesh=BoxMesh.new();m.mesh.size=size;m.material_override=g.city.mats[key]
 m.position=p;g.add_child(m)
 return m

# Batch within a single moving assembly so each lock still raises its own crew.
func cage_batch(root,centres,size,key):
 var mesh=BoxMesh.new()
 mesh.size=size
 var group=MultiMesh.new()
 group.transform_format=MultiMesh.TRANSFORM_3D
 group.mesh=mesh
 group.instance_count=centres.size()
 for i in centres.size():group.set_instance_transform(i,Transform3D(Basis.IDENTITY,centres[i]))
 var batch=MultiMeshInstance3D.new()
 batch.multimesh=group
 batch.material_override=g.city.mats[key]
 root.add_child(batch)

func build(game):
 g=game
 for row in [[COURIER,Vector3(-297,.08,99),"Witch"],[FIRE,at(0,3,-3),"Citizen"],[BOAT,at(1,-3,-2),"Guard"]]:
  var f=g.actor(row[2],row[1],row[0],PI)
  c.people[f.title]=f
 spot(CENSUS,at(5,3,-2));spot(CRANK,at(3,-3,3))
 spot(SPINDLE,at(4,3,-2));spot(SEAL,at(2,0,7));spot(COURT,at(0,-3,3))
 for i in 3:
  spot(LOCKS[i],at(3,(i-1)*8,10))
  var line=piece(at(3,(i-1)*8,13)+Vector3.UP*4.8,Vector3(.14,4.5,.14),"iron")
  lines.append(line)
  var root=Node3D.new();g.add_child(root)
  var bars=[]
  for j in 9:
   var a=TAU*j/9.
   bars.append(Vector3(.98*sin(a),1.3,.98*cos(a)))
  cage_batch(root,bars,Vector3(.093,2.6,.093),"iron")
  cage_batch(root,[Vector3.UP*.14,Vector3.UP*2.55],Vector3(2.17,.16,2.17),"oak")
  root.position=at(3,(i-1)*8,13);cages.append(root)
  for side in [-1,1]:
   var person=preload("res://marketfolk/citizen.gd").new()
   root.add_child(person)
   person.setup(["Traveler","Merchant","Mason"][i],person.ROLES[2*i+(1 if side>0 else 0)],"None")
   person.position=Vector3(side*.37,.23,.15*side)
   person.rotation.y=PI+side*.22
   person.play_clip("Rest" if side<0 else "Look")
   person.player.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
   person.player.advance(.17*i)
   crews.append(person)
  var vane=piece(at(4,6,5-i*4)+Vector3.UP*3.7,Vector3(2.9,.27,.32),"gold")
  vanes.append(vane)
  var q=[Vector2(-304,302),Vector2(-767,313),Vector2(-417,353)][i]
  spot(CACHE[i],Basin.foot(q)+Vector3(2.,.15,1.))
 mast=piece(at(1,13,8)+Vector3.UP*4.6,Vector3(4,.94,.14),"wine")
 plaque=piece(at(0,-3,3)+Vector3.UP*2.,Vector3(2.4,1.6,.22),"gold")
 for row in [[TITHE,at(3,2,3),386],[GALE,at(2,0,4),604],[BAILIFFS[0],at(4,1,5),170],[BAILIFFS[1],at(4,-3,-6),180]]:
  var f=g.actor("Homunculus",row[1],row[0],PI)
  f.hp=row[2];f.brine=true
  if f.title in [TITHE,GALE]:
   preload("res://duelist.gd").new().equip(f,"Tide" if f.title==TITHE else "Beacon")
  foes[f.title]=f;c.people[f.title]=f
 marker=MeshInstance3D.new();marker.mesh=TorusMesh.new()
 marker.mesh.inner_radius=2.7;marker.mesh.outer_radius=2.89;marker.mesh.rings=36;marker.mesh.ring_segments=6
 marker.material_override=g.city.mats.flame;marker.cast_shadow=0;g.add_child(marker)
 marker.hide()
 countdown=MeshInstance3D.new()
 countdown.mesh=marker.mesh
 countdown.material_override=g.city.mats.lit
 countdown.cast_shadow=0
 marker.add_child(countdown)
 # Single static broken stroke. No light source, flicker or screen pulse.
 bolt=MeshInstance3D.new()
 var shape=SurfaceTool.new()
 shape.begin(Mesh.PRIMITIVE_TRIANGLES)
 var trail=[Vector3.ZERO,Vector3(.16,1,.09),Vector3(-.21,2,.12),Vector3(.39,3.3,-.27),Vector3(.01,4.6,.1),Vector3(1.1,7,.2),Vector3(.75,8.2,-.46),Vector3(2.1,13,.2)]
 for j in range(1,trail.size()):
  for axis in [Vector3.RIGHT,Vector3.FORWARD]:
   var edge=axis*.048
   for idx in [0,1,2,2,1,3,2,1,0,3,1,2]:
    shape.add_vertex(trail[j-1+int(idx/2)]+(edge if idx%2 else -edge))
 shape.generate_normals()
 bolt.mesh=shape.commit()
 bolt.material_override=g.city.mats.lit
 bolt.cast_shadow=0
 g.add_child(bolt);bolt.hide()

func sync():
 s.merge({"brine":0,"floats":[],"unlocked":[],"signal":0,"cargo":"","salt_law":"","ransom":false,"crew":""})
 mast.visible=s.cargo!=""
 mast.material_override=g.city.mats.sea if s.cargo=="fleet" else g.city.mats.wine
 plaque.visible=s.brine==11
 plaque.material_override=g.city.mats.gold if s.salt_law=="wages" else g.city.mats.sea
 for i in 3:
  lines[i].visible=i not in s.unlocked
  cages[i].position.y=at(3,0,0).y+(4.5 if i in s.unlocked else 0.)
  for j in 2:crews[2*i+j].visible=i not in s.unlocked
  vanes[i].rotation.z=.8 if i<s.signal else -.8

func active():
 return s.bow==8 and s.brine<11

func hostile(f):
 if f.title==TITHE:return s.brine==4 and not s.ransom
 if f.title==GALE:return s.brine==8
 return s.brine==7 and s.cargo=="fleet"

func goal():
 var t=[COURIER,FIRE,CENSUS,BOAT,CRANK,LOCKS[[1,0,2][mini(2,s.unlocked.size())]],BOAT,SPINDLE,SEAL,c.compact.HALLS[2],COURT][s.brine]
 if c.pos.x>250:
  if c.pos.x>625 and s.brine==9:return ["Oss",c.people[c.compact.SPEAKERS[2]].body.position]
  if c.pos.x>525:
   var exit_name="Leave "+c.compact.HALLS[clampi(roundi((c.pos.x-550)/50),0,2)]
   return [exit_name,c.points[exit_name]]
  t="Leave the palace" if c.pos.x<350 else ["Leave the inn","Leave the archive","Leave the workshop"][clampi(roundi((c.pos.x-400)/50),0,2)]
 if c.people.has(t):return [t.get_slice(" •",0),c.people[t].body.position]
 return [t,c.points[t]]

func journal():
 var clue=TASK[s.brine]
 if s.brine==5:clue+="\nTwo hands, three hands, then seven. Read the marks on each."
 if s.brine==7:clue+="\nThe dead speak first. Then water. Then fire."
 if s.brine==8:clue+="\nWhen the storm ring closes, move or roll. Use the recovery."
 c.page("The king’s debt   •   %d / 11"%s.brine,clue+"\nLost floats %d / 3   ·   Crew seals %d / 3"%[s.floats.size(),s.unlocked.size()]+"\nThe red float is east, the glass west, pitch on the middle road.")

func tick(dt):
 if c.pos.z>165 and c.pos.x< -245:
  for i in 6:
   var p=at(i,0,0)
   if p.distance_squared_to(c.pos)<19*19 and last!=i:
    last=i;c.caption=Basin.LABELS[i];c.until=g.time+3.
    if i in [0,1,5] and not c.combat_near:s.camp=at(i,0,-4)
 if c.pos.distance_squared_to(at(3,0,12))<900:
  for person in crews:
   if person.visible:person.player.advance(dt)
 if bolt.visible:
  afterglow-=dt
  if afterglow<=0.:bolt.hide()
 var boss=foes[GALE]
 if not hostile(boss) or boss.hp<=0 or c.pos.distance_to(boss.body.position)>14.:
  marker.hide();warning=false;charge=2.45
  return
 charge-=dt
 if charge<1.21 and not warning:
  warning=true;marker.position=c.pos+Vector3.UP*.09;marker.show();g.sound("scrape-2",-10)
  g.say("Lightning   ·   Leave the ring")
 if warning:
  var fraction=clampf(charge/1.21,.035,1.)
  countdown.scale=Vector3(fraction,1.,fraction)
  marker.scale.y=1.+1.7*(1.-fraction)
 if charge<=0.:
  marker.hide();warning=false;charge=2.83 if boss.hp<300 else 4.1
  boss.wait=1.06;boss.rig.stagger(boss,false)
  g.say("Lightning passed   ·   Gale is recovering");g.ttl=1.05
  if not s.get("mute_flash",false):
   bolt.position=marker.position;bolt.show();afterglow=.18
  g.sound("bfh1_metal_hit_04",-8)
  if marker.position.distance_to(c.pos)<2.86 and g.you.dodge<0:
   g.you.hp-=26;g.you.hurt=1.
   if g.you.hp<=0:g.respawn()

func use(t):
 if t in CACHE:
  if t in s.floats:c.page(t,"Only the cord remains.")
  else:
   s.floats.append(t);s.coins+=5
   if s.floats.size()==3:s.draught=true;s.bread+=3
   c.page(t,["A deckhand’s pay is sewn into the seam.","A lead key is sealed behind the glass.","The third cord bears the Collector’s own mark."][CACHE.find(t)]+"\nLost floats %d / 3. Each holds five copper."%s.floats.size()+("\nA complete salvage claim. The Collector must yield.\nThree loaves and a draught." if s.floats.size()==3 else ""))
  return true
 if t in foes:
  c.page(t,"The blade stays in its scabbard. A ribbon of salt binds the wrist.")
  return true
 if t==c.compact.SPEAKERS[2] and s.brine==9:
  c.page("Oss • A claim on the crown","Oss scrapes the salt from the seal. Under it is Iven’s first law.\nThe lift took a worker for each boat that missed its toll.\n“Your council inherited the debt. How will you settle it?”\n1   Pay wages in copper     2   Give the crews the lift","saltlaw")
  return true
 if not sites.has(t) and t not in [COURIER,FIRE,BOAT]:return false
 if not active():
  c.page(t,"The crews own the lift." if s.salt_law=="shares" else "The wage rolls are open for inspection." if s.brine==11 else "Salt cakes the ledger. The Piper has yet to finish the inquiry.")
  return true
 if t==COURIER and s.brine==0:
  s.brine=1
  c.page("A letter that weighs a pound","Leda unfolds a sheet of salt. You can read it through your glove.\n“Six boats missed the toll. The court has taken six people.\nMy sister was one. Ask Ner at Whitekiln who signed the order.”\nTurn south from the mill road at the copper cairn.")
 elif t==FIRE and s.brine==1:
  s.brine=2;s.bread+=3;c.camp(at(0,0,-4))
  c.page("A hollow brick","Ner breaks a brick over his knee. The centre holds a roster.\n“Half these people died before I was born. Find their stones\nat Sleepers. See which names the court still draws wages for.”\nThree loaves   ·   Refuge established")
 elif t==CENSUS and s.brine==2:
  s.brine=3
  c.page("Double entry","Twelve names. Six are carved twice, once as sailors and once\nas boats. The salt office calls both cargo. Ari signed every line.\nOn the back you find a flag order. Bone, water, fire.")
 elif t==BOAT and s.brine==3:
  c.page("Ari • The salvage captain","“My ship is wrecked. The court has no right to its people.\nTake my rope to the lift, or find the three floats to prove it.”\n1   Take the brake by force     2   Present all three floats","claim")
 elif t==CRANK and s.brine==4:
  if hostile(foes[TITHE]) and foes[TITHE].hp>0:c.page(t,"Break the Collector’s hold or present three floats to Ari.")
  else:
   s.brine=5
   c.page(t,"The brake gives. The lines are knotted by the hands each takes.\nStart with two hands. Three next. Leave seven for last.")
 elif t==BOAT and s.brine==4:
  c.page(t,"“All three floats will make him yield.”\n1   Hold to the fight     2   Present all three floats","claim")
 elif t in LOCKS and s.brine==5:
  var i=LOCKS.find(t)
  if i in s.unlocked:c.page(t,"The crew are already clear.")
  elif i!=[1,0,2][s.unlocked.size()]:c.page(t,"This line needs %d hands. The beam twists. Try another."%[3,2,7][i])
  else:
   s.unlocked.append(i)
   if s.unlocked.size()==3:s.brine=6
   sync()
   c.page(t,["Three hands. A man with rope burns climbs out.","Two hands. Leda’s sister blinks at the light.","Seven hands. The last crew carry a broken oar to Ari."][i])
 elif t==BOAT and s.brine==6:
  c.page("A broken oar","The freed sailors ask for the ship. Ari offers a counterseal\nif you leave the hull to her. The watch knows that seal.\n1   Give the crews a fleet and face the watch\n2   Take safe conduct and leave Ari the salvage","fleet")
 elif t==SPINDLE and s.brine==7:
  if hostile(foes[BAILIFFS[0]]) and (foes[BAILIFFS[0]].hp>0 or foes[BAILIFFS[1]].hp>0):c.page(t,"Two keel guards bar the stair. Clear both sides.")
  else:flags()
 elif t==SEAL and s.brine==8:
  if foes[GALE].hp>0:c.page(t,"The Ninth still holds the seal. Dodge the circle of fire.")
  else:
   s.brine=9
   c.page(t,"The storm dies. A bronze seal clatters down the steps.\nOnly the council at Ash Weir can break the wax around it.")
 elif t==COURT and s.brine==10:
  s.brine=11;sync()
  s.coins+=18 if s.salt_law=="wages" else 6
  if s.salt_law=="shares":s.fare=true
  c.page("An open bench",("A blue board replaces the tariff. Every crossing is free.\nThe lift belongs to the hands that turn it." if s.salt_law=="shares" else "Ner nails a gold wage board above the ovens.\nFor the first time a worker signs a receipt with her own name.")+"\n"+("The crews sail under their own flag." if s.cargo=="fleet" else "Ari’s flag still flies above the bay."))
 else:c.page(t,TASK[s.brine])
 return true

func flags():
 c.page("Signals   •   %d / 3"%s.signal,"The census gives the order. Bone, water, fire.\n1   Red     2   Ivory     3   Blue","flags")

func choice(k):
 if g.menu=="flags" and k in [KEY_1,KEY_2,KEY_3]:
  if k!=[KEY_2,KEY_3,KEY_1][s.signal]:
   s.signal=0;c.page("The ropes slip","All three flags fall. Check the order at Sleepers.")
  else:
   s.signal+=1
   if s.signal==3:
    s.brine=8;s.bread+=4;c.camp(at(4,0,-4))
    c.page("The ridge opens","A signal answers from Storm Keep. Gale of the Ninth has seen you.\nHer lightning strikes where you stood a heartbeat before.\nFour loaves   ·   Refuge established")
   else:flags()
  sync()
 elif g.menu=="claim" and k in [KEY_1,KEY_2]:
  if k==KEY_2 and s.floats.size()<3:c.page("Broken claim","You need all three floats. The journal marks the three roads.")
  else:
   s.ransom=k==KEY_2;s.brine=4;c.camp(at(1,0,-4))
   c.page("The lift",("The Collector lowers the blade." if s.ransom else "The Collector is sworn to the brake. Expect a heavy counter.")+"\nGo south by the wrecks. Use the crank beyond the crane.")
 elif g.menu=="fleet" and k in [KEY_1,KEY_2]:
  s.cargo="fleet" if k==KEY_1 else "safe";s.brine=7;sync()
  c.camp(at(1,0,-4));s.bread+=3
  if k==KEY_1:s.standing["Weir guild"]=s.standing.get("Weir guild",0)+2
  c.page("Wind Stair","The flag ropes hang east of the storm ridge.\nTake the middle road through Sleepers. Three loaves packed.")
 elif g.menu=="saltlaw" and k in [KEY_1,KEY_2]:
  s.brine=10;s.salt_law="wages" if k==KEY_1 else "shares"
  c.page("Ash Weir","Oss stamps the judgment. Read it at the open bench in Whitekiln.")
 else:return false
 g.write_save()
 return true
