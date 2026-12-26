extends RefCounted

# Roadside rites and emblems are fictional. See Credits.md for studies.
const PAIRS=["Sobek & Thoth","Anubis & Osiris","Horus & Ra","Seth & Isis"]
var city
var anchor: Vector3
var frame: Basis

func build(g) -> void:
 city=g.city
 var sites=[
  [PAIRS[0],-38.,108.4,0.],
  [PAIRS[1],-125.,91.,PI*.5],
  [PAIRS[2],-58.,-87.35,PI],
  [PAIRS[3],62.,-96.65,0.]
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
 # A crescent above a river barque. The reed pen cuts across the water.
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
 disc(0,3.04,-.24,.76,"gold",36)
 disc(.13,3.21,-.14,.69,"sea",36)
 disc(.13,3.21,-.085,.58,"black",36)
 for i in range(-3,4):
  var x=i*.26
  stroke(Vector2(x-.13,1.88),Vector2(x,2.01),-.1,.065,"gold")
  stroke(Vector2(x,2.01),Vector2(x+.13,1.88),-.1,.065,"gold")
 stroke(Vector2(-.62,1.43),Vector2(.64,3.38),.03,.084,"linen")
 fin(.68,3.44,.03,.135,.36,.11,"gold",-.57)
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
 # Twelve layered flight feathers flank a luminous sun. An inlaid eye rests below the lintel.
 for s in [-1.,1.]:
  column(1.64*s,1.99,"clay","gold")
  for i in 6:
   var x:float=.41+i*.251
   block(x*s,3.52+i*.096,-.54,.324,1.9-i*.14,.33,"sea" if i%2 else "sandstone",-.59*s)
   block(x*s,3.52+i*.096,-.344,.06,1.81-i*.14,.07,"gold",-.59*s)
 block(0,2.22,-.83,4.14,.36,.55,"clay")
 block(0,2.42,-.83,4.33,.06,.64,"gold")
 block(0,1.72,-.65,2.2,.94,.39,"sea")
 for i in range(-8,8):
  var a=i*PI/16.
  var b=(i+1)*PI/16.
  for sign_y in [-1.,1.]:
   stroke(Vector2(.86*sin(a),1.74+sign_y*.255*cos(a)),Vector2(.86*sin(b),1.74+sign_y*.255*cos(b)),-.42,.055,"gold")
 disc(0,1.74,-.38,.21,"lit")
 disc(0,1.74,-.31,.136,"black")
 stroke(Vector2(-.32,1.5),Vector2(-.46,1.16),-.41,.064,"gold")
 block(0,2.59,-.44,.27,.68,.58,"gold")
 disc(0,3.52,-.16,.876,"gold")
 disc(0,3.52,-.096,.741,"wine")
 disc(0,3.52,-.026,.649,"lit")
 for i in 11:
  var a:=i*.2856
  fin(.998*cos(a),3.52+.998*sin(a),-.082,.16,.493,.069,"gold",a-PI*.5)

 collider(0,1.86,-.57,1.46,3.72,.44)
func tempest():
 # A torn fan of bronze flight feathers against a recessed storm panel.
 for side in [-1.,1.]:
  column(1.504*side,3.39,"grey","gold")
  for i in 8:
   var span=.86-.06*i
   var x=side*(.25+.138*i)
   block(x,2.48+.117*i,-.26,.145,span,.12,"linen" if i%2 else "sea",-.6*side)
   block(x,2.48+.117*i,-.184,.024,span,.035,"gold",-.6*side)
  stroke(Vector2(0,2.74),Vector2(1.39*side,3.66),-.163,.076,"gold")
 block(0,3.76,-.85,4.04,.32,1.09,"sea")
 block(0,3.98,-.85,4.28,.14,1.18,"gold")
 block(0,2.27,-.79,2.66,2.68,.44,"grey")
 disc(0,2.79,-.16,.25,"gold")
 disc(0,2.79,-.1,.182,"wine")
 stroke(Vector2(.12,2.54),Vector2(-.28,1.91),-.19,.12,"lit")
 stroke(Vector2(-.28,1.91),Vector2(.23,1.91),-.19,.105,"gold")
 stroke(Vector2(.23,1.91),Vector2(-.12,1.25),-.19,.105,"lit")
 collider(0,1.76,-.61,2.66,3.52,.44)
