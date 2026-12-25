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
 var t=w.roll.Sela
 var guard=w.roll["Lieutenant Vey"]
 var costumes={}
 for person in w.roll.values():
  var body=person.rig
  if body.rig.get_bone_count()==22:
   var kit=[]
   for child in body.rig.get_children():kit.append(child.name)
   if kit.has("FaceNoble") or kit.has("FaceTraveler") or kit.has("FaceMason"):
    for part in kit:
     if part.begins_with("Gear") and part!="GearNoble":check(false,"closed cap over full hair")
   costumes[str(kit)]=true
 print("Residents ",w.roll.size()," distinct mesh sets ",costumes.size())
 check(w.roll.size()==59 and costumes.size()>13,"wardrobe diversity")
 g.story.shift(t.home+Vector3(0,0,1.26))
 await frames(4)
 key(KEY_Z);await frames(41)
 check(t.hp==100 and not guard.angry,"default protection")
 key(KEY_G);key(KEY_1);key(KEY_Z)
 await frames(14)
 check(t.hp==100 and w.selected=="Sela","aimed wind-up")
 await frames(5)
 check(t.hp<100 and guard.angry and w.bill()==4 and g.story.price()==4,"witnessed blow and price")
 check(t.rig.state=="Flinch","visible skeletal recoil")
 var prev=t.body.position
 await frames(25)
 check(t.body.position.distance_to(prev)>.4 and t.fear>0,"flee")
 check(t.rig.state=="Flee","flight animation")
 var swing=false
 for frame in 115:
  await physics_frame
  if guard.rig.state=="Attack":swing=true
 check(swing,"weapon animation")
 check(g.you.hp<100,"watch closed and struck")
 key(KEY_G);key(KEY_3)
 check(not guard.angry and t.body.position==t.home and t.hp==100,"surrender and aid")
 g.story.shift(t.home+Vector3(0,0,1.32))
 await frames(4)
 t.hp=10
 key(KEY_G);key(KEY_1);key(KEY_Z);await frames(48)
 check(t.hp==0 and g.state.beds.has(t.title) and not g.state.dead.has(t.title),"temporary injury")
 check(t.rig.state=="Knockdown","skinned collapse")
 g.write_save()
 print("BEFORE ",w.bill(),w.armed,t.hp,g.state.beds,guard.angry)
 await boot()
 w=g.society;t=w.roll.Sela
 print("AFTER ",w.bill(),w.armed,t.hp,g.state.beds,w.roll["Lieutenant Vey"].angry)
 check(not w.armed and w.bill()==4 and t.hp==0 and w.roll["Lieutenant Vey"].angry,"new instance restores warrant and injury")
 g.state.coins=0
 key(KEY_G);key(KEY_2)
 check(w.bill()==4,"unpaid warrant")
 key(KEY_G);key(KEY_3);await frames(4)
 check(t.rig.recovering,"rise from care")
 check(t.hp==100 and t.body.collision_layer==2 and w.bill()==0 and g.target=="Sela","free recovery at quest contact")
 key(KEY_E)
 check(g.state.witch==1,"quest available")
 key(KEY_E)
 var porter=w.roll["Ada • porter"]
 var lighter=w.roll["Nox • lamplighter"]
 g.climate.set_conditions(23.,0);await frames(25)
 check(porter.duty=="Off duty" and lighter.duty=="Lighting the street","night shift")
 g.climate.set_conditions(8.,0);await frames(25)
 check(porter.duty=="Market shift" and lighter.duty=="Off duty","day shift")
 var alone=w.roll.Daro
 alone.body.position=Vector3(-80,1,70)
 alone.hp=0
 w.incident(alone)
 check(w.bill()==0,"no witness outside town")
 key(KEY_T);await frames(26)
 check(alone.hp==100 and not g.state.beds.has(alone.title),"natural recovery")
 g.state.coins=7
 w.incident(t)
 key(KEY_G);key(KEY_2)
 check(g.state.coins==3 and w.bill()==0 and g.story.price()==4,"payment clears pursuit but standing persists")
 guard=w.roll["Lieutenant Vey"]
 for number in 2:
  g.story.shift(Vector3(-10,.1,45))
  guard.body.position=Vector3(-10,.1,43)
  guard.body.velocity=Vector3.ZERO
  guard.body.rotation.y=0.
  guard.wait=0.;guard.angry=true;guard.attack=-1.;guard.counter=0.;guard.guard=false
  key(KEY_Z)
  await frames(10)
  check(guard.rig.state==["Guard","Dodge"][number],"watch response "+str(number))
  await frames(44)
  check(guard.hp==100,"defence denied damage")
 quit(failed)
