extends Node3D
# Physics and quest objects stay resident. Each entry shares one visual
# resource across all placements, then drops it entirely beyond the bay.
var placements={}
var pending={}
var live={}

func register(path,frame):
 if not placements.has(path):placements[path]=[]
 placements[path].append(frame)

func _process(_delta):
 var camera=get_viewport().get_camera_3d()
 if not camera:return
 var eye=to_local(camera.global_position)
 for path in placements:
  var distance=INF
  for frame in placements[path]:distance=minf(distance,eye.distance_to(frame.origin))
  var reach=minf(camera.far,draw_range(path))
  if live.has(path):
   if distance>reach+95.:
    live[path].queue_free()
    live.erase(path)
   continue
  if not pending.has(path):
   if distance>reach+55.:continue
   if ResourceLoader.load_threaded_request(path)!=OK:continue
   pending[path]=true
  # Walking towards the asset gives the loader a head start. On fast
  # travel wait for visible geometry before drawing the destination.
  if distance>reach+25. and ResourceLoader.load_threaded_get_status(path)==ResourceLoader.THREAD_LOAD_IN_PROGRESS:continue
  var scene=ResourceLoader.load_threaded_get(path)
  pending.erase(path)
  if scene and distance<=reach+95.:show_set(path,scene)

func draw_range(path):
 if path.ends_with("lighter.glb"):return 125.
 return 115. if path.ends_with("skerry.glb") else 195.

func show_set(path,scene):
 var group=Node3D.new()
 live[path]=group
 add_child(group)
 for frame in placements[path]:
  var m=scene.instantiate()
  m.transform=frame
  group.add_child(m)
  var parts=[m] if m is MeshInstance3D else m.find_children("*","MeshInstance3D",true,false)
  for part in parts:
   var fine=part.name=="Lashings"
   part.visibility_range_end=29 if fine else draw_range(path)
   part.visibility_range_end_margin=3 if fine else 8
   if path.ends_with("lighter.glb"):
    part.lod_bias=.26 if fine else .32
    if fine:part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
   else:
    part.lod_bias=.18 if path.ends_with("skerry.glb") else .12
