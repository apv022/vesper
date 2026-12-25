extends RefCounted
# Analytic road distance at half-metre samples. Building only narrow
# spans keeps the two ruts distinct across the coarse collision triangles.
static func distances(routes):
 var mask=Image.create(2020,1440,false,Image.FORMAT_R8)
 mask.fill(Color.WHITE)
 for path in routes:
  for j in range(1,path.size()):
   var a:Vector2=path[j-1]
   var b:Vector2=path[j]
   var u=a.direction_to(b)
   var span=a.distance_to(b)
   var vertical=absf(u.y)>absf(u.x)
   if vertical:
    a=Vector2(a.y,a.x);b=Vector2(b.y,b.x)
   var slope=(b.y-a.y)/(b.x-a.x)
   for x in range(floori(2*minf(a.x,b.x))-9,ceili(2*maxf(a.x,b.x))+10):
    var cross=floori(2*a.y+(x+.5-2*a.x)*slope)
    for z in range(cross-12,cross+13):
     var sample=Vector2(x+.5,z+.5)*.5
     var delta=sample-a
     if vertical:delta=Vector2(delta.y,delta.x)
     var dist=(delta-u*clampf(delta.dot(u),0.,span)).length()
     if dist>=4.:continue
     var ix=(z if vertical else x)+1640
     var iy=(x if vertical else z)+364
     if dist*.25<mask.get_pixel(ix,iy).r:mask.set_pixel(ix,iy,Color(dist*.25,0,0))
 return ImageTexture.create_from_image(mask)

static func gravel():
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var rng=RandomNumberGenerator.new()
 rng.seed=2161
 for j in 7:
  var r=rng.randf_range(.055,.19)
  var center=Vector3(rng.randf_range(-.53,.53),0,rng.randf_range(-.62,.62))
  var color=Color("47372d").lerp(Color("d5b78a"),rng.randf())
  var peak=center+Vector3(.23,rng.randf_range(.42,1.12),.09)*r
  for i in 5:
   var a=TAU*(i*.2+.03*j)
   st.set_color(color)
   st.add_vertex(center+Vector3(cos(a),-.54,sin(a)*.7)*r)
   st.add_vertex(center+Vector3(cos(a+TAU/5),-.54,sin(a+TAU/5)*.7)*r)
   st.add_vertex(peak)
 st.generate_normals()
 var mesh=st.commit()
 var mat=StandardMaterial3D.new()
 mat.vertex_color_use_as_albedo=true;mat.vertex_color_is_srgb=true;mat.roughness=.94
 mesh.surface_set_material(0,mat)
 return mesh

static func seed(k):
 var rng=RandomNumberGenerator.new()
 rng.seed=393219
 k.wood["grit"]=gravel()
 k.wood["thrift"]=thrift()
 for road in k.routes:
  for j in range(1,road.size()):
   var a=road[j-1];var b=road[j]
   var normal=a.direction_to(b).orthogonal()
   for n in int(a.distance_to(b)*1.27):
    var at=a.lerp(b,rng.randf())
    var side=rng.randf_range(1.64,5.1)*(-1 if rng.randf()<.5 else 1)
    var q=at+normal*side
    if k.path_dist(q)<1.55 or k.height_at(q.x,q.y)<0.:continue
    if k.sample(k.margins,q.x,q.y)<-3.11:continue
    var parched=q.y>178 or k.desert(q.x,q.y)>.5
    var tuft=absf(side)>2.48 and rng.randf()<(.24 if parched else .7)
    var size=rng.randf_range(.44,1.46)
    var kind="grass" if tuft else "grit"
    if tuft and parched:size*=.54
    k.plant(kind,q.x,q.y,size)
    if tuft and sin(q.x*.19+cos(q.y*.24))+cos(q.y*.167)>.64:
     for r in 3:
      var root=q+normal*signf(side)*(.37+r*.55)+a.direction_to(b)*sin(n+r)
      if k.path_dist(root)>2.6:k.plant("thrift",root.x,root.y,size*(1.+r*.17))

# A cluster of flowering thrift on the mineral flats. Small crown
# triangles sit above low, splayed spear leaves and three wiry stems.
static func thrift():
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for n in 3:
  var base=Vector3(cos(2.4*n),0,sin(2.4*n))*.27
  var stem=base+Vector3(.072,.38+.077*n,.065)
  for i in 8:
   var dir=Vector3(cos(i*2.4),0,sin(i*2.4))
   var side=Vector3(-dir.z,0,dir.x)
   var tip=base+dir*(.17+.053*(i%3))+Vector3.UP*(.21-.043*(i%4))
   for p in [base-Vector3.UP*.095,base+side*.055+Vector3.UP*.071,tip]:
    st.set_normal((Vector3.UP+dir*.33).normalized())
    st.set_color(Color("435934").lerp(Color("aac184"),maxf(0.,p.y*4.)))
    st.add_vertex(p)
   if i>=5:continue
   for p in [stem+Vector3.UP*.045,stem+dir*.067,stem+side*.067]:
    st.set_normal(Vector3.UP)
    st.set_color(Color("e4aa5a") if n==1 else Color("e8c5ae"))
    st.add_vertex(p)
  for edge in [Vector3.RIGHT,Vector3.FORWARD]:
   for p in [base-edge*.011,base+edge*.011,stem]:
    st.set_normal(Vector3.UP)
    st.set_color(Color("807446"))
    st.add_vertex(p)
 var mesh=st.commit()
 var wind=ShaderMaterial.new()
 wind.shader=preload("res://foliage.gdshader")
 wind.set_shader_parameter("tips",.63)
 wind.set_shader_parameter("flexibility",.04)
 mesh.surface_set_material(0,wind)
 return mesh
