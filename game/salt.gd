extends Node3D
const West=preload("res://marches.gd")
var kit={}
func place(key,p,yaw=0.,size=1.):
 if not kit.has(key):kit[key]=load("res://crimson_env/modules/"+key+".scn")
 var ob=kit[key].instantiate()
 ob.position=p;ob.rotation.y=yaw;ob.scale=Vector3.ONE*size
 add_child(ob)

func build():
 # Watch wall straddling the graded approach to the ford. The model's
 # decorated face looks back at the lake road.
 var facing=atan2(51.,-46.)
 var foot=Vector3(-265,0,58.+46.*16./51.)
 var frame=Transform3D(Basis(Vector3.UP,facing),foot)
 place("court_gate",foot,facing)
 for k in [-1,1]:
  place("rampart",frame*Vector3(k*4.7,0,0),facing)
  place("votive",frame*Vector3(k*2.06,0,1.67),facing)
  place("fan_aloe",frame*Vector3(k*3.28,0,1.22),k*.74)
  place("scree",frame*Vector3(k*3.77,0,1.26),k*.28)
 # Side lanes are offset from the main entrances and the cross-town roads.
 for i in 3:
  var town=West.TOWNS[i]
  var p=Vector3(town.x,West.grade(town.x),town.y)
  for side in [-1,1]:
   var base=p+Vector3(12*side,0,14)
   place("lime_house",base,PI)
   place("cedar_door",base+Vector3(0,0,-1.84),PI)
   place("wine_jar",base+Vector3(side*1.38,0,-2.39))
   place("votive",p+Vector3(side*3.74,0,8.86))
   place("incense_cypress",p+Vector3(side*7.65,0,10.62),side*.68,1.+.18*i)
   place("incense_cypress",p+Vector3(side*10.76,0,-3.46),side*.4,1.21)
   place("sun_pier",p+Vector3(side*8.44,0,-4.62),PI)
   for j in 3:
    place("fan_aloe",p+Vector3(side*(8.8+.81*j),0,-3.13+.2*sin(j)),j*.53,.69+.24*j)
   if i!=1:
    place("escarpment",p+Vector3(side*19.72,0,14.38),side*PI*.5)
    place("scree",p+Vector3(side*16.59,0,13.48),side)
