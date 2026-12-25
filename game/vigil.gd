extends RefCounted
# The day clerk and night porter belong to the civic roll. The print
# room itself is on a different clock from the outdoor lantern patrol.
const CLERK="Jori • scribe"
const PORTER="Wren • lamplighter"
const INK="Nefra • keeper of ink"
const LENDER="Daro"
const ROOM="The counting house"
const EXIT="Leave the counting house"
const SHELVES=["Empty beds","Paid mourners","False burials"]
const TABLE="The proof press"
const FINAL="Dame Orra"
const GUARDS=["The compositor","The binder"]
const TASK=[
 "Ask the archivist inside the Archive of Thoth about the glass clapper.",
 "Follow the missing wage to Daro, on the east bank in Rose Market.",
 "Find Jori the scribe in Saffron Ford during the day. Settle outstanding fines with the Ford guild first.",
 "Meet Wren in High Choir during the night shift. Clear any Choir warrant.",
 "Enter the counting house on the north side of Ash Weir.",
 "Search the three shelves in any order. Stay out of the amber paths. Open the press after collecting the records.",
 "Bring the proof to the archivist. Choose how to handle the stolen names.",
 "Deliver the list to Dame Orra in the palace."]
var g
var r:
 get:return g.story.reign
var c:
 get:return g.story
var s:
 get:return g.state
var guards=[]
var beams=[]
var books=[]
var seen=0.
func active():
 return s.get("supply",0)==8 and s.vigil<8
func p(x,z,h=.05):
 return Vector3(880+x,h,z)
func build(game):
 g=game
 var entry=r.ground(Vector2(-748,77))
 c.points[ROOM]=entry;c.points[EXIT]=p(0,24)
 c.portals[ROOM]=[p(0,21),0.]
 c.portals[EXIT]=[entry+Vector3(0,0,2.7),PI]
 var b=g.city
 var kit=preload("res://salt.gd").new()
 g.add_child(kit)
 kit.place("court_gate",entry+Vector3(0,0,-1.5))
 b.solid(p(0,0,-.38),Vector3(53,.76,54),"oak")
 for side in [-1,1]:
  b.b(p(3.45*side,0,.009),Vector3(.16,.018,51),"gold")
  for j in range(-12,13):
   b.b(p(side*4.43,j*2,.014),Vector3(1.82,.02,.12),"cut",Vector3(0,side*.42,0))
 for j in range(-2,3):
  b.b(p(0,j*10,.012),Vector3(6.6,.024,8.4),"wine")
  for end in [-1,1]:b.b(p(0,j*10+3.92*end,.027),Vector3(6.68,.031,.25),"gold")
 b.b(p(0,0,8.5),Vector3(53,.7,54),"beam")
 for side in [-1,1]:
  b.solid(p(25*side,0,4.),Vector3(1.,8,54),"plaster")
  b.solid(p(0,26*side,4.),Vector3(51,8,1.),"wall")
  for j in range(-3,4):
   b.post(p(23*side,j*7,4),.5,8,"beam",.72)
   b.b(p(side*14,j*7,7.56),Vector3(25,.68,.44),"beam")
   b.b(p(side*12,j*7,6.65),Vector3(.42,1.51,.42),"iron")
   b.post(p(side*12,j*7,5.89),.52,.64,"lit",.9,6)
  for z in [11,-11]:
   var light=OmniLight3D.new()
   light.position=p(side*12,z,4.4)
   light.light_color=Color("eaba78");light.omni_range=17;light.light_energy=5.
   light.distance_fade_enabled=true;light.distance_fade_begin=33;light.distance_fade_length=8.
   g.add_child(light)
  for z in [-16,-5,5,16]:
   var shelf=p(side*14,z,0)
   b.solid(shelf+Vector3.UP*1.9,Vector3(10.4,3.8,1.5),"beam")
   for tier in 4:
    var base=shelf+Vector3.UP*(tier*.85+.46)
    b.b(base,Vector3(10.8,.14,2.14),"oak")
    for j in range(-10,11):
     if (j+tier)%7==0:continue
     b.b(base+Vector3(.48*j,.36,0),Vector3(.43,.62-.18*cos(j+tier),1.92),["wine","sea","linen","clay"][(j+12+tier)%4],Vector3(0,0,sin(2*j)*.05))
 for i in 3:
  var loc=[p(-18,10),p(18,0),p(-18,-10)][i]
  c.points[SHELVES[i]]=loc
  b.solid(loc+Vector3(0,.61,-1.13),Vector3(3.1,1.24,1.16),"oak")
  books.append(c.brine.piece(loc+Vector3(0,1.31,-1.1),Vector3(1,.15,.7),"lit"))
  var beam=c.brine.piece(p(0,10-10*i),Vector3(3.6,.025,8.3),"lit")
  beam.material_override=ShaderMaterial.new()
  beam.material_override.shader=preload("res://lantern_scan.gdshader")
  beam.cast_shadow=0;beams.append(beam);beam.hide()
 c.points[TABLE]=p(0,-21)
 for x in [-2,2]:b.b(p(x,-22.7,2.4),Vector3(.56,4.8,.56),"beam")
 for y in [1.15,2.33,4.51]:b.b(p(0,-22.7,y),Vector3(5,.45,2.2),"oak")
 b.post(p(0,-22.7,3.58),.41,3.61,"iron")
 for j in 9:b.post(p(0,-22.7,2.81+j*.17),.5,.09,"gold")
 for i in 2:
  var f=g.actor("Homunculus",p(5-10*i,-15),GUARDS[i],0.)
  f.brine=true;f.printer=true;f.hp=215
  g.armour(f,false)
  guards.append(f)

func sync():
 s.merge({"vigil":0,"proof":[],"guise":false,"alarms":0,"press":0,"names_law":"","sweep":0.})
 paint()

func paint():
 for i in 3:
  books[i].visible=i not in s.proof
  beams[i].visible=s.vigil==5 and i not in s.proof

func goal():
 if s.vigil==5:
  for i in 3:
   if i not in s.proof:return r.locate(SHELVES[i])
  return r.locate(TABLE)
 return r.locate([INK,LENDER,CLERK,PORTER,ROOM,TABLE,INK,FINAL][s.vigil])
func journal():
 var extra=""
 if s.vigil in [2,3]:
  extra="Day   06–19   ·   Night   19–06   ·   "+c.clock_text()+"\n"+g.instruction("T   Wait six hours     G   Watch","More → Wait or Watch")
 elif s.vigil==5:
  extra="Records   %d / 3   ·   Alarms   %d\nA lamp holds your shadow after half a second. Roll clear."%[s.proof.size(),s.alarms]
 c.page("II   •   The empty beds",TASK[s.vigil]+"\n"+extra)

func hostile():
 return s.vigil==5 and s.alarms>int(s.guise) and c.pos.x>843
func tick(dt):
 if s.vigil!=5 or c.pos.x<843:
  seen=0.
  return
 s.sweep=fmod(s.sweep+dt,TAU*10.)
 var exposed=false
 for i in 3:
  var beam=beams[i]
  if not beam.visible:continue
  beam.position.x=880+20.2*sin(s.sweep*(.6+i*.1)+2.25*i)
  var offset=c.pos-beam.position
  if absf(offset.x)<1.8 and absf(offset.z)<4.15 and g.you.dodge<0:exposed=true
 if hostile():return
 if exposed:
  seen+=dt
  if seen>.11:g.say("Your shadow   ·   Roll out of the light");g.ttl=.38
  if seen>.54:
   seen=0.;s.alarms+=1
   g.say("The watch sees the disguise   ·   Alarm next time" if not hostile() else "The binders heard the bell")
   g.sound("scrape-2")
   g.write_save()
 else:seen=0.

func resident(t):
 if not active() or s.vigil not in [2,3] or t!=[CLERK,PORTER][s.vigil-2]:return false
 var ward=g.society.WARDS[g.society.roll[t].ward]
 var night=g.climate.hour<6. or g.climate.hour>=19.
 if s.charges.has(ward):
  c.page(t,"“The watch would take us both. Settle your debt to "+ward+".”\n"+g.instruction("G   Watch   ·   Serve or pay","More → Watch   ·   Serve or pay"))
 elif night!=(s.vigil==3):journal()
 elif s.vigil==2:
  s.vigil=3
  c.page("Jori • Surface tension","Jori pricks the paper. Two inks spread at different speeds.\n“They print the death notices first. The dates come later.\nYou need a night worker. Wren in High Choir will know\nwhich cart is carrying the type.”")
 else:
  s.vigil=4
  s.guise=s.guise or s.oil_law=="Bedside lamps"
  c.page("Wren • A moving shadow","“The counting house north of Ash Weir. Search the shelves.\nIf the light rests on you, the binders will come. Roll through.”\n"+("Wren pins a night badge to your collar. One alarm forgiven." if s.guise else "“I have no spare badge. Keep moving.”")+"\nThree loaves")
  s.bread+=3
 g.write_save()
 return true

func use(t):
 if t==ROOM:
  if s.vigil<4:
   c.page(ROOM,"A bell cord is looped through the ring. The door is sealed.")
   return true
  if s.vigil==4:s.vigil=5;paint()
  return false
 if t in SHELVES:
  var i=SHELVES.find(t)
  if s.vigil==5 and not i in s.proof:
   s.proof.append(i);paint()
   c.page(t,["The fever ward has been paid for ninety empty beds.\nThe line for a living patient bears a sun.","A mourner signs with a black moon. Eight copper a day.\nHe has cried at his own funeral six times.","The register carries a stamp of a white bird.\nA physician swears he saw the coffin closed."][i]+"\nRecords   %d / 3   ·   The lamp goes dark."%s.proof.size())
  else:c.page(t,"The shelf is empty. A line on the wood reads “Sun for beds,\nmoon for mourners, bird for burials.”")
  return true
 if t==TABLE:
  if s.vigil!=5:c.page(t,"The last proof hangs from its drying line.")
  elif s.proof.size()<3:journal()
  elif hostile() and (guards[0].hp>0 or guards[1].hp>0):c.page(t,"The binders have the press. Clear the room.")
  else:proof()
  return true
 if not active():return false
 if t==INK and s.vigil==0:
  s.vigil=1
  c.page("Nefra • A second register","“It’s your signature on the burial roll. Look at the date.\nThree days before you took the crown. Who stood for you?”\n"+("The hospital has sent back the sheets, still folded." if s.water_law=="care" else "There are more loaves than mouths on the morning cart.")+"\nAsk Daro in Rose Market who paid for the double seal.")
 elif t==LENDER and s.vigil==1:
  c.page("Daro • The price of silence","“A binder brought me your hand in wax. I sold it twice.\nIf you’ll leave my name off the charge, I’ll lend you my badge.”\n1   Spare Daro and take his badge\n2   Record his testimony and earn the watch’s trust","badge")
 elif t==INK and s.vigil==6:
  c.page("Nefra • A thin page",("“You printed their names once. Now each can claim a debt.”" if s.get("pledge","")=="names" else "“You hid the names once. Now the cipher is all we have.”")+"\n“The people marked dead include fugitives from Iven’s levy.”\n1   Publish compensation rolls   ·   Pay 20 copper in claims\n2   Seal the names   ·   Hide the fugitives from the watch","rolls")
 elif t==FINAL and s.vigil==7:
  s.vigil=8
  var ward="Rose Watch" if s.names_law=="public" else "Choir guild"
  s.standing[ward]=s.standing.get(ward,0)+3
  c.page("Orra • The first petitioner",("A line forms at the palace. A man comes to claim his own\nburial fee. Orra counts out the money twice." if s.names_law=="public" else "Orra puts a blank page on the record. In the night she\nopens a side gate. The first family slips through.")+"\n"+ward+"   +3   ·   A letter from the former king waits.")
 else:return false
 return true

func proof():
 c.page("The proof press   ·   %d / 3"%s.press,"Set the last rite first. Burial, mourner, bed.\nThe shelves bear the marks of each.\n1   Sun     2   Bird     3   Moon","imprint")
func choice(k):
 if g.menu=="imprint" and k in [KEY_1,KEY_2,KEY_3]:
  if k!=[KEY_2,KEY_3,KEY_1][s.press]:
   s.press=0;c.page("Smudged","The proof crumples. Read the marks on the empty shelves.")
  else:
   s.press+=1
   if s.press==3:
    s.vigil=6
    var bonus=12 if s.alarms==0 else 0
    s.coins+=bonus
    c.page("The missing signature","Your own seal stares back at you. Below it, scratched\ninto the frame, is the name of the first customer. Iven.\nBring the proof to Nefra at the lake."+("\nUndetected   ·   12 copper" if bonus else ""))
   else:proof()
 elif g.menu=="badge" and k in [KEY_1,KEY_2]:
  s.guise=k==KEY_1;s.vigil=2
  if not s.guise:s.standing["Rose Watch"]=s.standing.get("Rose Watch",0)+2
  c.page("A wet signature",("The badge will excuse one alarm." if s.guise else "Rose Watch   +2")+"\nTake the receipt to Jori in Saffron Ford by daylight.")
 elif g.menu=="rolls" and k in [KEY_1,KEY_2]:
  if k==KEY_1 and s.coins<20:c.page("A short purse","The clerk needs twenty copper to open the fund.\nReturn with payment or ask Nefra to seal the list.")
  else:
   if k==KEY_1:s.coins-=20
   s.vigil=7;s.names_law="public" if k==KEY_1 else "sealed"
   c.page("An envelope for Orra","Take the list to the east wing of the palace.")
 else:return false
 g.write_save();return true
