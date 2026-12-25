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
 var b=g.story.brine
 g.state.merge({"stage":13,"charter":9,"bow":8,"hearing":"boats","realm":"Heliopolis","bread":5},true)
 g.story.sync()
 var graphics=DisplayServer.get_name()!="headless"
 var dir=OS.get_environment("XDG_DATA_HOME")
 for name in [b.TITHE,b.GALE]:
  var f=b.foes[name]
  var hook=name==b.TITHE
  var tag="tide" if hook else "beacon"
  g.state.brine=4 if hook else 8
  for mode in ["hit","block","miss","roll","collapse"]:
   if graphics and mode!="hit":continue
   f.rig.recovery=0.;f.hp=500;f.wait=.32;f.attack=-1.;f.hurt=0.
   f.body.position=f.home;f.body.rotation.y=PI if graphics else 0.
   f.body.velocity=Vector3.ZERO
   b.charge=100.
   g.story.shift(f.home+Vector3(0,0,-1.59 if graphics else 1.59),PI if graphics else 0.)
   g.you.hp=100;g.you.energy=100
   g.touch_guard=mode=="block"
   g.climate.set_conditions(15.25,0)
   g.zoom=3.92;g.time=20;g.tilt=-.14
   var first=-1.
   var peak=0.
   var moved=false
   var samples=0
   for frame in 164:
    await physics_frame
    if mode=="miss" and not moved and f.attack>.27:
     g.you.body.position.x+=2.9
     moved=true
    if mode=="roll" and not moved and f.attack>f.rig.cue-.15:
     key(KEY_X);moved=true
    if mode=="collapse" and f.attack>.2:
     f.hp=0;f.attack=-1.
    if f.attack>=0:
     peak=maxf(peak,absf(f.attack-f.rig.player.current_animation_position/f.rig.player.current_animation_length))
    if g.you.hp<100 and first<0:first=f.rig.phase
    if graphics and mode=="hit" and f.attack>=[.29,f.rig.cue,.79,2.][samples]:
     root.get_texture().get_image().save_png(dir+"/"+tag+str(samples)+".png")
     samples+=1
    if frame>95 and f.attack<0:break
   if mode=="hit":
    print(tag," contact ",first," drift ",peak)
    check(first>=f.rig.cue and first<=f.rig.cue+.1 and g.you.hp==76 and peak<.025,tag+" one timed contact")
   else:check(g.you.hp==100,tag+" "+mode)
   if mode=="block":check(f.rig.interrupted and f.wait>0.,tag+" stagger and recovery")
   if mode=="collapse":check(f.rig.clip=="Death",tag+" terminal clip")
   g.touch_guard=false
 if graphics:
  g.state.brine=11;g.state.supply=8;g.state.vigil=5;g.state.shelter="Ash Weir"
  g.story.vigil.paint();g.story.until=0.;g.you.hp=100
  g.story.shift(Vector3(880,.04,13));g.tilt=-.24
  for j in 14:await process_frame
  root.get_texture().get_image().save_png(dir+"/vigil.png")
 quit(1 if failed else 0)
