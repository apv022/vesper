extends RefCounted
# A king's first investigation. Evidence may be gathered in either order.
const West=preload("res://marches.gd")
const PIPER="The Purple Piper"
const DARO="Daro"
const ARCHIVE="Nefra • keeper of ink"
const GLASS="Teren • glassblower"
const SHUTTER="The mountain shutter"
const READER="The buried negative"
const MOTH="Moth • prompter"
const ORRA="Dame Orra"
const CIPHER="The empty chair"
const HOUNDS=["First bailiff","Second bailiff"]
const CASE=[
 "Ask the Purple Piper about the third bow.",
 "Trace the yellow thread at Daro’s stall in the Silk Exchange.",
 "Collect both lenses. Visit the orchard workshop and Lake Archive.",
 "Align the shutter beneath the stone boat on Thunder Ridge.",
 "Read the projection beside the conquest stele at Buried Court.",
 "Find Moth at the abandoned press on the central western road.",
 "Take Moth’s warrant to Orra in the palace east wing.",
 "Settle the fate of the empty chair with the Purple Piper."
]
var g
var s:
 get:return g.state
var c:
 get:return g.story
var chair
var papers=[]
func build(game):
 g=game
 c.points[SHUTTER]=c.pt(-117,-81)
 c.points[READER]=c.pt(-151,6)
 c.actor("Witch",MOTH,-434,9,.65).body.position.y=West.grade(-434)+.05
 c.people[MOTH].home=c.people[MOTH].body.position
 for i in 2:
  var p=c.pt(-422-23*i,6,West.grade(-422-23*i)+.04)
  var enemy=g.actor("Homunculus",p,HOUNDS[i],PI/2)
  enemy.hp=208
  preload("res://regalia.gd").sentinel(enemy)
  c.people[HOUNDS[i]]=enemy
 var city=g.city
 # Three brass vanes and a negative set in a basalt frame.
 for tag in [SHUTTER,READER]:
  var p=c.points[tag]
  city.solid(p+Vector3.UP*.48,Vector3(1.34,.96,.72),"hSable")
  for k in [-1,1]:
   city.post(p+Vector3(k*.55,1.37,0),.064,.92,"hBrass")
  city.b(p+Vector3.UP*1.85,Vector3(1.24,.08,.17),"hBrass")
  for j in 3:
   city.b(p+Vector3((j-1)*.34,1.41,0),Vector3(.31,.72,.048),"hMint" if tag==SHUTTER else "hRose",Vector3(0,.12*j,0))
 # The screw, platen, chase and pages of the clandestine press.
 var p=c.pt(-434,11,West.grade(-434))
 city.solid(p+Vector3.UP*.54,Vector3(3,1.08,1.43),"oak")
 for k in [-1,1]:
  city.b(p+Vector3(k*1.21,1.7,0),Vector3(.24,2.9,.47),"beam")
  city.b(p+Vector3(0,1.16,k*.43),Vector3(2.32,.16,.1),"iron")
 city.b(p+Vector3.UP*3,Vector3(3,.37,.55),"beam")
 city.b(p+Vector3.UP*1.62,Vector3(2,.24,1.07),"oak")
 city.post(p+Vector3.UP*2.64,.165,1.91,"iron")
 for j in 12:city.post(p+Vector3.UP*(1.8+j*.145),.21,.051,"gold",1.,10,Vector3(.16,0,0))
 city.b(p+Vector3.UP*2.41,Vector3(2.28,.082,.1),"oak",Vector3(0,.29,0))
 for j in 9:city.b(p+Vector3(.1*sin(j),1.1+j*.018,0),Vector3(1.52,.018,.77),"linen",Vector3(0,.04*j,0))
 # The verdict becomes visible beside the musicians.
 chair=Node3D.new();g.add_child(chair);chair.position=c.pt(-4,-7)
 for k in [-1,1]:
  for l in [-1,1]:piece(Vector3(.33*k,.29,.33*l),Vector3(.1,.58,.1),"oak")
 piece(Vector3(0,.6,0),Vector3(.88,.15,.88),"wine")
 piece(Vector3(0,1.11,-.36),Vector3(.86,1.1,.16),"oak")
 piece(Vector3(0,1.45,-.25),Vector3(.57,.24,.04),"hBrass")
 for j in 4:papers.append(piece(Vector3(.03*j,.69+.02*j,0),Vector3(.46,.02,.54),"linen"))
func piece(pos,size,material):
 var m=MeshInstance3D.new()
 m.mesh=BoxMesh.new();m.mesh.size=size;m.position=pos
 m.material_override=g.city.mats[material]
 chair.add_child(m)
 return m
func sync():
 s.merge({"bow":0,"glass_lens":false,"ink_lens":false,"safe_passage":false,"verdict":""})
 chair.visible=s.bow==8
 for leaf in papers:leaf.visible=s.verdict=="publish"
func active():
 return c.crowned() and s.has("hearing") and s.charter==9 and s.bow<8
func hostile(f):
 return f.title in HOUNDS and s.bow==5 and not s.safe_passage

func goal():
 var t=[PIPER,DARO,ARCHIVE if s.glass_lens else GLASS,SHUTTER,READER,MOTH,ORRA,PIPER][s.bow]
 var x=c.pos.x
 if x>250:
  if x<350 and t!=ORRA:t="Leave the palace"
  elif x>=350 and x<425:t="Leave the inn"
  elif x>=425 and x<475:t=ARCHIVE if s.bow==2 and not s.ink_lens else "Leave the archive"
  elif x>=475 and x<525:t=GLASS if s.bow==2 and not s.glass_lens else "Leave the workshop"
  elif x>=525:return c.compact.goal()
 else:
  t={ORRA:"Palace doors",GLASS:"Orchard workshop",ARCHIVE:"Archive of Thoth"}.get(t,t)
 if t==DARO:return [t,c.pt(47,12)]
 if c.points.has(t):return [t,c.points[t]]
 return [t.split(" •")[0],c.people[t].body.position]

func journal():
 var note=CASE[s.bow]
 if s.bow==2:note+="\nOrchard glass   "+("✓" if s.glass_lens else "—")+"      Archive ink   "+("✓" if s.ink_lens else "—")
 if s.bow==3:note+="\nRead at three in the afternoon. The boat faces sunset.\nUse Wait to advance six hours. The shutter has a fine adjustment."
 if s.bow==5:note+="\nThe abandoned press stands between the kiln and the sluice.\nThe bailiffs recognise a counterseal cut at the buried negative."
 c.page("The third bow   ·   A royal inquiry",note+"\n\n"+c.compact.judgment()+"\n"+("Public ovens" if s.hearing=="bread" else "Free crossings"))

func use(t):
 if t in HOUNDS:
  c.page(t,"The bailiff watches the road. A yellow thread binds its wrists.")
  return true
 if t in [SHUTTER,READER,MOTH] and not active():
  c.page(t,("The press prints the testimony, one leaf at a time." if s.verdict=="publish" else "The press is silent.") if s.bow==8 else "A frayed yellow thread. The court musicians might know it.")
  return true
 if s.bow==8 and t==PIPER:
  c.page(CIPHER,"The names are read aloud before every performance." if s.verdict=="publish" else "A child sits here every night. No one asks her name.")
  return true
 if not active():return false
 if t==PIPER and s.bow==0:
  s.bow=1
  c.page("A rest in the score",("You recognise the missing place on the playbill." if s.secret else "Hush bows. Hark bows. Nobody moves for the third beat.")+"\nThe Piper pulls yellow wool from a silver key.\n“Somebody had to tell us when the watch was coming.\nAsk who paid for the sleeve. Daro keeps the ends.”")
 elif t==DARO and s.bow==1:
  s.bow=2
  c.page("A receipt sewn shut","“This wasn’t a costume. It was a flag, small enough to swallow.”\nBetween two hems you find a strip of glass, dark on both sides.\nThe orchard can grind it thin. Nefra can bring up the ink.\nEither journey can come first.")
 elif t in [GLASS,ARCHIVE] and s.bow==2:
  if t==GLASS:s.glass_lens=true
  else:s.ink_lens=true
  var note="Teren grinds the glass. A stone boat sails out of the scratches." if t==GLASS else "Nefra washes the hem. A line appears. Three hours after noon."
  if s.ink_lens and s.glass_lens:s.bow=3
  c.page(t,note+"\n"+CASE[s.bow])
 elif t==SHUTTER and s.bow==3:
  c.page("A clock without hands","The dial reads "+c.clock_text()+". Set the shutter to the hour in the hem.\nThe boat casts its longest shadow behind the prow.\n1   Noon     2   Three after noon     3   Midnight","shutter")
 elif t==READER and s.bow==4:
  c.page("The third signature","A girl lifts a yellow sleeve. Behind her the prison doors open.\nOrra’s bailiffs have a warrant for the girl, signed by Iven.\nThe strip can carry either the image or a forged safe conduct.\n1   Keep the image. Face the bailiffs.\n2   Cut a counterseal. Let the image go.","negative")
 elif t==MOTH and s.bow==5:
  if not s.safe_passage and (c.people[HOUNDS[0]].hp>0 or c.people[HOUNDS[1]].hp>0):
   c.page("Under the platen","“Both of them, Majesty. One reads and one remembers.”")
  else:
   s.bow=6
   c.page("Moth","“I raised my sleeve on the third bow. The prisoners ran.\nIven signed their release, then signed for my arrest.\nHere. The two warrants are on the same sheet.”\nConsult Orra in the east study.")
 elif t==ORRA and s.bow==6:
  s.bow=7
  c.page("The fourth signature","“Look below his signature.” Your own name shines in wet ink.\n“Every king inherits the last order. You could print the whole\nsheet, but the prisoners’ hiding places are on the back.”\nTake the evidence to the Piper.")
 elif t==PIPER and s.bow==7:
  c.page(CIPHER,"Three musicians wait for the downbeat.\n1   Publish the warrants. The court will answer in public.\n2   Burn them. Hide the fugitives and pardon Moth.","verdict")
 elif t in [MOTH,READER,SHUTTER]:c.page(t,CASE[s.bow])
 else:return false
 return true

func choice(k):
 if g.menu=="shutter" and k in [KEY_1,KEY_2,KEY_3]:
  if k!=KEY_2:c.page("No exposure","The ink reads three hours after noon. Set the dial again.")
  else:
   g.climate.set_conditions(15.,0,g.climate.solar.day+int(g.climate.hour>15.))
   s.bow=4;c.page("The missing beat","A line of light strikes the stones below Thunder Ridge.\nLook beside the stele in the Buried Court.")
 elif g.menu=="negative" and k in [KEY_1,KEY_2]:
  s.safe_passage=k==KEY_2;s.bow=5
  c.page("Ink and iron",("The seal fits inside your palm." if s.safe_passage else "You keep the image whole.")+"\nFind Moth at the press on the middle road west of the kiln.")
 elif g.menu=="verdict" and k in [KEY_1,KEY_2]:
  s.verdict="publish" if k==KEY_1 else "pardon";s.bow=8
  sync()
  if k==KEY_1:s.smith=true
  else:s.draught=true;s.bread+=5
  c.page("The third bow",("The watch reads its orders to the square.\nThe guild tempers your blade in gratitude." if k==KEY_1 else "The page curls to ash. Nobody comes for Moth.\nThe freed families send five loaves and a healing draught.")+"\nAt the third beat the whole square bows.")
 else:return false
 g.write_save()
 return true
