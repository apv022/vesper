extends SceneTree
var g
var failed=0
func key(k):
 var ev=InputEventKey.new()
 ev.keycode=k;ev.pressed=true;g._input(ev)
func check(ok,label):
 if ok:print("PASS ",label)
 else:failed+=1;push_error(label)

func _initialize():
 if not OS.get_user_data_dir().contains("/vesper-test-"):
  quit(2)
  return
 change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
 await process_frame
 await process_frame
 g=current_scene
 var w=g.society
 var school=w.school
 var wallet=g.state.coins
 for index in [0,1,2,3,0,2,3]:
  var f=w.roll[w.PEOPLE[index][3]+" • watch"]
  g.story.shift(f.body.position+Vector3(0,.05,.85))
  for frame in 6:await physics_frame
  check(g.target==f.title,"approach "+f.title)
  if g.target!=f.title:quit(1);return
  key(KEY_E);key(KEY_1)
  check(school.rival==f.title,"consent")
  if index==2 and g.state.seals.size()==4:
   key(KEY_R);check(school.rival=="","retreat")
   continue
  var lose=index==3 and g.state.seals.size()==4
  var end=g.time+18.
  while school.rival!="" and g.time<end:
   var step=school.STEPS[index][school.mark]
   var delta=f.body.position-g.you.body.position
   delta.y=0
   g.touch_guard=step=="Block" and not lose
   g.touch_move=Vector3.ZERO
   if not lose:
    if delta.length()>1.39:g.touch_move=delta.normalized()
    elif step=="Strike" and g.you.attack<0:key(KEY_Z)
    if step=="Roll" and f.attack>.29 and f.attack<.43:
     g.touch_move=Vector3.BACK
     key(KEY_X)
   await physics_frame
  g.touch_guard=false;g.touch_move=Vector3.ZERO
  print("result ",g.toast," mark ",school.mark," touches ",school.points)
  check(school.rival=="" and index in g.state.seals and (not lose or school.points==3),"result "+str(index))
  check(g.you.hp==100 and f.hp==100 and w.bill()==0,"blunted weapons")
  for frame in 60:await physics_frame
 check(g.state.coins==wallet+32,"four purses only")
 quit(failed)
