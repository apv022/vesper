extends Node
## Conservative occlusion only while the camera is at the two dense quays.
## The opaque cores remain inside the stone, even at a wall or window.
var active := false

func setup(town:Node3D) -> void:
 if DisplayServer.get_name()=="headless" or get_viewport().use_occlusion_culling:
  set_process(false)
  return
 for solid in town.get_children():
  if not solid is StaticBody3D or not solid.get_child_count():continue
  var collision=solid.get_child(0)
  if not collision is CollisionShape3D or not collision.shape is BoxShape3D:continue
  var size:Vector3=collision.shape.size
  var plan:=Vector2(size.x,size.z)
  # Only house()'s three opaque sizes. Stall roofs, towers, arches and
  # gameplay gates are not solid rectangular render meshes.
  var house:=size.y>=6.5 and (plan.is_equal_approx(Vector2(6.7,6.1)) or plan.is_equal_approx(Vector2(7.,7.9)) or plan.is_equal_approx(Vector2(6.8,5.)))
  var quay:=size.is_equal_approx(Vector3(36,3.2,66))
  if not house and not quay:continue
  var proxy:=OccluderInstance3D.new()
  proxy.occluder=BoxOccluder3D.new()
  proxy.occluder.size=size-Vector3.ONE*.18
  solid.add_child(proxy)

func _process(_dt):
 var camera=get_viewport().get_camera_3d()
 if not camera:return
 var p:Vector3=camera.global_position
 var inside:=absf(p.x-26.)<46. and absf(p.z)<34.
 if active:inside=absf(p.x-26.)<52. and absf(p.z)<40.
 if inside!=active:
  get_viewport().use_occlusion_culling=inside
  active=inside

func _exit_tree():
 if active:get_viewport().use_occlusion_culling=false
