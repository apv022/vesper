extends RefCounted
# The royal road begins with the living witnesses. Existing decrees and
# the way the player brought them home remain evidence in later chapters.
const BASIN="The underworks"
const EXIT="Leave the underworks"
const WELLS=["The mill cup","The reed cup","The kiln cup"]
const TRACES=["A child's slate","The payman's slate","The doctor's slate"]
const GUIDE="Nim • bell founder"
const GLASS="Teren • glassblower"
const REPORT="Sen • reed cutter"
const HATCH="Read the gauge"
const HANDS=["Ochre wheel","Verdigris wheel"]
const CORE="The heart pipe"
const NAME="Keeper of the Deep"
const STEPS=[
 "Sen reported bleeding at the reed beds. Find him at Lake of Thoth.",
 "Collect three water samples in any order. Look for copper basins at Saffron Ford, Ash Weir and Whitekiln.",
 "Take all three cups to Teren inside the orchard workshop. Compare their residues.",
 "Find Nim in the Choir loft. Someone has turned the city supply against itself.",
 "Enter the underworks north of High Choir. Read the gauge inside.",
 "Balance both wheels. The centre door opens at the marked levels.",
 "Reach the heart pipe behind the centre door. A living witness can stop the Keeper.",
 "Return to Sen by the archive. Decide where to send the first clean water."]
var g
var c:
 get:return g.story
var s:
 get:return g.state
var vault=preload("res://underworks.gd").new()
var taps=[]
var archive=[]
func build(game):
 g=game
 for i in 3:
  var q=[Vector2(-296,108),Vector2(-744,89),Vector2(-344,239)][i]
  var p=ground(q)
  c.points[WELLS[i]]=p
  var b=g.city
  b.post(p+Vector3.UP*.42,.71,.88,"cut",.78,12)
  b.post(p+Vector3.UP*.94,.72,.22,"gold",1.21,12)
  var water=c.brine.piece(p+Vector3.UP*1.06,Vector3(.96,.04,.96),"sea")
  taps.append(water)
  var v=[Vector2(-416,175),Vector2(-615,188),Vector2(-132,66)][i]
  var marker=ground(v)
  c.points[TRACES[i]]=marker
  for n in 4:
   b.b(marker+Vector3(0,.14+n*.24,0),Vector3(1.14-.12*n,.25,.72),"grey",Vector3(0,.27*n,0))
  b.b(marker+Vector3.UP*1.04,Vector3(.76,.15,.66),"gold")
  archive.append(c.brine.piece(marker+Vector3.UP*1.18,Vector3(.62,.18,.47),"black"))
 vault.build(self)

func ground(q):
 return Vector3(q.x,g.kingdom.height_at(q.x,q.y)+.05,q.y)

func sync():
 s.merge({"supply":0,"cups":[],"slates":[],"water_law":"","bleed":[0,0],"truce":false,"assay":0})
 for i in 3:
  archive[i].visible=i not in s.slates
  taps[i].material_override=g.city.mats.hMint if i in s.cups else g.city.mats.sea
 vault.paint()

func active():
 return s.get("shelter","")!="" and s.supply<8

func locate(t):
 var p
 if g.society.roll.has(t):p=g.society.roll[t].body.position
 elif c.people.has(t):p=c.people[t].body.position
 else:p=c.points[t]
 var room=0
 var entry=""
 var exit_name=""
 for key in c.portals:
  if not key.begins_with("Leave"):continue
  var x=c.points[key].x
  if absf(c.pos.x-x)<34:exit_name=key;room=x
  if absf(p.x-x)<33:
   for name in c.portals:
    if c.portals[name][0].x==x:entry=name;break
 if c.pos.x>250 and absf(p.x-room)>33 and exit_name!="":return [exit_name,c.points[exit_name]]
 if c.pos.x<250 and entry!="":return [entry,c.points[entry]]
 return [t.get_slice(" •",0),p]

func goal():
 if s.supply==1:
  var best=INF
  var current=""
  for i in 3:
   if i in s.cups:continue
   var d=c.pos.distance_to(c.points[WELLS[i]])
   if d<best:current=WELLS[i];best=d
  return locate(current)
 if s.supply==5:return locate(HANDS[0] if s.bleed[0]!=vault.want()[0] else HANDS[1])
 if s.supply==4 and c.pos.x>735:return locate(HATCH)
 return locate([REPORT,"",GLASS,GUIDE,BASIN,"",CORE,REPORT][s.supply])

func journal():
 var clue="The three slates lie by the eastern and western salt passes and the old reed fork."
 if s.supply==5:clue=vault.reading()
 if s.supply==6:clue="Avoid the lit lanes. Cross the flooding floor to the heart pipe."
 c.page("I   •   The bitter cups",STEPS[s.supply]+"\n"+clue+"\nCups   %d / 3     ·     Burial slates   %d / 3"%[s.cups.size(),s.slates.size()])

func tick(dt):
 vault.tick(dt)

func use(t):
 if t in TRACES:
  var i=TRACES.find(t)
  if i not in s.slates:
   s.slates.append(i);sync()
  c.page(t,["A small hand drew a line under the city's wells.\nEvery line leads to the bell foundry.","A column of names, each paid until the day after death.\nOne receipt for twenty years of water.","A physician writes, “The keeper is a contract. Bring him\nthe numbered slate, the wage and the cause of death.”"][i]+"\nBurial slates   %d / 3   ·   Bring all three to the gauge."%s.slates.size())
  return true
 if t==EXIT:
  vault.reset()
  return false
 if t==BASIN and s.supply<4:
  c.page(t,"The grille is sealed by a bell founder’s mark.")
  return true
 if t in WELLS:
  var i=WELLS.find(t)
  if s.supply==1 and not i in s.cups:
   s.cups.append(i);sync()
   if s.cups.size()==3:s.supply=2
   c.page(t,["A loaf floats on the surface. Inside the crust, black glass.","A reed stem splits. A clear drop slides along your blade.","The kiln water bubbles. A red skin forms over the cup."][i]+"\nCups   %d / 3   ·   "%s.cups.size()+STEPS[s.supply])
  else:c.page(t,"The cup hangs on a chain. A line is cut at the last safe level.")
  return true
 if t in HANDS or t in [HATCH,CORE]:return vault.use(t)
 if not active():return false
 if s.supply==0 and t==REPORT:
  s.supply=1
  var news="I read my own name in a copy of the mill register." if s.shelter=="Saffron Ford" else "Two sailors under oath sent me this letter."
  c.page("A black tooth","“"+news+"\nThe court pays for my burial every spring. I’m still here.\nLook at my reeds.” A shard of glass cuts your thumb.\nTake samples from the three wells. Have Teren test them.")
 elif s.supply==2 and t==GLASS:assay()
 elif s.supply==3 and t==GUIDE:
  s.supply=4;s.bread+=4
  c.page("The keeper’s due","“I cast the bell that wakes him. His law is simple.\nEach time someone dies he shuts another sluice.\nBut someone is billing him again for the same dead.”\nFind the grate north of town. Three burial slates can free him.\nFour loaves   ·   Underworks opened")
 elif s.supply==7 and t==REPORT:
  c.page("The first clean water","Sen cuts a reed flute. The note is clear.\n“One pipe, two mouths. The mill needs a harvest.\nThe fever house hasn’t had a clean sheet in weeks.”\n1   Irrigate grain   ·   Lower bread prices\n2   Wash the wards   ·   Halve time in care","supply")
 else:return false
 return true

func assay():
 c.page("Glass trial   ·   %d / 3"%s.assay,["“First, what settled out of the mill cup?”","“A black bead. Which cup will cool it without a stain?”","“Now which one leaves a scarlet rim?”"][s.assay]+"\nMill   ·   black glass     Reeds   ·   clear     Kiln   ·   red\n"+["1   Iron      2   Glass      3   Chalk","1   Kiln      2   Mill      3   Reeds","1   Kiln      2   Reeds      3   Mill"][s.assay],"assay")

func choice(k):
 if vault.choice(k):return true
 if g.menu=="assay" and k in [KEY_1,KEY_2,KEY_3]:
  if k==[KEY_2,KEY_3,KEY_1][s.assay]:
   s.assay+=1
   if s.assay<3:assay()
   else:
    s.supply=3
    c.page("A false spring","“The hot glass came from a casting pit. Think of it.\nSomething under High Choir is pouring slag into a well.\nNim will know which bell to silence.”")
  else:
   s.assay=0
   c.page("The bead splits","Teren saves the samples. Speak again to start another trial.")
 elif g.menu=="supply" and k in [KEY_1,KEY_2]:
  s.water_law="grain" if k==KEY_1 else "care";s.supply=8
  if k==KEY_2:
   for name in s.beds:s.beds[name]=minf(s.beds[name],g.society.now()+3.)
  c.page("The first clean water","The mill grinds through the night. The bakers lower their price." if k==KEY_1 else "A blue sheet hangs from every window of the infirmary.\nA watchman's son comes home in three hours.")
 else:return false
 g.write_save();return true
