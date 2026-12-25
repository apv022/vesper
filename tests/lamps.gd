extends SceneTree
var g
var failed=0
func check(pass_test,label):
 if pass_test:print("PASS ",label)
 else:failed+=1;push_error(label)
func key(k):
 var ev=InputEventKey.new()
 ev.pressed=true;ev.keycode=k
 g._input(ev)
func _initialize():
 if not OS.get_user_data_dir().contains("/vesper-test-"):
  quit(2)
  return
 change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
 await process_frame
 await process_frame
 g=current_scene
 key(KEY_G);key(KEY_4);key(KEY_E)
 var n=g.society.night
 var s=g.state
 check(n.tracking() and g.goal()[0]=="Nox","night book compass")
 for i in 5:
  var actor=g.society.roll[n.NAMES[i]]
  g.story.shift(actor.body.position+Vector3(0,.05,.87))
  for frame in 5:await physics_frame
  if i==0:
   key(KEY_E);check(g.panel.contains("night shift") and s.oil==0,"day lock");key(KEY_E)
  g.climate.set_conditions(21.,0)
  check(g.target==actor.title,actor.title)
  key(KEY_E)
  if i==0:key(KEY_1)
  if i<4:
   check(s.oil==i+1 and g.goal()[0]==n.NAMES[i+1].get_slice(" •",0),"entry "+str(i))
   key(KEY_E)
  else:
   var coins=s.coins
   var old=s.duplicate(true)
   key(KEY_1)
   check(s.coins==coins+24 and s.oil==5 and g.story.price()==1,"watch result")
   key(KEY_E);key(KEY_E)
   check(s.coins==coins+24,"cannot collect twice")
   key(KEY_E);g.state=old
   key(KEY_E);key(KEY_2);key(KEY_E)
   g.you.hp=15
   key(KEY_G);key(KEY_3)
   check(old.oil==5 and g.you.hp==100 and old.coins==coins and old.standing["Ford guild"]==2,"bedside lamps")
 quit(failed)
