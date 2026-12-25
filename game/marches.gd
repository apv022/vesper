extends RefCounted
# Control points double as the atlas and the graded road bed.
const TOWNS=[Vector2(-300,104),Vector2(-522,-108),Vector2(-748,85)]
const BELLS=[Vector2(-344,-120),Vector2(-550,131),Vector2(-761,-108)]
const ROUTES=[
 [Vector2(-133,63),Vector2(-193,81),Vector2(-249,58),TOWNS[0]],
 [TOWNS[0],Vector2(-334,40),Vector2(-300,-36),Vector2(-404,-65),TOWNS[1]],
 [TOWNS[1],Vector2(-613,-70),Vector2(-660,-114),Vector2(-707,-25),TOWNS[2]],
 [TOWNS[2],Vector2(-644,116),Vector2(-573,43),Vector2(-471,88),Vector2(-396,122),TOWNS[0]],
 [Vector2(-300,-36),BELLS[0],Vector2(-404,-65)],
 [Vector2(-573,43),BELLS[1],Vector2(-471,88)],
 [Vector2(-660,-114),BELLS[2],Vector2(-707,-25)],
 [TOWNS[1],Vector2(-492,-18),Vector2(-573,43)],
 [Vector2(-334,40),Vector2(-434,7),Vector2(-492,-18)]
]
# Keep each village on a level terrace. Grade changes are below 30%.
static func grade(x):
 return 24.*smoothstep(350,478,-x)-19.*smoothstep(570,710,-x)

static func relief(x,z,d):
 var fold=sin(.064*x+.8*sin(z*.045))+cos(z*.077)+.21*sin(x*.21+z*.14)
 var ridge=1.-smoothstep(30,172,absf(x+520))
 var rim=maxf(0,maxf(-795-x,absf(z+2)-151))
 return grade(x)+smoothstep(0,23,d)*((7.+fold*2.6)*(1.+ridge*2.7)+rim*1.7)

static func tint(x,z,h,dist):
 var rock=h-grade(x)
 var ground=Color("ac7347").lerp(Color("445338"),smoothstep(560,676,-x))
 ground=ground.lerp(Color("635550"),smoothstep(2,11,rock))
 ground=ground.lerp(Color("ddd9cd"),smoothstep(43,56,h+2*sin(z*.32)))
 return ground.lerp(Color("bf9666"),1.-smoothstep(1,3.65,dist))

static func dress(k):
 for j in 17200:
  var x=k.rng.randf_range(-798,-222)
  var z=k.rng.randf_range(-153,150)
  var space=k.sample(k.margins,x,z)
  if space<.2:continue
  var high=k.height_at(x,z)-grade(x)
  if j<2150:
   var tree=high<8 and (x< -590 or (x> -400 and z>25))
   k.plant(("oak" if x< -700 else "fir") if tree else "stone",x,z,k.rng.randf_range(.76,1.82))
  elif high<7 and (x< -580 or space<4):
   k.plant("grass",x,z,k.rng.randf_range(.5,1.42))

static func build(k):
 var c=k.town
 for i in 3:
  var v=TOWNS[i]
  var p=Vector3(v.x,grade(v.x),v.y)
  k.cottage(p+Vector3(0,0,10),0,i,true)
  for signum in [-1,1]:
   k.cottage(p+Vector3(9*signum,0,8.25),signum*PI/2,i)
   for n in 3:c.barrel(p+Vector3(signum*(6+n*.78),.46,7+.45*(n%2)))
  # Offset watch spires leave the three approaches clear.
  spire(c,p+Vector3(16,0,-13),12+4*i,["clay","wall","lime"][i])
  var b=BELLS[i]
  var base=Vector3(b.x,grade(b.x),b.y)
  c.arch(base,1.02 if i==2 else 0.,2.5,6.7)
  c.post(base+Vector3.UP*3.9,.85,1.47,"gold",.45)
  c.post(base+Vector3.UP*3.2,.95,.16,"iron")
  c.post(base+Vector3.UP*3,.16,.42,"gold")
 # Twin-tier conduit above the old cart road.
 for j in range(-3,4):
  var foot=Vector3(-404,grade(-404),-65+j*9)
  c.arch(foot,PI/2,3.75,8)
  c.arch(foot+Vector3.UP*8,PI/2,3.75,8)
  c.b(foot+Vector3.UP*16.5,Vector3(4,1,9),"sandstone")
 for v in [Vector2(-300,-36),Vector2(-573,43),Vector2(-658.5,-115)]:
  var p=Vector3(v.x,grade(v.x),v.y)
  c.post(p+Vector3.UP*.62,.81,1.24,"sandstone",.72)
  c.post(p+Vector3.UP*1.3,.91,.16,"hBrass")
  for j in 8:
   var a=j*PI/4
   c.post(p+Vector3(.71*cos(a),1.58,.71*sin(a)),.1,.48,"gold",.15,6)
  c.post(p+Vector3.UP*1.55,.32,.42,"lit",.23)
  c.solid(p+Vector3.UP*.67,Vector3(1.2,1.34,1.2))

static func spire(c,p,h,stone):
 c.solid(p+Vector3.UP*h*.5,Vector3(5,h,5))
 c.post(p+Vector3.UP*h*.5,3.25,h,stone,.76,12)
 for y in [1,h*.44,h*.85,h]:
  c.post(p+Vector3.UP*y,3.5-y/h*.62,.47,"cut")
 for j in 12:
  var a=j*PI/6
  var arm=Vector3(sin(a),0,cos(a))
  c.b(p+arm*2.68+Vector3.UP*h*.73,Vector3(.55,2.28,.14),"lit",Vector3(0,a,0))
  c.post(p+arm*2.32+Vector3.UP*(h+1.68),.19,3.36,"sandstone")
 for j in 9:
  c.post(p+Vector3.UP*(h+3.42+j*.38),3.3*sqrt(1.-pow(j/9.,2)),.42,"hBlue" if j%3 else "hBrass",.96,24)
 c.post(p+Vector3.UP*(h+7.5),.41,2.17,"gold",.01)
