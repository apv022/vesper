extends Node3D
var mats={}
var piles={}
var shapes={}
var fires=[]
var torches=[]
var boat=[]
var barrier
var rng=RandomNumberGenerator.new()
var phase=0.0
func paint(key,col,file="",size=3.0,shine=0.0):
 var m=StandardMaterial3D.new()
 m.albedo_color=Color(col)
 m.roughness=.88;m.metallic_specular=.16
 if file!="":
  m.albedo_texture=load("res://maps/"+file+".jpg")
  m.normal_enabled=true
  m.normal_texture=load("res://maps/"+file+"_n.jpg")
  m.normal_scale=.78
  m.uv1_triplanar=true
  m.uv1_world_triplanar=true
  m.uv1_scale=Vector3.ONE/size
  m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
 if shine>0:
  m.emission_enabled=true
  m.emission=Color(col)
  m.emission_energy_multiplier=shine
 mats[key]=m

func put(key,p,d,c,rot=Vector3.ZERO):
 var cell=12 if key=="cask" else 36
 var tag=key+"|"+c+"|"+str(floori(p.x/cell+.5))+"|"+str(floori(p.z/cell+.5))
 if not piles.has(tag): piles[tag]=[]
 piles[tag].append(Transform3D(Basis.from_euler(rot).scaled_local(d),p))
func b(p,d,c,rot=Vector3.ZERO):put("box",p,d,c,rot)
func post(p,r,h,c,ratio=1.0,sides=12,rot=Vector3.ZERO):
 var key=str(ratio)+"/"+str(sides)
 if not shapes.has(key):
  var m=CylinderMesh.new()
  m.height=1;m.bottom_radius=1;m.top_radius=ratio;m.radial_segments=sides;m.rings=0
  shapes[key]=m
 put(key,p,Vector3(r,h,r),c,rot)
func solid(p,d,c=""):
 if c!="":b(p,d,c)
 var s=StaticBody3D.new()
 s.position=p;add_child(s)
 var node=CollisionShape3D.new()
 node.shape=BoxShape3D.new();node.shape.size=d;s.add_child(node)
 return s
func build():
 rng.seed=1729
 shapes.box=BoxMesh.new()
 shapes.cask=preload("res://nature/grove.gd").scan("wine_barrel_01")
 mats.cask=shapes.cask.surface_get_material(0)
 shapes.budget=preload("res://nature/grove.gd").scan("cask_low")
 shapes.prism=PrismMesh.new()
 shapes.sail=preload("res://rose/awning.gd").sail()
 mats.sail=preload("res://rose/awning.gd").dye()
 paint("wall","c0b2a2","medieval_blocks_05",3.8)
 paint("cut","716760","medieval_blocks_05",2.3)
 var paving=ShaderMaterial.new()
 paving.shader=preload("res://rose/paving.gdshader")
 paving.set_shader_parameter("stone",preload("res://maps/cobblestone_floor_04.jpg"))
 paving.set_shader_parameter("relief",preload("res://maps/cobblestone_floor_04_n.jpg"))
 paving.set_shader_parameter("tint",Color("b5adaa"))
 mats.road=paving
 paint("plaster","dac5b2","rough_plaster_03",4)
 paint("grey","978c7f","rough_plaster_03",3)
 paint("roof","7d8295","roof_tiles_14",3.3)
 paint("oak","885b40","wood_table_001",2)
 paint("beam","503d35","wood_table_001",3)
 paint("gold","bf8642")
 paint("iron","292427")
 paint("black","151617")
 paint("pane","d18b42","rough_plaster_03",1.1,.4)
 paint("lit","ff993c","",1,1.7)
 paint("linen","efd0a0","rough_plaster_03")
 paint("wine","a82223","rough_plaster_03")
 paint("sea","23505a","rough_plaster_03")
 paint("leaf","465036")
 paint("berry","b1301d")
 paint("flame","ff7322","",1,4)
 # River wards, north and south revetments
 for x in [0,52]:
  solid(Vector3(x,-1.6,0),Vector3(36,3.2,66),"wall")
  b(Vector3(x,-.084,0),Vector3(36.04,.18,66.1),"road")
  solid(Vector3(x,2,-32),Vector3(36,4,1),"cut")
  if x==0:
   solid(Vector3(-15.5,2,32),Vector3(5,4,1),"cut")
   solid(Vector3(5.5,2,32),Vector3(25,4,1),"cut")
   arch(Vector3(-10,0,32),0,3.,7.5)
  else:solid(Vector3(x,2,32),Vector3(36,4,1),"cut")
  var side=-1 if x==0 else 1
  if x==0:solid(Vector3(-17.7,2,0),Vector3(.65,4,64),"wall")
  else:
   solid(Vector3(69.7,2,-8.5),Vector3(.65,4,47),"wall")
   solid(Vector3(69.7,2,26.5),Vector3(.65,4,11),"wall")
   arch(Vector3(69.7,0,18),PI/2,3.,7.5)
  for z in range(-30,31,2):
   if abs(z)>3 and abs(abs(z)-18)>3:
    solid(Vector3(x-17.72*side,.53,z),Vector3(.55,1.06,2),"cut")
    b(Vector3(x-17.72*side,1.09,z),Vector3(.7,.12,1.99),"wall")
  for z in range(-27,28,7):
   if (x==52 and z>=14) or (x==0 and z>20):continue
   house(x+14*side,z,6.1,6.7,side*-PI*.5)
  for z in [-27,-9,9,26]:
   house(x-10*side,z,7.9,7,side*PI*.5)
 for z in [-18,0,18]:
  solid(Vector3(26,-.5,z),Vector3(16,1,6),"road")
  for k in [-1,1]:
   solid(Vector3(26,.54,z+2.78*k),Vector3(16,1.08,.42),"cut")
   b(Vector3(26,1.1,z+2.78*k),Vector3(16,.16,.56),"wall")
   for x in [18,22,26,30,34]:
    solid(Vector3(x,1.17,z+2.76*k),Vector3(.82,1.2,.82))
    post(Vector3(x,-.77,z+2.76*k),.44,4.4,"wall",.82,8)
    post(Vector3(x,1.51,z+2.76*k),.46,.32,"cut",.3,8)
  if z!=0:arch(Vector3(26,0,z),PI*.5,3.1,5.5)
 for z in [-14,-9,9,14]:
  solid(Vector3(51,0,z),Vector3(3,.36,3),"cut")
 for z in [-30,29]:
  for x in [-7,0,7,44,51,58]:
   if x==-7 and z>0:continue
   house(x,z,6.8,5,0 if z<0 else PI)
 for x in [-15,-9,9,15]:
  tower(x,-21,rng.randf_range(14,19),3)
 for x in [-8,-4,0,4,8]:
  tower(x,-35,rng.randf_range(22,32) if x!=0 else 38,3.8)
 for i in range(21):
  tower(rng.randf_range(-14,64),-rng.randf_range(46,73),rng.randf_range(13,35),rng.randf_range(2,5),false)
 for x in [-14,64]:
  for z in range(-34,-59,-10):tower(x,z,17,4,false)
 for z in [-17,19]:
  for x in [-6,6]:tower(x,z+(-4 if z<0 else 6),11,2.1)
 arch(Vector3(0,0,-17),0,4.45,9.5)
 arch(Vector3(0,0,25),0,4.2,8)
 solid(Vector3(0,3.5,-26.6),Vector3(9,7,.4),"oak")
 for j in range(-7,8):b(Vector3(j*.6,3.55,-26.34),Vector3(.075,7,.12),"iron")
 for y in [1,3,5,6.5]:b(Vector3(0,y,-26.29),Vector3(9,.14,.14),"gold")
 for x in [-5.25,5.25,45,58]:
  for z in [-11,-4.5,5.7,12]:
   stall(x,z)
 for p in [Vector3(-3,0,17),Vector3(3,0,17),Vector3(-3,0,-13),Vector3(3,0,-13),Vector3(16,0,2.6),Vector3(36,0,-2.6),Vector3(48,0,2.8),Vector3(54,0,-2.8),Vector3(0,0,0)]:
  brazier(p)
 for k in [-1,1]:
  for z in range(-23,24,5):
   if abs(z)<3 or abs(abs(z)-18)<2:continue
   for j in range(3):
    var pos=Vector3(k*rng.randf_range(8.6,9.9),.45,z+j*.89)
    barrel(pos)
    solid(pos,Vector3(.75,.94,.75))
 for i in range(560):
  var pos=Vector3(rng.randf_range(-11,16),.018,rng.randf_range(-22,24))
  b(pos,Vector3(.041,.013,rng.randf_range(.044,.18)),["oak","gold","leaf","beam"][i%4],Vector3(0,i,0))
 for i in range(22):
  var x=13+i*1.4
  b(Vector3(x,5+sin(i/21.*PI)*-1.3,0),Vector3(1.54,.036,.04),"beam",Vector3(0,0,-.14*cos(i/21.*PI)))
  if i%2==0:put("prism",Vector3(x,4.55-sin(i/21.*PI)*1.3,0),Vector3(.6,.88,.05),"wine" if i%4 else "linen",Vector3(0,0,PI))
 # Moorings, reeds and gate machinery
 for x in [18.9,33.1]:
  for z in [10.8,15.5]:
   post(Vector3(x,-.61,z),.155,4.3,"beam")
   for y in [.57,.68,.79]:post(Vector3(x,y,z),.169,.07,"oak")
  var hull=Node3D.new()
  add_child(hull)
  hull.position=Vector3(x+(1.15 if x<26 else -1.15),-1.48,13)
  boat.append(hull)
  var oak=[]
  var rim=[]
  for j in range(-6,7):
   var r=1.0-.78*pow(j/6.,2)
   oak.append(Transform3D(Basis.from_scale(Vector3(1.72*r,.22,.42)),Vector3(0,.19*(1-r),j*.39)))
   for k in [-1,1]:
    var frame=Basis.from_euler(Vector3(0,-.09*j*k,-.16*k))
    rim.append(Transform3D(frame.scaled_local(Vector3(.11,.55,.56)),Vector3(.85*r*k,.23+.28*(1-r),j*.39)))
   if j%3==0 and abs(j)<5:
    oak.append(Transform3D(Basis.from_scale(Vector3(1.82*r,.101,.33)),Vector3(0,.42,j*.39)))
  boat_parts(hull,oak,mats.oak)
  boat_parts(hull,rim,mats.beam)
 for j in range(110):
  var n=rng.randf_range(-.44,.44)
  b(Vector3(17+n,.19,7.4+rng.randf_range(-1.3,1.3)),Vector3(.024,rng.randf_range(.35,.91),.029),"leaf" if j%4 else "gold",Vector3(n,0,rng.randf_range(-.62,.62)))
 solid(Vector3(24,.52,-19.82),Vector3(.62,1.04,.5),"beam")
 post(Vector3(24,1.15,-19.55),.61,.12,"gold",1.,24,Vector3(PI/2,0,0))
 for j in 8:
  var u=j*PI/4
  post(Vector3(24+.44*cos(u),1.15+.44*sin(u),-19.46),.097,.17,"iron",1.,8,Vector3(PI/2,0,0))
 for z in [-20,20]:
  for x in [-13,13,42,66]:post(Vector3(x,3.6,z),.127,7.2,"beam")
 var water=MeshInstance3D.new()
 water.mesh=PlaneMesh.new();water.mesh.size=Vector2(24,128);water.mesh.subdivide_width=36;water.mesh.subdivide_depth=164
 water.position=Vector3(26,-1.7,0);water.material_override=ShaderMaterial.new()
 water.material_override.shader=load("res://water.gdshader")
 add_child(water)
# Keep the two moving hulls independent of fixed city batches.
func boat_parts(hull,parts,wood):
 var mm=MultiMesh.new()
 mm.transform_format=MultiMesh.TRANSFORM_3D
 mm.mesh=shapes.box
 mm.instance_count=parts.size()
 for i in parts.size():mm.set_instance_transform(i,parts[i])
 var ob=MultiMeshInstance3D.new()
 ob.multimesh=mm
 ob.material_override=wood
 hull.add_child(ob)

var casks=[]
var fine=[]
func detail(economy):
 for mm in casks:mm.mesh=shapes.budget if economy else shapes.cask
 for pair in fine:
  pair[0].visibility_range_end=pair[1] if economy else 67.
  pair[0].visibility_range_end_margin=1. if economy else 5.
func flush():
 var masonry=preload("res://rose/masonry.gd").new()
 for tag in piles:
  var mm=MultiMesh.new()
  mm.transform_format=MultiMesh.TRANSFORM_3D;mm.mesh=shapes[tag.split("|")[0]]
  mm.instance_count=piles[tag].size()
  for j in mm.instance_count:mm.set_instance_transform(j,piles[tag][j])
  var ob=MultiMeshInstance3D.new()
  ob.multimesh=mm;ob.material_override=masonry.finish(tag,mats[tag.split("|")[1]])
  if tag.split("|")[1] in ["black","lit","gold","leaf","berry","linen","sea","flame"]:ob.cast_shadow=0
  ob.visibility_range_end=115. if tag.split("|")[1] in ["wall","roof","cut","road"] else 67.
  ob.visibility_range_end_margin=5.
  var material=tag.split("|")[1]
  if material=="cask":
   fine.append([ob,23.]);casks.append(mm)
  if material in ["berry","leaf","flame","iron","gold","black","oak"]:fine.append([ob,39.])
  var bounds=piles[tag][0]*mm.mesh.get_aabb()
  for tr in piles[tag]:bounds=bounds.merge(tr*mm.mesh.get_aabb())
  mm.custom_aabb=bounds
  add_child(ob)
 piles.clear()

func house(x,z,w,d,a):
 var floors=rng.randi_range(2,4)
 var h=floors*3.1+.35
 var p=Vector3(x,0,z)
 var axis=Basis(Vector3.UP,a)
 var e=Vector3(0,a,0)
 solid(p+Vector3.UP*h*.5,(axis*Vector3(w,h,d)).abs())
 b(p+Vector3.UP*1.67,Vector3(w,3.34,d),"wall",e)
 var upper=["grey","plaster","wall"][rng.randi_range(0,2)]
 # Limewash the exposed upper storey facing the southern approach.
 if x==10 and z==9 and "--plain-market" not in OS.get_cmdline_user_args():upper="plaster"
 b(p+Vector3.UP*(h+3.26)*.5,Vector3(w+.23,h-3.22,d+.28),upper,e)
 put("prism",p+Vector3.UP*(h+1.83),Vector3(w+.82,3.95,d+.88),"roof",e)
 b(p+Vector3.UP*(h+3.82),Vector3(.17,.15,d+1.07),"beam",e)
 b(p+axis*Vector3(1.5,h+2.39,.41),Vector3(.8,3.8,.8),"wall")
 b(p+axis*Vector3(1.5,h+4.3,.41),Vector3(.96,.29,.96),"cut")
 for j in range(floors+1):
  var y=.22+3.1*j
  b(p+Vector3.UP*y,Vector3(w+.43,.25,d+.48),"cut" if j<=1 else "beam",e)
 for k in [-1,1]:
  var f=axis*Vector3(0,0,d*.5+.19)*k
  if x==-14 and z==15 and k==1 and floors==3 and "--plain-market" not in OS.get_cmdline_user_args():
   # Match the eight original window draws so the rest of the city stays put.
   for j in floors*3-1:rng.randf()
   load("res://rose/weighhouse.gd").build(self,Transform3D(axis,p+axis*Vector3(0,0,d*.5)))
   continue
  for i in [-1,0,1]:
   var q=p+f+axis*Vector3(w*.316*i,0,0)
   if i==0:
    b(q+Vector3.UP*1.33,Vector3(1.67,2.66,.21),"beam",e)
    for j in range(-3,4):b(q+axis*Vector3(j*.204,1.22,.116*k),Vector3(.19,2.43,.08),"oak",e)
    for j in [1,2]:b(q+axis*Vector3(0,j,.17*k),Vector3(1.6,.075,.07),"iron",e)
   for j in range(1 if i==0 else 0,floors):
    var c=q+Vector3.UP*(1.92+3.1*j)
    b(c,Vector3(1.21,1.83,.15),"beam",e)
    b(c+axis*Vector3(0,0,.09*k),Vector3(.9,1.54,.06),"pane" if rng.randf()<.39 else "black",e)
    b(c+axis*Vector3(0,0,.144*k),Vector3(.071,1.63,.09),"beam",e)
    b(c+axis*Vector3(0,.274,.14*k),Vector3(1,.081,.09),"beam",e)
    b(c+Vector3.DOWN*.91,Vector3(1.48,.134,.44),"cut",e)
   for j in [-1,1]:
    b(q+axis*Vector3(w*.154*j,(h+3.3)*.5,0),Vector3(.14,h-3.3,.21),"beam",e)
   if i!=0:b(q+axis*Vector3(0,2.9,0),Vector3(1.6,.125,.77),"roof",e)
func tower(x,z,h,r,coll=true):
 var p=Vector3(x,0,z)
 if coll:solid(p+Vector3.UP*h*.5,Vector3(1.78*r,h,1.78*r))
 post(p+Vector3.UP*h*.5,r,h,"wall",.92,10)
 post(p+Vector3.UP*h,r*1.12,1,"cut",1,10)
 post(p+Vector3.UP*(h+r*1.52),r*1.19,3*r,"roof",.04,10)
 post(p+Vector3.UP*(h+r*3),.095,2.9,"gold",.02,8)
 for j in [1.0,h*.54,h-1.41]:post(p+Vector3.UP*j,r*1.04,.37,"cut",1,10)
 for i in 10:
  var a=TAU*i/10
  var arm=Vector3(sin(a),0,cos(a))
  b(p+arm*r*.95+Vector3.UP*(h*.75),Vector3(.43,h*.205,.18),"lit" if i%4==1 else "black",Vector3(0,a,0))
  b(p+arm*r+Vector3.UP*h,Vector3(.58,2,.65),"wall",Vector3(0,a,0))
  if coll:b(p+arm*r+Vector3.UP*h*.28,Vector3(.54,h*.56,.43),"cut",Vector3(0,a,0))
func arch(p,a,r,h):
 var t=Basis(Vector3.UP,a)
 for k in [-1,1]:
  solid(p+t*Vector3((r+.74)*k,h*.5,0),(t*Vector3(1.5,h,2.52)).abs(),"wall")
  for j in [0,1,2]:
   var q=p+t*Vector3((r+.22*j)*k,1.61,1.22)
   post(q,.17,3.24,"cut")
   post(q+Vector3.UP*1.47,.26,.24,"wall")
  var l=p+t*Vector3((r+.74)*k,h*.81,1.35)
  b(l,Vector3(1.28,3.62,.11),"wine",Vector3(0,a,0))
  put("prism",l-Vector3.UP*2.19,Vector3(1.28,.8,.11),"wine",Vector3(0,a,PI))
  post(l+t*Vector3(0,0,.08),.38,.065,"gold",1,24,Vector3(PI/2,a,0))
 b(p+Vector3.UP*(h+3+r)*.5,Vector3(2*r+.4,max(.66,h-3-r),2.44),"wall",Vector3(0,a,0))
 for j in 27:
  var u=(j+.5)*PI/27
  var pos=Vector3(r*cos(u),3+r*sin(u),0)
  b(p+t*pos,Vector3(.129*r,.86,2.82),"cut" if j%4 else "wall",Vector3(0,a,u-PI/2))
  var height=h-pos.y
  b(p+t*(pos+Vector3.UP*height*.5),Vector3(.14*r,height,2.28),"wall",Vector3(0,a,0))
 b(p+Vector3.UP*h,Vector3(2*r+3.5,.35,3),"cut",Vector3(0,a,0))
 for j in range(-5,6):b(p+t*Vector3(j*(r+1)*.2,h+.5,0),Vector3(.49,1,.72),"wall")
func barrel(p):
 put("cask",p-Vector3.UP*.45,Vector3.ONE*1.04,"cask",Vector3(0,p.x*2.31+p.z*.72,0))
func stall(x,z):
 var p=Vector3(x,0,z)
 solid(p+Vector3.UP*.465,Vector3(2.58,.93,3.46),"oak")
 # Camera-only volume under the fabric and around the upright posts.
 var shade=solid(p+Vector3.UP*1.83,Vector3(2.86,2.12,3.76))
 shade.collision_layer=4;shade.collision_mask=0
 for k in [-1,1]:
  for l in [-1,1]:b(p+Vector3(k*1.21,1.185,l*1.63),Vector3(.1,2.37,.1),"beam")
  b(p+Vector3(k*1.21,2.105,0),Vector3(.08,.09,3.67),"beam",Vector3(.0,0,-k*.38))
 put("sail",p,Vector3.ONE,"sail")
 for j in range(-1,2):
  var pos=p+Vector3(0,.96,j*1.03)
  for s in [-1,1]:
   b(pos+Vector3(s*1.19,0,0),Vector3(.09,.25,1.05),"beam")
   b(pos+Vector3(0,0,s*.49),Vector3(2.4,.2,.08),"beam")
  for i in 24:
   post(pos+Vector3(rng.randf_range(-1,1),.137,rng.randf_range(-.38,.38)),.137,.225,["berry","leaf","gold"][j+1],.56,6)
func brazier(p):
 solid(p+Vector3.UP*.51,Vector3(.88,1.04,.88))
 post(p+Vector3.UP*.14,.59,.28,"cut",.76,8)
 post(p+Vector3.UP*.58,.34,.77,"iron",.63)
 post(p+Vector3.UP*.99,.25,.37,"iron",2.21)
 for y in [.33,.79,1.14]:post(p+Vector3.UP*y,.57 if y>1 else .32,.067,"gold")
 post(p+Vector3.UP*1.17,.482,.036,"flame")
 for i in 9:
  b(p+Vector3.UP*1.24,Vector3(.83,.128,.14),"beam",Vector3(0,i*1.31,.19))
 var flame=MeshInstance3D.new()
 flame.mesh=QuadMesh.new()
 flame.mesh.size=Vector2(1.32,1.78)
 flame.material_override=ShaderMaterial.new()
 flame.material_override.shader=load("res://fire.gdshader")
 flame.position=p+Vector3.UP*1.98
 flame.cast_shadow=0
 add_child(flame)
 var spark=CPUParticles3D.new();spark.amount=30;spark.lifetime=1.68;spark.preprocess=1.68
 spark.mesh=BoxMesh.new();spark.mesh.size=Vector3(.016,.043,.016);spark.material_override=mats.flame
 spark.position=p+Vector3.UP*1.27;spark.gravity=Vector3(.34,.2,0);spark.direction=Vector3.UP;spark.spread=22
 spark.initial_velocity_min=.63;spark.initial_velocity_max=1.9
 spark.emission_shape=CPUParticles3D.EMISSION_SHAPE_SPHERE;spark.emission_sphere_radius=.29
 add_child(spark)
 var light=OmniLight3D.new();light.position=p+Vector3.UP*1.8;light.light_color=Color("ff8832")
 light.omni_range=6.2;light.omni_attenuation=1.32
 add_child(light);fires.append(light)
func _process(dt):
 phase+=dt
 for h in boat:
  h.rotation.z=.055*sin(phase*1.7+h.position.x);h.position.y=-1.48+.045*sin(phase*2+h.position.x)
 for i in fires.size():fires[i].light_energy=1.58+.19*sin(phase*18+i)+.14*sin(phase*12.39+i*2)

