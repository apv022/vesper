extends RefCounted

static func place(k,origin,side):
 var ship=preload("res://lighter/lighter.glb").instantiate()
 # Keep the graded road from the lift clear of the western bow.
 ship.position=origin+(Vector3(-15,-.18,6.4) if side<0 else Vector3(13,0,8))
 ship.rotation=Vector3(.133,-.44,-.231) if side<0 else Vector3(.025,2.84,.127)
 k.add_child(ship)
 for part in ship.find_children("*","MeshInstance3D",true,false):
  var fine=part.name=="Lashings"
  part.visibility_range_end=29 if fine else 125
  part.visibility_range_end_margin=3 if fine else 8
  part.lod_bias=.48 if fine else .68
  if fine:part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 var scene=preload("res://lighter/proxy.glb").instantiate()
 var proxy=scene if scene is MeshInstance3D else scene.find_children("*","MeshInstance3D",true,false)[0]
 var body=StaticBody3D.new()
 body.add_to_group("wreck_hulls")
 var hull=CollisionShape3D.new()
 hull.shape=proxy.mesh.create_trimesh_shape()
 hull.shape.backface_collision=true
 body.add_child(hull)
 ship.add_child(body)
 scene.free()
 if side>0:flag(k,ship.transform)

# Keep the campaign's cargo decision attached to the eastern mast.
static func flag(k,frame):
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var anchor=frame*Vector3(-.84,6.33,.11)
 for i in 14:
  for n in [0,1,2,2,1,3,2,1,0,3,1,2]:
   var u=(i+floori(n*.5))/14.
   var height=.76*(1.-.52*u)
   st.add_vertex(anchor+Vector3(u*2.56,-(n%2)*height-.25*u,.22*sin(u*8.4)))
 st.generate_normals()
 var pennant=MeshInstance3D.new()
 pennant.name="CargoPennant"
 pennant.mesh=st.commit()
 pennant.visibility_range_end=118
 k.add_child(pennant)
