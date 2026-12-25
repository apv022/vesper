extends RefCounted
# The charter is a separate state machine so pre-charter saves keep their
# stage, decree and physical crown. The actors and focus points are static.
const West=preload("res://marches.gd")
const IVEN="Iven • Crimson King"
const TOWNS=["Saffron Ford","High Choir","Ash Weir"]
const HALLS=["The Measure","Choir loft","Council of Ash"]
const SPEAKERS=["Tala • miller","Nim • bell founder","Oss • lock keeper"]
const BELLS=["Bell of clay","Bell of reeds","Bell of iron"]
const POSTS=["The kiln register","The brass sluice","The watch fire"]
const WARDEN="The Unsworn"
const TASKS=[
 "Ask Iven why the western benches stand empty.",
 "Follow the fork west of Reed patrol to Saffron Ford.",
 "Search the cold kiln north of Saffron Ford.",
 "Bring the kiln tally through the arches to High Choir.",
 "Recover the watch key on the high road to Ash Weir.",
 "Take the key to the council at Ash Weir.",
 "Follow the south road east. Set the brass sluice.",
 "Return to Tala with the water judgment.",
 "Carry the compact to Iven at the palace arch."
]
var c:
 get:return g.story
var s:
 get:return c.s
var g
var guards=[]
var streams=[]
var last=-1
func init(campaign):
 g=campaign.g
 for i in 3:
  var v=West.TOWNS[i]
  var x=550+i*50
  c.doorway(HALLS[i],v.x,v.y+10,c.pt(x,4),HALLS[i],c.pt(v.x,v.y+7,West.grade(v.x)+.05))
  c.points[HALLS[i]].y+=West.grade(v.x)
  c.actor(["Citizen","Witch","Guard"][i],SPEAKERS[i],x+1,-1,-.4)
  var b=West.BELLS[i]
  c.points[BELLS[i]]=c.pt(b.x,b.y,West.grade(b.x)+.05)
  var post=[Vector2(-300,-36),Vector2(-573,43),Vector2(-660,-114)][i]
  c.points[POSTS[i]]=c.pt(post.x,post.y,West.grade(post.x)+.05)
  var p=c.pt(v.x-4,v.y+4,West.grade(v.x)+.05)
  g.patrol("Citizen",TOWNS[i]+" porter",p,p+Vector3(8,0,0))
 for row in [["Cinder",-287,-5],["Tithe",-404,-65],["Flood",-600,74],[WARDEN,-655,-110]]:
  var f=g.actor("Homunculus",c.pt(row[1],row[2],West.grade(row[1])+.05),row[0],1.57)
  f.hp=360 if row[0]==WARDEN else 162
  if row[0]==WARDEN:
   f.rig.scale*=1.19
   preload("res://regalia.gd").sentinel(f)
  guards.append(row[0])
  c.people[row[0]]=f
 # The two carved channels visibly record the player's water judgment.
 for i in 2:
  var base=c.points[POSTS[1]]+Vector3(0,0,2*i-1)
  var signum=1-2*i
  for k in [-1,1]:
   g.city.b(base+Vector3(signum*3,.18,.41*k),Vector3(6,.42,.16),"cut")
  var stream=MeshInstance3D.new()
  stream.mesh=BoxMesh.new()
  stream.mesh.size=Vector3(6,.22,.72)
  stream.material_override=g.city.mats.hMint
  stream.position=base+Vector3(signum*3,.12,0)
  g.add_child(stream)
  streams.append(stream)

func sync():
 s.merge({"charter":0,"bells":[],"water":"","tune":0,"released":false})
 for i in 2:streams[i].visible=s.water==["mill","reed"][i]

func active():
 return s.stage==13 and s.charter<9

func hostile(f):
 return s.stage==13 and s.charter>=1 and s.charter<=6 and not (f.title==WARDEN and s.released)

func tick():
 for i in 3:
  var v=West.TOWNS[i]
  var p=c.pt(v.x,v.y,West.grade(v.x)+.06)
  if c.pos.distance_squared_to(p)<100 and last!=i:
   last=i;c.caption=TOWNS[i];c.until=g.time+3.6
   if not c.combat_near:s.camp=p

func goal():
 var n=s.charter
 var hall=[-1,0,-1,1,-1,2,-1,0,-1][n]
 if c.pos.x>525:
  var i=clampi(roundi((c.pos.x-550)/50),0,2)
  if i==hall:return [SPEAKERS[i].split(" •")[0],c.people[SPEAKERS[i]].body.position]
  return ["Leave "+HALLS[i],c.points["Leave "+HALLS[i]]]
 if hall>=0:return [TOWNS[hall],c.points[HALLS[hall]]]
 if n in [0,8,9]:return ["Meet Iven",c.people[IVEN].body.position]
 var i={2:0,4:2,6:1}[n]
 return [POSTS[i],c.points[POSTS[i]]]

func journal():
 var text=TASKS[s.charter]+"\n"
 if s.charter==3:text+="The founder sings clay, iron, reed.\n"
 if s.charter==4:text+="Ring all three bells to call off the Unsworn without a fight.\n"
 text+="\nRoadside bells   ·   %d / 3   ·   Teal marks on the western map\n"%s.bells.size()
 for bell in BELLS:text+=bell+("   •   rung" if bell in s.bells else "   •   silent")+"\n"
 c.page("The western compact",text+judgment())

func judgment():
 if s.water=="mill":return "Water turns the mill. Tala bakes for the road."
 if s.water=="reed":return "Water feeds the reeds. Oss can distil medicine."
 return "The two channels stand dry."

func use(t):
 if t==IVEN and active():
  if s.charter==8:
   s.charter=9
   if c.crowned():
    c.page("The king comes home","Iven finds a seat on the lowest step.\n“Let me hear what you signed in our name.”\n"+judgment())
    return true
   return false
  if s.charter==0:
   s.charter=1
   c.page("Three empty benches","“The Queen took my hand. I took their river long before that.\nThe western towns still turn their cups upside down for me.\nBring me their terms, even if they cost us the throne.”\nTake the lake road. Turn west at the reed beds.\nThe old clay soldiers obey only the watch bells.")
  else:c.page("Iven",TASKS[s.charter])
  return true
 if t in BELLS:
  if t in s.bells:c.page(t,"The metal is still warm from your hand.")
  else:
   s.bells.append(t);s.coins+=6;g.sound("sign")
   c.page(t,"Beneath the lip a child has scratched a line.\n"+["“I carried clay to stop the leak.”","“I cut a reed to find the bottom.”","“I hit the iron until somebody came.”"][BELLS.find(t)]+"\n6 copper   ·   %d of 3 bells rung"%s.bells.size()+("\nThe watch can now hear the recall." if s.bells.size()==3 else ""))
  return true
 if t in guards:
  c.page(t,"The soldier stands listening for the bells.")
  return true
 if t.ends_with(" porter") and t.trim_suffix(" porter") in TOWNS:
  c.page(t,"Three teal bells on the map. You can hear each from the next.\n"+judgment())
  return true
 if t not in SPEAKERS and t not in POSTS:return false
 if s.stage<13 or s.charter==0:
  c.page(t,"A dry cup hangs from the lintel.\n“We speak to the crown when Iven can lift his own hand.”")
  return true
 if t==SPEAKERS[0] and s.charter==1:
  s.charter=2
  c.page("The price of a loaf","Tala breaks a loaf against the edge of the desk. It cracks.\n“My son fed the kiln for a year. They paid him in this.\nFind his tally north of here. Tell the founder how old he was.”\nShe gives you the last soft heel.")
  s.bread+=1
 elif t==POSTS[0] and s.charter==2:
  s.charter=3
  c.page("Eleven","A small handprint, fired hard. The same mark on every pipe.\nBehind it, the seal of the court. The date precedes Ysabet.\nThe load song survives in three signs. Clay, iron, reed.\nCarry it west through the aqueduct to the Choir.")
 elif t==SPEAKERS[1] and s.charter==3:tune()
 elif t==POSTS[2] and s.charter==4:
  if c.people[WARDEN].hp>0 and s.bells.size()<3:
   c.page("The watch refuses","The Unsworn keeps one hand on the iron key.\nDefeat the sentinel or ring all three roadside bells.")
  else:
   s.released=c.people[WARDEN].hp>0;s.charter=5
   c.page("The watch key",("Three notes. The sentinel opens a clay fist." if s.released else "You prise the key from the broken clay.")+"\nTwo teeth on opposite sides. Only one gate can turn.\nOss holds the map at Ash Weir.")
 elif t==SPEAKERS[2] and s.charter==5:
  s.charter=6
  c.page("A river drawn in ash","Oss tips a cup of ash across the council table.\n“One channel feeds Tala’s mill. One keeps the fever reeds alive.\nWe used to alternate. The second pin rusted through.\nNobody at court thought to send us another.”\nTake the south road east to the brass sluice.")
 elif t==POSTS[1] and s.charter==6:
  c.page("A single turn","The key will break in the lock. The first flood is yours to give.\n1   Send water to the mill. Bread for travellers.\n2   Flood the reed beds. Medicine for the sick.","sluice")
 elif t==SPEAKERS[0] and s.charter==7:
  s.charter=8
  c.page("An upside-down cup",("“My son can grind grain now. I will send flour to the sick.”" if s.water=="mill" else "“I wanted bread. My son needed the medicine more.”")+"\nTala turns her cup upright. Three marks circle the rim.\n“Take it to Iven. Tell him the next pin comes out of his purse.”")
 elif t==SPEAKERS[0] and s.water=="mill":
  s.bread=maxi(3,s.bread);c.page(t,"Tala tops up your pack to three loaves.")
 elif t==SPEAKERS[2] and s.water=="reed":
  s.draught=true;c.page(t,"Oss fills your flask with reed cordial.")
 else:c.page(t,judgment()+"\n"+(TASKS[s.charter] if active() else "The first new pin came wrapped in Iven’s court sash."))
 return true

func tune():
 c.page("The founder’s song   ·   %d / 3"%s.tune,"“Eleven? We rang for him until the rope broke.”\nNim lays three scraps beside the handprint.\nRepeat the load song to wake the watch.\n1   Reed     2   Clay     3   Iron","tune")

func choice(k):
 if g.menu=="tune" and k in [KEY_1,KEY_2,KEY_3]:
  if k!=[KEY_2,KEY_3,KEY_1][s.tune]:
   s.tune=0;c.page("A cracked note","The handprint reads clay, iron, reed. Speak to Nim again.")
  else:
   s.tune+=1;g.sound("bfh1_metal_hit_02")
   if s.tune<3:tune()
   else:
    s.charter=4
    c.page("A fourth voice","Something answers from the west.\n“Take the watch key. The Unsworn will fight to keep it.\nRing the three roadside bells and it will remember us.”")
 elif g.menu=="sluice" and k in [KEY_1,KEY_2]:
  s.water="mill" if k==KEY_1 else "reed";s.charter=7;sync()
  g.sound("sign");c.page("The pin snaps",judgment()+"\nReturn to Tala at Saffron Ford.")
 else:return false
 g.write_save()
 return true
