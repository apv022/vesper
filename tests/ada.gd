extends SceneTree
# Run in a fresh copy of the post-rescue slot from tests/olin.gd --seed.
# Use --touch for taps and --crown to appoint the watch at the west ferry.
const Slots=preload("res://hall/slots.gd")
var args=OS.get_cmdline_user_args()
var touch="--touch" in args
var dir=OS.get_environment("XDG_DATA_HOME")
var g

func frames(n):
 for i in n:await process_frame

func check(ok,label):
 if ok:
  print("PASS ",label)
  return true
 push_error(label)
 quit(1)
 return false

func key(code):
 for down in [true,false]:
  var ev=InputEventKey.new()
  ev.keycode=code
  ev.pressed=down
  root.push_input(ev,true)

func tap(at):
 for down in [true,false]:
  var ev=InputEventScreenTouch.new()
  ev.position=at
  ev.index=1
  ev.pressed=down
  root.push_input(ev,true)

func action(id,code):
 if not touch:
  key(code)
  return
 for item in g.touch_ui.buttons:
  if item.id==id:
   tap(item.at)
   return
 check(false,"Missing control "+id)

func snap(label):
 if DisplayServer.get_name()=="headless":return
 await RenderingServer.frame_post_draw
 check(root.get_texture().get_image().save_png(dir+"/"+label+".png")==OK,label)

func boot(first):
 change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
 await frames(4)
 var hall=current_scene.get_node("Interface/Menu")
 if not check(hall.latest==1 and hall.rows[0].text=="Continue","Hall Continue"):return false
 if first:await snap("hall")
 if touch:tap(hall.rows[0].get_rect().get_center())
 else:key(KEY_ENTER)
 await frames(12)
 g=hall.game
 return check(hall.page=="play" and g!=null,"Entered campaign")

const SCRIBE="Bata • scribe"
const PORTER="Ada • porter"

# Skip only travel. Leave the residents on their ordinary shift routes and
# select them through gameplay focus. Try the opposite side if a crowd blocks us.
func approach(who):
 var actor=g.society.roll[who]
 var side=1. if who==PORTER else -1.
 for angle in [side*PI*.5,-side*PI*.5,0.,PI]:
  var offset=Vector3.BACK.rotated(Vector3.UP,angle)*.94
  g.story.shift(actor.body.position+offset+Vector3.UP*.06,angle)
  await frames(4)
  if g.target==who:return check(true,"Focused "+who)
 return check(false,"Could not approach "+who+" at "+str(actor.body.position))

func purse():
 return [g.state.coins,g.state.bread,g.state.fare,g.state.get("draught",false)]

func stored():
 var slot=Slots.read(1)
 return slot.get_value("game","state").get("porter_case","") if slot else null

func _initialize():
 if not OS.get_user_data_dir().contains("/vesper-test-") or dir.is_empty():
  quit(2)
  return
 if not await boot(true):return
 if not check(g.state.get("beacon")==4 and not g.state.has("pilot") and g.target=="Olin","West ferry before ruling"):return
 var crown="--crown" in args
 var pilot="crown" if crown else "guild"
 action("use",KEY_E)
 await frames(5)
 if not check(g.menu=="pilot","Olin asks for a ruling"):return
 action("opt2" if crown else "opt1",KEY_2 if crown else KEY_1)
 await frames(5)
 if not check(g.state.get("pilot")==pilot,"Chose "+pilot):return
 action("continue",KEY_E)
 await frames(3)
 if not check(g.panel=="","Left the ferry"):return
 if "--stage" in args:
  # Meet Ada off shift so she will still be here after the title loads.
  g.climate.set_conditions(19.2,0)
  for i in 420:await physics_frame
  g.story.shift(g.society.roll[PORTER].home+Vector3(-.79,.06,0),-PI*.5)
  await frames(5)
  if not check(g.target==PORTER and g.write_save(),"Meet Ada after work"):return
  if not await boot(false):return
  for i in 480:await physics_frame
  if not check(g.target==PORTER,"Continue at Ada"):return
  print("STAGED ",dir)
  quit()
  return
 var starting=purse()
 if not await approach(PORTER):return
 await snap("approach")
 action("use",KEY_E)
 await frames(8)
 if not check(g.speaker==PORTER and g.panel!="","Ada answers"):return
 await snap("petition")
 var grievance="second toll" if crown else "second shift"
 if not check(g.menu=="porter" and grievance in g.panel and "rope" in g.panel,"Ada recalls "+pilot):return
 action("opt2",KEY_2)
 await frames(3)
 if not check(g.panel=="" and g.state.get("porter_case","")=="" and stored()=="","Deferral leaves case open"):return
 if not await approach(PORTER):return
 action("use",KEY_E)
 await frames(3)
 if not check(g.menu=="porter","Ada can be heard after deferral"):return
 action("opt1",KEY_1)
 await frames(3)
 if not check(g.state.get("porter_case")=="heard" and stored()=="heard","Accepted case autosaved"):return
 action("continue",KEY_E)
 await frames(3)
 if not check(preload("res://hall/journey_card.gd").goal(g.state,g.you.body.position)=="Find Bata","Slot preview follows testimony"):return
 if not check(g.goal()[0]==SCRIBE and g.goal()[1].is_equal_approx(g.society.roll[SCRIBE].body.position),"Compass tracks moving scribe"):return
 if not await approach(SCRIBE):return
 action("use",KEY_E)
 await frames(8)
 if not check(g.speaker==SCRIBE and g.menu=="roster","Bata presents alternatives"):return
 await snap("roster")
 var wage="--wage" in args
 var ruling="wage" if wage else ("seal" if crown else "rotate")
 action("opt2" if wage else "opt1",KEY_2 if wage else KEY_1)
 await frames(6)
 if not check(g.state.get("porter_case")==ruling and stored()==ruling and "The first boat" in g.panel,"Autosaved "+ruling):return
 await snap("ruling")
 action("continue",KEY_E)
 await frames(3)
 if not await boot(false):return
 if not check(g.state.get("pilot")==pilot and g.state.get("porter_case")==ruling,"Both decisions survive Continue"):return
 if not check(purse()==starting and g.goal()[0]!=SCRIBE,"No changes to inventory or pass, compass released"):return
 action("log",KEY_J)
 await frames(3)
 action("opt1",KEY_1)
 await frames(3)
 if not check("Jackal" in g.panel and "Ada" in g.panel and g.story.porter.ORDERS[ruling] in g.panel,"Journal remembers both decisions"):return
 await snap("journal")
 action("continue",KEY_E)
 await frames(3)
 if not await approach(PORTER):return
 action("use",KEY_E)
 await frames(6)
 if not check(g.speaker==PORTER and g.menu!="porter" and "rope" in g.panel,"Ada remembers the rescue without restarting"):return
 if not check(stored()==ruling and purse()==starting,"No repeat payment or overwrite"):return
 await snap("aftermath")
 action("continue",KEY_E)
 await frames(3)
 # Advance the sun, leaving the regular NPC scheduler to assign each duty.
 var porter=g.society.roll[PORTER]
 for hour in [8.,16.,21.]:
  g.climate.set_conditions(hour,0)
  for i in 24:await physics_frame
  var expected="Off duty"
  if (hour==8. and ruling=="seal") or (hour==16. and ruling!="wage"):expected="Market shift"
  if hour==21. and ruling=="wage":expected="Market shift"
  if not check(porter.duty==expected,"Ada at %02d:00 "%int(hour)+porter.duty+" expected "+expected):return
 # Validate an impossible combination in memory, never rewrite the slot.
 var copy=Slots.read(1)
 var invalid=copy.get_value("game","state").duplicate(true)
 invalid.porter_case="rotate" if crown else "seal"
 copy.set_value("game","state",invalid)
 if not check(not Slots.valid(copy) and stored()==ruling,"Reject mismatched ferry order"):return
 print("DONE ",pilot," / ",ruling," ",dir)
 quit()
