extends MeshInstance3D
# Reuse Vey's Wardrobe skeleton, animation player, steering and crate.
var near_mesh: Mesh
var far_mesh: Mesh
var near_skin: Skin
var far_skin: Skin

func equip(skeleton_node: Skeleton3D):
 var near_model=preload("Vey.glb").instantiate()
 var far_model=preload("VeyFar.glb").instantiate()
 var front=near_model.find_children("*","MeshInstance3D",true,false)[0]
 var distant=far_model.find_children("*","MeshInstance3D",true,false)[0]
 near_mesh=front.mesh
 near_skin=front.skin
 far_mesh=distant.mesh
 far_skin=distant.skin
 for i in far_mesh.get_surface_count():
  for j in near_mesh.get_surface_count():
   var mat=near_mesh.surface_get_material(j)
   if mat.resource_name==far_mesh.surface_get_material(i).resource_name:
    far_mesh.surface_set_material(i,mat)
    break
 near_model.free()
 far_model.free()
 for part in skeleton_node.get_children():
  if part is MeshInstance3D and part.name!="Crate":
   part.free()
 name="Officer"
 mesh=far_mesh
 skin=far_skin
 skeleton=NodePath("..")
 skeleton_node.add_child(self)

func _process(_dt):
 if not is_visible_in_tree():return
 var camera=get_viewport().get_camera_3d()
 if not camera:return
 var range_limit=3.6 if mesh==near_mesh else 3.15
 var close=camera.global_position.distance_squared_to(global_position+Vector3.UP*1.35)<range_limit*range_limit
 if close!=(mesh==near_mesh):
  mesh=near_mesh if close else far_mesh
  skin=near_skin if close else far_skin
