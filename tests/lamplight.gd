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
 var c=g.story
 var s=g.state
 s.merge({"stage":13,"charter":9,"bow":8,"brine":11,"hearing":"boats","realm":"Heliopolis","verdict":"publish","shelter":"Ash Weir","water":"reed","supply":8,"water_law":"care","coins":19},true)
 c.sync()
 var v=c.vigil
 var w=g.society
 c.use(v.INK);c.use(v.LENDER);c.choice(KEY_1)
 check(s.vigil==2 and s.guise,"borrow badge")
 g.climate.set_conditions(22,0)
 w.talk(v.CLERK)
 check(s.vigil==2,"day clerk closed")
 g.climate.set_conditions(14,0)
 s.charges["Ford guild"]=4
 w.talk(v.CLERK)
 check(s.vigil==2,"debt delays testimony")
 w.open();w.choice(KEY_2)
 w.talk(v.CLERK)
 check(s.vigil==3,"settle at the watch")
 w.talk(v.PORTER)
 check(s.vigil==3,"night worker closed")
 var f=w.roll[v.PORTER]
 f.hp=0;w.incident(f)
 check(absf(s.beds[f.title]-w.now()-3)<.01,"three-hour care")
 w.open();w.choice(KEY_3)
 w.talk(v.PORTER)
 check(s.vigil==4,"night worker recovered")
 c.use(v.ROOM)
 s.sweep=0.
 c.shift(v.p(0,10))
 for i in 5:v.tick(.02)
 check(s.alarms==0,"short exposure")
 for i in 32:
  c.shift(v.beams[0].position)
  v.tick(.02)
 check(s.alarms==1 and not v.hostile(),"badge saves one exposure")
 c.shift(v.p(3,21));g.write_save()
 await boot()
 c=g.story;s=g.state;v=c.vigil
 check(s.guise and s.alarms==1 and c.pos.x>843,"reload badge and room")
 for i in 35:
  c.shift(v.beams[0].position)
  v.tick(.02)
 check(v.hostile() and c.hostile(v.guards[1]),"second exposure wakes both binders")
 for label in v.SHELVES:c.use(label);c.use(label)
 c.use(v.TABLE)
 check(s.proof.size()==3 and g.menu!="imprint","press held until room is clear")
 for guard in v.guards:guard.hp=0
 c.use(v.TABLE);c.choice(KEY_1)
 check(s.press==0,"bad order")
 c.use(v.TABLE)
 for digit in [KEY_2,KEY_3,KEY_1]:c.choice(digit)
 c.use(v.INK);c.choice(KEY_1)
 check(s.vigil==6,"insufficient funds")
 s.coins=20
 c.use(v.INK);c.choice(KEY_1);c.use(v.FINAL)
 check(s.vigil==8 and s.coins==0 and s.names_law=="public","published names and exact price")
 quit(1 if failed else 0)
