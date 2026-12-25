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
 var t=c.brine
 var s=g.state
 s.merge({"stage":13,"charter":9,"bow":8,"realm":"Heliopolis","hearing":"boats","brine":3},true)
 c.sync()
 c.use(t.BOAT);c.choice(KEY_2)
 check(s.brine==3,"incomplete claim")
 var purse=s.coins
 for tag in t.CACHE:
  c.use(tag);c.use(tag)
 check(s.coins==purse+15,"single payout")
 c.use(t.BOAT);c.choice(KEY_2)
 check(s.ransom and not c.hostile(t.foes[t.TITHE]),"release without violence")
 c.use(t.CRANK);c.use(t.LOCKS[0])
 check(s.unlocked.is_empty(),"invalid load")
 c.use(t.LOCKS[1]);c.use(t.LOCKS[0])
 var porter=g.society.roll["Nim • porter"]
 c.shift(t.at(1,0,0))
 porter.turn=2;porter.fear=6.
 g.write_save()
 await boot()
 c=g.story;t=c.brine;s=g.state
 porter=g.society.roll["Nim • porter"]
 check(porter.turn==2 and porter.fear>0. and porter.duty=="Fleeing","flight interrupts route across reload")
 check(t.crews[4].visible and not t.crews[0].visible,"rescued cages clear")
 var ari=g.society.roll[t.BOAT]
 ari.hp=0;g.society.incident(ari)
 check(s.beds.has(ari.title) and g.society.talk(t.BOAT),"injured captain unavailable")
 g.society.open();g.society.choice(KEY_3)
 check(ari.hp==100 and not g.society.talk(t.BOAT) and porter.fear==0,"service restores captain and routes")
 check(s.brine==5 and s.unlocked==[1,0] and s.floats.size()==3,"reload rescue")
 c.use(t.LOCKS[2]);c.use(t.BOAT);c.choice(KEY_2)
 check(s.cargo=="safe" and not c.hostile(t.foes[t.BAILIFFS[0]]),"safe conduct")
 c.use(t.SPINDLE);c.choice(KEY_1)
 check(s.signal==0,"wrong signal")
 c.use(t.SPINDLE)
 for k in [KEY_2,KEY_3,KEY_1]:c.choice(k)
 c.shift(t.at(2,0,0))
 t.charge=.1;t.tick(.02)
 check(t.marker.visible,"storm warning")
 check(t.countdown.scale.x<.2,"closing warning")
 s.mute_flash=true
 g.you.dodge=.2;t.tick(.1)
 check(not t.bolt.visible,"no flash setting")
 s.mute_flash=false
 check(g.you.hp==100,"dodge storm")
 g.you.dodge=-1.;g.you.hp=10
 t.charge=.1;t.tick(.11)
 check(t.bolt.visible,"strike visible")
 check(g.you.hp==100 and c.pos.distance_to(s.camp)<.1 and s.brine==8,"storm death and refuge")
 t.foes[t.GALE].hp=0
 c.use(t.SEAL)
 c.shift(Vector3(650,0,0))
 check(c.goal()[0]=="Oss","ash hall inside")
 c.use(c.compact.SPEAKERS[2]);c.choice(KEY_1)
 check(c.goal()[0].begins_with("Leave"),"ash hall exit")
 purse=s.coins
 c.use(t.COURT);c.use(t.COURT)
 check(s.brine==11 and s.coins==purse+18 and s.salt_law=="wages","wage judgment once")
 quit(1 if failed else 0)
