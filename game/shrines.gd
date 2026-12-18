extends RefCounted

# Wayfarers' shrines. The bronze details follow the lyre, thunderbolt and
# staff on The Met's Cypriot relief and the crook on its Osiris statuette.
# https://www.metmuseum.org/art/collection/search/241924
# https://www.metmuseum.org/art/collection/search/570654
var city
var anchor: Vector3
var frame: Basis

func build(g) -> void:
 city=g.city
 var sites=[
  ["Poseidon & Mercury",-38.,108.4,0.],
  ["Anubis & Osiris",-125.,91.,PI*.5],
  ["Horus & Apollo",-58.,-87.35,PI],
  ["Zeus & Hermes",62.,-96.65,0.]
 ]
 for i in sites.size():
  var site=sites[i]
  frame=Basis(Vector3.UP,site[3])
  anchor=Vector3(site[1],g.kingdom.height_at(site[1],site[2]),site[2])
  var q:=at(0,0,.57)
  q.y=g.kingdom.height_at(q.x,q.z)+.06
  g.story.points[site[0]]=q
  var stone: String=["wall","sandstone","clay","grey"][i]
  var tint: String=["sea","black","wine","sea"][i]
  # All obstacles stay behind the working face. No step collision on the approach.
  block(0,-.33,-.37,4.85,.78,2.34,"cut")
  block(0,.081,-.37,4.64,.058,2.24,stone)
  for s in [-1.,1.]:
   block(s*1.52,.123,-.04,1.33,.042,1.51,tint)
   for t in [-.48,.34]:
    block(s*1.53,.152,t,1.29,.025,.054,"gold")
   lamp(s*1.98,.44)
  pillar(0,.18,.34,.71,.21,stone)
  pillar(0,.5,.34,.46,.55,tint,.86)
  pillar(0,.795,.34,.59,.104,"gold")
  pillar(0,.89,.34,.61,.11,stone)
  pillar(0,.961,.34,.37,.038,"black")
  pillar(0,1.,.34,.27,.05,"lit")
  collider(0,.47,.34,1.02,1.,1.02)
  match i:
   0: tide()
   1: gates()
   2: sunrise()
   3: tempest()

func at(x:float,y:float,z:float)->Vector3:
 return anchor+frame*Vector3(x,y,z)
func block(x,y,z,w,h,d,c,r=0.) -> void:
 city.b(at(x,y,z),Vector3(w,h,d),c,(frame*Basis(Vector3.BACK,r)).get_euler())
func pillar(x,y,z,r,h,c,k=1.,n=12) -> void:
 city.post(at(x,y,z),r,h,c,k,n)
func disc(x,y,z,r,c,n=24) -> void:
 city.post(at(x,y,z),r,.084,c,1.,n,(frame*Basis(Vector3.RIGHT,PI*.5)).get_euler())
func collider(x,y,z,w,h,d) -> void:
 city.solid(at(x,y,z),(frame*Vector3(w,h,d)).abs())
func stroke(a:Vector2,b:Vector2,z:float,w:float,c:String) -> void:
 var t:=a.lerp(b,.5)
 block(t.x,t.y,z,a.distance_to(b)+w*.41,w,w,c,(b-a).angle())
func lamp(x,z) -> void:
 pillar(x,.31,z,.21,.42,"iron",.7,8)
 pillar(x,.59,z,.17,.21,"gold",1.4,8)
 pillar(x,.772,z,.14,.21,"lit",.25,8)
 collider(x,.37,z,.36,.74,.36)
func column(x,y,mat,cap):
 pillar(x,.26,-.82,.405,.34,"cut")
 pillar(x,(y+.37)*.5,-.82,.302,y-.37,mat,.81)
 for z in [.41,.57,y-.26,y]:
  pillar(x,z,-.82,.331,.113,cap)
 pillar(x,y-.13,-.82,.266,.196,mat,1.33)
 block(x,y+.127,-.82,.844,.19,.89,mat)
 collider(x,y*.5,-.82,.56,y,.56)
func fin(x,y,z,w,h,d,c,r=0.):
 city.put("prism",at(x,y,z),Vector3(w,h,d),c,(frame*Basis(Vector3.BACK,r)).get_euler())
func tide():
 # A ship's prow and trident beneath a shell vault on the lip of the lake.
 for s in [-1.,1.]:
  column(1.57*s,2.77,"wall","sea")
  for i in 4:
   block(s*(1.53+.12*i),2.95+.22*i,-.8,.19,.75,.19,"gold",-.42*s)
  for i in 3:
   fin(s*(.86+.18*i),1.63+.191*i,-.12,.49,.78,.18,"wall",-.95*s)
 for i in range(-8,9):
  var a:=i*.177
  block(1.56*sin(a),2.93+1.56*cos(a),-.82,.328,.38,1.11,"wall" if i%2 else "sea",-a)
  block(1.56*sin(a),2.93+1.56*cos(a),-.226,.17,.23,.09,"gold",-a)
  block(.145*i,1.17+.006*i*i,-.35,.175,.36,.46,"sea",i*.08)
 for x in [-.45,0.,.45]:
  var y:=3.69 if x==0 else 3.43
  block(x,(y+2.33)*.5,-.145,.083,y-2.33,.083,"gold")
  fin(x,y+.11,-.145,.214,.43,.16,"lit")
  stroke(Vector2(0,1.96),Vector2(x,2.34),-.145,.084,"gold")
 block(0,1.74,-.145,.12,1.56,.12,"gold")
 collider(0,1.72,-.44,2.74,3.44,.32)
func gates():
 # Two tapered gate towers and jackal profiles stand over the barred threshold.
 for s in [-1.,1.]:
  var x:float=s*1.46
  for i in 7:
   block(x,.362+.486*i,-.9,1.28-.064*i,.489,1.14-.034*i,"clay" if i in [1,5] else "sandstone")
   block(x,.37+.486*i,-.305,.19,.19,.088,"gold" if i%2 else "black",PI*.25)
  block(x,3.62,-.9,1.18,.2,1.25,"black")
  block(x,3.75,-.9,1.26,.097,1.31,"gold")
  fin(x,4.215,-.9,.873,.89,.9,"gold")
  collider(x,1.83,-.9,1.18,3.66,1.02)
  block(s*.523,1.58,-.38,.53,.94,.43,"black")
  block(s*.523,2.114,-.36,.53,.57,.55,"black",-.11*s)
  block(s*.38,2.019,-.062,.32,.26,.46,"iron",.21*s)
  for t in [-.145,.145]:fin(s*.523+t,2.655,-.38,.222,.84,.18,"black",t*-1.21)
  disc(.515*s,2.205,-.05,.061,"lit",8)
  block(s*.523,1.773,-.38,.58,.087,.53,"gold")
 block(0,1.75,-.887,1.89,3.38,.53,"clay")
 block(0,3.416,-.83,2.69,.25,.88,"sandstone")
 collider(0,1.74,-.68,1.84,3.48,.92)
 disc(0,3.385,-.318,.42,"gold")
 disc(0,3.385,-.265,.31,"lit")
 stroke(Vector2(-.314,1.08),Vector2(.138,2.26),.106,.061,"gold")
 for j in 7:
  var a:=j*PI/7.
  stroke(Vector2(.138*cos(a),2.26+.138*sin(a)),Vector2(.138*cos(a+PI/7.),2.26+.138*sin(a+PI/7.)),.106,.062,"gold")
func sunrise():
 # Twelve layered flight feathers flank a luminous sun. The lyre is playable at its foot.
 for s in [-1.,1.]:
  column(1.64*s,1.99,"clay","gold")
  for i in 6:
   var x:float=.41+i*.251
   block(x*s,3.52+i*.096,-.54,.324,1.9-i*.14,.33,"sea" if i%2 else "sandstone",-.59*s)
   block(x*s,3.52+i*.096,-.344,.06,1.81-i*.14,.07,"gold",-.59*s)
  stroke(Vector2(.36*s,1.32),Vector2(.72*s,1.94),-.37,.121,"gold")
  stroke(Vector2(.72*s,1.94),Vector2(.65*s,2.54),-.37,.121,"gold")
  disc(s*.653,2.52,-.293,.138,"gold")
 block(0,2.22,-.83,4.14,.36,.55,"clay")
 block(0,2.42,-.83,4.33,.06,.64,"gold")
 block(0,2.32,-.316,1.41,.1,.076,"gold")
 for i in range(-3,4):block(i*.136,1.82,-.357,.023,1.03,.028,"linen")
 block(0,2.59,-.44,.27,.68,.58,"gold")
 disc(0,3.52,-.16,.876,"gold")
 disc(0,3.52,-.096,.741,"wine")
 disc(0,3.52,-.026,.649,"lit")
 for i in 11:
  var a:=i*.2856
  fin(.998*cos(a),3.52+.998*sin(a),-.082,.16,.493,.069,"gold",a-PI*.5)
 disc(0,1.264,-.359,.419,"clay")
 collider(0,1.86,-.57,1.46,3.72,.44)
func tempest():
 # A split pediment carries the thunderbolt and the winged staff.
 for s in [-1.,1.]:
  column(1.504*s,3.39,"grey","gold")
  block(s*1.179,4.04,-.82,2.09,.31,1.16,"wall",-.48*s)
  block(s*1.179,4.242,-.82,2.25,.09,1.28,"gold",-.48*s)
  for i in 4:
   block(s*(.319+.198*i),2.774+.114*i,-.255,.233,.961-i*.126,.176,"linen",-.837*s)
  var last:=Vector2(0,1.13)
  for i in range(1,17):
   var next:=Vector2(.35*sin(i*PI*.131)*s,1.13+i*.094)
   stroke(last,next,-.16+s*.06,.068,"gold")
   last=next
 block(0,3.49,-.85,3.96,.319,.89,"sea")
 block(0,2.258,-.283,.078,2.54,.07,"gold")
 disc(0,3.28,-.249,.226,"gold")
 disc(0,3.28,-.164,.138,"lit")
 stroke(Vector2(.34,5.19),Vector2(-.25,4.362),-.29,.147,"lit")
 block(0,4.37,-.29,.63,.131,.14,"gold")
 stroke(Vector2(.264,4.368),Vector2(-.31,3.676),-.29,.147,"lit")
 collider(0,1.76,-.42,.78,3.52,.44)
