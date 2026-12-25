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
 s.merge({"stage":13,"charter":9,"bow":8,"brine":11,"hearing":"boats","realm":"Heliopolis","verdict":"publish","shelter":"Ash Weir","water":"reed","supply":8,"water_law":"care","vigil":8,"levy":10,"muster":1,"coins":1,"bread":0},true)
 c.sync()
 var m=c.muster
 for t in [m.MILL,m.JUDGE]:
  c.use(t);c.choice(KEY_1)
  check(s.mandates[m.OATHS.find(t)]=="","insufficient provisions at "+t)
  c.use(t);c.choice(KEY_2)
 check(s.standing["Ford guild"]==-2 and s.standing["Weir guild"]==-2,"coercion remembered")
 c.use(m.ARI);c.choice(KEY_1)
 c.use(m.BEACON);c.choice(KEY_2);c.choice(KEY_3)
 check(s.drums==0,"reset mistaken call")
 c.use(m.BEACON);c.choice(KEY_2);c.choice(KEY_1);c.choice(KEY_3)
 c.shift(c.brine.at(5,0,-8),PI)
 c.use(m.SUMMONS)
 check(m.hostile() and m.boss.body.visible,"forced battle")
 m.boss.hp=700;m.tick(1.6)
 check(m.boss.hp==736,"two tethers")
 c.use(m.STAKES[0]);m.tick(1.6)
 check(m.boss.hp==754,"one tether")
 g.write_save();await boot()
 c=g.story;s=g.state;m=c.muster
 check(m.hostile() and not m.tethers[0].visible and m.tethers[1].visible,"reload during siege")
 c.use(m.STAKES[1]);m.boss.hp=700;m.tick(1.6)
 check(m.boss.hp==700,"repairs halted")
 m.boss.hp=0;m.tick(.01)
 for t in [m.PARLEY,m.REGENT,m.PIPER]:
  c.use(t);c.choice(KEY_1)
 check(s.fare and s.trial=="trial" and s.constitution=="assembly","fleet, trial and shared rule")
 c.use(m.CHAIR)
 var meals=s.bread
 await boot()
 c=g.story;s=g.state;m=c.muster
 c.use(m.CHAIR)
 check(s.bread==meals,"no double claim")
 g.climate.set_conditions(12,0,s.reward_day+1)
 c.use(m.CHAIR)
 check(s.bread==meals+2,"next day meal")
 quit(1 if failed else 0)
