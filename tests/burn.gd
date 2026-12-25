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
 s.merge({"stage":13,"charter":9,"bow":8,"brine":11,"hearing":"boats","realm":"Heliopolis","verdict":"publish","shelter":"Ash Weir","water":"reed","supply":8,"water_law":"care","vigil":8,"levy":3},true)
 c.sync()
 var b=c.embers
 c.shift(c.pt(120,18))
 c.use(b.SMITH)
 await frames(30)
 check(s.heat==30,"paused in the briefing")
 g.screen("")
 c.use(b.FIRES[1])
 check(s.rescued.is_empty(),"empty bucket")
 c.use(b.PUMP);c.use(b.FIRES[0]);c.use(b.PUMP)
 g.write_save()
 await boot()
 c=g.story;b=c.embers;s=g.state
 check(s.bucket and s.rescued==[0] and not b.sparks[0].visible,"reload rescue")
 s.heat=.05;await frames(9)
 check(s.levy==4 and s.heat==0,"late second rescue still possible")
 c.use(b.FIRES[2])
 check(s.loss==1 and s.levy==5 and s.draught,"lost payroll")
 c.use(b.SMITH)
 c.shift(c.pt(120,18))
 b.tick(.05)
 var a=s.trail
 c.shift(c.pt(70,18))
 b.tick(.05)
 check(a==s.trail and not s.alert,"courier waits out of range")
 for i in 12:
  c.shift(b.ground(s.trail))
  b.tick(.10)
 check(s.alert,"courier detects pursuit")
 s.levy=7
 c.use(b.RUNNER)
 check(g.menu!="edda","ambush prevents confession")
 for guard in b.hunters:guard.hp=0
 c.use(b.RUNNER);c.choice(KEY_1)
 check(s.testimony=="confession" and s.levy==8,"record confession")
 quit(1 if failed else 0)
