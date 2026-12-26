extends Node3D
# A visual attachment. The Traveler controller retains every gameplay pivot.
const JOINTS = ["Head", "ArmL", "ForearmL", "ArmR", "ForearmR",
                "LegL", "LegR", "ShinL", "ShinR", "Sword"]
const BLADE_AXIS = Vector3(-.157, -.484, .861)
var sources = {}
var ids = {}
var rig: Skeleton3D
var display: MeshInstance3D
var close: ArrayMesh
var far: ArrayMesh
var legacy = []
var game: Node3D

func attach(traveler):
 name = "Pathfinder"
 game = traveler.body.get_parent()
 legacy = traveler.rig.find_children("*", "MeshInstance3D", true, false)
 for label in JOINTS:
  sources[label] = traveler.rig.find_child(label, true, false)
 traveler.rig.add_child(self)
 var visual = preload("Wayfarer.glb").instantiate()
 add_child(visual)
 rig = visual.find_children("*", "Skeleton3D", true, false)[0]
 for i in rig.get_bone_count():
  ids[rig.get_bone_name(i)] = i
 display = visual.find_children("*", "MeshInstance3D", true, false)[0]
 close = display.mesh
 var other = preload("WayfarerFar.glb").instantiate()
 far = other.find_children("*", "MeshInstance3D", true, false)[0].mesh
 other.free()
 for i in close.get_surface_count():
  assert(close.surface_get_material(i).resource_name == far.surface_get_material(i).resource_name)
  far.surface_set_material(i, close.surface_get_material(i))
 display.extra_cull_margin = .7
 # Patrols duplicate the original cloak during scene assembly.
 call_deferred("hide_original")

func hide_original():
 for part in legacy:
  part.layers = 0
  part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 legacy.clear()

func bend(label, angle):
 var id = ids[label]
 var rest = rig.get_bone_rest(id).basis
 rig.set_bone_pose_rotation(id, (Basis.from_euler(angle)*rest).get_rotation_quaternion())

func _process(_delta):
 if not is_visible_in_tree():return
 var camera = get_viewport().get_camera_3d()
 if camera:
  var distance = camera.global_position.distance_to(game.you.body.global_position + Vector3.UP*1.52)
  var cutoff = 2.55 if game.low else 3.35
  cutoff += .16 if display.mesh == close else -.16
  var desired = far if distance > cutoff else close
  if display.mesh != desired:display.mesh = desired
 for label in JOINTS:
  var rotation = sources[label].basis.get_rotation_quaternion()
  if label == "Sword":
   rotation *= Quaternion(Vector3.BACK, BLADE_AXIS.normalized())
  rig.set_bone_pose_rotation(ids[label], rotation)
 var cloth = game.mantle
 var roll = sin(PI*maxf(0.,game.you.dodge))
 var shoulder = cloth.pitch * (1.-roll)
 var hem = cloth.hem * (1.-roll)
 bend("Mantle",Vector3(shoulder.x*.8,0.,shoulder.y*.74))
 bend("Hem",Vector3(hem.x-.6*shoulder.x,0.,hem.y-.65*shoulder.y))
 rig.set_bone_pose_scale(ids.Mantle,Vector3(1.,1.-.7*roll,1.-.38*roll))
 bend("Tress",Vector3(hem.x*.73,0.,hem.y*.67))
