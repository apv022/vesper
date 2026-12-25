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
 g.state.merge({"stage":13,"charter":9,"bow":8,"brine":11,"hearing":"boats","realm":"Heliopolis","verdict":"publish","shelter":"Ash Weir","water":"reed"},true)
 var c=g.story
 var r=c.reign
 var s=g.state
 c.sync()
 c.use(r.REPORT)
 c.use(r.WELLS[1]);c.use(r.WELLS[1]);c.use(r.WELLS[0])
 check(s.cups.size()==2 and s.supply==1,"duplicate cups")
 c.use(r.WELLS[2]);c.use(r.GLASS);c.choice(KEY_1)
 check(s.supply==2 and s.assay==0 and c.goal()[0]=="Orchard workshop","broken trial")
 c.use(r.GLASS)
 for keycode in [KEY_2,KEY_3,KEY_1]:c.choice(keycode)
 c.use(r.GUIDE)
 for t in r.TRACES:c.use(t)
 c.use(r.BASIN)
 check(c.goal()[0]==r.HATCH and c.pos.x==780,"enter below Choir")
 c.use(r.HATCH);c.choice(KEY_1)
 check(s.truce and not c.hostile(r.vault.boss),"peaceful dissolution")
 c.use(r.HANDS[1])
 for i in 4:c.use(r.HANDS[0])
 check(s.bleed==[0,0],"wheel spill")
 c.use(r.HANDS[0]);c.use(r.HANDS[1]);g.write_save()
 await boot()
 c=g.story;r=c.reign;s=g.state
 check(s.bleed==[1,1] and s.truce and c.pos.x>735,"loaded valve positions and truce")
 c.use(r.HANDS[0]);c.use(r.HANDS[0]);c.use(r.HANDS[1])
 check(s.bleed==[3,2] and s.supply==6 and r.vault.bars.position.y>6,"reversed levels and gate")
 c.use(r.CORE)
 check(s.supply==7 and c.goal()[0]==r.EXIT and r.vault.boss.hp>0,"skip keeper and leave")
 c.use(r.EXIT);c.use(r.REPORT);c.choice(KEY_1)
 check(s.water_law=="grain" and c.price()==1,"grain law")
 s.supply=6;s.truce=false
 var v=r.vault
 v.boss.hp=286
 c.shift(v.p(0,-9));v.clock=.12;v.tick(.1)
 check(v.lanes[0].visible and v.lanes[1].visible,"cross surge")
 g.you.hp=8;v.tick(.04)
 check(g.you.hp==100 and c.pos.distance_to(s.camp)<.1,"surge recovery")
 quit(1 if failed else 0)
