extends Node3D
# A light boat, built along the keel. Station geometry follows the gunwales.
var hull=Node3D.new()
var spool=Node3D.new()
var lights=[]
var eyes=[]
var beams=[]
var amber
var blue
var dark
var brass
var rope
var oar
var sailor
var old_time=-1.
var toll
const QUAY=Vector3(17.72,1.15,13.44)

func paint(hex,energy=0.):
 var m=StandardMaterial3D.new()
 m.albedo_color=Color(hex)
 m.cull_mode=BaseMaterial3D.CULL_DISABLED
 if energy>0:
  m.emission_enabled=true
  m.emission=m.albedo_color
  m.emission_energy_multiplier=energy
 return m

func part(parent,mesh,mat,p=Vector3.ZERO):
 var ob=MeshInstance3D.new()
 ob.mesh=mesh
 ob.material_override=mat
 ob.position=p
 ob.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 parent.add_child(ob)
 return ob

func rod(parent,a,b,r,mat,tip=-1.):
 var m=CylinderMesh.new()
 m.rings=0
 m.radial_segments=10
 m.height=a.distance_to(b)
 m.top_radius=tip if tip>=0 else r
 m.bottom_radius=r
 var ob=part(parent,m,mat,(a+b)*.5)
 ob.quaternion=Quaternion(Vector3.UP,a.direction_to(b))
 return ob

func grid(parent,w,h,fn,mat):
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 st.set_material(mat)
 for j in h+1:
  for i in w+1:
   var u=i/float(w)
   var v=j/float(h)
   st.set_uv(Vector2(u,v))
   st.add_vertex(fn.call(u,v))
   if i and j:
    var k=j*(w+1)+i
    for index in [k-w-2,k-w-1,k,k,k-1,k-w-2]:st.add_index(index)
 st.generate_normals()
 st.generate_tangents()
 return part(parent,st.commit(),mat)

func build(city,marks):
 amber=paint("ffa539",2.3)
 blue=paint("39def9",2.7)
 dark=paint("143846")
 brass=paint("d59a47")
 brass.metallic=.52
 brass.roughness=.32
 var wood=city.mats.oak.duplicate()
 wood.cull_mode=BaseMaterial3D.CULL_DISABLED
 add_child(hull)
 var section=[Vector2(-1,.77),Vector2(-.86,.25),Vector2(-.44,-.08),Vector2(.44,-.08),Vector2(.86,.25),Vector2(1,.77),Vector2(-1,.77)]
 var boat_shape=func(u,v):
  var z=u*2.-1.
  var pair=section[roundi(v*6)]
  return Vector3(pair.x*(1.-.98*z*z),pair.y+.95*pow(z,4.),z*3.1)
 grid(hull,28,6,boat_shape,wood)
 for side in [-1,1]:
  var stripe=func(u,v):
   var z=u*2.-1.
   return Vector3(side*(1.01-.98*z*z),.70+v*.105+.95*pow(z,4.),z*3.1)
  grid(hull,28,1,stripe,brass)
  rod(hull,Vector3(0,.79,side*2.1),Vector3(0,5.38,0),.019,brass)
 rod(hull,Vector3(0,.74,0),Vector3(0,5.72,0),.094,wood,.046)
 rod(hull,Vector3(-2.04,5.23,-.16),Vector3(2.04,5.23,-.16),.05,wood)
 var sail=func(u,v):
  return Vector3((u-.5)*(3.25+.64*v),1.98+v*3.22+.19*cos(TAU*u)*(1.-v),-.16-(.62+.07*sin(u*PI*10.))*sin(PI*v))
 var cloth=ShaderMaterial.new()
 cloth.shader=preload("res://jackal/cloth.gdshader")
 cloth.set_shader_parameter("linen",preload("res://pathfinder/cloth/linen_color.jpg"))
 grid(hull,30,12,sail,cloth)
 rod(hull,Vector3(0,5.72,0),Vector3(0,6.14,0),.12,amber,.048)
 # A visual-only pilot. The ship never adds an attackable civilian.
 sailor=CharacterBody3D.new()
 sailor.collision_layer=0
 sailor.collision_mask=0
 city.get_parent().add_child(sailor)
 var rig=preload("res://resident.gd").new()
 sailor.add_child(rig)
 var pilot={"job":-1,"title":"Hori","body":sailor,"rig":rig}
 rig.dress(pilot)
 preload("res://folk/outfit.gd").new().equip(pilot)
 rig.play_clip("Look")
 for i in 4:
  var p=marks[i]+Vector3(0,1.67,-1.01 if i<2 else 1.06)
  rod(self,p-Vector3.UP*.75,p+Vector3.UP*.47,.235,dark,.12)
  rod(self,p+Vector3.UP*.4,p+Vector3.UP*.56,.11,brass,.39)
  var ctr=p+Vector3.UP*.92
  var ring=TorusMesh.new()
  ring.inner_radius=.31
  ring.outer_radius=.39
  ring.rings=24
  ring.ring_segments=6
  var rim=part(self,ring,brass,ctr)
  rim.rotation.x=PI/2
  var eye=rod(self,ctr-Vector3.BACK*.045,ctr+Vector3.BACK*.045,.242,dark)
  eyes.append(eye)
  var light=OmniLight3D.new()
  light.position=ctr
  light.omni_range=3.4
  add_child(light)
  lights.append(light)
  var beam=rod(self,ctr,Vector3(26,3.52,9),.019,blue)
  beams.append(beam)
 spool.position=marks[3]+Vector3(0,1.38,1.06)
 add_child(spool)
 for j in 3:
  var axis=Vector3.RIGHT.rotated(Vector3.UP,j*PI/3)
  rod(spool,-axis*.72,axis*.72,.046,brass)
 rope=rod(self,Vector3.ZERO,Vector3.UP,.022,brass)

func show_signal(step,ready,haul,t,order):
 if step==4:
  var near=get_viewport().get_camera_3d().global_position.distance_squared_to(QUAY)<144.
  if near and not toll:
   toll=load("res://jackal/toll_lamp.gd").new()
   add_child(toll)
   toll.position=QUAY
   toll.forge(get_parent().get_parent().state)
  if toll:
   toll.visible=near
   toll.set_process(near and order=="")
 var pos=Vector3(26,-1.61,9).lerp(Vector3(20.3,-1.61,6.55),smoothstep(0.,1.,haul))
 hull.position=pos+Vector3.UP*.067*sin(t*1.7)
 hull.rotation=Vector3(.03*sin(t),.49+.65*haul,.054*sin(t*1.61))
 sailor.visible=step<4
 sailor.transform=hull.transform*Transform3D(Basis(Vector3.UP,.7),Vector3(0,.84,1.22))
 if old_time>=0:sailor.get_child(0).player.advance(clampf(t-old_time,0.,.1))
 old_time=t
 spool.rotation.y=haul*TAU*3.
 var bow=hull.transform*Vector3(0,1.36,-2.55)
 rope.visible=step>=3
 rope.position=(bow+spool.position)*.5
 rope.quaternion=Quaternion(Vector3.UP,bow.direction_to(spool.position))
 rope.scale.y=bow.distance_to(spool.position)
 for i in 4:
  var lit=step>i or (ready and step==i)
  var mat=blue if lit else (amber if step==i else dark)
  if step==4 and order=="crown":mat=amber
  eyes[i].material_override=mat
  lights[i].visible=mat!=dark
  lights[i].light_color=mat.albedo_color
  lights[i].light_energy=1.05 if step!=i else 1.7+.46*sin(t*3.)
  beams[i].visible=i in [1,2] and lit and step<4
