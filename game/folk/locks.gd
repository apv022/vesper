extends BoneAttachment3D

# One shared rest-space surface per style. The head socket carries the
# adjusted skull proportions as well as the animated glance.
static var cache={}
var surface:SurfaceTool
var count:=0

func fit(rig:Skeleton3D,watch:bool,dye:Material):
 name="Brim" if watch else "Coil"
 rig.add_child(self)
 bone_name="Head"
 if not cache.has(watch):
  surface=SurfaceTool.new()
  surface.begin(Mesh.PRIMITIVE_TRIANGLES)
  if watch:brim()
  else:coil()
  cache[watch]=surface.commit() if watch else flexible(surface.commit_to_arrays())
  surface=null
 var part=MeshInstance3D.new()
 part.mesh=cache[watch]
 part.material_override=dye
 part.transform=rig.get_bone_global_rest(rig.find_bone("Head")).affine_inverse()
 part.visibility_range_end=7.
 part.visibility_range_end_margin=.4
 add_child(part)

# Flex the outer loops and short ends only. Roots on the hairline stay fixed.
# Reuse the fitted garment's turn spring, with no independent animation clock.
func flexible(arrays):
 var profile=ArrayMesh.new()
 profile.add_blend_shape("Follow")
 profile.blend_shape_mode=Mesh.BLEND_SHAPE_MODE_RELATIVE
 var shape=[]
 shape.resize(Mesh.ARRAY_MAX)
 var shift=PackedVector3Array()
 var normals=PackedVector3Array()
 for v in arrays[Mesh.ARRAY_VERTEX]:
  var outer=smoothstep(1.789,1.867,v.y)*smoothstep(.0,.054,-v.z)
  var end=smoothstep(.094,.124,-v.z)*(1.-smoothstep(1.708,1.82,v.y))
  shift.append(Vector3(.012*outer+.026*end,-.002*outer,.002*end))
  normals.append(Vector3.ZERO)
 shape[Mesh.ARRAY_VERTEX]=shift
 shape[Mesh.ARRAY_NORMAL]=normals
 profile.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays,[shape])
 return profile

func point(p:Vector3,n:Vector3,u:float,v:float):
 surface.set_normal(n.normalized())
 surface.set_uv(Vector2(u,v))
 surface.add_vertex(p)
 count+=1

func join_ring(start:int,n:int):
 for k in n:
  var a=start+k
  var b=start+(k+1)%n
  for i in [a,a+n,b,b,a+n,b+n]:surface.add_index(i)

func brim():
 # Roll the lower edge over the front rise of the kettle helm.
 var n=36
 var rows=[[.098,.127,-.009],[.105,.135,-.006],[.101,.131,.005],[.096,.126,.007]]
 for i in rows.size():
  var r=rows[i]
  for k in n:
   var a=TAU*k/n
   var p=Vector3(r[0]*sin(a),1.727+r[2]+.008*cos(a),r[1]*cos(a))
   point(p,Vector3(sin(a),[-.8,.21,.45,1.3][i],cos(a)*.8),k*.125,i*.17)
  if i:join_ring((i-1)*n,n)

func strand(path:PackedVector3Array,width:float):
 var n=5
 var start=count
 var axis=Vector3.UP
 for i in path.size():
  var d=(path[mini(path.size()-1,i+1)]-path[maxi(0,i-1)]).normalized()
  var side=d.cross(axis).normalized()
  axis=side.cross(d)
  var t=float(i)/(path.size()-1)
  var radius=width*(.08+.92*pow(sin(PI*t),.48))
  for k in n:
   var a=TAU*k/n
   var normal=axis*cos(a)+side*sin(a)
   point(path[i]+normal*radius,normal,k*.07,t)
  if i:join_ring(start+(i-1)*n,n)

func coil():
 # Gather the temples above the ears into an offset wound knot.
 for s in [-1.,1.]:
  for i in 5:
   var path=PackedVector3Array()
   var q=i/4.
   for j in 9:
    var t=j/8.
    var a=1.32*t-.08
    var x=s*(.079-.047*q)*cos(a)+.014*t
    var y=1.668+(.136+.019*q)*sin(a)+.052*q*(1.-t)
    var z=(.051+.056*q)*cos(a)-.071*sin(a)+.007*sin(8.*t+i)
    path.append(Vector3(x,y,z))
   strand(path,.009 if i%3 else .004)
 for i in 7:
  var path=PackedVector3Array()
  for j in 14:
   var t=j/13.
   var a=TAU*t+.47*i
   var b=TAU*i/7.+a*.72
   var r=.034+.013*sin(b)+.004*cos(3.*a+b)+.003*sin(5.*a)
   path.append(Vector3(.015+1.09*r*cos(a)+.008*sin(a),1.815+.87*r*sin(a),-.047+.034*cos(b)))
  strand(path,.015)

 # Tapered ends clear the nape, below the tie but above the collar.
 for s in [-1.,1.]:
  var path=PackedVector3Array()
  for i in 9:
   var t=i/8.
   path.append(Vector3(.012+s*(.024+.012*sin(PI*t)),1.823-t*(.105+.013*s),-.066-.051*sin(t*1.88)))
  strand(path,.006)
