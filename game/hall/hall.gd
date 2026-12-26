extends Control
## This layer owns the lifetime of a single vanilla Vesper campaign.
const Slots = preload("slots.gd")
const BOOK = preload("res://Book.ttf")
const PREFS = "user://hall-settings.cfg"
const GOLD = Color("f6cf8a")
const PAPER = Color("fff1d4")
const SOFT = Color("c7c3bc")
const OPTIONS = {
 "Graphics":["Automatic","Economy","Full"],
 "Volume":["Muted","25%","50%","75%","100%"],
 "Look speed":["Slow","Standard","Quick"],
 "Vertical look":["Standard","Inverted"],
 "Storm flashes":["Off","On"],
 "Menu motion":["Reduced","Full"]
}
var choices = [0,4,1,0,1,1]
var page = ""
var title = ""
var intro = ""
var notice = ""
var previous = ""
var destination = -1
var selected = 0
var latest = -1
var rows: Array[Button] = []
var opening := false
var finished := 0
var captured := false
var archive = Slots.new()
var game
var music = AudioStreamPlayer.new()
var backdrop:Texture2D
var shade = GradientTexture2D.new()
var clock = 0.
var mobile = OS.has_feature("android") or "--touch" in OS.get_cmdline_user_args()
var pad = -1
var pressed = -1
var finger = -1
var margin = 0.
var unit = 1.
var pause_rect:Rect2

func _ready():
 get_tree().auto_accept_quit = false
 get_tree().quit_on_go_back = false
 var prefs=ConfigFile.new()
 if prefs.load(PREFS)==OK:
  for i in choices.size():
   var key=OPTIONS.keys()[i]
   var v=prefs.get_value("prefs",key,choices[i])
   if v is int and v>=0 and v<OPTIONS[key].size():choices[i]=v
 add_child(music)
 _audio()
 if DisplayServer.get_name()!="headless":
  backdrop=load("res://hall/vesper.jpg")
  music.stream=load("res://audio/wind.ogg")
  music.stream.loop=true
  music.volume_db=-20
  music.play()
 var grad=Gradient.new()
 grad.offsets=PackedFloat32Array([0.,.19,.4,.63,.85,1.])
 grad.colors=PackedColorArray([Color("070f19"),Color("09101af9"),Color("060d17d7"),Color("10151b40"),Color("16121806"),Color("0d101637")])
 shade.gradient=grad
 shade.width=512
 shade.height=2
 resized.connect(_layout)
 show_page("title")

func _audio():
 AudioServer.set_bus_mute(0,choices[1]==0)
 AudioServer.set_bus_volume_db(0,linear_to_db(maxf(.01,choices[1]*.25)))

func _apply():
 _audio()
 if not game:return
 var low=choices[0]==1 or (choices[0]==0 and (mobile or "llvmpipe" in RenderingServer.get_video_adapter_name().to_lower()))
 if game.low!=low:
  game.low=low
  game.quality()
 game.look_scale=[.65,1.,1.55][choices[2]]
 game.vertical=-1. if choices[3] else 1.
 game.state.mute_flash=choices[4]==0

func _cycle(i:int,step:int=1):
 var key=OPTIONS.keys()[i]
 choices[i]=posmod(choices[i]+step,OPTIONS[key].size())
 var prefs=ConfigFile.new()
 for n in choices.size():prefs.set_value("prefs",OPTIONS.keys()[n],choices[n])
 if prefs.save(PREFS)!=OK:notice="Could not keep settings on disk."
 _apply()
 rows[i].text=_option(i)
 queue_redraw()

func _option(i:int)->String:
 var key=OPTIONS.keys()[i]
 return key+"    ·    "+OPTIONS[key][choices[i]]

func _row(text:String,fn:Callable,enabled=true):
 var b=Button.new()
 b.text=text
 b.alignment=HORIZONTAL_ALIGNMENT_LEFT
 b.focus_mode=Control.FOCUS_ALL
 b.disabled=not enabled
 b.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND if enabled else Control.CURSOR_ARROW
 b.add_theme_font_override("font",BOOK)
 b.add_theme_color_override("font_color",PAPER)
 b.add_theme_color_override("font_hover_color",GOLD)
 b.add_theme_color_override("font_focus_color",GOLD)
 b.add_theme_color_override("font_pressed_color",Color.WHITE)
 b.add_theme_color_override("font_disabled_color",Color("a19e99"))
 var blank=StyleBoxEmpty.new()
 blank.content_margin_left=30.
 for state in ["normal","hover","focus","pressed","disabled","hover_pressed"]:
  b.add_theme_stylebox_override(state,blank)
 var id=rows.size()
 rows.append(b)
 add_child(b)
 b.focus_entered.connect(_mark.bind(id))
 b.mouse_entered.connect(_select.bind(id))
 b.pressed.connect(fn)

func _mark(i:int):
 selected=i
 queue_redraw()

func _select(i:int):
 if i>=0 and i<rows.size() and not rows[i].disabled:rows[i].grab_focus()

func _move(step:int):
 for offset in range(1,rows.size()+1):
  var i=posmod(selected+step*offset,rows.size())
  if not rows[i].disabled:
   _select(i)
   return

func _summary(id:int)->String:
 var c=Slots.read(id)
 var lead="Original" if id==0 else "Slot %d"%id
 if not c:return lead+"   ·   "+("Unreadable" if FileAccess.file_exists(Slots.path(id)) else "Empty")
 var s=c.get_value("game","state")
 var where="Heliopolis" if s.get("realm","")=="Heliopolis" else "Stage "+str(s.stage+1)
 var when=Time.get_date_string_from_unix_time(FileAccess.get_modified_time(Slots.path(id)))
 return lead+"   ·   "+where+"   ·   "+when

func show_page(next:String,msg=""):
 for row in rows:
  remove_child(row)
  row.queue_free()
 rows.clear()
 selected=0
 pressed=-1
 finger=-1
 notice=msg
 page=next
 title=""
 intro=""
 if page!="play":Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
 if game and page=="settings":choices[4]=0 if game.state.get("mute_flash",false) else 1
 match page:
  "title":
   latest=Slots.newest()
   if latest>=0:
    _row("Continue",_load.bind(latest))
    intro=_summary(latest)
   elif FileAccess.file_exists(Slots.LEGACY):
    intro="Original save unreadable. File preserved."
   _row("New Game",show_page.bind("new"))
   _row("Load Game",show_page.bind("load"))
   _row("Settings",show_page.bind("settings"))
   _row("Credits",show_page.bind("credits"))
   if not OS.has_feature("web") and not mobile:_row("Quit",_confirm.bind("quit"))
  "new","import","load":
   title={"new":"New Game","import":"Import journey","load":"Load Game"}[page]
   intro={"new":"Choose where to keep your journey.","import":"Choose a slot. The original stays untouched.","load":"Choose a journey to resume."}[page]
   for id in [1,2,3]:
    var empty=not FileAccess.file_exists(Slots.path(id))
    _row(_summary(id),_slot.bind(id),page!="load" if empty else Slots.read(id)!=null)
   if page=="load" and FileAccess.file_exists(Slots.LEGACY):
    _row(_summary(0),_load.bind(0),Slots.read(0)!=null)
   _row("Back",_back)
  "overwrite","quit","return","discard":
   title={"overwrite":"Replace save?","quit":"Leave Vesper?","return":"Return to title?","discard":"Leave unsaved?"}[page]
   intro={"overwrite":"Slot %d will be replaced permanently."%destination,"quit":"Close the game and return to desktop.","return":"Save your place before leaving.","discard":"Unsaved progress will be lost."}[page]
   _row("Cancel",_back)
   if page=="overwrite":_row("Replace slot %d"%destination,_launch.bind(destination,0 if previous=="import" else -1))
   if page=="quit":_row("Quit",_quit)
   if page=="return":_row("Save and return",_return)
   if page=="discard":_row("Leave without saving",_close)
  "pause","ending":
   title="Journey paused" if page=="pause" else "The Crimson King"
   intro="Slot %d   ·   %s"%[archive.slot,game.story.area() if game.story.area()!="" else "Stage "+str(game.state.stage+1)] if page=="pause" else "The crown is yours. Your reign begins."
   if page=="ending" and finished==2:
    title="After the flood"
    intro="Two boats return to the reeds. The court stays open." if game.state.river_order=="cutters" else "A clinic crosses the river. The court stays open."
   _row("Resume" if page=="pause" else "Continue your reign",_resume)
   _row("Save Game",_save)
   if page=="pause":_row("Controls",show_page.bind("controls"))
   _row("Settings",show_page.bind("settings"))
   _row("Credits",show_page.bind("credits"))
   _row("Return to title",_confirm.bind("return"))
  "settings":
   title="Settings"
   intro="Select an option to change it."
   for i in choices.size():_row(_option(i),_cycle.bind(i))
   _row("Back",_back)
  "controls":
   title="Controls"
   intro="Field guide   /   Year of the Fox"
   _row("Back",_back)
  "credits":
   title="Credits"
   intro="Year of the Fox   /   An original Vesper story"
   _row("Back",_back)
  "loading":
   title="Entering Vesper"
   intro="Preparing the kingdom…"
  "play":pass
 _layout()
 if rows.size():
  _select(0)
  if rows[0].disabled:_move(1)

func _quit():
 # Leave the mixer running briefly to release the looping wind playback.
 opening=true
 music.stop()
 music.stream=null
 await get_tree().create_timer(.25,true,false,true).timeout
 get_tree().quit()

func _confirm(action):
 previous=page
 show_page(action)

func _slot(id:int):
 if page=="load":
  _load(id)
 elif FileAccess.file_exists(Slots.path(id)):
  destination=id
  _confirm("overwrite")
 else:_launch(id,0 if page=="import" else -1)

func _load(id:int):
 if not Slots.read(id):
  show_page("load","This save is unavailable.")
  return
 if id==0:
  for dest in [1,2,3]:
   if not FileAccess.file_exists(Slots.path(dest)):
    _launch(dest,0)
    return
  show_page("import")
 else:_launch(id,id)

func _launch(id:int,source:int):
 if opening or game:return
 if not archive.prepare(id,source):
  show_page("title","Save unavailable. No files changed.")
  return
 opening=true
 show_page("loading")
 await get_tree().process_frame
 await get_tree().process_frame
 var scene=load("res://Vesper.tscn")
 if not scene:
  opening=false
  show_page("title","Could not open the campaign.")
  return
 game=scene.instantiate()
 game.archive=archive
 game.process_mode=Node.PROCESS_MODE_PAUSABLE
 var root=get_parent().get_parent()
 root.add_child(game)
 root.move_child(game,0)
 music.stop()
 finished=_complete()
 if game.state.has("mute_flash"):
  choices[4]=0 if game.state.mute_flash else 1
 _apply()
 opening=false
 captured=false
 if source!=id and not game.write_save():
  _pause("pause","Could not create the save. Please try again.")
 else:
  _resume()
  game.say("Slot %d   ·   %s"%[id,"Original imported" if source==0 else "Journey resumed" if source==id else "A new journey"])

func _complete():
 if game.state.has("river_order"):return 2
 return int(game.story.crowned() and game.state.has("hearing"))

func _pause(mode="pause",msg=""):
 if not game or opening:return
 captured=Input.mouse_mode==Input.MOUSE_MODE_CAPTURED
 if game.touch_ui:game.touch_ui._reset()
 game.touch_guard=false
 game.touch_run=false
 game.touch_move=Vector3.ZERO
 get_tree().paused=true
 show_page(mode,msg)

func _resume():
 show_page("play")
 get_tree().paused=false
 if captured:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED

func _save():
 notice="Saved in slot %d."%archive.slot if game.write_save() else "Could not save. Return to safe ground."
 queue_redraw()

func _return():
 if game.write_save():_close()
 else:show_page("discard","Save failed. The last save was kept.")

func _close():
 game.get_parent().remove_child(game)
 game.queue_free()
 game=null
 get_tree().paused=false
 if music.stream:music.play()
 show_page("title")

func _back():
 match page:
  "play":_pause()
  "pause","ending":_resume()
  "quit","overwrite","return","discard":show_page(previous)
  "controls","settings","credits":show_page("pause" if game else "title")
  "title":
   if not OS.has_feature("web"):_confirm("quit")
  "loading":pass
  _:show_page("title")

func _notification(what):
 if not is_node_ready() or opening:return
 if what==NOTIFICATION_WM_GO_BACK_REQUEST:_back()
 if what==NOTIFICATION_WM_CLOSE_REQUEST:
  if game:
   if page=="play":_pause()
   if page not in ["return","discard"]:_confirm("return")
  elif page!="quit":_confirm("quit")
 if what==NOTIFICATION_APPLICATION_PAUSED and game:
  if page=="play":_pause()
  _save()
 if what==NOTIFICATION_APPLICATION_FOCUS_OUT and page=="play":_pause()

func _input(e):
 if opening:
  get_viewport().set_input_as_handled()
  return
 if e is InputEventJoypadButton or e is InputEventJoypadMotion:pad=e.device
 if pad>=0 and (e is InputEventKey or e is InputEventMouseButton or e is InputEventScreenTouch):
  pad=-1
  if game:
   game.touch_move=Vector3.ZERO
   game.touch_run=false
   game.touch_guard=false
 if page=="play":
  if e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_ESCAPE and game.panel=="":_pause()
  elif e is InputEventJoypadButton and e.pressed:
   if e.button_index==JOY_BUTTON_START:_pause()
   else:
    var map={JOY_BUTTON_A:KEY_E,JOY_BUTTON_X:KEY_Z,JOY_BUTTON_B:KEY_X,JOY_BUTTON_Y:KEY_SPACE,JOY_BUTTON_BACK:KEY_J,JOY_BUTTON_DPAD_LEFT:KEY_1,JOY_BUTTON_DPAD_UP:KEY_2,JOY_BUTTON_DPAD_RIGHT:KEY_3,JOY_BUTTON_DPAD_DOWN:KEY_4}
    if game.panel!="":
     map[JOY_BUTTON_B]=KEY_ESCAPE
     map[JOY_BUTTON_X]=KEY_5
    else:
     map[JOY_BUTTON_DPAD_LEFT]=KEY_G
     map[JOY_BUTTON_DPAD_UP]=KEY_B
     map[JOY_BUTTON_DPAD_RIGHT]=KEY_F
     map[JOY_BUTTON_DPAD_DOWN]=KEY_P
     map[JOY_BUTTON_LEFT_STICK]=KEY_I
     map[JOY_BUTTON_RIGHT_STICK]=KEY_M
    if map.has(e.button_index):
     var k=InputEventKey.new()
     k.keycode=map[e.button_index]
     k.pressed=true
     game._input(k)
  elif mobile and (e is InputEventScreenTouch or e is InputEventMouseButton) and e.pressed and pause_rect.has_point(e.position) and game.panel=="":_pause()
  else:return
  get_viewport().set_input_as_handled()
  return
 if e is InputEventMouseButton and e.device==-1:
  get_viewport().set_input_as_handled()
  return
 if e is InputEventScreenTouch:
  get_viewport().set_input_as_handled()
  if e.pressed:
   if finger!=-1:return
   finger=e.index
   for i in rows.size():
    if rows[i].get_rect().has_point(e.position) and not rows[i].disabled:
     pressed=i
     _select(i)
  elif finger==e.index:
   var target=pressed
   finger=-1
   pressed=-1
   if target>=0 and not e.canceled and rows[target].get_rect().has_point(e.position):
    rows[target].pressed.emit()
  return
 var button=e.button_index if e is InputEventJoypadButton and e.pressed else -1
 if e.is_action_pressed("ui_cancel") or button in [JOY_BUTTON_START,JOY_BUTTON_B]:
  _back()
 elif button==JOY_BUTTON_DPAD_UP or e.is_action_pressed("ui_up",true):_move(-1)
 elif button==JOY_BUTTON_DPAD_DOWN or e.is_action_pressed("ui_down",true):_move(1)
 elif page=="settings" and selected<choices.size() and (button in [JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_RIGHT] or e.is_action_pressed("ui_left") or e.is_action_pressed("ui_right")):
  _cycle(selected,-1 if button==JOY_BUTTON_DPAD_LEFT or e.is_action_pressed("ui_left") else 1)
 elif (button==JOY_BUTTON_A or e.is_action_pressed("ui_accept")) and rows.size() and not rows[selected].disabled:
  rows[selected].pressed.emit()
 else:return
 get_viewport().set_input_as_handled()

func _process(dt):
 if page=="play":
  if game.panel=="" and _complete()>finished:
   finished=_complete()
   _pause("ending")
   return
  if pad>=0 and game.panel=="":
   var move=Vector2(Input.get_joy_axis(pad,JOY_AXIS_LEFT_X),Input.get_joy_axis(pad,JOY_AXIS_LEFT_Y))
   var look=Vector2(Input.get_joy_axis(pad,JOY_AXIS_RIGHT_X),Input.get_joy_axis(pad,JOY_AXIS_RIGHT_Y))
   game.touch_move=Vector3(move.x,0.,move.y).limit_length() if move.length()>.18 else Vector3.ZERO
   game.touch_run=Input.is_joy_button_pressed(pad,JOY_BUTTON_RIGHT_SHOULDER)
   game.touch_guard=Input.is_joy_button_pressed(pad,JOY_BUTTON_LEFT_SHOULDER)
   if look.length()>.18:
    game.yaw-=look.x*dt*2.8*game.look_scale
    game.tilt=clampf(game.tilt-look.y*dt*1.85*game.vertical*game.look_scale,-.91,.76)
  return
 if choices[5]:
  clock+=dt
  queue_redraw()

func _layout():
 unit=minf(size.y/720.,size.x/1160.)
 margin=maxf(size.x*.084,62.*unit)
 if OS.has_feature("android"):
  var safe=DisplayServer.get_display_safe_area()
  margin=maxf(margin,safe.position.x*size.x/maxf(1.,DisplayServer.screen_get_size().x)+16.)
 pause_rect=Rect2(Vector2(size.x*.5+173*unit,21*unit),Vector2(70,70)*unit)
 var start=244. if page=="title" else 198.
 if page in ["credits","controls"]:start=562.
 var height=minf(69. if mobile else 60.,(652.-start)/maxi(1,rows.size()))
 for i in rows.size():
  var b=rows[i]
  b.add_theme_font_size_override("font_size",roundi((28. if page in ["settings","new","load","import"] else 32.)*unit))
  b.position=Vector2(margin,(start+i*height)*unit)
  b.size=Vector2(426.,height-2)*unit
 queue_redraw()

func _words(value:String,x:float,y:float,points:float,color:Color,serif=true):
 var face=BOOK if serif else ThemeDB.fallback_font
 draw_string(face,Vector2(margin+x*unit,y*unit),value,HORIZONTAL_ALIGNMENT_LEFT,-1,roundi(points*unit),color)

func _seal(center:Vector2,r:float):
 for angle in 24:
  var ray=Vector2.RIGHT.rotated(angle*TAU/24.)
  draw_line(center+ray*r*.73,center+ray*r*(1.1 if angle%3==0 else .92),GOLD,1.,true)
 draw_circle(center,r*.6,Color("842c22"))
 draw_arc(center,r*.61,0.,TAU,48,GOLD,1.4,true)
 draw_line(center+Vector2(-.27,-.22)*r,center+Vector2(0,.34)*r,PAPER,2.,true)
 draw_line(center+Vector2(.27,-.22)*r,center+Vector2(0,.34)*r,PAPER,2.,true)

func _draw():
 if page=="play":
  if mobile and game and game.panel=="":
   draw_circle(pause_rect.get_center(),31.*unit,Color("09101ee6"))
   draw_arc(pause_rect.get_center(),31.*unit,0,TAU,48,GOLD,1.6,true)
   for side in [-1,1]:draw_rect(Rect2(pause_rect.get_center()+Vector2(side*6.-2.,-10.)*unit,Vector2(4.,20.)*unit),PAPER)
  return
 if not game or page=="ending":
  draw_rect(Rect2(Vector2.ZERO,size),Color("090d15"))
  if backdrop:
   var extent=backdrop.get_size()
   extent*=maxf(size.x*1.16/extent.x,size.y/extent.y)
   draw_texture_rect(backdrop,Rect2(Vector2(0.,(size.y-extent.y)*.23),extent),false)
 else:draw_rect(Rect2(Vector2.ZERO,size),Color("050a1570"))
 draw_texture_rect(shade,Rect2(Vector2.ZERO,size),false)
 var center=Vector2(margin+20.*unit,68.*unit)
 _seal(center,23.*unit)
 _words("Y E A R   O F   T H E   F O X" if page=="title" else "V E S P E R",58,73,19 if mobile else 15,GOLD,false)
 if page=="title":
  _words("VESPER",-4,178,108,PAPER)
 else:_words(title,0,147,55 if title.length()>15 else 62,PAPER)
 var rule=Vector2(margin,(196. if page=="title" else 164.)*unit)
 draw_line(rule,rule+Vector2(400.*unit,0),Color("c6995b95"),1.)
 if intro!="":_words(intro,0,225 if page=="title" else 188,19 if mobile else 16,SOFT,false)
 if page=="controls":
  var controls=["GAMEPAD","Move / look   ·   Left / right stick","A   Use     X   Strike     B   Roll     Y   Jump","LB   Guard     RB   Run     Start   Pause","D-PAD   /   IN THE WORLD","Left   Watch     Up   Solar     Right   Eat     Down   Heal","Click left   Pack     Click right   Map     Back   Journal","Choices   Left / Up / Right / Down / X   ·   1–5"]
  if pad<0:
   controls=["KEYBOARD & MOUSE","WASD   Move     Shift   Run     Space   Jump","Left   Strike     Right   Guard     Middle   Roll","E   Use     1–5   Choose     Esc   Close or pause","ON THE ROAD","G   Watch     B   Solar     F   Eat     P   Heal","I   Pack     M   Map     J   Journal     T   Wait","F5   Save     R   Refuge     H   All controls"]
   if mobile:controls=["TOUCH","Drag left to walk. Reach the rim to run.","Drag the open right side to turn and aim.","Tap Use near a person, door or object.","IN A FIGHT","Hold Guard. Tap Strike, Roll or Jump.","Use More to eat, heal, rest or save.","Tap a number to choose. Use Back to pause."]
  for i in controls.size():
   var header=i in [0,4]
   _words(controls[i],0,240+i*39,14 if header else 17,GOLD if header else PAPER,false)
 if page=="credits":
  var lines=["WORLD & CHARACTERS","Original Vesper art and animation","ENGINE & LETTERING","Godot 4.8   /   Cormorant Garamond","SURFACES & SOUND","Poly Haven   /   Thimras   /   GboxMikeFozzy","AntumDeluge   /   rubberduck","Full notices in Credits.md and Atmos-Credits.md"]
  for i in lines.size():
   var tag=i in [0,2,4]
   _words(lines[i],0,240+i*39,14 if tag else 17,GOLD if tag else PAPER,false)
 for i in rows.size():
  var rect=rows[i].get_rect()
  if i==selected:
   draw_rect(rect,Color("e4ae5d22"))
   draw_rect(Rect2(rect.position,Vector2(3.*unit,rect.size.y)),GOLD)
   var p=Vector2(rect.position.x+15.*unit,rect.get_center().y)
   draw_colored_polygon(PackedVector2Array([p+Vector2(-4,-6),p+Vector2(3,0),p+Vector2(-4,6)]),GOLD)
  else:draw_line(rect.end-Vector2(rect.size.x,0),rect.end,Color("c89a5e24"))
 var hint="Tap to choose" if mobile else "↑ ↓   Navigate      Enter   Select      Esc   Back"
 if pad>=0:hint="D-pad   Navigate      A   Select      B   Back"
 if page=="loading":hint="Loading the campaign…"
 _words(notice if notice!="" else hint,0,685,19 if mobile else 16,GOLD if notice!="" else SOFT,false)
 if choices[5]:
  for i in 29:
   var x=size.x*(.42+.57*fposmod(i*.618+.014*sin(i+clock*.8),1.))
   var y=size.y*fposmod(i*.37-clock*.026,1.)
   draw_circle(Vector2(x,y),(1.+sin(i*.5)*.6)*unit,Color(1.,.67,.3,.4+.27*sin(clock+i)))
