extends RefCounted
# A circuit of three exchanges. Each contract can be paused without
# discarding cargo. Resting, dying and revisiting a stall do not duplicate it.
const West=preload("res://marches.gd")
const MERCHANTS=["Rin • seed seller","Toll • chandler","Yali • dyer"]
const DEST=[0,2,1,0,2,1,0]
const CARGO=["","Saffron seed","Wax impressions","Blue glass","Mill rolls","Reed oil","Winter lantern"]
const SIGNS=["Saffron Ford","High Choir","Ash Weir"]
const NEWS=[
 "“I bought this seed with a promise. It has to reach the weir.\nCome back with the names of the people who plant it.”",
 "“You can plant seed in this soil if you set it in a broken jar.\nTell Rin we had no ink. We pressed our thumbs into wax.”",
 "“A widow’s print, a sailor’s, a child’s. I cast them in blue.\nCarry the pane to Rin so she can count them in the light.”",
 "“Three families! The child’s print is so small I missed it.\nTake the first hot rolls from the mill to their table.”",
 "“My youngest has never had a roll of her own.\nTake this oil to the chandler. Mind the stopper.”",
 "“One lamp made from three trades. I set a shutter over it.\nOn the first night of winter, let Rin open it.”",
 "“Look. Three thumbs in a window. Even after dark.”"
]
var g
var lamps=[]
var s:
 get:return g.state
func build(game):
 g=game
 var c=g.city
 for i in 3:
  var v=West.TOWNS[i]
  var p=Vector3(v.x,West.grade(v.x),v.y)
  # The centre lane and both approaches stay open for patrols.
  var q=p+Vector3(-6,0,-.9)
  var f=g.actor(["Witch","Citizen","Guard"][i],q+Vector3(1.45,.05,0),MERCHANTS[i],PI/2)
  g.story.people[f.title]=f
  stall(q,i)
  var lamp=OmniLight3D.new()
  lamp.position=q+Vector3(.58,1.88,1.16)
  lamp.light_color=Color("ffd497");lamp.omni_range=5.2;lamp.light_energy=1.7
  lamp.visible=false;g.add_child(lamp);lamps.append(lamp)
  # Flush paving and a contrasting tile inlay radiate from the well.
  c.post(p+Vector3.DOWN*.087,5.78,.21,"road",1,36)
  for j in 36:
   var a=TAU*j/36.
   var arm=Vector3(sin(a),0,cos(a))
   c.b(p+arm*5.35+Vector3.UP*.023,Vector3(.89,.02,.23),"clay" if j%3 else "sandstone",Vector3(0,a,0))
  for k in [-1,1]:
   var base=p+Vector3(8*k,0,-2.6)
   c.post(base+Vector3.UP*2.69,.117,5.38,"beam",.81)
   c.post(base+Vector3.UP*5.37,.18,.46,"gold",.02)
   c.solid(base+Vector3.UP*2.69,Vector3(.23,5.38,.23))
  for j in range(-12,13):
   var top=4.32+j*j*.006
   var cord=p+Vector3(.64*j,top,-2.6)
   c.b(cord,Vector3(.66,.024,.025),"oak",Vector3(0,0,.01875*j))
   if j%2==0:
    c.put("prism",cord+Vector3.DOWN*.355,Vector3(.59,.72,.036),"linen" if j%4 else ["wine","sea","leaf"][i],Vector3(.12*sin(j+.4),0,PI))
  # The right bank holds the municipal scales and tied grain sacks.
  var bench=p+Vector3(6,0,-.92)
  c.solid(bench+Vector3.UP*.44,Vector3(1.35,.88,2.65),"oak")
  for j in [-1,0,1]:
   var foot=bench+Vector3(0,.88,j*.81)
   c.post(foot+Vector3.UP*.35,.35,.72,"linen",.87,10)
   c.post(foot+Vector3.UP*.8,.32,.24,"linen",.23,10)
   c.post(foot+Vector3.UP*.92,.1,.065,"beam")
   c.post(foot+Vector3.UP*1.01,.084,.14,"linen",1.73,8)

func stall(q,i):
 var c=g.city
 var cloth=["wine","sea","leaf"][i]
 c.solid(q+Vector3.UP*.45,Vector3(1.35,.9,3.28),"beam")
 for j in range(-6,7):
  var side=q+Vector3(0,0,j*.25)
  c.b(side+Vector3.UP*.93,Vector3(1.59,.085,.24),"oak")
  c.b(side+Vector3.UP*2.94,Vector3(2.62,.09,.25),cloth if j%2 else "linen",Vector3(0,0,-.19))
  c.put("prism",side+Vector3(1.26,2.52,0),Vector3(.25,.42,.04),cloth if j%2 else "linen",Vector3(0,PI/2,PI))
 for k in [-1,1]:
  c.post(q+Vector3(-.55,1.62,1.51*k),.088,3.24,"oak")
  c.post(q+Vector3(.56,1.38,1.51*k),.072,2.76,"oak")
  c.b(q+Vector3(0,2.8,1.51*k),Vector3(1.62,.12,.11),"beam",Vector3(0,0,-.19))
 for j in 3:
  var tray=q+Vector3(.08,1.01,.89*(j-1))
  c.b(tray,Vector3(1.1,.12,.84),"oak")
  for k in 9:
   var p=tray+Vector3(.29*(k%3-1),.06,.24*(floori(k/3.)-1))
   if i==0:
    c.post(p+Vector3.UP*.12,.124,.24,["clay","gold","berry"][j],.74,8)
    c.post(p+Vector3.UP*.27,.083,.078,"linen")
   elif i==1:
    c.post(p+Vector3.UP*.165,.077,.33,"linen")
    c.post(p+Vector3.UP*.35,.013,.06,"black")
   else:
    c.post(p+Vector3.UP*.18,.105,.36,["wine","sea","hBlue"][j],.74,8)
    c.post(p+Vector3.UP*.39,.048,.12,"gold")
func sync():
 s.merge({"parcel":0,"follow_parcel":false})
func tracking():
 return s.follow_parcel and s.parcel>0 and s.parcel<7
func goal():
 var i=DEST[s.parcel]
 return [SIGNS[i],g.story.people[MERCHANTS[i]].body.position]
func tick():
 if s.parcel!=7:return
 for lamp in lamps:lamp.visible=g.you.body.position.distance_squared_to(lamp.position)<576
func use(t):
 if t not in MERCHANTS:return false
 if s.parcel==7:
  g.story.page(t,"The lamp burns behind blue glass. Three prints shine in the dust.")
 elif MERCHANTS.find(t)==DEST[s.parcel]:
  var n=s.parcel
  if n==6:
   s.parcel=7;s.follow_parcel=false;s.coins+=40;s.bread+=4;s.draught=true
   g.story.page("The winter light",NEWS[n]+"\nThe three markets light their lamps.\n40 copper, four loaves and a draught.")
  else:
   g.story.page(t,NEWS[n]+"\n"+CARGO[n+1]+"   →   "+SIGNS[DEST[n+1]]+"\n1   Take the parcel and follow it     2   Keep my current task","delivery")
 else:
  g.story.page(t,"The market circuit starts at Rin’s stall in Saffron Ford." if s.parcel==0 else CARGO[s.parcel]+"   →   "+MERCHANTS[DEST[s.parcel]]+" at "+SIGNS[DEST[s.parcel]])
 return true
func journal():
 var line="The three markets are lit." if s.parcel==7 else "Rin offers work at Saffron Ford." if s.parcel==0 else CARGO[s.parcel]+"   →   "+MERCHANTS[DEST[s.parcel]]+" at "+SIGNS[DEST[s.parcel]]
 return line
func choice(k):
 if g.menu=="delivery" and k in [KEY_1,KEY_2]:
  if k==KEY_1:
   s.parcel+=1;s.follow_parcel=true;s.trail_book=-1;s.oil_track=false;s.mint_pin=false
   if s.parcel>1:s.coins+=7
   g.say(journal())
  g.screen("")
 elif (g.menu=="dispatch" and k==KEY_1) or (g.menu=="both" and k==KEY_2):
  s.follow_parcel=not s.follow_parcel
  if s.follow_parcel:s.trail_book=-1;s.oil_track=false;s.mint_pin=false
  g.screen("");g.say("Following the parcel" if tracking() else "Following the crown")
 else:return false
 g.write_save()
 return true
