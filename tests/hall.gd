extends SceneTree
## Exercise the launch shell through real input events in an empty, disposable profile.
var menu
var mobile=false
var dir
var count=0

func check(ok,label):
 if not ok:
  push_error(label)
  quit(1)
  return false
 count+=1
 print("PASS ",label)
 return true

func frames(n=3):
 for i in n:await process_frame

func key(code):
 for down in [true,false]:
  var e=InputEventKey.new()
  e.keycode=code
  e.pressed=down
  root.push_input(e,true)

func joy(code):
 for down in [true,false]:
  var e=InputEventJoypadButton.new()
  e.device=0
  e.button_index=code
  e.pressed=down
  root.push_input(e,true)

func tap(at):
 for down in [true,false]:
  var e=InputEventScreenTouch.new()
  e.index=2
  e.pressed=down
  e.position=at
  root.push_input(e,true)

func hit(label):
 for i in menu.rows.size():
  var b=menu.rows[i]
  if b.text.begins_with(label):
   if mobile:tap(b.get_rect().get_center())
   else:
    menu._select(i)
    key(KEY_ENTER)
   return
 check(false,"Missing button "+label)

func capture(name):
 await frames()
 if DisplayServer.get_name()!="headless":
  var image=root.get_texture().get_image()
  image.save_jpg(dir+"/"+("touch-" if mobile else "desktop-")+name+".jpg",.94)
 for b in menu.rows:
  if not check_bounds(b):
   push_error("Clipped row "+b.text)
   quit(1)
   return

func check_bounds(b):
 return menu.get_rect().encloses(b.get_rect()) and b.get_minimum_size().x<=b.size.x

func _initialize():
 dir=OS.get_environment("XDG_DATA_HOME")
 if not OS.get_user_data_dir().contains("/vesper-test-") or FileAccess.file_exists("user://court1.cfg") or FileAccess.file_exists("user://vesper-1.cfg"):
  quit(2)
  return
 mobile="--touch" in OS.get_cmdline_user_args()
 change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
 await frames()
 menu=current_scene.get_node("Interface/Menu")
 if not check(menu.page=="title" and menu.rows[0].text=="New Game","fresh title without Continue"):return
 await capture("title")
 joy(JOY_BUTTON_DPAD_DOWN)
 joy(JOY_BUTTON_A)
 if not check(menu.page=="load","controller navigation"):return
 joy(JOY_BUTTON_B)
 hit("Settings")
 await capture("settings")
 hit("Storm flashes")
 hit("Back")
 hit("Credits")
 await capture("credits")
 hit("Back")
 hit("New Game")
 await capture("new")
 hit("Slot 1")
 await capture("loading")
 await frames(4)
 if not check(menu.page=="play" and menu.game.state.mute_flash,"new game, inherited settings"):return
 await capture("world")
 if mobile:tap(menu.pause_rect.get_center())
 else:key(KEY_ESCAPE)
 if not check(paused and menu.page=="pause","pause"):return
 var timer=menu.game.time
 await capture("pause")
 hit("Controls")
 await capture("controls")
 hit("Back")
 if not check(menu.game.time==timer,"pause freezes game"):return
 menu.game.state.coins=19
 hit("Save Game")
 if not check(menu.archive.read(1).get_value("game","state").coins==19,"save current slot"):return
 hit("Resume")
 await frames()
 joy(JOY_BUTTON_DPAD_LEFT)
 if not check(menu.game.menu=="watch","gamepad watch"):return
 joy(JOY_BUTTON_X)
 if not check(menu.game.state.mint_pin,"gamepad fifth choice"):return
 joy(JOY_BUTTON_B)
 joy(JOY_BUTTON_START)
 if not check(paused,"controller pause"):return
 joy(JOY_BUTTON_A)
 menu.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
 if not check(paused and menu.page=="pause","suspend"):return
 menu.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
 if not check(not paused,"Android back to play"):return
 menu.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
 hit("Return to title")
 await capture("return")
 hit("Cancel")
 hit("Return to title")
 hit("Save and return")
 await frames()
 if not check(menu.page=="title" and menu.rows[0].text=="Continue","title with Continue"):return
 await capture("continue")
 var hash=FileAccess.get_sha256("user://vesper-1.cfg")
 hit("New Game")
 hit("Slot 1")
 await capture("overwrite")
 hit("Cancel")
 hit("Back")
 if not check(hash==FileAccess.get_sha256("user://vesper-1.cfg"),"cancel preserves save"):return
 hit("Load Game")
 await capture("load")
 hit("Back")
 hit("Continue")
 await frames(7)
 if not check(menu.page=="play" and menu.game.state.coins==19,"continue restores saved coins"):return
 var g=menu.game
 g.state.stage=13
 g.story.procession()
 g.menu="coronation"
 g.story.choice(KEY_ENTER)
 g.story.choice(KEY_ENTER)
 g.story.choice(KEY_2)
 g.screen("")
 await frames()
 if not check(paused and menu.page=="ending","coronation and first decree"):return
 await capture("ending")
 hit("Continue your reign")
 await frames()
 if not check(menu.page=="play" and g.story.crowned() and not paused,"play after coronation"):return
 g.state.muster=8
 g.state.cubit=15
 g.state.constitution="assembly"
 g.story.muster.sync()
 g.story.use(g.story.muster.CHAIR)
 g.story.choice(KEY_2)
 await frames()
 if not check(menu.page=="play" and g.panel!="","ruling stays readable"):return
 g.screen("")
 await frames()
 if not check(paused and menu.page=="ending" and menu.title=="After the flood","late ending"):return
 await capture("flood")
 hit("Continue your reign")
 await frames()
 if not check(menu.page=="play" and not paused,"free play after the flood"):return
 menu.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
 hit("Return to title")
 hit("Save and return")
 await frames()
 hit("Continue")
 await frames(8)
 if not check(menu.page=="play" and menu.game.state.river_order=="crossing" and not paused,"no ending replay on load"):return
 print("CHECKS ",count)
 quit()
