extends SceneTree
# Tap a second slot to compare it, then cancel before loading anything.
const Slots=preload("res://hall/slots.gd")
func tap(b,cancel):
 for down in [true,false]:
  var e=InputEventScreenTouch.new()
  e.index=3
  e.position=b.get_rect().get_center()
  e.pressed=down
  e.canceled=cancel and not down
  root.push_input(e,true)
func _initialize():
 if not OS.get_user_data_dir().contains("/vesper-test-"):
  quit(2)
  return
 for i in 4:
  if FileAccess.file_exists(Slots.path(i)):quit(2);return
 for i in [1,3]:
  var c=ConfigFile.new()
  c.set_value("game","state",{"coins":i,"stage":i-1,"sight":false,"pass":false,"fare":false,"witch":0,"bread":1,"camp":Vector3.ZERO,"dead":[],"mirror":[0,0,0]})
  c.set_value("game","hp",85)
  c.set_value("game","pos",Vector3.ZERO)
  c.set_value("game","yaw",0.)
  var archive=Slots.new()
  assert(archive.prepare(i,-1) and archive.commit(c))
 change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
 for frame in 3:await process_frame
 var h=current_scene.get_node("Interface/Menu")
 tap(h.rows[2],false)
 assert(h.page=="load" and h.selected==0 and h.preview.target=="Find Vey")
 var digest=FileAccess.get_sha256(Slots.path(3))
 tap(h.rows[2],false)
 assert(h.page=="load" and h.selected==2 and h.preview.target=="Return to Vey")
 assert("3 copper" in h.rows[2].accessibility_description)
 tap(h.rows[2],true)
 assert(h.page=="load" and not h.game)
 tap(h.rows[1],false)
 assert(h.selected==2 and h.rows[1].disabled)
 assert(FileAccess.get_sha256(Slots.path(3))==digest)
 print("PASS two-slot touch preview, cancelled touch, disabled slot and unchanged file")
 quit()
