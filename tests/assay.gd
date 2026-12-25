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
 var w=g.society
 var s=g.state
 var silver=w.silver
 s.oil=5
 key(KEY_G);key(KEY_4);key(KEY_E)
 check(silver.tracking(),"reclaimed lamp shortcut")
 w.talk(silver.NAMES[0])
 g.climate.set_conditions(23.,0)
 w.talk(silver.NAMES[1])
 check(s.mint==1,"porter sleeping")
 g.climate.set_conditions(8.,0)
 w.talk(silver.NAMES[1]);w.talk(silver.NAMES[2])
 key(KEY_1);key(KEY_2)
 var die=s.die
 await boot()
 w=g.society;s=g.state;silver=w.silver
 check(silver.tracking() and s.die==die and s.weighed and s.numbered,"persist assay")
 w.talk(silver.NAMES[2]);key(KEY_3);key(KEY_1+int(die/3));key(KEY_1+(die+1)%3)
 check(s.mint==2,"reject wrong number")
 for i in 9:
  s.die=i;s.mint=2
  w.talk(silver.NAMES[2]);key(KEY_1);key(KEY_2);key(KEY_3);key(KEY_1+int(i/3));key(KEY_1+i%3)
  check(s.mint==3,"weigh "+str(i))
 w.talk(silver.NAMES[3]);key(KEY_2)
 w.talk(silver.NAMES[4]);check(s.mint==4,"witness waits for night")
 g.climate.set_conditions(23.,0)
 w.talk(silver.NAMES[4]);s.coins=0
 w.talk(silver.NAMES[5]);key(KEY_1)
 check(s.mint==3,"no surety recovery")
 g.climate.set_conditions(10.,0)
 w.talk(silver.NAMES[3]);key(KEY_2)
 g.climate.set_conditions(22.,0)
 w.talk(silver.NAMES[4]);w.talk(silver.NAMES[5]);key(KEY_2)
 w.talk(silver.NAMES[6]);w.talk(silver.NAMES[6])
 check(s.coins==32 and s.mint==7 and not silver.tracking(),"sealed court reward once")
 quit(1 if failed else 0)
