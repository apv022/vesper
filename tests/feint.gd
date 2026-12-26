extends SceneTree
var g
var failures=0
func check(ok,label):
 if ok:print("PASS ",label)
 else:
  push_error(label)
  failures+=1

func _initialize():
 if not OS.get_user_data_dir().contains("/vesper-test-") or "--touch" not in OS.get_cmdline_user_args():
  quit(2)
  return
 change_scene_to_file("res://Vesper.tscn")
 for i in 4:await process_frame
 g=current_scene
 g.screen("")
 var b=g.story.brine
 g.state.merge({"stage":13,"charter":9,"bow":8,"mute_flash":true},true)
 g.story.sync()
 var ui=g.touch_ui
 for key in [b.TITHE,b.GALE,g.story.muster.CHAMPION]:
  var champion=key==g.story.muster.CHAMPION
  var hook=key!=b.GALE
  var f=g.story.muster.boss if champion else b.foes[key]
  g.state.muster=4 if champion else 0
  g.state.brine=11 if champion else 4 if hook else 8
  for mode in ["guard","sidestep"]:
   f.rig.recovery=0.;f.hp=500;f.wait=.25;f.attack=-1.;f.hurt=0.
   f.body.position=f.home;f.body.rotation.y=PI;f.body.velocity=Vector3.ZERO
   g.story.shift(f.home+Vector3(0,0,-1.59),PI)
   g.you.hp=100;g.you.energy=100
   b.charge=100.
   g.time=20.
   var held=false
   var seen=false
   var active=false
   var defended=false
   var moved=false
   var late=false
   var aimed=false
   var committed=0.
   var synced=true
   var signature="HookSweep" if hook else "BeaconThrust"
   for i in 170:
    await physics_frame
    var hud=g.hud.state
    if f.attack>.12 and not champion:
     if committed==0.:
      committed=f.swing_time
      f.hp=135
     var anim=f.rig.player
     if anim.current_animation==signature:
      var phase=anim.current_animation_position/anim.current_animation_length
      synced=synced and absf(phase-f.attack)<.025 and f.swing_time==committed
    if f.attack>0. and f.attack<f.rig.cue:
     if hud.warning==signature and hud.windup>=0. and hud.windup<1.:seen=true
     if g.duel_view>.8 and is_equal_approx(g.yaw,PI):aimed=true
     if mode=="guard" and not held and f.attack>.24:
      ui._layout()
      for item in ui.buttons:
       if item.id=="guard":
        ui._down(3,item.at)
        held=g.touch_guard
     elif mode=="sidestep" and not moved and f.attack>.23:
      g.touch_move=Vector3.RIGHT;g.touch_run=true
      moved=true
    if f.attack>=f.rig.cue and f.rig.contact_open():
     active=true
     if hud.windup!=1. or hud.warning!=signature:late=true
    if held and f.rig.interrupted and f.attack<0:
     defended=hud.warning=="" and f.rig.spent and f.rig.recovery>0.
     ui._up(3,Vector2.ZERO,false)
     break
    if f.attack>f.rig.cue+.14:break
   if not champion:check(synced and committed>1.3,key+" keeps committed timing across rage threshold")
   check(seen and aimed,key+" "+mode+" visible before contact, aim retained")
   check(g.you.hp==100 and not b.bolt.visible,key+" "+mode+" no damage or bolt")
   if mode=="guard":check(held and defended,key+" touch guard clears warning")
   else:check(active and not late and g.hud.state.warning=="",key+" retains warning until miss")
   ui._reset()
   g.touch_move=Vector3.ZERO;g.touch_run=false
 # An ordinary earlier entry in the actor list must not mask a live attack.
 g.state.muster=0
 g.state.stage=1
 var enemies=[]
 for f in g.cast:
  if f.role=="Homunculus" and not f.has("brine") and g.story.hostile(f):enemies.append(f)
 var a=enemies[0]
 var z=enemies[1]
 a.body.position=g.you.body.position+Vector3.RIGHT
 z.body.position=g.you.body.position+Vector3.LEFT*2.
 a.attack=.18;z.attack=.39
 a.swing_time=1.35;z.swing_time=1.35
 g.focus()
 check(is_equal_approx(g.hud.state.windup,.39/.43) and g.hud.state.warning=="","earliest ordinary attack wins")
 quit(1 if failures else 0)
