extends SceneTree
var g
var failures=0
func check(ok,label):
 if not ok:
  failures+=1
  push_error(label)
 else:print("PASS ",label)

func _initialize():
 if not OS.get_user_data_dir().contains("/vesper-test-"):
  quit(2)
  return
 change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
 await process_frame
 await process_frame
 g=current_scene
 var c=g.story
 var w=c.compact
 var s=g.state
 s.traveller=true
 s.stage=13;s.realm="Heliopolis";s.hearing="boats";s.fare=true
 c.sync()
 c.use(w.IVEN)
 check(s.charter==1 and c.crowned() and s.fare,"returning monarch")
 check(g.you.base_model.visible and not g.you.plate.model.visible,"cloak restore hides armour")
 c.items();c.choice(KEY_1)
 check(not g.you.base_model.visible and g.you.plate.model.visible,"plate hides cloak and old circlet")
 for t in w.BELLS:
  c.use(t);c.use(t)
 check(s.bells.size()==3 and s.coins==22,"bell rewards once")
 c.use(w.SPEAKERS[0]);c.use(w.POSTS[0]);c.use(w.SPEAKERS[1]);c.choice(KEY_1)
 check(s.tune==0 and s.charter==3,"wrong tune")
 c.use(w.SPEAKERS[1]);c.choice(KEY_2);c.choice(KEY_3)
 g.write_save()
 s.tune=0
 g.restore();c.sync();s=g.state
 check(s.tune==2 and s.bells.size()==3,"partial tune reload")
 c.use(w.SPEAKERS[1]);c.choice(KEY_1);c.use(w.POSTS[2])
 check(s.released and not c.hostile(c.people[w.WARDEN]),"bloodless watch")
 c.use(w.SPEAKERS[2]);c.use(w.POSTS[1]);c.choice(KEY_2)
 c.use(w.SPEAKERS[2]);c.use(w.SPEAKERS[0]);c.use(w.IVEN)
 check(s.water=="reed" and s.draught and w.streams[1].visible and s.charter==9 and s.hearing=="boats","reed judgment and original decree")
 var b=c.inquiry
 c.use(b.PIPER);c.use(b.DARO)
 c.use(b.ARCHIVE);c.use(b.ARCHIVE)
 check(s.bow==2 and s.ink_lens and not s.glass_lens,"either lens first without duplicate credit")
 c.use(b.GLASS);c.use(b.SHUTTER);c.choice(KEY_3)
 check(s.bow==3,"wrong shutter hour")
 c.use(b.SHUTTER);c.choice(KEY_2);c.use(b.READER);c.choice(KEY_2)
 check(s.safe_passage and not c.hostile(c.people[b.HOUNDS[0]]),"counterseal")
 c.use(b.MOTH);c.use(b.ORRA);c.use(b.PIPER);c.choice(KEY_1)
 check(s.verdict=="publish" and s.smith and b.chair.visible,"publish testimony")
 var market=c.markets
 for i in 7:
  c.use(market.MERCHANTS[market.DEST[i]])
  if i<6:
   c.choice(KEY_1)
   check(s.parcel==i+1 and market.tracking(),"market leg "+str(i))
   c.items();c.choice(KEY_2)
   check(not market.tracking(),"switch to crown")
 var balance=s.coins
 c.use(market.MERCHANTS[0])
 check(s.parcel==7 and balance==s.coins,"market payout once")
 var f=c.people["Flood"]
 s.charter=5
 c.camp(Vector3(-300,.05,104))
 c.shift(f.home+Vector3(0,0,-1))
 f.body.rotation.y=PI
 g.you.hp=1
 g.contact(f)
 check(g.you.hp==100 and g.you.body.position==s.camp and s.charter==5,"fatal damage and recovery")
 s.stage=10;s.ledger=true;s.secret=true
 c.use("Ysabet • Black Queen");c.choice(KEY_2)
 check(s.spared and s.stage==11,"court evidence")
 for i in 5:await process_frame
 quit(failures)
