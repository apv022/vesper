extends RefCounted
# The white pans and storm coast south of the western basin. The two
# approaches meet older roads at their exact surveyed heights.
const West=preload("res://marches.gd")
const EAST=Vector2(-396,122)
const WEST=Vector2(-644,116)
const KILNS=Vector2(-348,235)
const FERRY=Vector2(-680,237)
const KEEP=Vector2(-519,449)
const CRANE=Vector2(-734,383)
const DUNE=Vector2(-321,401)
const TOMB=Vector2(-532,292)
const ROAD=[
 [EAST,Vector2(-415,173),KILNS],
 [KILNS,Vector2(-304,302),DUNE,Vector2(-409,487),KEEP],
 [KEEP,Vector2(-631,478),CRANE,Vector2(-767,313),FERRY],
 [FERRY,Vector2(-616,186),WEST],
 [FERRY,Vector2(-614,324),TOMB,Vector2(-456,252),KILNS],
 [TOMB,Vector2(-478,369),KEEP],
 [DUNE,Vector2(-417,353),Vector2(-478,369)],
 [CRANE,Vector2(-614,324),Vector2(-631,478)]]
const SITES=[KILNS,FERRY,KEEP,CRANE,DUNE,TOMB]
const LABELS=["Whitekiln","Wreck Bay","Storm Keep","Chain lift","Wind stair","Sleepers"]
static func grade(x,z):
 var h=base(x,z)
 for q in SITES:
  var d=Vector2(x,z).distance_squared_to(q)
  if d<1600:return lerpf(base(q.x,q.y),h,smoothstep(19.,40.,sqrt(d)))
 return h

static func base(x,z):
 var inland=West.grade(x)
 var table=31.*smoothstep(603,753,-x)*smoothstep(292,384,z)
 var mesa=25.*(1.-smoothstep(318,450,-x))*smoothstep(267,385,z)
 var peak=38.*smoothstep(340,447,z)*(1.-smoothstep(36,153,absf(x+519)))
 return lerpf(inland,2.+table+mesa+peak,smoothstep(143,261,z))

static func relief(x,z,d):
 var basalt=sin(x*.064+cos(.05*z))+cos(.041*z+sin(.083*x))
 var flank=1.-smoothstep(0,105,absf(z-358))
 var cliff=8.+(basalt+2.)*5.+flank*13.
 var rim=maxf(0.,maxf(z-504,maxf(-786-x,x+272)))
 var rock=cliff*smoothstep(0,31,d)
 rock=lerpf(rock,round(rock*.5)*2.,.47)
 return grade(x,z)+rock+rim*1.28

static func tint(x,z,h,dist):
 var rise=h-grade(x,z)
 var salt=Color("d8cfb7").lerp(Color("c97b4e"),smoothstep(-563,-325,x))
 salt=salt.lerp(Color("61414d"),smoothstep(1,12,rise))
 return salt.lerp(Color("975838"),1.-smoothstep(.6,3.7,dist))

static func foot(q):
 return Vector3(q.x,grade(q.x,q.y),q.y)

static func dress(k):
 var rand=RandomNumberGenerator.new()
 rand.seed=60337
 for j in 1150:
  var x=rand.randf_range(-790,-273)
  var z=rand.randf_range(184,510)
  if k.sample(k.margins,x,z)<2.:continue
  k.plant("stone",x,z,rand.randf_range(.55,2.75))

static func build(k):
 var c=k.town
 var kit=preload("res://salt.gd").new()
 k.add_child(kit)
 for i in SITES.size():
  var p=foot(SITES[i])
  for side in [-1,1]:
   kit.place("votive",p+Vector3(5.4*side,0,3.6))
   if i<2:
    kit.place("lime_house",p+Vector3(side*10,0,-8),0)
    kit.place("cedar_door",p+Vector3(side*10,0,-6.16))
    kit.place("fan_aloe",p+Vector3(side*8.1,0,-5.58))
    kit.place("wine_jar",p+Vector3(side*11.31,0,-5.55))
    c.b(p+Vector3(10*side,3.16,-3.9),Vector3(5,.12,3.78),"wine" if i==0 else "sea",Vector3(.13,0,0))
    for n in [-1,1]:c.post(p+Vector3(10*side+n*2.3,1.46,-2.17),.09,2.92,"beam")
    # Shutters, lintels and a shaded loggia on the approach.
    var front=p+Vector3(side*10,0,-9.91)
    for n in [-1,1]:
     var sill=front+Vector3(1.03*n,1.35,0)
     c.b(sill,Vector3(.72,1.17,.2),"beam")
     for l in 5:
      c.b(sill+Vector3(0,l*.19-.38,-.12),Vector3(.63,.115,.09),"oak",Vector3(.3,0,0))
     c.b(sill+Vector3(0,-.61,0),Vector3(.95,.17,.49),"cut")
    c.b(front+Vector3(0,2.68,-.39),Vector3(4.4,.13,1.3),"wine" if i==0 else "sea",Vector3(-.21,0,0))
    for j in 7:c.b(front+Vector3(j*.66-2,2.51,-.53),Vector3(.11,.13,1.41),"oak",Vector3(-.21,0,0))
    for j in 4:kit.place("wine_jar",front+Vector3(side*(.1+j*.46),0,-.62-.36*(j%2)),.45*j,.8+.12*(j%3))
    kit.place("incense_cypress",p+Vector3(side*7.3,0,-10.2),side,.88)
    kit.place("scree",p+Vector3(side*15,0,1),side)
   if i==0:
    var oven=p+Vector3(13*side,0,6)
    for n in 8:c.post(oven+Vector3.UP*(.42+n*.76),2.48-.18*n,.83,"clay" if n%2 else "lime",.91,16)
    c.solid(oven+Vector3.UP*2,Vector3(3.2,4,3.2))
    for n in 3:
     var mouth=oven+Vector3(-2.12*side,.74,(n-1)*1.08)
     c.b(mouth,Vector3(.39,1.41,.97),"iron")
     c.b(mouth+Vector3(-.22*side,-.16,0),Vector3(.14,.92,.77),"flame")
    for n in 7:
     var at=p+Vector3(side*(5+n*1.3),0,11)
     c.post(at+Vector3.UP*.45,1.,.9,"lime",.05,9)
   if i==1:
    # Scuttled lighters. Paired curved ribs and a snapped mast.
    var hull=p+Vector3(13*side,0,8)
    for n in range(-5,6):
     var beam=hull+Vector3(0,0,n*.78)
     for arm in [-1,1]:
      c.b(beam+Vector3(arm*(1.41-.044*n*n),1.22,.0),Vector3(.24,2.9,.3),"beam",Vector3(0,0,-.48*arm))
      for l in 4:
       if n>2 and arm==side and l>0:continue
       var width=maxf(.15,.92-.044*n*n+.21*l)
       c.b(beam+Vector3(arm*width,.61+.39*l,0),Vector3(.14,.36,.86),"oak",Vector3(0,-arm*.11*n,-.47*arm))
     c.b(beam+Vector3.UP*.4,Vector3(2.1-.055*n*n,.37,.79),"oak")
    c.post(hull+Vector3.UP*4,.19,8,"beam",.47,10,Vector3(.23,0,.1))
    for j in 6:
     var cloth=Vector3(.61*(j-2.5),4.04+.21*sin(j),1.06)
     c.b(hull+cloth,Vector3(.62,1.77-.4*sin(j),.09),"sea" if j%3 else "lime",Vector3(.16,0,0))
    c.b(hull+Vector3(0,5,1),Vector3(5.7,.19,.17),"beam")
   if i==2:
    c.post(p+Vector3(side*13,8,9),3.7,16,"cut",.78,16)
    for j in 8:
     var a=j*PI*.25
     c.b(p+Vector3(side*13+2.86*sin(a),16.54,9+2.86*cos(a)),Vector3(1.17,1.41,1.06),"sandstone",Vector3(0,a,0))
    c.solid(p+Vector3(side*13,8,9),Vector3(5,16,5))
    for j in 2:kit.place("rampart",p+Vector3((5+4*j)*side,0,10),PI)
   if i==3:
    c.post(p+Vector3(8*side,5,6),.36,10,"beam",.85)
    c.b(p+Vector3(8*side,6,6),Vector3(.41,10,.4),"oak",Vector3(0,0,.39*side))
   if i==4:
    for j in 6:
     c.post(p+Vector3(side*7,3+j*.62,10-j*3.6),.71,6+j*1.24,"sandstone",.63,8)
     c.b(p+Vector3(side*7,5+j*1.24,10-j*3.6),Vector3(.12,1.8,2.87),"wine",Vector3(.08*j,0,.13))
   if i==5:
    for n in 6:
     var q=p+Vector3(9*side,0,-10+4*n)
     c.post(q+Vector3.UP*2.3,.88,4.6,"grey",.45,7,Vector3(.14,0,side*.1))
     c.post(q+Vector3.UP*4.63,.57,.19,"gold",.84,7)
  if i==2:
   kit.place("court_gate",p+Vector3(0,0,10),PI)
   sanctuary_gate(c,p)
  if i==3:
   for j in [-8,0,8]:
    c.b(p+Vector3(j,9.67,9.52),Vector3(.44,.57,7.77),"oak")
    c.post(p+Vector3(j,8.32,13),.09,2.73,"iron",1.,7)
   c.b(p+Vector3(0,9.78,6),Vector3(19,.85,.68),"beam")
   for side in [-1,1]:
    for j in 9:c.post(p+Vector3(2*side,9.27-j*.52,6),.12,.58,"iron",1.,6)
   c.b(p+Vector3(0,4.84,6),Vector3(5.8,.22,2.3),"oak")

# A shallow portal frames the existing opening. Keep the seal, approach and
# sightline through the gate free. Share the Archive's painted reed profile.
static func sanctuary_gate(c,p):
 c.shapes.saltReed=preload("res://thoth/column.gd").turn()
 c.shapes.saltLow=preload("res://thoth/column.gd").turn(12)
 c.paint("saltReed","ffffff","rough_plaster_03",2.1)
 c.mats.saltReed.vertex_color_use_as_albedo=true
 for side in [-1,1]:
  var foot=p+Vector3(2.72*side,0,8.33)
  c.put("saltReed",foot,Vector3(1.54,4.48,1.54),"saltReed")
  c.b(foot+Vector3.UP*.12,Vector3(1.16,.31,1.18),"cut")
 var crown=p+Vector3(0,4.95,8.33)
 c.b(crown,Vector3(7.08,.95,1.21),"cut")
 c.b(crown+Vector3.UP*.52,Vector3(7.46,.17,1.44),"gold")
 var panel=MeshInstance3D.new()
 panel.mesh=QuadMesh.new()
 panel.mesh.size=Vector2(6.97,.91)
 panel.position=crown+Vector3.FORWARD*.62
 panel.rotation.y=PI
 panel.visibility_range_end=66.
 var dye=ShaderMaterial.new()
 dye.shader=preload("res://thoth/fresco.gdshader")
 dye.set_shader_parameter("paint",preload("res://thoth/lintel.svg"))
 dye.set_shader_parameter("lime",preload("res://rose/lime.jpg"))
 dye.set_shader_parameter("relief",preload("res://rose/lime_nr.jpg"))
 panel.material_override=dye
 c.add_child(panel)
