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
 change_scene_to_file("res://Vesper.tscn")
 await process_frame
 await process_frame
 g=current_scene
 await frames(24)
func _initialize():
 if not OS.get_user_data_dir().contains("/vesper-test-"):
  quit(2)
  return
 await boot()
 for ruling in [KEY_1,KEY_2]:
  var c=g.story
  var s=g.state
  s.erase("cubit")
  s.erase("river_order")
  s.merge({"stage":13,"charter":9,"bow":8,"brine":11,"hearing":"bread","realm":"Heliopolis","verdict":"publish","shelter":"Ash Weir","water":"reed","supply":8,"water_law":"care","vigil":8,"levy":10,"muster":8,"constitution":"assembly" if ruling==KEY_1 else "seal","coins":1,"bread":0,"fare":false,"reward_day":-1},true)
  c.sync()
  var sites=c.cubit.SITES
  c.use(c.muster.CHAIR)
  check(c.goal()[0]==sites[0],"petition")
  c.use(sites[0]);key(KEY_2);key(KEY_1)
  check(c.blessing()=="Tide" and s.cubit==0,"prayer during case")
  for i in ([0,2,1,3] if ruling==KEY_1 else [0,1,2,3]):
   var t=sites[i]
   var a=[0.,PI*.5,PI,0.][i]
   c.shift(c.points[t]+Vector3.BACK.rotated(Vector3.UP,a)*1.36,a)
   await frames(2)
   check(c.focus_at(g.you.body.position,null,2.03)==t,"reach "+t)
   c.use(t);key(KEY_1)
   if i==0:
    await boot()
    c=g.story;s=g.state
    check(s.cubit==1,"reload ink")
  check(g.menu=="measure","stone")
  key(KEY_3)
  check(s.cubit==7,"retry")
  c.use(sites[3]);key(KEY_1);key(KEY_2)
  check(s.cubit==15 and c.goal()[0]==c.muster.CHAIR,"return")
  c.use(c.muster.CHAIR);key(ruling)
  await boot()
  c=g.story;s=g.state
  check(not c.cubit.open(s) and s.fare==(ruling==KEY_2),"settled")
  var b=s.bread
  var cash=s.coins
  g.climate.set_conditions(12,0,s.reward_day+1)
  c.use(c.muster.CHAIR);c.use(c.muster.CHAIR)
  check(s.coins==cash and s.bread==b+(3 if ruling==KEY_1 else 0),"next day and duplicate")
  if ruling==KEY_2:
   s.draught=false
   g.sail()
   check(s.draught,"ferry clinic")
   s.draught=false
   g.sail()
   check(not s.draught,"one draught daily")
   g.climate.set_conditions(12,0,s.clinic_day+1)
   g.sail()
   check(s.draught,"clinic reopens")
 quit(int(failed>0))
