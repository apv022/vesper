extends Node3D

# Vesper, south positive Z. These control points are also the traversal test itinerary.
const West=preload("res://marches.gd")
var routes=[
 [Vector2(-10,32),Vector2(-10,105)],
 [Vector2(70,18),Vector2(120,18)],
 [Vector2(-10,105),Vector2(-34,113),Vector2(-102,113),Vector2(-120,120)],
 [Vector2(-120,120),Vector2(-120,92),Vector2(-133,63),Vector2(-155,40),Vector2(-155,10)],
 [Vector2(-155,10),Vector2(-129,6),Vector2(-120,-27),Vector2(-125,-58),Vector2(-112,-75),Vector2(-80,-91),Vector2(-25,-92),Vector2(-25,-100)],
 [Vector2(120,18),Vector2(100,-55),Vector2(83,-92),Vector2(-25,-92)],
 [Vector2(-10,105),Vector2(55,105),Vector2(93,87),Vector2(127,62),Vector2(127,18),Vector2(120,18)],
 [Vector2(-10,105),Vector2(-44,72),Vector2(-87,57),Vector2(-133,63)]
]
var villages=[Vector2(-10,105),Vector2(-120,120),Vector2(120,18)]
var doors=[Vector3(-10,0,115),Vector3(-120,0,130),Vector3(120,0,28)]
var points= villages+[Vector2(-155,10),Vector2(-112,-75),Vector2(-25,-100)]
var road_cells={}
var ground=ShaderMaterial.new()
var grid=PackedFloat32Array()
var margins=PackedFloat32Array()
const South=preload("res://saltreach.gd")
var cove=load("res://headland/cove.gd") if "--coast-pilot" in OS.get_cmdline_user_args() else null
const WIDTH=506
const DEPTH=361
var rng=RandomNumberGenerator.new()
var town
var grove=StaticBody3D.new()
var wood={}
var groups={}
var bark=CylinderShape3D.new()
func path_dist(q:Vector2)->float:
 var d=99999.0
 for line in road_cells.get(Vector2i(floori(q.x/48),floori(q.y/48)),[]):
  d=minf(d,q.distance_squared_to(Geometry2D.get_closest_point_to_segment(q,line[0],line[1])))
 return sqrt(d)

func margin(x:float,z:float,dist:float)->float:
 var q=Vector2(x,z)
 var d=dist-4.6
 if z>154:
  for v in South.SITES:d=minf(d,q.distance_to(v)-19)
 if x< -220:
  for v in West.TOWNS:d=minf(d,q.distance_to(v)-23)
  for v in West.BELLS:d=minf(d,q.distance_to(v)-9)
  return d
 for c in points:d=minf(d,q.distance_to(c)-10)
 for c in villages:d=minf(d,q.distance_to(c)-23)
 d=minf(d,Vector2(maxf(absf(x+155)-24,0),maxf(absf(z+10)-17,0)).length())
 d=minf(d,Vector2(maxf(absf(x+25)-24,0),maxf(absf(z+115)-28,0)).length())
 d=minf(d,Vector2(maxf(absf(x-26)-45,0),maxf(absf(z+23)-57,0)).length())
 return d
func basin(x:float,z:float)->float:
 return minf(absf(x-26)-8,(Vector2(x+70,(z-113)*.78)).length()-21)
func rise(x:float,z:float,d:float)->float:
 if z>=150 and x< -244:
  return lerpf(West.relief(x,z,d),South.relief(x,z,d),smoothstep(150,178,z))
 if x< -254:return West.relief(x,z,d)
 var shore=basin(x,z)
 if shore<3.5:return -4.2*(1-smoothstep(-4,3.5,shore))
 var edge=maxf(x-164,absf(z+2)-152)
 var v=sin(.084*x+.9*cos(z*.067))+.55*cos(.124*z-.5*sin(x*.14))+.25*sin(x*.31+z*.13)
 var mt=(1-smoothstep(-65,4,z))*(1-smoothstep(-94,-32,x))
 var h=(2.6+v*1.26)*(1+mt*3.9)
 h+=12*(1-smoothstep(-158,-95,z))
 h+=maxf(0,edge)*1.68*(1+.23*v)
 var east=maxf(.0,h)*smoothstep(0,14,d)*smoothstep(3.5,10,shore)
 return lerpf(east,West.relief(x,z,d),smoothstep(220,254,-x)) if x< -220 else east
func sample(a:PackedFloat32Array,x:float,z:float)->float:
 var u=clampf((x+820)*.5,0,WIDTH-1.01)
 var v=clampf((z+182)*.5,0,DEPTH-1.01)
 var i=int(v)*WIDTH+int(u)
 return lerpf(lerpf(a[i],a[i+1],u-int(u)),lerpf(a[i+WIDTH],a[i+WIDTH+1],u-int(u)),v-int(v))
func height_at(x:float,z:float)->float:return sample(grid,x,z)
func desert(x:float,z:float)->float:
 return (1-smoothstep(-138,-92,x))*(1-smoothstep(27,69,z)) * smoothstep(-58,-28,z)
func terrain():
 var mesh=ArrayMesh.new()
 var pos=PackedVector3Array()
 var col=PackedColorArray()
 var layers=PackedVector2Array()
 var faces=PackedInt32Array()
 var normals=PackedVector3Array()
 var uv=PackedVector2Array()
 for j in DEPTH:
  var z=j*2-182
  for i in WIDTH:
   var x=i*2-820
   if j>180 and i>288:
    grid.append(0);margins.append(0);pos.append(Vector3(x,0,z));col.append(Color.BLACK);uv.append(Vector2.ZERO);layers.append(Vector2.ZERO)
    continue
   var dist=path_dist(Vector2(x,z))
   var d=margin(x,z,dist)
   var h=rise(x,z,d)
   if cove and x< -694 and z>178 and z<266:h=cove.bed(x,z,h,dist)
   var shore=basin(x,z)
   var sand=desert(x,z)
   var grass=Color("40472e").lerp(Color("72703c"),.5+.23*sin(x*.25+cos(.1*z))+.19*sin(z*.24))
   var tint=grass.lerp(Color("b27745"),sand)
   tint=tint.lerp(Color("403739"),smoothstep(4,14,h)).lerp(Color("665f60"),smoothstep(22,34,h+sin(x*.27)*2))
   tint=tint.lerp(Color("987656"),1-smoothstep(1.2,4.0,shore))
   tint=tint.lerp(Color("9e7955").lerp(Color("905337"),sand),1-smoothstep(1,3.4,dist))
   if x< -220:tint=West.tint(x,z,h,dist)
   if z>178:tint=South.tint(x,z,h,dist)
   if shore<0:tint=Color("334a46")
   if x>=-18 and x<=70 and z>=-33 and z<=33:h=minf(h,-.11)
   grid.append(h);margins.append(d)
   pos.append(Vector3(x,h,z));uv.append(Vector2(x,z)/6.0)
   var meadow=(1.-sand)*smoothstep(1.8,5.,dist)
   if x< -220:meadow*=smoothstep(520,675,-x)
   if z>178:meadow=smoothstep(1.,4.5,dist)
   layers.append(Vector2(meadow,smoothstep(39,56,h+3*sin(x*.18))))
   col.append(tint*(rng.randf_range(.92,1.06) if j<=180 else 1.+.055*sin(x*.36+z*.61)))
   if i>0 and j>0:
    var k=j*WIDTH+i
    faces.append_array(PackedInt32Array([k-WIDTH-1,k-WIDTH,k,k-WIDTH-1,k,k-1]))
 for j in DEPTH:
  for i in WIDTH:
   var k=j*WIDTH+i
   var dx=grid[k-int(i>0)]-grid[k+int(i<WIDTH-1)]
   var dz=grid[k-WIDTH*int(j>0)]-grid[k+WIDTH*int(j<DEPTH-1)]
   normals.append(Vector3(dx,4,dz).normalized())
 var a=[]
 a.resize(Mesh.ARRAY_MAX)
 a[Mesh.ARRAY_VERTEX]=pos;a[Mesh.ARRAY_INDEX]=faces;a[Mesh.ARRAY_NORMAL]=normals;a[Mesh.ARRAY_COLOR]=col;a[Mesh.ARRAY_TEX_UV]=uv;a[Mesh.ARRAY_TEX_UV2]=layers
 mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
 # One continuous collision surface avoids internal edges at tile seams.
 var body=StaticBody3D.new()
 var collision=CollisionShape3D.new()
 collision.shape=mesh.create_trimesh_shape()
 body.add_child(collision)
 add_child(body)
 ground.shader=preload("res://nature/land.gdshader")
 for pair in [["track","dry_ground_rocks"],["loam","grass_path_3"],["crag","rock_face_03"]]:
  for channel in [["","Diffuse"],["_n","nor_gl"],["_arm","arm"]]:
   ground.set_shader_parameter(pair[0]+channel[0],load("res://nature/"+pair[1]+"_"+channel[1]+".jpg"))
 ground.set_shader_parameter("roads",Verge.distances(routes))
 ground.set_shader_parameter("silt",preload("res://nature/dry_mud_field_001_Diffuse.jpg"))
 ground.set_shader_parameter("silt_n",preload("res://nature/dry_mud_field_001_nor_gl.jpg"))
 ground.set_shader_parameter("moss",preload("res://nature/coast_sand_rocks_02_Diffuse.jpg"))
 # Share the edge samples (including normals) between adjacent draw tiles.
 for section in [[0,180,505],[180,360,288]]:
  for z in range(section[0],section[1],32):
   for x in range(0,section[2],32):
    ground_tile(a,ground,x,z,mini(33,section[2]-x+1),mini(33,section[1]-z+1))
 # Raised bedrock at the map rim is steep. A buried boundary keeps jumps inside the relief.
 for s in [-1,1]:
  town.solid(Vector3(-315+s*501,22,-2),Vector3(3,130,362))
 town.solid(Vector3(-315,22,-178),Vector3(1010,130,3))
 town.solid(Vector3(-27,22,174),Vector3(438,130,3))
 town.solid(Vector3(-532,22,534),Vector3(576,150,3))
 for x in [-816,-248]:town.solid(Vector3(x,22,354),Vector3(3,150,364))
 water(-70,113,52,66)
 water(26,123,23,118)
 water(26,-123,23,118)
func ground_tile(source,material,x,z,w,h):
 var a=[]
 a.resize(Mesh.ARRAY_MAX)
 for attr in [Mesh.ARRAY_VERTEX,Mesh.ARRAY_NORMAL,Mesh.ARRAY_COLOR,Mesh.ARRAY_TEX_UV,Mesh.ARRAY_TEX_UV2]:
  var data=source[attr]
  var part=data.slice(0,0)
  for j in h:
   var offset=(z+j)*WIDTH+x
   part.append_array(data.slice(offset,offset+w))
  a[attr]=part
 var faces=PackedInt32Array()
 for j in range(1,h):
  for i in range(1,w):
   var k=j*w+i
   faces.append_array(PackedInt32Array([k-w-1,k-w,k,k-w-1,k,k-1]))
 a[Mesh.ARRAY_INDEX]=faces
 var ob=MeshInstance3D.new()
 ob.mesh=ArrayMesh.new()
 ob.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
 ob.material_override=material
 add_child(ob)

func water(x,z,w,d):
 var sheet=MeshInstance3D.new()
 sheet.mesh=PlaneMesh.new();sheet.mesh.size=Vector2(w,d)
 sheet.mesh.subdivide_width=w;sheet.mesh.subdivide_depth=d
 sheet.position=Vector3(x,-1.7,z)
 var mat=ShaderMaterial.new()
 mat.shader=load("res://water.gdshader")
 sheet.material_override=mat;add_child(sheet)
func bridge(x,z,len_m):
 town.solid(Vector3(x,-.29,z),Vector3(len_m,.58,6),"beam")
 for j in range(-len_m,len_m):
  town.b(Vector3(x+j*.5+.25,.008,z),Vector3(.483,.028,6.2),"oak")
 for side in [-1,1]:
  var t=z+side*2.93
  town.solid(Vector3(x,.54,t),Vector3(len_m,1.08,.24))
  town.b(Vector3(x,1,t),Vector3(len_m,.18,.24),"beam")
  town.b(Vector3(x,.43,t),Vector3(len_m,.11,.13),"oak")
  for j in range(-int(len_m*.5),int(len_m*.5)+1,4):
   town.post(Vector3(x+j,-1.5,t),.23,5.6,"beam",.86,8)
   town.post(Vector3(x+j,1.29,t),.25,.15,"gold",.51,8)
   if j%8==0:town.post(Vector3(x+j,1.53,t),.115,.36,"lit",.85,6)
func cottage(p:Vector3,angle:float,style:int,inn=false):
 var axis=Basis(Vector3.UP,angle)
 var e=Vector3(0,angle,0)
 var w=8.4 if inn else 6.6
 var d=7 if inn else 6
 var h=4.6 if inn else 3.65
 var hue=["lime","grey","earth"][style]
 var roof=["thatch","roof","tile"][style]
 var center=p+axis*Vector3(0,0,d*.5)
 town.solid(center+Vector3.UP*(h*.5),(axis*Vector3(w,h,d)).abs())
 town.b(center+Vector3.UP*(h*.5),Vector3(w,h,d),hue,e)
 town.b(center+Vector3.UP*.35,Vector3(w+.2,.7,d+.18),"cut",e)
 preload("res://frontage.gd").new().build(town,p,angle,w,d,h,style,inn)
 if style!=0:town.put("prism",center+Vector3.UP*(h+1.27),Vector3(w+1,2.94,d+1.1),roof,e)
 if style!=0:town.b(center+Vector3.UP*(h+2.76),Vector3(.17,.21,d+1.3),"beam",e)
 town.b(center+axis*Vector3(2.19,h+(.09 if style==0 else 1.45),.48),Vector3(.71,3.5,.8),"wall",e)
 town.b(center+axis*Vector3(2.19,h+(1.84 if style==0 else 3.2),.48),Vector3(.92,.28,1),"cut",e)
 for s in [-1,1]:
  var face=center+axis*Vector3(0,0,s*d*.5)
  for k in [-1,1]:
   town.b(face+axis*Vector3(k*(w*.5-.09),h*.5,0),Vector3(.28,h+.21,.28),"beam",e)
   var q=face+axis*Vector3(k*w*.318,1.98,s*.08)
   town.b(q,Vector3(1.48,1.71,.17),"beam",e)
   town.b(q+axis*Vector3(0,0,s*.13),Vector3(1.22,1.46,.12),"pane" if inn or k==1 else "black",e)
   for size in [Vector3(.09,1.45,.12),Vector3(1.25,.08,.12)]:town.b(q+axis*Vector3(0,0,s*.21),size,"beam",e)
   town.b(q+Vector3.DOWN*.84,Vector3(1.7,.16,.75),"oak",e)
  for y in [.76,h-.12]:
   town.b(face+Vector3.UP*y,Vector3(w+.14,.17,.22),"beam",e)
   town.b(center+axis*Vector3(s*w*.5,y,0),Vector3(.2,.17,d),"beam",e)
  town.b(face+Vector3.UP*1.39,Vector3(1.95,2.78,.17),"beam",e)
  for i in range(-3,4):town.b(face+axis*Vector3(i*.23,1.26,s*.113),Vector3(.218,2.52,.12),"oak",e)
  for y in [.32,1.81]:town.b(face+axis*Vector3(0,y,s*.18),Vector3(1.68,.082,.045),"iron",e)
  town.b(face+axis*Vector3(.59,1.2,s*.216),Vector3(.11,.11,.1),"gold",e)
 if inn:
  town.b(p+Vector3(0,3.32,-.86),Vector3(4,.21,2.22),["wine","sea","leaf"][style],Vector3(-.2,0,0))
  for s in [-1,1]:
   town.post(p+Vector3(s*1.82,1.58,-1.72),.105,3.16,"oak")
   town.solid(p+Vector3(s*1.82,1.58,-1.72),Vector3(.23,3.16,.23))
   town.post(p+Vector3(1.27*s,2.68,-.58),.17,.48,"lit",.87,6)
  town.post(p+Vector3(0,4,-.24),.47,.18,"gold",1,16,Vector3(PI*.5,0,0))
func settlement(i):
 var v=villages[i]
 var p=Vector3(v.x,0,v.y)
 cottage(doors[i],0,i,true)
 var layouts=[[[11,-9,1],[-12,-2,-1],[12,12,1],[-13,14,-1]],[[-11,1,-1],[12,12,1],[-13,-12,-1],[12,-15,1]],[[12,-5,1],[13,10,1],[-13,11,-1],[-14,-10,-1]]]
 for q in layouts[i]:
  cottage(p+Vector3(q[0],0,q[1]),q[2]*PI*.5,i)
 for s in [-1,1]:
  var c=p+Vector3(6.7*s,0,(-7.5 if i==2 else 7.5))
  town.barrel(c+Vector3.UP*.45)
  town.solid(c+Vector3.UP*.45,Vector3(.82,.9,.82))
  town.b(c+Vector3(s*.9,.38,0),Vector3(.92,.76,.89),"oak")
  town.solid(c+Vector3(s*.9,.38,0),Vector3(.92,.76,.89))

const Verge=preload("res://nature/verge.gd")
const Grove=preload("res://nature/grove.gd")
func template(key):
 # Advance by the previous mesh generator's sample count so trees and
 # collision trunks stay in their original locations across upgrades.
 if key!="grass":
  for j in {"stone":16,"oak":164,"fir":179}[key]:rng.randf()
  wood[key]=Grove.scan("boulder_01") if key=="stone" else Grove.new().tree(key=="fir")
  return
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 if key=="grass":
  for i in 10:
   var a=i*2.4
   var radial=Vector3(sin(a),0,cos(a))
   var foot=radial*(.07+.025*i)-Vector3.UP*.06
   var width=Vector3(cos(a),0,-sin(a))*(.022+.006*(i%3))
   var h=rng.randf_range(.26,.66)*(1.-.04*i)
   var tip=foot+radial*(.07+i*.025)+Vector3(.05,h,0)
   var mid=foot+radial*(.018+.004*i)+Vector3.UP*h*.64
   var tint=Color("94a354") if i%3 else Color("d3ad5e")
   for pt in [foot-width,foot+width,mid+width*.72,foot-width,mid+width*.72,mid-width*.72,mid-width*.72,mid+width*.72,tip]:
    st.set_normal((Vector3.UP+radial*.36).normalized())
    st.set_color(Color("474d25").lerp(tint,clampf((pt.y+.06)/h,0,1)))
    st.add_vertex(pt)
 st.index()
 var mesh=st.commit()
 var wind=ShaderMaterial.new()
 wind.shader=preload("res://foliage.gdshader")
 wind.set_shader_parameter("tips",.67)
 wind.set_shader_parameter("flexibility",.087)
 mesh.surface_set_material(0,wind)
 wood[key]=mesh
func plant(key,x,z,k,fruit=false):
 var h=height_at(x,z)
 var p=Vector3(x,h,z)
 if key=="grass":p.y-=.015
 var tr=Transform3D(Basis(Vector3.UP,rng.randf_range(0,TAU)).scaled(Vector3.ONE*k),p)
 var edge=14. if key in ["grit","grass","thrift"] else 23.
 var tile=key+"|"+str(floori(x/edge))+"|"+str(floori(z/edge))
 if not groups.has(tile):groups[tile]=[]
 groups[tile].append(tr)
 if key in ["oak","fir"]:
  var cs=CollisionShape3D.new()
  cs.shape=bark;cs.position=p+Vector3.UP*2.05;grove.add_child(cs)
 if fruit:
  for i in 11:
   var a=i*2.4
   town.post(p+Vector3(cos(a)*2.52,rng.randf_range(3.65,4.8),sin(a)*2.52)*k,.139,.23,"berry",.59,6)
func dress():
 for key in ["grass","stone","oak","fir"]:template(key)
 bark.radius=.31;bark.height=4.7
 add_child(grove)
 for j in 18600:
  var x=rng.randf_range(-198,169)
  var z=rng.randf_range(-150,151)
  if x>-21 and x<73 and z>-83 and z<35:continue
  if x>-45 and x< -5 and z> -141 and z< -86:continue
  if x>87 and x<156 and z> -32 and z<56:continue
  var d=sample(margins,x,z)
  var h=height_at(x,z)
  if h<-.08 or h>22:continue
  if j<1950:
   if d<2:continue
   if h>9 or desert(x,z)>.24:
    plant("stone",x,z,rng.randf_range(.61,1.53))
   else:
    var evergreen=x< -88 or z< -9 or rng.randf()<.62
    plant("fir" if evergreen else "oak",x,z,rng.randf_range(.77,1.57))
  elif h<6 and desert(x,z)<.48 and (d>0 or (d> -1.45 and d<-.035)):
   plant("grass",x,z,rng.randf_range(.47,1.23))
 # Rows of apple trees are planted separately on the terraces.
 for x in range(88,156,8):
  for z in range(-30,58,8):
   if Vector2(x,z).distance_to(villages[2])<21 or path_dist(Vector2(x,z))<5:continue
   plant("oak",x,z,.84,true)
 West.dress(self)
 South.dress(self)
 if cove:cove.build(self)
 var saved=rng.state
 Verge.seed(self)
 rng.state=saved
 for tile in groups:
  var key=tile.split("|")[0]
  var ob=MultiMeshInstance3D.new()
  var mm=MultiMesh.new()
  mm.mesh=wood[key];mm.transform_format=MultiMesh.TRANSFORM_3D;mm.instance_count=groups[tile].size()
  for i in mm.instance_count:mm.set_instance_transform(i,groups[tile][i])
  var bounds=groups[tile][0]*mm.mesh.get_aabb()
  for tr in groups[tile]:bounds=bounds.merge(tr*mm.mesh.get_aabb())
  mm.custom_aabb=bounds.grow(.42)
  ob.multimesh=mm
  ob.visibility_range_end=25 if key in ["grit","thrift"] else 43 if key=="grass" else 74 if key=="stone" else 126
  if key in ["stone","grass","grit","thrift"]:ob.cast_shadow=0
  add_child(ob)
 groups.clear()
func sanctuary():
 var p=Vector3(-155,0,-11)
 for i in 8:
  var w=25-2.46*i
  town.solid(p+Vector3.UP*(i*1.51+.745),Vector3(w,1.51,w),"sandstone")
  town.b(p+Vector3.UP*(i*1.51+1.36),Vector3(w+.21,.24,w+.21),"clay")
  for j in range(-4,5):
   town.b(p+Vector3(j*w/9.,i*1.51+.8,w*.5),Vector3(w*.089,.94,.12),"sandstone" if (i+j)%3 else "clay")
 for side in [-1,1]:
  var a=p+Vector3(side*2.48,14.53,2)
  town.post(a,1.1,5.14,"sandstone",.76,6)
  town.post(a+Vector3.UP*2.47,1.32,.54,"gold",1,6)
  for j in 6:
   if side==1 and j==1:continue
   var q=Vector3(-155+side*9.6,0,3+j*5.25)
   var ht=7.6 if j%3==0 else rng.randf_range(1.05,5.7)
   town.post(q+Vector3.UP*ht*.5,.91,ht,"sandstone",.8,10)
   town.solid(q+Vector3.UP*ht*.5,Vector3(1.55,ht,1.55))
   for y in [.25,ht-.25]:town.post(q+Vector3.UP*y,1.04,.35,"clay",1.,10)
   if j%3==0:town.post(q+Vector3.UP*(ht+.16),1.23,.59,"sandstone",1.17,10)
 town.b(p+Vector3(0,17.61,2),Vector3(8.2,1.15,2.85),"sandstone")
 town.post(p+Vector3(0,17.84,3.59),1.45,.31,"gold",1,24,Vector3(PI/2,0,0))
 var tablet=Vector3(-155,0,2)
 town.solid(tablet+Vector3.UP*1.68,Vector3(2.72,3.36,.86),"black")
 for side in [-1,1]:town.b(tablet+Vector3(1.22*side,1.68,.43),Vector3(.13,3.36,.13),"gold")
 for y in [.15,3.34]:town.b(tablet+Vector3.UP*y,Vector3(3.01,.36,1.05),"gold")
 for t in [[.94,.5,"gold"],[.77,.58,"clay"]]:town.post(tablet+Vector3(0,1.98,t[1]),t[0],.14,t[2],1,32,Vector3(PI/2,0,0))
 for i in range(-1,2):town.b(tablet+Vector3(.34*i,1.98,.68),Vector3(.11,.91,.12),"lit",Vector3(0,0,-.32))
func waymarkers():
 for line in routes:
  for i in range(1,line.size()):
   var a=line[i-1]
   var b=line[i]
   var direction=a.direction_to(b)
   for step in range(13,int(a.distance_to(b))-6,21):
    var q=a+direction*step+direction.orthogonal()*3.75
    if cove and q.distance_to(South.FERRY+Vector2(-15,6.4))<5.:q-=direction*7.
    if basin(q.x,q.y)<3.5 or path_dist(q)<3.35:continue
    var skip=false
    for c in points:
     if c.distance_to(q)<21:skip=true
    if skip:continue
    var p=South.foot(q) if q.y>149 else Vector3(q.x,West.grade(q.x),q.y)
    town.post(p+Vector3.UP*1.42,.094,2.9,"oak")
    town.post(p+Vector3.UP*2.7,.28,.16,"iron",1.,6)
    town.post(p+Vector3.UP*2.99,.2,.44,"lit",1.,6)
    town.post(p+Vector3.UP*3.36,.39,.32,"iron",.1,6)
    town.solid(p+Vector3.UP*1.4,Vector3(.19,2.8,.19))
 # The stone boat marks the head of the mountain pass.
 var head=Vector3(-117,0,-84)
 town.solid(head+Vector3.UP*1.72,Vector3(5.4,3.44,3.3),"cut")
 for j in range(-7,8):
  town.b(head+Vector3(.67*j,4.4+j*j*.042,0),Vector3(.79,1.88,3.9-.051*j*j),"wall",Vector3(0,0,.10*j))
 town.b(head+Vector3.UP*7.42,Vector3(.24,6.53,.26),"gold")
 town.put("prism",head+Vector3(1.68,7.88,0),Vector3(3.23,4.1,.22),"wine")
func build(city):
 town=city;rng.seed=42017
 routes.append_array(West.ROUTES)
 routes.append_array(South.ROAD)
 for road in routes:
  for j in range(1,road.size()):
   var pair=[road[j-1],road[j]]
   # Terrain influence ends inside 32 metres, including the graded shoulders.
   var low=(pair[0].min(pair[1])-Vector2.ONE*32)/48
   var high=(pair[0].max(pair[1])+Vector2.ONE*32)/48
   for x in range(floori(low.x),floori(high.x)+1):
    for z in range(floori(low.y),floori(high.y)+1):
     var cell=Vector2i(x,z)
     if not road_cells.has(cell):road_cells[cell]=[]
     road_cells[cell].append(pair)
 town.paint("lime","ac9985","rough_plaster_03",4)
 town.paint("earth","b99365","rough_plaster_03",4)
 town.paint("sandstone","e9bb83","medieval_blocks_05",4)
 town.paint("clay","ad6b42","medieval_blocks_05",3)
 town.paint("thatch","aa7246","roof_tiles_14",2.3)
 town.paint("tile","c56147","roof_tiles_14",2.4)
 terrain()
 bridge(-70,113,56)
 bridge(26,105,32)
 bridge(26,-92,32)
 for i in 3:settlement(i)
 sanctuary()
 waymarkers()
 dress()
 ornaments()
 West.build(self)
 South.build(self)
func ornaments():
 # Woven skeps beside the Hart’s Rest road.
 for i in range(5):
  var q=Vector3(-4+i*1.53,0,89)
  town.post(q+Vector3.UP*.46,.59,.86,"thatch",.83,9)
  town.post(q+Vector3.UP*1.1,.49,.45,"thatch",.08,9)
  town.solid(q+Vector3.UP*.51,Vector3(1.05,1.02,1.05))
  for h in [.27,.6,.85]:town.post(q+Vector3.UP*h,.625-.118*h,.067,"oak",1,9)
  town.b(q+Vector3(0,.26,.56),Vector3(.23,.14,.07),"black")
 # Fishing skiffs and dock below the archive.
 var dock=Vector3(-95,0,120)
 town.solid(dock,Vector3(12,.22,3.7),"beam")
 for i in 26:town.b(dock+Vector3(i*.46-5.75,.11,0),Vector3(.436,.09,3.9),"oak")
 for s in [-1,1]:
  for i in 4:
   var p=dock+Vector3(i*3.65-5.45,-1.84,s*1.79)
   town.post(p,.16,5.3,"beam",1.,7)
   town.post(p+Vector3.UP*2.63,.21,.11,"gold")
   town.solid(p+Vector3.UP*2.2,Vector3(.33,1,.33))
 for n in 2:
  var p=Vector3(-85+2*n,-1.37,125+4*n)
  for i in range(-6,7):
   var w=1.8-.031*i*i
   town.b(p+Vector3(i*.54,.005*i*i,0),Vector3(.62,.31,w),"oak")
   for s in [-1,1]:town.b(p+Vector3(i*.54,.23+.005*i*i,s*w*.5),Vector3(.61,.34,.12),"beam",Vector3(0,i*-.051*s,0))
  for i in [-2,0,2]:town.b(p+Vector3(i,.33,0),Vector3(.37,.11,1.63),"oak")
  town.post(p+Vector3.UP*1.94,.067,4.19,"beam")
  town.put("prism",p+Vector3(.93,2.28,0),Vector3(1.75,3.12,.035),"linen" if n==0 else "sea")
 # Branches of reeds frame the lake breach and show the edge of the deep water.
 for i in 280:
  var a=rng.randf_range(0,TAU)
  var radius=rng.randf_range(20.9,22.4)
  var x=-70+sin(a)*radius
  var z=113+cos(a)*radius/.78
  if absf(z-113)<5 or (x< -89 and absf(z-120)<3):continue
  var h=height_at(x,z)
  var t=rng.randf_range(.73,2.33)
  town.put("prism",Vector3(x,h+t*.36,z),Vector3(.14,t,.087),"leaf" if i%3 else "gold",Vector3(.05,i,.26*sin(i)))
 # Pots and furnace mark the glass workshop.
 for i in range(5):
  var p=Vector3(131+i*.45,0,11)
  town.post(p+Vector3.UP*.4,.195,.65,"clay",1.28,10)
  town.post(p+Vector3.UP*.8,.25,.24,"clay",.63,10)
  town.post(p+Vector3.UP*.95,.168,.09,"gold",1,10)
 town.solid(Vector3(131.9,.45,11),Vector3(2.32,.9,.5))
 for p in [Vector3(131,0,36),Vector3(136,0,36)]:
  town.solid(p+Vector3.UP*1.3,Vector3(2.9,2.6,2.9))
  town.post(p+Vector3.UP*1.56,1.84,3.12,"clay",.78,12)
  town.post(p+Vector3.UP*3.59,1.5,.97,"clay",.4)
  town.post(p+Vector3.UP*5.4,.61,2.8,"cut",.79)
  town.b(p+Vector3(0,.94,-1.6),Vector3(1.34,1.82,.6),"black")
  town.b(p+Vector3(0,.82,-1.91),Vector3(1,.89,.17),"lit")
 # Striated sandstone bluffs on both sides of the valley.
 for xz in [Vector2(-184,-20),Vector2(-190,15),Vector2(-180,39),Vector2(-102,19),Vector2(-108,-9),Vector2(-163,-45)]:
  var bottom=height_at(xz.x,xz.y)-2
  var h=rng.randf_range(7,15)
  for i in 6:
   var y=bottom+(i+.5)*h/6
   var rad=6.33-.35*i+rng.randf_range(-.45,.38)
   town.post(Vector3(xz.x,y,xz.y),rad,h/6+.12,"clay" if i==4 or i==1 else "sandstone",.98,8)
  town.solid(Vector3(xz.x,bottom+h*.5,xz.y),Vector3(9,h,9))
