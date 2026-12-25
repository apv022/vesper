extends SceneTree
var g
var failed=0
func check(value,label):
 if value:print("PASS ",label)
 else:
  failed+=1
  push_error(label)
func key(k):
 var ev=InputEventKey.new()
 ev.keycode=k;ev.pressed=true
 g._input(ev)
func frames(n):
 for i in n:await physics_frame
func boot():
 change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
 await process_frame
 await process_frame
 g=current_scene
 await frames(24)
func _initialize():
 if not OS.get_user_data_dir().contains("/vesper-test-"):
  quit(2)
  return
 await boot()
 g.state.merge({"stage":13,"charter":9,"bow":8,"brine":11,"hearing":"boats","realm":"Heliopolis","coins":40,"bread":7,"verdict":"publish"},true)
 g.story.sync()
 var v=g.story.convoy
 var west="west" in OS.get_cmdline_user_args()
 g.story.shift(g.story.points[v.POSTS[0]]+Vector3(0,0,1))
 await frames(3)
 check(g.target==v.POSTS[0],"shroud focus")
 key(KEY_E);key(KEY_2 if west else KEY_1);key(KEY_E)
 check(g.state.exodus==(2 if west else 1),"crew sets out")
 var saved=false
 var waited=false
 var elapsed=0.
 var leg=1
 while elapsed<220:
  await physics_frame
  elapsed+=1./60
  var s=g.state
  var at=g.you.body.position
  var d=v.ground(s.column).distance_to(at)
  if leg!=s.leg:
   leg=s.leg
   print("LEG ",leg," t ",elapsed)
  if not waited and d>12.:
   var hold=s.column
   g.touch_move=Vector3.ZERO
   await frames(80)
   check(hold==s.column,"wait for player")
   waited=true
  if leg==2 and not saved:
   g.write_save()
   var hold=s.column
   await boot()
   v=g.story.convoy
   check(g.state.column.distance_to(hold)<2 and g.state.leg==2,"reload position")
   saved=true
   continue
  if g.panel!="":key(KEY_E)
  if west and g.target=="Settle the toll":
   key(KEY_E);key(KEY_1);key(KEY_E)
   continue
  if leg==6 and g.target==v.POSTS[s.exodus]:
   key(KEY_E)
   break
  var dest=v.ground(v.road[leg]) if leg<6 else g.story.points[v.POSTS[s.exodus]]
  if waited and leg<6 and d>5.:dest=v.ground(s.column)
  var f=v.threat()
  if f and not west and at.distance_to(f.body.position)<15.:
   dest=f.body.position
   if at.distance_to(dest)<1.93:
    if g.you.hp<40:key(KEY_F)
    key(KEY_Z)
    g.touch_move=Vector3.ZERO
    continue
  if west and g.story.points.has("Settle the toll"):dest=v.ground(s.column)
  var dir=dest-at;dir.y=0
  g.touch_run=true
  g.touch_move=dir.normalized().rotated(Vector3.UP,-g.yaw)
 print("END ",elapsed," ",g.state.column," ",g.you.body.position," ",g.target," ",g.state.tribute)
 check(g.state.shelter==("Ash Weir" if west else "Saffron Ford"),"signed")
 check(g.state.tribute==[2,3] if west else v.foes[0].hp<=0 and v.foes[1].hp<=0,"toll resolved")
 check(saved and waited,"route coverage")
 quit(1 if failed else 0)
