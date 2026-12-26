extends SceneTree
# Real Hall, routed keyboard and camera input, then a staged incident at the stalls.
var dir=OS.get_environment("XDG_DATA_HOME")
func key(code):
 for down in [true,false]:
  var e=InputEventKey.new()
  e.keycode=code
  e.pressed=down
  root.push_input(e,true)
func frames(n):
 for i in n:await physics_frame
func snap(label):
 if DisplayServer.get_name()!="headless":
  root.get_texture().get_image().save_png(dir+"/"+label+".png")
func _initialize():
 if not OS.get_user_data_dir().contains("/vesper-test-") or FileAccess.file_exists("user://vesper-1.cfg"):
  quit(2)
  return
 seed(137)
 change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
 await frames(6)
 var hall=current_scene.get_node("Interface/Menu")
 key(KEY_ENTER)
 await frames(4)
 key(KEY_ENTER)
 await frames(12)
 if hall.page!="play" or hall.archive.slot!=1:
  quit(1)
  return
 var g=hall.game
 var paving=g.city.mats.road
 var dry=paving.get_shader_parameter("tint")
 g.climate.set_conditions(16.2,1)
 if paving.get_shader_parameter("wetness")!=1. or paving.get_shader_parameter("tint").r>=dry.r:
  quit(1)
  return
 g.climate.set_conditions(16.2,0)
 if paving.get_shader_parameter("wetness")!=0. or not dry.is_equal_approx(paving.get_shader_parameter("tint")):
  quit(1)
  return
 print("PASS wet paving and dry recovery")
 var mouse=InputEventMouseMotion.new()
 mouse.relative=Vector2(58,-19)
 mouse.button_mask=MOUSE_BUTTON_MASK_RIGHT
 var prior=g.yaw
 var start=g.you.body.position
 root.push_input(mouse,true)
 var walk=InputEventKey.new()
 walk.keycode=KEY_W
 walk.pressed=true
 Input.parse_input_event(walk)
 await frames(18)
 walk=walk.duplicate()
 walk.pressed=false
 Input.parse_input_event(walk)
 await frames(3)
 print("Camera turn ",g.yaw-prior," walked ",start.distance_to(g.you.body.position))
 if absf(prior-g.yaw)<.1 or start.distance_to(g.you.body.position)<.5:
  quit(1)
  return
 # At the nearest legal approach, turn the camera into each side of a
 # stall. The pivot must begin outside the camera-only volume.
 for i in 4:
  var side=i*PI*.5
  var centre=Vector3(5.25,.04,12.)
  var dist=2.07 if i%2==0 else 1.63
  g.story.shift(centre+Vector3.BACK.rotated(Vector3.UP,side)*dist,side+PI)
  if g.boom>.4:
   print("Unblocked canopy ",i," ",g.boom)
   quit(1)
   return
  g.yaw=side
  g.update_cam()
  if g.boom<.7:
   print("Camera stuck ",i," ",g.boom)
   quit(1)
   return
 print("PASS stall camera on all four faces")
 var s=g.society.roll.Sela
 var v=g.society.roll["Lieutenant Vey"]
 g.time=10.
 g.climate.set_conditions(15.,0)
 g.story.shift(s.home+Vector3(0,.04,1.26))
 await frames(5)
 key(KEY_G)
 key(KEY_1)
 key(KEY_Z)
 g.yaw=-.77
 g.tilt=-.22
 g.update_cam()
 await frames(19)
 print("Witness ",v.angry," victim ",s.rig.state," bill ",g.society.bill())
 if not v.angry or s.rig.state!="Flinch" or g.society.bill()!=4:
  quit(1)
  return
 snap("response")
 await frames(25)
 if s.rig.state!="Flee":
  quit(1)
  return
 snap("flight")
 for i in 115:
  await physics_frame
  if g.you.hp<100:
   snap("guard")
   break
 if g.you.hp>=100:
  quit(1)
  return
 key(KEY_G)
 key(KEY_3)
 await frames(6)
 if v.angry or s.hp!=100 or g.society.bill()!=0:
  quit(1)
  return
 print("PASS turn, walk, recoil, witness, flight, guard contact and surrender")
 quit()
