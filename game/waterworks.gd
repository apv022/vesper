extends Node3D
# The mill and the physic garden share a single key. Wheels use local
# transforms so the rim, paddles and spokes rotate as one rigid assembly.
var rotors=[]
var water=[]
var speed=0.
var game

func build(g):
 game=g
 var c=g.city
 var mill=Vector3(-306,0,113)
 var garden=Vector3(-742,5,94)
 for p in [mill,garden]:
  c.solid(p+Vector3.UP*.24,Vector3(4.6,.48,2.7),"cut")
  for k in [-1,1]:
   c.b(p+Vector3(0,.54,1.24*k),Vector3(4.68,.39,.22),"sandstone")
   c.b(p+Vector3(2.21*k,.54,0),Vector3(.22,.39,2.42),"sandstone")
  var plane=MeshInstance3D.new()
  plane.mesh=PlaneMesh.new()
  plane.mesh.size=Vector2(4.2,2.3)
  plane.mesh.subdivide_depth=12
  plane.mesh.subdivide_width=20
  plane.material_override=ShaderMaterial.new()
  plane.material_override.shader=preload("res://water.gdshader")
  plane.position=p+Vector3.UP*.61
  add_child(plane)
  water.append(plane)
 for k in [-1,1]:
  var support=mill+Vector3(0,1.28,1.26*k)
  c.b(support,Vector3(.31,2.56,.28),"beam")
  c.b(support+Vector3.UP*1.05,Vector3(.65,.33,.41),"iron")
  for j in [-1,1]:
   c.b(support+Vector3(.48*j,0,0),Vector3(.18,2.17,.21),"oak",Vector3(0,0,.53*j))
 c.solid(mill+Vector3.UP*1.63,Vector3(3.5,3.26,2.3))
 c.post(mill+Vector3.UP*2.34,.25,3.25,"iron",1,12,Vector3(PI/2,0,0))
 for n in 2:
  var parts=[]
  for j in 24:
   var angle=TAU*j/24
   var basis=Basis(Vector3.BACK,angle)
   if n==0:
    for k in [-1,1]:
     parts.append(Transform3D(basis.scaled_local(Vector3(.46,.14,.14)),basis*Vector3(0,1.58,.79*k)))
     if j%3==0:parts.append(Transform3D(basis.scaled_local(Vector3(.13,1.56,.13)),basis*Vector3(0,.8,.79*k)))
    parts.append(Transform3D(basis.rotated(Vector3.BACK,.24).scaled_local(Vector3(.09,.41,1.72)),basis*Vector3(0,1.67,0)))
   else:
    for k in [-1,1]:
     parts.append(Transform3D(basis.scaled_local(Vector3(.086,.084,.08)),basis*Vector3(0,1.58,.88*k)))
  var wheel=MultiMeshInstance3D.new()
  var mesh=MultiMesh.new()
  mesh.transform_format=MultiMesh.TRANSFORM_3D
  mesh.mesh=c.shapes.box
  mesh.instance_count=parts.size()
  for i in parts.size():mesh.set_instance_transform(i,parts[i])
  wheel.multimesh=mesh
  wheel.material_override=c.mats.oak if n==0 else c.mats.hBrass
  wheel.position=mill+Vector3.UP*2.34
  wheel.visibility_range_end=72
  add_child(wheel)
  rotors.append(wheel)
 for j in 87:
  var p=garden+Vector3(1.9*sin(31*j),.48,.9*cos(17*j))
  var h=1.1+.47*sin(j*3.4)
  c.post(p+Vector3.UP*h*.5,.023,h,"leaf",.56,5)
  c.post(p+Vector3.UP*h,.051,.28,"clay",.88,6)
  for k in [-1,1]:
   c.put("prism",p+Vector3(.15*k,h*.35,0),Vector3(.08,.65,.05),"leaf",Vector3(0,j*.16,-k*.52))
 # The foundry's suspended bells are cast in stepped profiles.
 for j in range(-2,3):
  var p=Vector3(-522+j*1.45,24,-114)
  if abs(j)==2:c.solid(p+Vector3.UP*2.6,Vector3(.31,5.2,.31),"beam")
  var h=3.5-.42*abs(j)
  c.post(p+Vector3.UP*((5+h)*.5),.061,5-h,"iron")
  for n in 6:
   c.post(p+Vector3.UP*(h-.114*n),.22+.011*n*n,.13,"hBrass" if n!=4 else "iron",.91,16)
  c.post(p+Vector3.UP*(h-.73),.109,.26,"gold",1,8)
 c.b(Vector3(-522,29,-114),Vector3(7,.35,.4),"beam")

func _process(dt):
 var choice=game.state.get("water","")
 water[0].visible=choice=="mill"
 water[1].visible=choice=="reed"
 speed=move_toward(speed,.38 if choice=="mill" else 0.,dt*.13)
 if speed>0 and game.panel=="":
  for wheel in rotors:wheel.rotation.z+=dt*speed
