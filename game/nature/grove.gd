extends RefCounted
# Original, metre-scale tree meshes. Only the bark and branch atlases
# come from the source trees. A whole stand shares two draw surfaces.
var stem=SurfaceTool.new()
var crown=SurfaceTool.new()
var rng=RandomNumberGenerator.new()

static func scan(file):
 var scene=load("res://nature/"+file+".glb").instantiate()
 var obj=scene if scene is MeshInstance3D else scene.find_children("*","MeshInstance3D",true,false)[0]
 var mesh=obj.mesh
 scene.free()
 return mesh

func limb(a,b,r,t,n):
 var axis=a.direction_to(b)
 var side=axis.cross(Vector3.RIGHT if absf(axis.x)<.85 else Vector3.UP).normalized()
 var out=side.cross(axis)
 for i in n:
  var p=side*cos(TAU*i/n)+out*sin(TAU*i/n)
  var q=side*cos(TAU*(i+1)/n)+out*sin(TAU*(i+1)/n)
  for j in [0,1,2,2,1,3]:
   var normal=p if j%2==0 else q
   stem.set_normal(normal)
   stem.set_uv(Vector2(float(i+j%2)/n,0 if j<2 else a.distance_to(b)*.5))
   stem.add_vertex(a+normal*r if j<2 else b+normal*t)

func spray(root,tip,span,rect,light):
 for j in [0,1,2,2,1,3]:
  var side=1 if j%2 else -1
  crown.set_uv(rect.position+rect.size*Vector2(j%2,1 if j<2 else 0))
  crown.set_uv2(Vector2(.1 if j<2 else 1.,light))
  crown.set_normal((Vector3.UP*.71+(tip-root).normalized()*.36+span.normalized()*.3*side).normalized())
  crown.add_vertex((root if j<2 else tip)+span*side)

func tree(fir):
 rng.seed=621 if fir else 1741
 stem.begin(Mesh.PRIMITIVE_TRIANGLES)
 crown.begin(Mesh.PRIMITIVE_TRIANGLES)
 limb(Vector3.DOWN*.3,Vector3.UP*2.7,.31,.17,8)
 limb(Vector3.UP*2.7,Vector3.UP*(9.8 if fir else 5.8),.17,.026,7)
 for j in 6:
  var foot=Vector3(sin(j*1.05),0,cos(j*1.05))
  limb(Vector3.UP*.61,foot*.75-Vector3.UP*.11,.16,.053,4)
 for i in (52 if fir else 13):
  var h=i/52. if fir else i/13.
  var a=i*2.4+rng.randf_range(-.17,.17)
  var d=Vector3(cos(a),0,sin(a))
  var lateral=d.cross(Vector3.UP)
  var origin=Vector3.UP*(2.2+h*(7.65 if fir else 3.85))
  var r=(2.54-1.96*h if fir else 2.4-h)*rng.randf_range(.8,1.18)
  var end=origin+d*r+Vector3.UP*((h-.65)*1.03 if fir else 1.36)
  if fir:
   if i<19:limb(origin,origin.lerp(end,.72),.053,.012,3)
   var atlas=Rect2(.29,.405,.35,.39)
   var wing=r*(.41+.09*sin(a))
   spray(origin,end,lateral*wing,atlas,.26+.71*h)
   spray(origin,end+Vector3.UP*.4,(lateral*.54+Vector3.UP*.68)*wing,atlas,.2+.72*h)
   spray(origin,end-Vector3.UP*.25,(lateral*.64-Vector3.UP*.5)*wing,atlas,.23+.71*h)
  else:
   limb(origin,end,.095,.025,5)
   for j in 6:
    var f=Vector3(cos(j*2.4),.26+sin(j)*.48,sin(j*2.4))
    var pos=end+f*.63
    var along=f.cross(Vector3.UP).normalized()
    var atlas=Rect2(.49,.01,.27,.6)
    spray(pos-Vector3.UP*.88,pos+Vector3.UP*.95,along*.81,atlas,.45+.5*h)
    spray(pos-f*.82,pos+f,lateral*.89+Vector3.UP*.59,atlas,.32+.52*h)
 stem.index();crown.index()
 var mesh=stem.commit()
 crown.commit(mesh)
 var bark=StandardMaterial3D.new()
 bark.albedo_texture=preload("res://nature/fir_tree_01_bark_diff.jpg")
 bark.cull_mode=BaseMaterial3D.CULL_DISABLED
 bark.roughness=.95
 mesh.surface_set_material(0,bark)
 var m=ShaderMaterial.new()
 m.shader=preload("res://nature/sprays.gdshader")
 var name="fir_tree_01_twig" if fir else "tree_small_02_leaves"
 m.set_shader_parameter("leaf",load("res://nature/"+name+"_diff.jpg"))
 m.set_shader_parameter("mask",load("res://nature/"+name+"_alpha.jpg"))
 m.set_shader_parameter("evergreen",fir)
 mesh.surface_set_material(1,m)
 return mesh
