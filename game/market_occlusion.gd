extends OccluderInstance3D
# Keep the occluder inside the corresponding opaque, static box batches.
# The camera never gets farther than EXIT from the district centre while
# this is active, so each participating batch is still inside its draw range.
const ENTER=26.
const EXIT=30.
var previous=false
var active=false

func build(city):
 var points=PackedVector3Array()
 var indices=PackedInt32Array()
 var cube=city.shapes.box.get_mesh_arrays()
 # Trim and movable details may disappear earlier in economy mode.
 var trim={}
 for pair in city.fine:trim[pair[0]]=true
 for batch in city.get_children():
  if not batch is MultiMeshInstance3D or trim.has(batch):continue
  var mm=batch.multimesh
  if mm.mesh!=city.shapes.box or batch.visibility_range_end<67.:continue
  var center=mm.custom_aabb.get_center()
  if absf(center.x)>19. or absf(center.z)>42.:continue
  if center.length()+EXIT>=batch.visibility_range_end-batch.visibility_range_end_margin:continue
  for i in mm.instance_count:
   var tr=mm.get_instance_transform(i)
   var size=tr.basis.get_scale()
   # Solid house storeys, quay foundations and walls only.
   if size.x<.5 or size.z<.5 or size.y<1. or size.x*size.y*size.z<25.:continue
   tr.basis=tr.basis.orthonormalized().scaled_local(size-Vector3.ONE*.08)
   var offset=points.size()
   for index in cube[Mesh.ARRAY_INDEX]:indices.append(offset+index)
   points.append_array(tr*cube[Mesh.ARRAY_VERTEX])
 occluder=ArrayOccluder3D.new()
 occluder.set_arrays(points,indices)
 visible=false
 city.add_child(self)
 previous=get_viewport().use_occlusion_culling

func _process(_delta):
 var cam=get_viewport().get_camera_3d()
 var inside=cam!=null and cam.global_position.length()<(EXIT if active else ENTER)
 if inside==active:return
 active=inside
 visible=active
 get_viewport().use_occlusion_culling=previous or active

func _exit_tree():
 get_viewport().use_occlusion_culling=previous
