extends SceneTree
var ui
var failures=0
func check(ok,name):
 if not ok:
  failures+=1
  push_error(name)
 else:print("PASS ",name)
func tap(id):
 ui._layout()
 for item in ui.buttons:
  if item.id==id:
   ui._down(1,item.at)
   ui._up(1,item.at,false)
   return
 check(false,"Missing touch button "+id)
func _initialize():
 if not OS.get_user_data_dir().contains("/vesper-test-") or "--touch" not in OS.get_cmdline_user_args():
  quit(2)
  return
 change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
 await process_frame
 await process_frame
 var g=current_scene
 var c=g.story
 var s=g.state
 ui=g.touch_ui
 s.stage=13;s.charter=3
 c.use(c.compact.SPEAKERS[1])
 tap("opt2");tap("opt3");tap("opt1")
 check(s.charter==4,"foundry sequence")
 tap("continue")
 s.charter=6;c.use(c.compact.POSTS[1]);tap("opt1")
 check(s.water=="mill" and s.charter==7,"mill decree")
 tap("continue")
 s.charter=8;c.use(c.compact.IVEN)
 tap("confirm");tap("confirm");tap("opt2")
 check(c.crowned() and s.hearing=="bread","coronation and first decree")
 tap("continue")
 s.bow=3;c.use(c.inquiry.SHUTTER);tap("opt2");tap("continue")
 c.use(c.inquiry.READER);tap("opt2")
 check(s.bow==5 and s.safe_passage,"shutter and counterseal")
 tap("continue")
 tap("more");tap("watch");tap("opt4");tap("continue")
 check(g.society.night.tracking(),"watch inquiry")
 tap("more");tap("watch");tap("opt1")
 check(g.society.armed,"deliberate attack mode")
 tap("more");tap("watch");tap("opt3")
 check(not g.society.armed,"serve time")
 ui._down(3,ui.center)
 ui._steer(ui.center+Vector2(80,0))
 ui._steer(ui.center+Vector2(69,0))
 check(g.touch_run,"run hysteresis")
 ui._up(3,ui.center,false)
 check(not g.touch_run and g.touch_move==Vector3.ZERO,"release")
 s.bow=8;s.brine=3;s.floats=c.brine.CACHE.duplicate()
 c.use(c.brine.BOAT);tap("opt2");tap("continue")
 check(s.ransom and s.brine==4,"salvage claim")
 s.brine=6;c.use(c.brine.BOAT);tap("opt2");tap("continue")
 c.use(c.brine.SPINDLE);tap("opt2");tap("opt3");tap("opt1");tap("continue")
 check(s.brine==8 and s.cargo=="safe","ship and pennants")
 s.brine=9;c.use(c.compact.SPEAKERS[2]);tap("opt1");tap("continue")
 c.use(c.brine.COURT);tap("continue")
 c.use(c.convoy.POSTS[0]);tap("opt2");tap("continue")
 check(s.salt_law=="wages" and s.exodus==2,"wages and asylum")
 quit(failures)
