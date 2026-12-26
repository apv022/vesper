extends SceneTree
# Fresh Hall slot, standard player camera, actual archive and dialogue targets.
# Run with an isolated XDG_DATA_HOME=/tmp/vesper-test-XXXX, --fixed-fps 24 and -- --touch.
func accept():
 for down in [true,false]:
  var e=InputEventKey.new()
  e.keycode=KEY_ENTER
  e.pressed=down
  root.push_input(e,true)
func _initialize():
 if not OS.get_user_data_dir().contains("/vesper-test-") or DisplayServer.get_name()=="headless":
  quit(2)
  return
 seed(137)
 change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
 for i in 4:await process_frame
 var hall=current_scene.get_node("Interface/Menu")
 if hall.latest!=-1 or hall.page!="title":
  quit(2)
  return
 accept()
 await process_frame
 var start=Time.get_ticks_usec()
 accept()
 for i in 12:
  await process_frame
  if hall.page=="play":break
 if hall.page!="play" or hall.archive.slot!=1:
  quit(1)
  return
 var g=hall.game
 print("Load ms ",(Time.get_ticks_usec()-start)/1000.)
 g.climate.set_conditions(16.,0)
 g.time=8
 g.story.shift(Vector3(-120,.1,120),PI)
 await photograph("approach")
 g.story.shift(Vector3(-120,.1,129),PI)
 if not await activate(g,"Archive of Thoth"):return
 await photograph("entrance")
 g.story.shift(Vector3(451,.1,0))
 await photograph("keeper")
 if not await activate(g,"Nefra • keeper of ink"):return
 if g.panel=="":
  quit(1)
  return
 await photograph("ink")
 g.screen("")
 g.story.shift(Vector3(450,.1,2),PI)
 await photograph("exit")
 g.story.shift(Vector3(450,.1,5),PI)
 if not await activate(g,"Leave the archive"):return
 quit(0 if g.you.body.position.distance_to(Vector3(-120,.1,127.65))<.2 else 1)

func activate(g,label):
 for i in 6:await process_frame
 if g.target!=label:
  push_error("Expected "+label+" found "+str(g.target))
  quit(1)
  return false
 g.interact()
 print("PASS ",label)
 return true

func photograph(label):
 for i in 9:await process_frame
 var t=[]
 for i in 24 if label=="entrance" else 2:
  var start=Time.get_ticks_usec()
  await process_frame
  t.append((Time.get_ticks_usec()-start)*.001)
 t.sort()
 print(label," median ms ",(t[t.size()/2-1]+t[t.size()/2])*.5," calls ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," primitives ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
 if root.get_texture().get_image().save_png(OS.get_environment("XDG_DATA_HOME")+"/"+label+".png")!=OK:
  quit(1)
