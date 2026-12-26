extends SceneTree
# Use a disposable XDG_DATA_HOME under /tmp/vesper-test-*.
# Seed using tests/campaign.gd -- river, then this script -- --seed.
# Copy that profile into a fresh directory per run. --touch and --crown optional.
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

# Stage only the travel between interactions. The rescue, lighting, winding and
# rewards all use campaign logic and the regular save writer.
func prepare_rescue():
 if not check(g.state.has("river_order") and not g.state.has("beacon"),"Settled flood"):return
 g.story.shift(Vector3(19,.05,16.55),0.)
 await frames(5)
 key(KEY_E)
 if not check(g.menu=="watchfire","Offer watch"):return
 key(KEY_1)
 var index=1
 for mark in [[33,16.53,.75],[33,1.61,2.36],[19,1.58,-2.35]]:
  if not check(g.state.get("beacon")==index,"Light %d"%index):return
  key(KEY_E)
  g.story.shift(Vector3(mark[0],.05,mark[1]),mark[2])
  await frames(5)
  key(KEY_E)
  index+=1
 for i in 300:
  if g.state.beacon==4:break
  await physics_frame
 if not check(g.state.beacon==4,"Boat landed"):return
 key(KEY_E)
 g.story.shift(Vector3(16.2,.05,12.2),PI)
 await frames(5)
 if not check(g.target=="Olin" and g.write_save(),"Staged west ferry"):return
 if not check(Slots.read(1).get_value("game","state").get("beacon")==4,"Saved rescue"):return
 print("COPY PROFILE ",dir)
 quit()

func _initialize():
 if not OS.get_user_data_dir().contains("/vesper-test-"):
  quit(2)
  return
 if not await boot("--seed" not in args):return
 if "--seed" in args:
  await prepare_rescue()
  return
 if not check(g.state.get("beacon")==4 and not g.state.has("pilot") and g.target=="Olin","Unsettled rescue at west ferry"):return
 await snap("approach")
 var lens=g.cam.fov
 action("use",KEY_E)
 await frames(20)
 if not check(g.menu=="pilot","Who owns the light?"):return
 if not check(g.hud.portrait!=null and is_equal_approx(g.cam.fov,47.),"Ferry lens"):return
 await snap("decision")
 var crown="--crown" in args
 var result="crown" if crown else "guild"
 var bread=g.state.bread
 var coins=g.state.coins
 var stocked=g.state.get("draught",false)
 action("opt2" if crown else "opt1",KEY_2 if crown else KEY_1)
 await frames(26)
 if not check(g.state.get("pilot")==result and g.panel!="","Decision "+result):return
 await snap("outcome")
 action("continue",KEY_E)
 await frames(6)
 if not check(g.panel=="","Closed dialogue"):return
 if not check(g.hud.portrait==null and is_equal_approx(g.cam.fov,lens),"Restored gameplay lens"):return
 if not await boot(false):return
 if not check(g.state.get("pilot")==result,"Persistent ruling"):return
 var reward=g.state.fare and g.state.bread==bread+2
 if crown:reward=g.state.draught and g.state.coins==coins+(4 if stocked else 0)
 if not check(reward and not g.story.crossing.ruling(g.story),"Reward persists and ruling unavailable"):return
 await snap("reload")
 print("DONE ",dir)
 quit()
