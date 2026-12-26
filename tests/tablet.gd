extends SceneTree
# Real menu, fresh disposable profile. Use --restart with this same profile.
const Slots=preload("res://hall/slots.gd")
var h
var dir=OS.get_environment("XDG_DATA_HOME")
var touch="--touch" in OS.get_cmdline_user_args()
func frames(n=3):
 for i in n:await process_frame
func joy(button):
 for down in [true,false]:
  var e=InputEventJoypadButton.new()
  e.button_index=button
  e.pressed=down
  root.push_input(e,true)
func stick(value):
 var e=InputEventJoypadMotion.new()
 e.axis=JOY_AXIS_LEFT_Y
 e.axis_value=value
 root.push_input(e,true)
func hit(label):
 for i in h.rows.size():
  var b=h.rows[i]
  if b.text.begins_with(label):
   assert(not b.disabled)
   if touch:
    for down in [true,false]:
     var e=InputEventScreenTouch.new()
     e.position=b.get_rect().get_center()
     e.pressed=down
     root.push_input(e,true)
   else:
    h._select(i)
    joy(JOY_BUTTON_A)
   return
 assert(false,label)
func capture(label):
 await frames()
 for b in h.rows:
  assert(h.get_rect().encloses(b.get_rect()) and b.get_minimum_size().x<=b.size.x)
 if DisplayServer.get_name()!="headless":root.get_texture().get_image().save_jpg(dir+"/"+label+".jpg",.93)
 print("PASS ",label)

func _initialize():
 if not OS.get_user_data_dir().contains("/vesper-test-"):
  quit(2)
  return
 var restart="--restart" in OS.get_cmdline_user_args()
 if not restart:
  for i in 4:
   if FileAccess.file_exists(Slots.path(i)):quit(2);return
 change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
 await frames()
 h=current_scene.get_node("Interface/Menu")
 if restart:
  assert(h.latest==2 and h.rows[0].text=="Continue")
  hit("Continue")
  await frames(8)
  assert(h.page=="play" and h.game.state.coins==37 and h.game.state.stage==1)
  print("PASS restarted Continue")
  quit()
  return
 await capture("title")
 stick(.74)
 stick(.75)
 assert(h.selected==1)
 stick(0.)
 stick(-.8)
 assert(h.selected==0)
 stick(0.)
 var file=FileAccess.open(Slots.path(1),FileAccess.WRITE)
 file.store_string("unreadable")
 file.close()
 hit("New Game")
 assert(h.rows[0].disabled and h.selected==1)
 hit("Slot 2")
 await frames(8)
 assert(h.page=="play")
 h.game.state.coins=37
 h.game.state.stage=1
 h.game.state.sight=false
 h.game.state.witch=0
 h.game.story.shift(Vector3(0,.1,14.5))
 await frames()
 h.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
 await capture("pause")
 assert(h.preview.target=="Three rays" and not h.game.hud.visible)
 assert(not h.game.touch_ui or not h.game.touch_ui.visible)
 assert("Three rays" in h.rows[0].accessibility_description)
 hit("Save Game")
 hit("Return to title")
 hit("Save and return")
 await capture("continue")
 assert(h.latest==2 and h.preview.target=="Three rays")
 assert("37 copper" in h.preview.facts and "Three rays" in h.rows[0].accessibility_description)
 var digest=FileAccess.get_sha256(Slots.path(2))
 hit("Load Game")
 await capture("load")
 joy(JOY_BUTTON_B)
 hit("New Game")
 hit("Slot 2")
 await capture("overwrite")
 joy(JOY_BUTTON_B)
 assert(h.page=="new" and FileAccess.get_sha256(Slots.path(2))==digest)
 assert(FileAccess.get_file_as_string(Slots.path(1))=="unreadable")
 print("PASS protected corrupt slot and cancelled overwrite")
 # A second valid save arrives during overwrite confirmation.
 hit("Slot 2")
 assert(h.page=="overwrite")
 var alternate=Slots.new()
 assert(alternate.prepare(2,2))
 var snap=alternate.initial
 snap.get_value("game","state").coins=38
 assert(alternate.commit(snap))
 hit("Replace slot 2")
 assert(h.page=="new" and not h.game and Slots.read(2).get_value("game","state").coins==38)
 assert(alternate.prepare(2,2))
 snap=alternate.initial
 snap.get_value("game","state").coins=37
 assert(alternate.commit(snap))
 print("PASS changed save protected and updated through archive")

 quit()
