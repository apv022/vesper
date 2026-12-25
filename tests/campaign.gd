extends SceneTree
# Walk the actual main scene using the analog controller and gameplay keys.
# A step is [x,z, optional focus label, optional key sequence].
var g
var step=0
func deliveries():
 # Start at the musicians and walk the three trade roads in both circuits.
 route.append_array([[0,18],[-10,18],[-10,105],[-34,113],[-102,113],[-120,120],[-120,92],[-133,63],[-193,81],[-249,58],[-300,104]])
 for circuit in 2:
  route.append_array([
   [-304,103,"Rin • seed seller",[KEY_1]],[-300,104],[-396,122],[-471,88],[-573,46],[-644,116],[-748,85],
   [-752,84,"Yali • dyer",[KEY_1]],[-748,85],[-707,-25],[-660,-111],[-613,-70],[-522,-108],
   [-526,-109,"Toll • chandler",[KEY_1]],[-522,-108],[-404,-65],[-300,-34],[-334,40],[-300,104]
  ])
 route.append([-304,103,"Rin • seed seller"])

var route=[
 [-1,15,"Lieutenant Vey"],[1,15,"Sela"],[0,18],[15,18],[16,8,"Catch the toad"],[15,18],[3,18],[3,15,"Sela"],[3,18],[15,18],
 [15,14,"Olin",[KEY_1]],[47,13.5,"Daro"],[47,15,"Olin"],[15,18],[0,18],[-1,15,"Lieutenant Vey"],
 [-10,18],[-10,33],[-10,105],[-12,105,"Ada • beekeeper"],[-10,114,"Hart’s Rest inn"],
 [401,0,"Ilan • innkeeper"],[400,5,"Leave the inn"],
 [-10,105],[-34,113],[-102,113],[-117,120,"Sen • reed cutter"],[-120,129,"Archive of Thoth"],
 [451,0,"Nefra • keeper of ink",[KEY_1]],[450,5,"Leave the archive"],
 [-120,120],[-120,92],[-133,63],[-155,40],[-155,10],[-155,4,"Read the conquest stele"],
 [-155,10],[-129,6],[-120,-27],[-125,-58],[-112,-75],[-80,-91],[-25,-92],[-25,-101],
 [-27,-103,"I   •   Dawn mirror"],[-25,-105],[-25,-108],[-23,-108,"II   •   Zenith mirror",[KEY_E]],
 [-25,-110],[-25,-114],[-27,-114,"III   •   Dusk mirror",[KEY_E,KEY_E]],[-25,-115,"Draw the sun"],
 [-25,-92],[83,-92],[100,-55],[120,18],[120,27,"Orchard workshop"],[501,0,"Teren • glassblower"],
 [500,-1,"Polish the glass"],[500,5,"Leave the workshop"],[120,18],[70,18],[47,18],[15,18],[0,18],[0,-25,"Palace doors"],
 [300,-4],[283,-4,"Meret • Fire Witch"],[281,-5,"The furnace",[KEY_4,KEY_2,KEY_1,KEY_3]],
 [300,-4],[300,-9,"Ysabet • Black Queen",[KEY_1]],[302,-13,"Iven • Crimson King"],
 [300,21,"Leave the palace"],[1,-16,"Iven • Crimson King"],[0,18],[-10,18],[-10,105],[-12,105,"Ada • beekeeper"],
 [-34,113],[-102,113],[-120,120],[-120,92],[-133,63],[-193,81],[-249,58],[-300,104],
 [-300,113,"The Measure"],[550,0,"Tala • miller"],[550,5,"Leave The Measure"],
 [-300,104],[-334,40],[-300,-35,"The kiln register"],[-302,-36],[-404,-65],[-522,-108],
 [-522,-99,"Choir loft"],[600,0,"Nim • bell founder",[KEY_2,KEY_3,KEY_1]],[600,5,"Leave Choir loft"],
 [-522,-108],[-613,-70],[-658.5,-114,"The watch fire"],[-707,-25],[-748,85],[-748,94,"Council of Ash"],
 [650,0,"Oss • lock keeper"],[650,5,"Leave Council of Ash"],[-748,85],[-644,116],[-574,44,"The brass sluice",[KEY_1]],
 [-471,88],[-396,122],[-300,104],[-300,113,"The Measure"],[550,0,"Tala • miller"],[550,5,"Leave The Measure"],
 [-300,104],[-249,58],[-193,81],[-133,63],[-120,92],[-120,120],[-102,113],[-34,113],[-10,105],[-10,18],[0,18],
 [1,-16,"Iven • Crimson King",[KEY_E,KEY_E,KEY_2]],
 [-2,-7,"The Purple Piper"],[0,18],[47,18],[47,13,"Daro"],[70,18],[120,18],[120,27,"Orchard workshop"],
 [501,0,"Teren • glassblower"],[500,5,"Leave the workshop"],[120,18],[127,18],[127,62],[93,87],[55,105],[-10,105],
 [-34,113],[-102,113],[-120,120],[-120,129,"Archive of Thoth"],[451,0,"Nefra • keeper of ink"],[450,5,"Leave the archive"],
 [-120,120],[-120,92],[-133,63],[-155,40],[-155,10],[-129,6],[-120,-27],[-125,-58],[-112,-75],
 [-117,-80,"The mountain shutter",[KEY_2]],[-112,-75],[-125,-58],[-120,-27],[-129,6],
 [-151,7,"The buried negative",[KEY_1]],[-155,40],[-133,63],[-193,81],[-249,58],[-300,104],[-334,40],
 [-422,6],[-445,6],[-434,8,"Moth • prompter"],[-334,40],[-300,104],[-249,58],[-193,81],[-133,63],
 [-120,92],[-120,120],[-102,113],[-34,113],[-10,105],[-10,18],[0,18],[0,-25,"Palace doors"],
 [300,-4],[317,-4,"Dame Orra"],[300,-4],[300,21,"Leave the palace"],[-2,-7,"The Purple Piper",[KEY_2]]
]
func key(k):
 var e=InputEventKey.new()
 e.keycode=k;e.pressed=true
 g._input(e)

func _initialize():
 if not OS.get_user_data_dir().contains("/vesper-test-"):
  push_error("Use tests/run.sh")
  quit(2)
  return
 change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
 await process_frame
 await process_frame
 g=current_scene
 g.hud.hide()
 var args=OS.get_cmdline_user_args()
 if "deliveries" in args:deliveries()
 while step<route.size():
  var a=route[step]
  var limit=g.time+35
  var check=g.time+.42
  var prev=g.you.body.position
  var side=0.
  var avoid=0.
  while true:
   var at=g.you.body.position
   var dir=Vector3(a[0]-at.x,0,a[1]-at.z)
   if g.time>limit:
    print("STUCK ",step," ",a," at ",at," focus ",g.target," stage ",g.state.stage," ",g.state.charter)
    quit(1)
    return
   var danger=false
   for f in g.cast:
    if g.story.hostile(f) and f.hp>0 and f.body.position.distance_to(at)<1.94:
     danger=true
     if g.you.hp<45:key(KEY_F)
     key(KEY_Z)
     break
   g.touch_run=true
   g.touch_move=Vector3.ZERO if danger else dir.normalized().rotated(Vector3.UP,-g.yaw)
   if not danger and g.time>=check:
    if prev.distance_to(at)<.46:
     side=1. if side==0 else -side
     avoid=g.time+.43
    prev=at;check=g.time+.44
   if g.time<avoid and not danger:g.touch_move=g.touch_move.rotated(Vector3.UP,side*1.28)
   if g.panel!="":key(KEY_E)
   if not danger and not g.state.duel and ((a.size()==2 and dir.length()<.85) or (a.size()>2 and g.target==a[2])):
    g.touch_move=Vector3.ZERO
    if a.size()>2:
     key(KEY_E)
     if a.size()>3:
      for k in a[3]:key(k)
     if g.panel!="":key(KEY_E)
    if step==189:print("VERDICT ",g.time)
    if step==126:print("CORONATION ",g.time)
    print(step," ",a," ",g.state.stage,"/",g.state.charter," t ",g.time)
    step+=1
    break
   await physics_frame
  await physics_frame
 var ok=g.story.crowned() and g.state.get("hearing")=="bread" and g.state.charter==9 and g.state.rescue==3 and g.state.witch==3 and g.state.verdict=="pardon"
 if "deliveries" in args:ok=ok and g.state.parcel==7
 print("COMPLETE ",ok," active seconds ",g.time)
 quit(0 if ok else 1)
