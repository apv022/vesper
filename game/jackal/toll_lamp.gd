extends Node3D
# An oil lamp in a cast lotus cradle. The fee chain runs along the coping,
# behind its collision edge. Local +X points downstream and +Z faces the quay.
const GOLD=Color("e6ae58")
const OXIDE=Color("92613a")
const ENAMEL=Color("247376")
const DARK=Color("342d30")
var st=SurfaceTool.new()
var count=0
var chain
var state

func surface(w,h,fn,tint):
 var start=count
 count+=(w+1)*(h+1)
 for j in h+1:
  for i in w+1:
   var u=float(i)/w
   var v=float(j)/h
   st.set_color(tint)
   st.add_vertex(fn.call(u,v))
   if i and j:
    var k=start+j*(w+1)+i
    for index in [k-w-2,k-w-1,k,k,k-1,k-w-2]:st.add_index(index)

func turn(profile,offset=Vector3.ZERO):
 for i in profile.size()-1:
  var lo=profile[i]
  var hi=profile[i+1]
  var sweep=func(u,v):
   var r=lerpf(lo[1],hi[1],v)
   return offset+Vector3(cos(TAU*u)*r,lerpf(lo[0],hi[0],v),sin(TAU*u)*r)
  surface(20,1,sweep,lo[2])

func loop(center,r,s,width,tilt=0.,steps=12):
 var wire=func(u,v):
  var w=width*cos(TAU*v)
  return center+Vector3((r+w)*cos(TAU*u),(s+w)*sin(TAU*u),width*sin(TAU*v)).rotated(Vector3.RIGHT,tilt)
 surface(steps,6,wire,GOLD)

func cast_metal(material):
 st.generate_normals()
 var ob=MeshInstance3D.new()
 ob.mesh=st.commit()
 ob.material_override=material
 ob.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(ob)
 count=0
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 return ob

func forge(campaign):
 state=campaign
 rotation.y=-PI/2
 var alloy=StandardMaterial3D.new()
 alloy.vertex_color_use_as_albedo=true
 alloy.cull_mode=BaseMaterial3D.CULL_DISABLED
 alloy.metallic=.35
 alloy.roughness=.41
 count=0
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 turn([[0.,.196,OXIDE],[.051,.196,GOLD],[.067,.178,ENAMEL],[.092,.17,OXIDE],
  [.134,.106,GOLD],[.156,.106,ENAMEL],[.36,.078,GOLD],[.396,.089,OXIDE],
  [.454,.176,GOLD],[.48,.181,DARK],[.49,.02]])
 # Two alternating ranks of incurved blue and gilded petals.
 for j in 12:
  var a=j*TAU/12.
  var petal=func(u,v):
   var rad=.121+.104*sin(v*1.94)-.024*pow(2.*u-1.,2.)
   var y=.413+(.235 if j%2 else .174)*v
   return Vector3(rad*cos(a),y,rad*sin(a))+Vector3(-sin(a),0,cos(a))*(u-.5)*(.008+.142*sin(PI*v))
  surface(4,5,petal,ENAMEL if j%2 else GOLD)
 loop(Vector3(0,.674,0),.248,.267,.014,0.,32)
 loop(Vector3(0,.986,0),.047,.052,.012,0.,16)
 turn([[.81,.096,OXIDE],[.828,.142,GOLD],[.852,.139,ENAMEL],[.913,.051,GOLD],[.944,.026,OXIDE],[.945,.001]])
 var pin=Vector3(1.46,0,0)
 turn([[0.,.088,OXIDE],[.065,.088,GOLD],[.081,.052,ENAMEL],[.42,.052,GOLD],[.453,.079,OXIDE],[.49,.003]],pin)
 cast_metal(alloy)
 var fire=StandardMaterial3D.new()
 fire.vertex_color_use_as_albedo=true
 fire.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 turn([[.47,.085,Color("f69530")],[.58,.121,Color("ffcb59")],[.63,.119,Color("fff2aa")],
  [.73,.11,Color("ffcc69")],[.79,.092,Color("e89436")],[.82,.09]])
 cast_metal(fire)
 for j in 16:
  var t=j/15.
  loop(Vector3(.096+1.31*t,.372-.17*4.*t*(1.-t),0),.058,.033,.009,.19 if j%2 else 1.19)
 chain=cast_metal(alloy)
 st=null
 settle()

func settle():
 if state.has("pilot"):
  chain.visible=state.pilot!="guild"
  set_process(false)

# The dialogue pauses world simulation while the decision is displayed.
func _process(_dt):
 settle()
