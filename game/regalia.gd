extends RefCounted
# Model-space dress pieces. Use the actor's own pivots for recoil and rolls.
static func metal(color):
 var m=StandardMaterial3D.new()
 m.albedo_color=Color(color)
 m.metallic=.58
 m.roughness=.36
 return m

static func attach(parent,mesh,p,material,rot=Vector3.ZERO):
 var ob=MeshInstance3D.new()
 ob.mesh=mesh;ob.material_override=material
 ob.position=p;ob.rotation=rot;parent.add_child(ob)
 ob.visibility_range_end=34.
 return ob

static func cabochon(parent,p,size,mat):
 var gem=SphereMesh.new()
 gem.radius=.5;gem.height=1;gem.radial_segments=12;gem.rings=5
 attach(parent,gem,p,mat).scale=size

static func mantle(player):
 var velvet=StandardMaterial3D.new()
 velvet.albedo_color=Color("87132d")
 velvet.roughness=.91
 velvet.cull_mode=BaseMaterial3D.CULL_DISABLED
 var braid=metal("f8bc60")
 var body=player.rig.find_child("Body",true,false)
 var cloak=player.cloak
 for i in cloak.mesh.get_surface_count():
  var surface=cloak.mesh.surface_get_material(i)
  var dyed=velvet.duplicate()
  if surface is StandardMaterial3D:
   dyed.albedo_texture=surface.albedo_texture
   dyed.normal_texture=surface.normal_texture
   dyed.normal_enabled=surface.normal_enabled
  cloak.set_surface_override_material(i,dyed if i==0 else braid)
 for k in [-1,1]:
  cabochon(body,Vector3(k*.18,1.45,.165),Vector3(.095,.095,.044),braid)
  cabochon(body,Vector3(k*.18,1.45,.187),Vector3(.058,.058,.024),velvet)
 # A draped chain of alternating stamped plates.
 for j in range(-6,7):
  var p=Vector3(.026*j,1.30+.0034*j*j,.202-.00045*j*j)
  cabochon(body,p,Vector3(.028,.029,.016),braid)
 cabochon(body,Vector3(0,1.265,.213),Vector3(.068,.089,.027),braid)
 cabochon(body,Vector3(0,1.265,.231),Vector3(.04,.06,.021),velvet)

static func sentinel(f):
 var head=f.rig.find_child("Head",true,false)
 var bronze=metal("d19754")
 var iron=metal("393944")
 var plate=CylinderMesh.new()
 plate.top_radius=.122;plate.bottom_radius=.104;plate.height=.19
 plate.radial_segments=12
 attach(head,plate,Vector3(0,.16,0),iron)
 for i in range(-5,6):
  var a=i*.287
  var dir=Vector3(sin(a),cos(a),0)
  var tine=CylinderMesh.new()
  tine.height=.082+.065*cos(a)+.042*int(i%2==0)
  tine.bottom_radius=.028;tine.top_radius=.003;tine.radial_segments=5
  attach(head,tine,Vector3(0,.172,-.057)+dir*(.125+tine.height*.5),bronze,Vector3(0,0,-a))
 for k in [-1,1]:
  cabochon(head,Vector3(.049*k,.15,.117),Vector3(.067,.025,.029),bronze)
  cabochon(head,Vector3(.106*k,.096,.025),Vector3(.035,.17,.08),bronze)
