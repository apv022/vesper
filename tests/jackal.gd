extends SceneTree
var g
var hall
var walk=false
var snapshots=false
var started=0
var start_time=0.
var distance=0.
var reading=0.
var fail=false
var last=Vector3.ZERO
var args=OS.get_cmdline_user_args()
func key(code):
 if code in [KEY_1,KEY_2] and "--touch" in args:
  var ui=g.touch_ui
  ui._layout()
  for item in ui.buttons:
   if item.id==("opt1" if code==KEY_1 else "opt2"):
    ui._down(1,item.at)
    ui._up(1,item.at,false)
    return
  check(false,"Missing touch choice")
  return
 for down in [true,false]:
  var ev=InputEventKey.new()
  ev.keycode=code
  ev.pressed=down
  root.push_input(ev,true)
func wait_frames(n):
 for i in n:await process_frame
func check(ok,label):
 if not ok:
  fail=true
  push_error(label)
  quit(1)
 else:print("PASS ",label)
func snap(label):
 if snapshots:
  await wait_frames(12)
  root.get_texture().get_image().save_png(OS.get_environment("XDG_DATA_HOME")+"/"+label+".png")
func read():
 if walk:
  var seconds=g.panel.split(" ",false).size()*.3
  reading+=seconds
  await create_timer(seconds).timeout
 if g.menu=="":key(KEY_E)
func boot():
 change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
 await wait_frames(5)
 hall=current_scene.get_node("Interface/Menu")
 if hall.latest!=1:return false
 key(KEY_ENTER)
 await wait_frames(10)
 g=hall.game
 return hall.page=="play" and g!=null
func move(x,z,angle):
 var dest=Vector3(x,.05,z)
 if not walk:
  g.story.shift(dest,angle)
 else:
  var prev=g.you.body.position
  var next=g.time+.65
  var avoid=0.
  var limit=g.time+30.
  while true:
   var p=g.you.body.position
   var v=dest-p
   v.y=0
   if v.length()<.38:break
   if g.time>limit or g.panel!="":
    check(false,"Stuck "+str(p)+" toward "+str(dest)+" "+g.panel)
    return
   if g.time>next:
    if prev.distance_to(p)<.37:avoid=g.time+.38
    next=g.time+.65
    prev=p
   g.touch_move=v.normalized().rotated(Vector3.UP,(.94 if g.time<avoid else 0.)-g.yaw)
   await physics_frame
   distance+=p.distance_to(g.you.body.position)
  g.touch_move=Vector3.ZERO
  var mouse=InputEventMouseMotion.new()
  mouse.relative=Vector2(-angle_difference(g.yaw,angle)/(.0036*g.look_scale),0)
  mouse.button_mask=MOUSE_BUTTON_MASK_RIGHT
  root.push_input(mouse,true)
 await wait_frames(5)
 print("At ",g.you.body.position," looking ",g.yaw," target ",g.target)
func _initialize():
 if not OS.get_user_data_dir().contains("/vesper-test-"):
  quit(2)
  return
 snapshots=DisplayServer.get_name()!="headless"
 walk="--walk" in args
 if not await boot():
  quit(2)
  return
 check(g.state.has("river_order") and not g.state.has("beacon"),"Continue settled flood slot")
 if "--cutters" in args:
  g.state.river_order="cutters"
  g.state.draught=false
  g.state.fare=false
 var slots=preload("res://hall/slots.gd")
 var copy=slots.read(1)
 var state=copy.get_value("game","state")
 state.beacon=5
 copy.set_value("game","state",state)
 check(not slots.valid(copy),"reject invalid mirror")
 state.beacon=2
 state.pilot="guild"
 copy.set_value("game","state",state)
 check(not slots.valid(copy),"reject premature award")
 if "--stocked" in args:g.state.draught=true
 started=Time.get_ticks_msec()
 start_time=g.time
 if walk:
  await move(0,-7,0.)
  await move(0,18,0.)
  await move(19,18,0.)
 await move(19,16.55,0.)
 await snap("west")
 key(KEY_E)
 check(g.menu=="watchfire","watch offered")
 check(("grain boat" if "--cutters" in args else "clinic lamp") in g.panel,"previous verdict")
 if not walk:
  key(KEY_2)
  check(not g.state.has("beacon"),"decline without change")
  key(KEY_E)
 await read()
 key(KEY_1)
 check(g.state.get("beacon")==1,"begin")
 await read()
 if walk:await move(26,18,0.)
 await move(33,16.53,0.)
 key(KEY_E)
 check(g.state.beacon==1,"reject missed sightline")
 await move(33,16.53,.75)
 await snap("align")
 key(KEY_E)
 check(g.state.beacon==2,"first light")
 await read()
 if not walk and not snapshots:
  check(await boot() and g.state.beacon==2,"resume between mirrors")
 if walk:
  await move(36,17,.75)
  await move(35,4,.75)
 await move(33,1.61,2.36)
 await snap("beam")
 key(KEY_E)
 check(g.state.beacon==3,"second light")
 await read()
 if walk:await move(26,0,2.36)
 await move(19,1.58,-2.35)
 key(KEY_E)
 if not walk and not snapshots:
  await wait_frames(18)
  await move(21,0,-2.35)
  check(not g.story.crossing.winding,"interrupted haul")
  await move(19,1.58,-2.35)
  key(KEY_E)
 await snap("tow")
 for i in 300:
  if g.state.beacon==4:break
  await physics_frame
 check(g.state.beacon==4,"landed")
 await read()
 if walk:
  await move(17,1.,0.)
  await move(16.8,11.,0.)
 await move(16.2,12.2,PI)
 if "--touch" not in args:check("Decide the toll" in g.prompt,"ruling before ferry")
 if "--touch" in args:check("Decide the toll" in g.touch_ui._prompt_text(),"touch ruling prompt")
 key(KEY_E)
 check(g.menu=="pilot","Olin hears the ruling")
 await snap("decision")
 await read()
 var crown="--crown" in args
 var before=g.state.bread
 var purse=g.state.coins
 key(KEY_2 if crown else KEY_1)
 var result="crown" if crown else "guild"
 if crown and "--stocked" in args:check(g.state.coins==purse+4,"full flask substitute")
 check(g.state.get("pilot")==result,"decision "+result)
 check(g.state.draught if crown else g.state.fare and g.state.bread==before+2,"grant")
 await read()
 print("ROUTE wall seconds ",(Time.get_ticks_msec()-started)*.001," simulation ",g.time-start_time," moving metres ",distance," reading budget ",reading)
 check(await boot() and g.state.pilot==result,"reload final ruling")
 check(not g.story.crossing.use(g.story,"Olin"),"cannot collect twice")
 g.story.book.archive()
 check("Jackal" in g.panel,"decision journal")
 g.screen("")
 check(g.society.talk("Ada • porter") and "rope" in g.panel,"porter remembers the rescue")
 quit(int(fail))
