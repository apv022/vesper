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
var expression=preload("expression.gd").new()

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
  preload("cloth/fabric.gd").apply(close.surface_get_material(i))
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
 if display.mesh == close:expression.animate(display,game,_delta)
 for label in JOINTS:
  var rotation = sources[label].basis.get_rotation_quaternion()
  if label == "Sword":
   rotation *= Quaternion(Vector3.BACK, BLADE_AXIS.normalized())
   # Let the wrist take a limited share of the sword rotation.
   var flex=Quaternion.IDENTITY.slerp(rotation,minf(.70,.66/maxf(.001,rotation.get_angle())))
   rig.set_bone_pose_rotation(ids.HandR,flex)
   rotation=flex.inverse()*rotation
  rig.set_bone_pose_rotation(ids[label], rotation)
 var cloth = game.mantle
 var roll = sin(PI*maxf(0.,game.you.dodge))
 var shoulder = cloth.pitch * (1.-roll)
 var hem = cloth.hem * (1.-roll)
 bend("Mantle",Vector3(shoulder.x*.8,0.,shoulder.y*.74))
 bend("Hem",Vector3(hem.x-.6*shoulder.x,0.,hem.y-.65*shoulder.y))
 rig.set_bone_pose_scale(ids.Mantle,Vector3(1.,1.-.7*roll,1.-.38*roll))
 style_hair(roll)

const BRAID = ["Tress", "Weave", "Tassel"]
var angles = [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]
var rates = [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]
var wisp = Vector2.ZERO
var flutter_rate = Vector2.ZERO
var primed = false

func _physics_process(dt):
 if not is_visible_in_tree():
  primed=false
  return
 if game.panel!="":return
 # Mantle.pitch is the existing filtered movement, turn and weather response.
 # The lighter temple locks run ahead of the heavy plait during a reversal.
 var pitch=game.mantle.pitch
 var stride=game.you.stride
 var speed=minf(1.,game.you.body.get_real_velocity().length()/6.3)
 var tuck=sin(PI*maxf(0.,game.you.dodge))
 var flick=Vector2(.026*cos(stride*2.),.054*sin(stride))*speed
 var aim=(pitch*1.35+flick)*(1.-tuck)
 var breeze=.025*sin(2.7*game.time)+.009*sin(7.3*game.time)
 aim.y+=breeze
 if not primed:
  for i in 3:
   angles[i]=Vector2.ZERO
   rates[i]=Vector2.ZERO
  wisp=Vector2.ZERO
  flutter_rate=Vector2.ZERO
  primed=true
 # Fixed physics time, bounded substeps for low tick-rate hosts.
 var count=maxi(1,ceili(minf(dt,.1)*90.))
 var h=minf(dt,.1)/count
 for step in count:
  flutter_rate+=((aim*.47+Vector2(breeze,breeze)-wisp)*255.-flutter_rate*18.)*h
  wisp+=flutter_rate*h
  for i in 3:
   var target=aim if i==0 else angles[i-1]*1.14
   rates[i]+=((target-angles[i])*(188.-34.*i)-rates[i]*(16.-2.5*i))*h
   angles[i]+=rates[i]*h
   angles[i]=angles[i].clamp(Vector2(-.12,-.74),Vector2(.73,.74))

func style_hair(roll):
 # Author the three angles in torso coordinates and convert through each
 # current parent. This avoids summing the swing down the length of the plait.
 var parent=sources.Head.basis.orthonormalized()
 var swing_limit=1.-.87*roll
 for i in 3:
  var id=ids[BRAID[i]]
  var tilt=angles[i]*swing_limit
  # Keep the knot outside the gathered cowl even when the chin lifts.
  tilt.x=maxf(tilt.x,.034+.46*roll+.30*absf(tilt.y))
  var orientation=Basis.from_euler(Vector3(tilt.x,0.,tilt.y))*rig.get_bone_global_rest(id).basis.orthonormalized()
  rig.set_bone_pose_rotation(id,(parent.transposed()*orientation).get_rotation_quaternion())
  parent=orientation
 var drift=wisp.clamp(Vector2(-.16,-.22),Vector2(.23,.22))*swing_limit
 bend("WispL",Vector3(drift.x,0.,maxf(-.058,drift.y)))
 bend("WispR",Vector3(drift.x*.84,0.,minf(.058,drift.y*.81)))
