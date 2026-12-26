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

func accept():
 for down in [true,false]:
  var ev=InputEventKey.new()
  ev.keycode=KEY_ENTER
  ev.pressed=down
  root.push_input(ev,true)

func _initialize():
 if not OS.get_user_data_dir().contains("/vesper-test-"):
  push_error("Use tests/run.sh")
  quit(2)
  return
 var args=OS.get_cmdline_user_args()
 var hall=null
 var resume_case="river" in args and "--resume-case" in args
 if "realm" in args or "river" in args:
  change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
  await process_frame
  await process_frame
  hall=current_scene.get_node("Interface/Menu")
  if hall.latest!=(1 if resume_case else -1):
   quit(2)
   return
  accept()
  if not resume_case:
   await process_frame
   accept()
  for i in 10:
   await process_frame
   if hall.page=="play":break
  if hall.page!="play" or hall.archive.slot!=1:
   push_error("New Game did not enter slot 1")
   quit(1)
   return
  g=hall.game
  print("Resumed slot 1 through Hall" if resume_case else "Fresh slot 1 through Hall")
 else:
  change_scene_to_file("res://Vesper.tscn")
  await process_frame
  await process_frame
  g=current_scene
 g.hud.hide()
 if "deliveries" in args or "realm" in args:deliveries()
 if "tide" in args:
  route=[];g.state.merge({"stage":13,"bow":8,"charter":9,"hearing":"bread","realm":"Heliopolis","bread":6},true)
  g.story.sync();g.story.shift(Vector3(-300,.07,104))
 if "realm" in args or "tide" in args:salt_route()
 if "realm" in args:
  route.append_array([[-348,235],[-456,252],[-532,292],[-535,294,"The book in the shroud",[KEY_1]],[-532,292],[-456,252],[-348,235],[-415,173],[-396,122],[-300,104],[-305,100,"The mill register"]])
 if "cups" in args:
  route=[];g.state.merge({"stage":13,"bow":8,"charter":9,"hearing":"bread","realm":"Heliopolis","bread":6,"brine":11,"shelter":"Saffron Ford","water":"mill","verdict":"pardon"},true)
  g.story.sync();g.story.shift(Vector3(-300,.07,104))
 if "cups" in args or "realm" in args:water_route()
 if "vigil" in args:
  route=[];g.state.merge({"stage":13,"bow":8,"charter":9,"hearing":"bread","realm":"Heliopolis","bread":6,"brine":11,"shelter":"Saffron Ford","water":"mill","verdict":"pardon","supply":8,"water_law":"care"},true)
  g.story.sync();g.story.shift(Vector3(-120,.07,120))
 if "vigil" in args or "realm" in args:night_route()
 if "wax" in args:
  route=[];royal_start();g.story.shift(Vector3(317,.06,-4))
 if "wax" in args or "realm" in args:wax_route()
 if "muster" in args:
  route=[];royal_start();g.state.levy=10;g.state.rescued=[0,1,2];g.state.testimony="mercy";g.story.shift(Vector3(-434,24.06,8))
 if "realm" in args or "muster" in args:last_route()
 if "silver" in args:
  royal_start();g.story.shift(Vector3(0,.07,14));g.state.levy=10
  key(KEY_G);key(KEY_5);key(KEY_E)
  var names=g.society.silver.NAMES
  var ford=[[-10,18],[-10,105],[-34,113],[-102,113],[-120,120],[-120,92],[-133,63],[-193,81],[-249,58],[-300,104]]
  var quay=[[-348,235],[-456,252],[-532,292],[-614,324],[-680,237]]
  var highway=[[-396,122],[-471,88],[-573,46],[-644,116],[-748,85]]
  route=[[0,8,names[0]],[0,18]]+ford+[[-300,104,names[1]],[-300,104],[-396,122],[-415,173],[-348,235,names[2]]]+quay+[[-680,237,names[3],[KEY_1]]]
  quay.reverse();ford.reverse();highway.reverse()
  route+=quay+[[-348,235,names[4]],[-348,235],[-415,173],[-396,122],[-471,88],[-573,46],[-644,116],[-748,85,names[5],[KEY_1]]]+highway+ford+[[0,18],[0,8,names[6]]]
 if "river" in args:
  if resume_case:
   if g.state.muster!=8 or g.state.has("cubit") or g.state.constitution!="assembly":
    quit(2)
    return
  else:
   g.state.merge({"levy":10,"muster":8,"constitution":"assembly"},true)
   royal_start()
   g.story.shift(Vector3(0,.05,-7))
  route=[[-4,-7,g.story.muster.CHAIR]]
 if "river" in args or "realm" in args:
  var shrines=g.story.cubit.SITES
  route.append_array([[0,-7],[0,18],[-10,18],[-10,105],[-34,113],[-38,109,shrines[0],[KEY_1]],
   [-34,113],[-102,113],[-120,120],[-120,92],[-124,91,shrines[1],[KEY_1]],[-120,92],
   [-133,63],[-155,40],[-155,10],[-129,6],[-120,-27],[-125,-58],[-112,-75],[-80,-91],
   [-58,-91],[-58,-88,shrines[2],[KEY_1]],[-58,-91],[-25,-92],[62,-92],[62,-96,shrines[3],[KEY_1,KEY_2]],
   [62,-92],[83,-92],[100,-55],[120,18],[70,18],[47,18],[15,18],[0,18],[0,-7],[-4,-7,g.story.muster.CHAIR,[KEY_2]]])
 while step<route.size():
  var a=route[step]
  var limit=g.time+45
  var check=g.time+.42
  var prev=g.you.body.position
  var side=0.
  var avoid=0.
  while true:
   if hall and paused:
    if hall.page!="ending":
     push_error("Unexpected pause "+hall.page)
     quit(1)
     return
    print("Continue your reign")
    accept()
   var at=g.you.body.position
   var dir=Vector3(a[0]-at.x,0,a[1]-at.z)
   if g.state.levy==6:
    var courier=g.story.embers.ground(g.state.trail)
    if courier.distance_to(at)>15.:
     dir=courier-at;dir.y=0.
   var ambush=false
   if g.state.levy==7 and g.state.alert and a.size()>2 and a[2]=="Edda • levy courier":
    for hunter in g.story.embers.hunters:
     if hunter.hp>0:
      ambush=true;dir=hunter.body.position-at;dir.y=0.
      break
   if a.size()>2 and a[2] in ["Jori • scribe","Wren • lamplighter","Daro"]:
    if a[2]!="Daro" and ((g.climate.hour<6. or g.climate.hour>=19.)!=(a[2]=="Wren • lamplighter")):key(KEY_T)
    var dst=g.society.roll[a[2]].body.position
    dir=Vector3(dst.x-at.x,0,dst.z-at.z)
   if "silver" in args and a.size()>2:
    var n=g.state.mint
    if n in [1,3,4] and (g.climate.hour<6. or g.climate.hour>=19.)!=(n==4):key(KEY_T)
    var body=g.society.roll[a[2]].body
    dir=body.position-at;dir.y=0
   if "realm" in args and step>=305 and g.state.leg<6 and g.state.leg==step-304:
    var escort=g.story.convoy
    var crew=escort.ground(g.state.column)
    var foe=escort.threat()
    if foe and foe.body.position.distance_to(at)<14:
     dir=foe.body.position-at
     dir.y=0.
    elif crew.distance_to(at)>5.:
     dir=crew-at
     dir.y=0.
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
   if g.state.muster==4 and a.size()>2 and a[2] in g.story.muster.STAKES:danger=false
   g.touch_run=true
   g.touch_move=Vector3.ZERO if danger else dir.normalized().rotated(Vector3.UP,-g.yaw)
   if not danger and g.time>=check:
    if prev.distance_to(at)<.46:
     side=1. if side==0 else -side
     avoid=g.time+.43
    prev=at;check=g.time+.44
   if g.time<avoid and not danger:g.touch_move=g.touch_move.rotated(Vector3.UP,side*1.28)
   if g.panel!="":key(KEY_E)
   var together=not ("realm" in args and step>=305 and step<=309) or g.state.leg>step-304
   if g.state.levy==6 and a[0]==-25:together=false
   if together and not ambush and not danger and not g.state.duel and ((a.size()==2 and dir.length()<.85) or (a.size()>2 and g.target==a[2])):
    g.touch_move=Vector3.ZERO
    if a.size()>2:
     key(KEY_E)
     if "silver" in args and g.menu=="balance":
      key(KEY_1);key(KEY_2);key(KEY_3)
      key(KEY_1+int(g.state.die/3));key(KEY_1+g.state.die%3)
     if a.size()>3:
      for k in a[3]:key(k)
     if g.panel!="":key(KEY_E)
    if step==189:print("VERDICT ",g.time)
    if step==126:print("CORONATION ",g.time)
    if "wax" in args:print("trail ",g.state.levy," ",g.state.rescued," ",g.state.alert," ",g.state.testimony)
    print(step," ",a," ",g.state.stage,"/",g.state.charter," salt ",g.state.brine," t ",g.time)
    step+=1
    break
   await physics_frame
  await physics_frame
 var ok=g.story.crowned() and g.state.get("hearing")=="bread" and g.state.charter==9 and g.state.rescue==3 and g.state.witch==3 and g.state.verdict=="pardon"
 if "deliveries" in args or "realm" in args:ok=ok and g.state.parcel==7
 if "tide" in args:ok=true
 if "realm" in args or "tide" in args:ok=ok and g.state.brine==11 and g.state.floats.size()==3 and g.state.salt_law=="shares"
 if "realm" in args:ok=ok and g.state.shelter=="Saffron Ford"
 if "cups" in args:ok=true
 if "cups" in args or "realm" in args:ok=ok and g.state.supply==8 and g.state.water_law=="care" and g.story.reign.vault.boss.hp<=0
 if "vigil" in args:ok=true
 if "vigil" in args or "realm" in args:ok=ok and g.state.vigil==8 and g.state.names_law=="sealed"
 if "wax" in args:ok=true
 if "wax" in args or "realm" in args:ok=ok and g.state.levy==10 and g.state.testimony=="mercy" and g.state.rescued.size()==3
 if "muster" in args:ok=true
 if "realm" in args or "muster" in args:ok=ok and g.state.muster==8 and g.state.constitution=="assembly" and g.state.reward_day>0
 if "silver" in args:ok=g.state.mint==7 and g.state.mint_law=="Refunds"
 if "river" in args:ok=true
 if hall:
  for i in 4:await process_frame
  ok=ok and hall.finished==2 and hall.page=="ending" and g.write_save()
  var saved=hall.archive.read(1)
  ok=ok and saved!=null and saved.get_value("game","state").constitution=="assembly" and saved.get_value("game","state").get("river_order")=="crossing"
 print("COMPLETE ",ok," active seconds ",g.time)
 quit(0 if ok else 1)

func salt_route():
 route.append_array([
 [-300,104],[-297,99,"Leda • salt courier"],[-300,104],[-396,122],[-415,173],[-348,235],[-345,232,"Ner • kiln tender"],
 [-348,235],[-456,252],[-532,292],[-529,290,"The salt census"],[-532,292],[-614,324],[-680,237],[-683,235,"Ari • salvage captain",[KEY_1]],
 [-680,237],[-767,313],[-765,314,"A glass float"],[-734,383],[-737,386,"Lift the cages"],[-734,393,"The middle shackle"],
 [-742,393,"The lead shackle"],[-726,393,"The last shackle"],[-734,383],[-767,313],[-680,237],[-683,235,"Ari • salvage captain",[KEY_1]],
 [-680,237],[-614,324],[-532,292],[-478,369],[-417,353],[-415,354,"A pitch float"],[-321,401],[-318,399,"Wind the pennants",[KEY_2,KEY_3,KEY_1]],
 [-321,401],[-409,487],[-519,449],[-519,456,"The drowned seal"],[-519,449],[-631,478],[-614,324],[-680,237],[-616,186],[-644,116],[-748,85],
 [-748,94,"Council of Ash"],[650,0,"Oss • lock keeper",[KEY_2]],[650,5,"Leave Council of Ash"],[-748,85],[-644,116],[-573,46],
 [-471,88],[-396,122],[-415,173],[-348,235],[-304,302],[-302,303,"A red float"],[-348,235],[-351,238,"The open bench"]])

func water_route():
 route.append_array([
 [-300,104],[-249,58],[-193,81],[-133,63],[-132,66,"The doctor's slate"],[-120,92],[-120,120],[-117,121,"Sen • reed cutter"],
 [-120,92],[-133,63],[-193,81],[-249,58],[-300,104],[-296,108,"The mill cup"],[-300,104],[-396,122],
 [-415,173],[-416,175,"A child's slate"],[-348,235],[-344,239,"The kiln cup"],[-348,235],[-456,252],[-532,292],[-614,324],
 [-680,237],[-616,186],[-615,188,"The payman's slate"],[-644,116],[-748,85],[-744,89,"The reed cup"],
 [-748,85],[-644,116],[-573,46],[-471,88],[-396,122],[-300,104],[-249,58],[-193,81],[-133,63],[-120,92],[-120,120],
 [-102,113],[-34,113],[-10,105],[55,105],[93,87],[127,62],[127,18],[120,18],[120,27,"Orchard workshop"],
 [501,0,"Teren • glassblower",[KEY_2,KEY_3,KEY_1]],[500,5,"Leave the workshop"],[120,18],[70,18],[47,18],[15,18],[-10,18],[-10,105],
 [-34,113],[-102,113],[-120,120],[-120,92],[-133,63],[-193,81],[-249,58],[-300,104],[-334,40],[-300,-34],[-404,-65],[-522,-108],
 [-522,-99,"Choir loft"],[600,0,"Nim • bell founder"],[600,5,"Leave Choir loft"],[-522,-108],[-522,-116,"The underworks"],
 [780,17,"Read the gauge",[KEY_2]],[780,21],[761,21],[761,10,"Ochre wheel"],[761,10,"Ochre wheel"],[761,3],[799,3],
 [799,10,"Verdigris wheel"],[799,10,"Verdigris wheel"],[799,10,"Verdigris wheel"],[799,3],[780,3],[780,-15],[780,-22,"The heart pipe"],
 [780,25,"Leave the underworks"],[-522,-108],[-404,-65],[-300,-34],[-334,40],[-300,104],[-249,58],[-193,81],[-133,63],
 [-120,92],[-120,120],[-117,121,"Sen • reed cutter",[KEY_2]]])

func night_route():
 route.append_array([
 [-120,120],[-120,129,"Archive of Thoth"],[451,0,"Nefra • keeper of ink"],[450,5,"Leave the archive"],[-120,120],
 [-102,113],[-34,113],[-10,105],[-10,18],[15,18],[47,18],[47,13,"Daro",[KEY_2]],[47,18],[15,18],[-10,18],[-10,105],
 [-34,113],[-102,113],[-120,120],[-120,92],[-133,63],[-193,81],[-249,58],[-300,104],[-300,104,"Jori • scribe"],
 [-300,104],[-334,40],[-300,-34],[-404,-65],[-522,-108],[-522,-108,"Wren • lamplighter"],[-522,-108],
 [-613,-70],[-660,-111],[-707,-25],[-748,85],[-748,77,"The counting house"],
 [880,10],[862,10,"Empty beds"],[880,10],[880,0],[898,0,"Paid mourners"],[880,0],[880,-10],[862,-10,"False burials"],
 [880,-10],[880,-15],[880,-21,"The proof press",[KEY_2,KEY_3,KEY_1]],[880,24,"Leave the counting house"],
 [-748,85],[-644,116],[-573,46],[-471,88],[-396,122],[-300,104],[-249,58],[-193,81],[-133,63],[-120,92],[-120,120],
 [-120,129,"Archive of Thoth"],[451,0,"Nefra • keeper of ink",[KEY_2]],[450,5,"Leave the archive"],[-120,120],
 [-102,113],[-34,113],[-10,105],[-10,18],[0,18],[0,-25,"Palace doors"],[300,-4],[317,-4,"Dame Orra"]])

func royal_start():
 g.state.merge({"stage":13,"bow":8,"charter":9,"hearing":"bread","realm":"Heliopolis","bread":8,"brine":11,"shelter":"Saffron Ford","water":"mill","verdict":"pardon","supply":8,"water_law":"care","vigil":8,"names_law":"sealed"},true)
 g.story.sync()

func wax_route():
 route.append_array([
 [300,-4],[300,21,"Leave the palace"],[1,-15,"Iven • Crimson King"],[0,18],[-10,18],[-10,105],[-13,104,"Ada • beekeeper"],
 [-10,105],[4,107,"A split skep"],[55,105],[56,103,"A wax boot print"],[93,87],[94,89,"A burnt wick"],
 [127,62],[127,18],[120,18],[116,19,"The orchard smith"],
 [120,16,"Fill the bucket"],[115,14,"The winter store"],[120,16,"Fill the bucket"],[125,14,"The levy papers"],
 [120,16,"Fill the bucket"],[125,23,"The grafting bench"],[116,19,"The orchard smith"],
 [119,8],[100,-55],[83,-92],[-25,-92],[-25,-92,"Edda • levy courier",[KEY_2]],
 [-80,-91],[-112,-75],[-125,-58],[-120,-27],[-129,6],[-155,10],[-159,8,"The hollow plinth"],[-155,40],[-133,63],
 [-193,81],[-249,58],[-300,104],[-334,40],[-422,6],[-434,8,"Moth • prompter"]])

func last_route():
 route.append_array([
 [-445,6],[-492,-18],[-522,-108],[-522,-99,"Choir loft"],[600,0,"Nim • bell founder"],[600,5,"Leave Choir loft"],
 [-522,-108],[-613,-70],[-660,-111],[-707,-25],[-748,85],[-748,94,"Council of Ash"],[650,0,"Oss • lock keeper",[KEY_1]],
 [650,5,"Leave Council of Ash"],[-748,85],[-644,116],[-616,186],[-680,237],[-683,235,"Ari • salvage captain",[KEY_1]],
 [-680,237],[-767,313],[-734,383],[-729,379,"The signal drum",[KEY_2,KEY_1,KEY_3]],[-734,383],[-614,324],
 [-532,292],[-456,252],[-348,235],[-415,173],[-396,122],[-300,104],[-300,113,"The Measure"],[550,0,"Tala • miller",[KEY_1]],
 [550,5,"Leave The Measure"],[-300,104],[-396,122],[-415,173],[-348,235],[-456,252],[-532,292],[-532,284,"Raise the white standard",[KEY_2]],
 [-538,293,"The copper tether"],[-526,293,"The bone tether"],[-532,296],[-532,301,"The soldiers’ bench",[KEY_1]],
 [-532,292],[-456,252],[-348,235],[-415,173],[-396,122],[-300,104],[-249,58],[-193,81],[-133,63],[-120,92],[-120,120],
 [-102,113],[-34,113],[-10,105],[-10,18],[0,18],[1,-15,"Iven • Crimson King",[KEY_1]],[-2,-7,"The Purple Piper",[KEY_1]],
 [-4,-7,"The seat of petitions"]])
