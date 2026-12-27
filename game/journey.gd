extends Node3D
const SAVE="user://court1.cfg"
const START=Vector3(.25,.002,20.3)
var city
var story
var society=preload("res://townsfolk.gd").new()
var climate
var atmos
var atlas
var kingdom
var halls
var env
var sun_key
var cpu=0.
var you
var cam=Camera3D.new()
var hud
var yaw=0.0
var tilt=-.017
var boom=0.
var hit_confirm=0.
var zoom=3.92
var shoulder=.46
var duel_view=0.
var duel_lead=0.
var mantle=preload("res://mantle.gd").new()
var time=0.
var cast=[]
var shadow_mesh=PlaneMesh.new()
var rigs={}
var target=null
var prompt=""
var panel=""
var speaker=null
var toast=""
var ttl=0.
var shop=false
var state={"coins":4,"witch":0,"fare":false,"bread":1,"stage":0,"pass":false,"sight":false,"dead":[]}
var toad
var gate
var ray
var buffered_strike=0.
var roll_dir=Vector3.ZERO
var laststep=0
var paused_capture=false
# Injected by Hall only. Standalone scenes and campaign harnesses keep court1.cfg.
var archive
var look_scale=1.
var vertical=1.
var guards=[]
var paths={}
var menu=""
var touch_move=Vector3.ZERO
var touch_guard=false
var touch_run=false
var touch_ui
var mobile=OS.has_feature("android") or "--touch" in OS.get_cmdline_user_args()
var low=false
var spawn_timer=0.0
var note=""
func _ready():
 shadow_mesh.size=Vector2(1.27,.93)
 shadow_mesh.material=ShaderMaterial.new()
 shadow_mesh.material.shader=preload("res://nature/contact.gdshader")
 city=preload("res://city.gd").new()
 add_child(city);city.build()
 kingdom=load("res://kingdom.gd").new();add_child(kingdom);kingdom.build(city)
 var salt=preload("res://salt.gd").new()
 add_child(salt);salt.build()
 halls=load("res://halls.gd").new();add_child(halls);halls.build(city)
 sky()
 add_child(cam);cam.current=true;cam.fov=68;cam.near=.062
 for role in ["Traveler","Guard","Homunculus","Citizen","Witch","Queen","King","Hush","Hark","Meret"]:
  var file="res://models/"+role+".glb"
  if ResourceLoader.exists(file):rigs[role]=load(file)
 you=actor("Traveler",START,"Traveler",PI)
 preload("res://traveler_hair.gd").new().build(you)
 you.cloak=you.rig.find_child("Cloak",true,false)
 actor("Guard",Vector3(-2,.1,14.7),"Lieutenant Vey",.28)
 actor("Guard",Vector3(15,.1,-1.7),"Captain Rull",-1.4)
 actor("Guard",Vector3(-1.8,.1,-19),"Palace sentry",0)
 patrol("Guard","Watchman",Vector3(2,.1,11),Vector3(2,.1,-11))
 patrol("Guard","Bridge guard",Vector3(18,.1,19),Vector3(34,.1,19))
 actor("Witch",Vector3(2.4,.1,15.3),"Sela",-.48)
 toad=load("res://models/Toad.glb").instantiate()
 add_child(toad)
 actor("Citizen",Vector3(15.7,.1,13),"Olin",-1.18)
 actor("Citizen",Vector3(3.1,.1,11.5),"Tavi",-1.9)
 actor("Citizen",Vector3(-3.26,.1,-4.6),"Bram",1.8)
 actor("Citizen",Vector3(3.33,.1,-10.7),"Giles",-1.7)
 actor("Citizen",Vector3(47,.1,12),"Daro",1.35)
 patrol("Citizen","Porter",Vector3(-1.35,.1,-11),Vector3(-1.35,.1,12))
 patrol("Citizen","Miller",Vector3(8,.1,-1.15),Vector3(13,.1,-1.15))
 patrol("Citizen","Pilot",Vector3(55,.1,13),Vector3(55,.1,-12))
 for a in [[38,0],[49,-2],[53,6],[52,-15]]:
  actor("Homunculus",Vector3(a[0],.1,a[1]),"Queen’s hand "+str(a[0]),-1.58)
 gate=city.solid(Vector3(26,2,-18),Vector3(.32,4,5.52))
 for i in range(-6,7):
  var m=MeshInstance3D.new();m.mesh=BoxMesh.new();m.mesh.size=Vector3(.16,4.3,.16)
  m.position=Vector3(0,.05,i*.43);m.material_override=city.mats.iron;gate.add_child(m)
 ray=Node3D.new();add_child(ray);ray.position=Vector3(12,0,0)
 for i in [-1,0,1]:
  var m=MeshInstance3D.new();m.mesh=BoxMesh.new();m.mesh.size=Vector3(.084,.018,2.35)
  m.position=Vector3(i*.53,.035,0);m.rotation.y=.49;m.material_override=city.mats.lit;ray.add_child(m)
 if ResourceLoader.exists("res://hud.gd"):
  hud=load("res://hud.gd").new();add_child(hud);hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
  hud.mouse_filter=Control.MOUSE_FILTER_IGNORE
 story=preload("res://campaign.gd").new()
 story.init(self)
 society.build(self)
 var works=preload("res://waterworks.gd").new()
 add_child(works);works.build(self)
 preload("res://shrines.gd").new().build(self)
 city.flush()
 if DisplayServer.get_name()!="headless":preload("res://market_occlusion.gd").new().build(city)
 restore()
 story.sync()

 if DisplayServer.get_name()!="headless":sound("wind",-15,true)
 update_cam()
 low=mobile or "llvmpipe" in RenderingServer.get_video_adapter_name().to_lower()
 quality()
 if hud:
  atlas=preload("res://atlas.gd").new();add_child(atlas);atlas.setup(self)
  atmos=preload("res://atmos.gd").new();add_child(atmos)
 climate=preload("res://climate.gd").new();add_child(climate);climate.setup(self)
 focus()
 if mobile:
  get_tree().quit_on_go_back=false
  Engine.max_fps=60
  touch_ui=load("res://touch.gd").new();add_child(touch_ui);touch_ui.setup(self)

func quality():
 kingdom.ground.shader=preload("res://nature/land_low.gdshader") if low else preload("res://nature/land.gdshader")
 kingdom.ground.set_shader_parameter("economy",low)
 get_viewport().scaling_3d_scale=.68 if low else 1.
 city.detail(low)
 for node in get_children():
  if node is DirectionalLight3D:node.shadow_enabled=not low
 for f in cast:
  if f!=you:
   for part in f.body.find_children("*","MeshInstance3D",true,false):
    part.lod_bias=.32 if low else 1.
 for m in city.mats.values():
  if m is StandardMaterial3D and m.normal_texture:
   m.normal_enabled=not low
   m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS if low else BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
 cam.far=93. if low else 225.
 get_viewport().mesh_lod_threshold=3.5 if low else 1.
 for light in city.fires:light.visible=not low or light.position.z>14
func sky():
 var world=WorldEnvironment.new()
 var e=Environment.new();env=e;world.environment=e;add_child(world)
 e.background_mode=Environment.BG_SKY
 e.reflected_light_source=Environment.REFLECTION_SOURCE_DISABLED
 e.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 e.ambient_light_color=Color("9aabc9");e.ambient_light_energy=.54
 e.fog_enabled=true;e.fog_density=.014;e.fog_light_color=Color("606574");e.fog_sun_scatter=.038
 e.tonemap_mode=Environment.TONE_MAPPER_FILMIC
 var sun=DirectionalLight3D.new();sun_key=sun;sun.rotation_degrees=Vector3(-28,-126,0)
 sun.light_color=Color("ffd092");sun.light_energy=.81;sun.shadow_enabled=true
 sun.directional_shadow_max_distance=64;sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
 add_child(sun)
func actor(role,p,title,angle):
 var body=CharacterBody3D.new()
 body.position=p;body.rotation.y=angle;add_child(body)
 var c=CollisionShape3D.new();c.shape=CapsuleShape3D.new();c.shape.radius=.32;c.shape.height=1.77;c.position.y=.9
 body.add_child(c);body.floor_snap_length=.3;body.collision_layer=2;body.collision_mask=3
 var rig=rigs.get(role,rigs.Traveler).instantiate()
 body.add_child(rig)
 var extra=null
 if title in ["Bridge guard","Captain Rull","Porter","Daro","Pilot","Olin"]:
  extra=you.cloak.duplicate()
  rig.find_child("Body",true,false).add_child(extra)
  extra.position=Vector3(0,1.51 if role=="Guard" else 1.42,-.155)
  extra.scale=Vector3(1.08,.89 if role=="Guard" else .81,1.)
 var pose=null
 if ResourceLoader.exists("res://pose.gd"):pose=load("res://pose.gd").new()
 var f={"body":body,"rig":rig,"pose":pose,"role":role,"title":title,"home":p,"hp":100.0,"energy":100.0,"stride":0.0,"attack":-1.0,"dodge":-1.0,"hurt":0.0,"guard":false,"wait":0.0,"to":p,"start":p,"end":p}
 if extra:f.cloak=extra
 var shadow=MeshInstance3D.new()
 shadow.mesh=shadow_mesh
 shadow.cast_shadow=0;shadow.visibility_range_end=22.
 body.add_child(shadow)
 f.shadow=shadow
 cast.append(f)
 return f
func armour(f,royal,enabled=true):
 if not f.has("plate"):
  f.base_model=f.rig
  f.plate=preload("res://plate.gd").new(f.body,royal)
 f.base_model.hide()
 f.plate.model.hide()
 f.rig=f.plate.model if enabled else f.base_model
 f.rig.visible=f==you or f.body.position.distance_squared_to(you.body.position)<1024
 f.plate.reset()
 f.pose.reset_motion()

func patrol(role,title,p,q):
 var f=actor(role,p,title,0)
 f.end=q;f.to=q
func sound(key,db=-8,loop=false):
 if DisplayServer.get_name()=="headless":return
 var a=AudioStreamPlayer.new();a.stream=load("res://audio/"+key+".ogg")
 a.volume_db=db
 if loop:a.stream.loop=true
 else:
  a.pitch_scale=randf_range(.88,1.07)
  a.finished.connect(a.queue_free)
 add_child(a);a.play()
func update_cam(dt=0.):
 var pivot=you.body.position+Vector3.UP*1.52
 # Frame a close, centered champion over the shoulder. Orbit the boom
 # and lens together so the existing wall ray still covers the camera.
 if dt==0.:duel_view=0.;duel_lead=0.
 var river_view=story.crossing.overlook if story else 0.
 pivot.y+=1.6*river_view
 var lens=Vector3(tilt-.18*river_view-.10*duel_view,yaw+.27*duel_view,0.)
 var rot=Basis.from_euler(lens)
 var want=pivot+rot.z*zoom+rot.x*min(shoulder,zoom*.3)
 var h=get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(pivot,want,5))
 var limit=maxf(.14,pivot.distance_to(h.get("position",want))-.21)
 # Retract immediately at obstacles. Ease back out when a doorway clears.
 boom=limit if dt==0 or boom>limit else lerpf(boom,limit,1.-exp(-9.*dt))
 cam.position=pivot.direction_to(want)*boom+pivot
 cam.rotation=lens
 # The palace and city blocks close the northern sightline. Ease out to
 # the landscape range before a view opens across the water or a gate.
 if low:
  var street=(1.-smoothstep(4.,13.,absf(pivot.x)))*(1.-smoothstep(19.,29.,absf(pivot.z)))
  var north=smoothstep(.68,.99,rot.z.z)
  cam.far=lerpf(93.,clampf(pivot.z+42.,36.,72.),street*north)
 you.rig.visible=cam.position.distance_to(pivot)>.68
func say(text):
 toast=text;ttl=4.
func write_save():
 if you.hp<=0 or you.body.position.y< -1.5:return false
 story.stash()
 var cfg=ConfigFile.new()
 cfg.set_value("game","state",state);cfg.set_value("game","hp",you.hp)
 cfg.set_value("game","pos",you.body.position);cfg.set_value("game","yaw",yaw)
 if archive:
  var ok=archive.commit(cfg)
  if not ok:say(archive.last_error)
  return ok
 if cfg.save(SAVE+".tmp")==OK:
  return DirAccess.rename_absolute(ProjectSettings.globalize_path(SAVE+".tmp"),ProjectSettings.globalize_path(SAVE))==OK
 return false
func restore():
 var cfg=ConfigFile.new()
 if archive:
  if not archive.initial:return
  cfg=archive.initial
 elif cfg.load(SAVE)!=OK:return
 state=cfg.get_value("game","state",state)
 you.hp=cfg.get_value("game","hp",100)
 you.body.position=cfg.get_value("game","pos",START);yaw=cfg.get_value("game","yaw",0.)
 for f in cast:
  if f.title in state.dead:f.hp=0;f.body.collision_layer=0;f.body.collision_mask=1
func _exit_tree():
 for a in find_children("*","AudioStreamPlayer",true,false):a.stop()
func _notification(what):
 if archive:return # Hall handles suspend, back and close.
 if what==NOTIFICATION_APPLICATION_PAUSED and story and you:
  write_save()
  touch_move=Vector3.ZERO;touch_run=false;touch_guard=false
  if panel=="":screen("Journey paused\nYour progress has been saved.\nContinue when you’re ready.")
 if what==NOTIFICATION_WM_GO_BACK_REQUEST and mobile and story:
  if panel!="":screen("")
  else:
   write_save();screen("Journey paused\nProgress saved. Use Home to leave or continue to return.")
 if what==NOTIFICATION_WM_CLOSE_REQUEST and story:
  write_save()
  for a in get_children():
   if a is AudioStreamPlayer:a.stop()
 if what==NOTIFICATION_APPLICATION_FOCUS_OUT:
  Input.mouse_mode=Input.MOUSE_MODE_VISIBLE;paused_capture=false
func instruction(desktop,phone):
 return phone if mobile else desktop
func screen(text):
 if text=="" and hud and hud.portrait:hud.portrait.leave()
 if atlas and text=="":atlas.hide()
 if panel=="" and text!="":paused_capture=Input.mouse_mode==Input.MOUSE_MODE_CAPTURED
 panel=text
 if text=="":speaker=null
 if hud:
  hud.speaking=target!=null and (society.roll.has(target) or story.people.has(target))
  hud.bottom_clearance=134. if mobile else 32.
  hud.state["panel"]=text
  hud.state["message"]=""
  hud.queue_redraw()
 if text=="":menu=""
 if text!="":Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
 else:
  shop=false
  if paused_capture:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
func trade():
 shop=true
 screen(("Tavi   /   Rose Market\n“Fresh from the ovens. Eat before you cross.”\n%d copper    ·    %d loaves\n1    Buy bread for %d copper       2    Sell a loaf for %d\n"+instruction("E   Leave the stall","Tap Close to leave the stall"))%[state.coins,state.bread,story.price(),min(2,story.price())])
func sail():
 var west=you.body.position.x<26
 you.body.position=Vector3(47,.15,15) if west else Vector3(15,.15,14.5)
 you.body.velocity=Vector3.ZERO
 yaw=0.;say("Passage   ·   "+("Silk Exchange" if west else "West Quay"))
 if state.get("river_order","")=="crossing" and not state.get("draught",false) and state.get("clinic_day",-1)!=climate.solar.day:
  state.clinic_day=climate.solar.day
  state.draught=true
  say("Ferry clinic   ·   Healing draught")
 sound("scrape-2",-17)
 write_save()
func goal():
 if story.book.tracking():return story.book.goal()
 if society.silver.tracking() and you.body.position.x<250:return society.silver.goal()
 if society.night.tracking() and you.body.position.x<250:return society.night.goal()
 if story.markets.tracking() and you.body.position.x<250:return story.markets.goal()
 if state.stage>=3 or you.body.position.x>525:return story.goal()
 if state.witch==1:return ["Marsh toad",toad.position]
 if state.witch==2:return ["Sela",Vector3(2.4,0,15.3)]

 match state.stage:
  0:return ["Find Vey",Vector3(-2,0,14.7)]
  1:
   if not state.sight and you.body.position.x<14:return ["Three rays",ray.position]
   if state.sight and not state["pass"] and you.body.position.x<18:return ["Crown Bridge",Vector3(22,0,-18)]
   return ["Find Daro",Vector3(47,0,12)]
  2:return ["Return to Vey",Vector3(-2,0,14.7)]
 return ["Palace sentry",Vector3(-1.8,0,-19)]
func interact():
 if target==null:return
 var contact=target
 _interact()
 if panel!="":speaker=contact
 if menu in ["porter","roster"] and panel!="" and society.roll.has(contact):
  preload("res://jackal/witness.gd").new().begin(self,contact)

func _interact():
 if society.talk(target):return
 if story.use(target):write_save();return
 match target:
  "Sela":
   match state.witch:
    0,1:
     state.witch=1
     screen("Sela   /   Witch of Hart’s Rest\n“A little marsh toad is sleeping by the south quay.\nBring it alive. Its song tells me when my brew is ready.”\nReward   ·   12 copper and a healing draught\n"+instruction("E   Follow the riverbank","Follow the riverbank."))
    2:
     state.witch=3;state.coins+=12;state.draught=true
     screen("The chorus in the cup\n“Listen. Three notes. Off the flame with you.”\nSela returns the toad to the reeds. Your flask turns gold.\n12 copper earned   ·   "+instruction("Press P to drink when hurt","More → Draught to heal")+"\nOlin sells safe passage on the south quay."+instruction("     E   Leave",""))
    3:screen("Sela\n“He comes back each night for the warmth.”\n"+instruction("E   Leave","Tap Continue to leave"))
  "Catch the toad":
   state.witch=2;say("A toad in your satchel   ·   Return to Sela")
  "Olin":
   if state.fare:
    sail()
   elif state.coins<10:
    screen(("Olin   /   Boatman\n“Ten copper buys both shores for life. You have %d.\nSela pays well for small errands. Look by the market fire.”\n"+instruction("E   Leave","Tap Continue to leave"))%state.coins)
   else:
    screen("Olin   /   Boatman\n“Ten copper for a lifetime of crossings.\nI put you down at the Silk Exchange, past the Queen’s men.”\n1   Buy passage and cross"+instruction("     E   Leave",""))
    menu="fare"
  "Lieutenant Vey":
   if state.stage==2:
    state.stage=3;state.coins+=15;state["pass"]=true
    screen("A witness in silk\n“Daro stitched the Queen’s seal over the King’s mark.\nI’ll get this to the palace before they change the watch.”\n15 copper   ·   Leave by the south gate for Hart’s Rest inn\n"+instruction("E   Continue","Tap Continue"))
   elif state.stage==3:screen("Lieutenant Vey\n“The city owes you a debt. I’ve sent word to the sentry.”\n"+instruction("E   Continue","Tap Continue"))
   else:
    state.stage=1
    screen("Lieutenant Vey\n“The Queen’s men hold the river. Daro saw who sent them.\nHe’s at the silk stalls across the water. Bring me his proof.”\nLook for three rays by Funeral Bridge or fight across.\n"+instruction("E   Take the errand","Tap Continue to take the errand"))
  "Read the rays":
   state.sight=true;sound("sign",-7)
   screen("The Eye of Ra\nThree bars of sunlight cut through the shadow.\nIn their reflection the northern gate is already raised.\nUse the gilded winch at Crown Bridge to bypass the ambush.\n"+instruction("E   Remember","Tap Continue to remember"))
  "Turn the winch":
   state["pass"]=true;say("Crown Bridge opens. The way north is clear.");sound("scrape-2")
  "Daro":
   if state.stage<2:
    state.stage=2
    screen("Daro   /   Silk Exchange\n“They had me stitch over the King’s mark. Here, feel it.\nTwo seals. One piece of silk. Tell Vey my prices just went up.”\nReceived the double seal     ·     "+instruction("E   Continue","Tap Continue"))
   else:screen("Daro\n“The truth feels different under your fingers.”\n"+instruction("E   Continue","Tap Continue"))
  "Tavi":trade()
  "Palace sentry":screen("King’s Guard\n"+("“Vey spoke for you. My men will guard the crossing.”\nThe errand is complete. Explore the city at will." if state.stage==3 else "“No audiences. Orders from the Queen.”")+"\n"+instruction("E   Continue","Tap Continue"))
  "Rest at the fire":
   you.hp=100;you.energy=100;say("Warmth restored")
  "Bram":
   if state.get("paid",false):say("“My children ate well tonight. Thank you.”")
   elif state.bread>0:
    state.bread-=1;state.coins+=6;state.paid=true;say("Bram bought your loaf for six copper.")
   else:say("“I’ll pay six copper for a loaf from Tavi.”")
  "Captain Rull":screen("Captain Rull\n“The men in red don’t answer to my watch.\nTake Salt Bridge to the south if you want to avoid them.”\n"+instruction("E   Continue","Tap Continue"))
  _:screen(str(target)+"\n“The King’s men wear blue. Watch the hands of those in red.”\n"+instruction("E   Continue","Tap Continue"))
 write_save()
func _input(ev):
 if not you or not story:return
 if mobile and ev is InputEventMouse:return
 if ev is InputEventMouseMotion and panel=="":
  if Input.mouse_mode==Input.MOUSE_MODE_CAPTURED or ev.button_mask&MOUSE_BUTTON_MASK_RIGHT:
   yaw-=ev.relative.x*.0036*look_scale;tilt=clamp(tilt-ev.relative.y*.0031*look_scale*vertical,-.91,.76)
 if ev is InputEventKey and ev.pressed and not ev.echo:
  var key=ev.keycode
  if panel!="":
   if menu=="map" and key==KEY_M:screen("");return
   if society.choice(key) or climate.solar.choice(key) or story.choice(key):return
   if menu=="fare" and key==KEY_1:
    state.coins-=10;state.fare=true;screen("");sail()
   elif shop and key in [KEY_1,KEY_2]:
    if key==KEY_1 and state.coins>=story.price():state.coins-=story.price();state.bread+=1
    elif key==KEY_2 and state.bread>0:state.coins+=min(2,story.price());state.bread-=1
    trade();write_save()
   elif key in [KEY_E,KEY_ESCAPE,KEY_H,KEY_I,KEY_J,KEY_ENTER]:screen("")
   return
  match key:
   KEY_ESCAPE:Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
   KEY_L:Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if Input.mouse_mode==Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED
   KEY_E:interact()
   KEY_H:
    if mobile:
     screen("Touch guide\nMove with the left stick. Push to the rim to run.\nSwipe to look. Pinch to zoom.\nNear a person or object, tap the gold prompt or Use.\nTap Continue to advance. Tap a number to choose.\nMore → Watch enables strikes on residents. Hold Guard or tap Roll.\nOpen More for food, healing, saves and settings.")
    else:screen("Year of the Fox\nW A S D   Move     Shift   Run     Space   Jump\nClick or L   Mouse look     Esc   Release     Arrows   Turn\nFree pointer   Hold right to look     Wheel   Zoom\nLeft or Z   Strike     Right or Q   Guard     Middle or X   Roll\nE   Speak or use     I   Pack     J   Journal     F   Eat     P   Potion\nB   Solar events     T   Wait 6 h     M   Roads     F3   Quality     F5   Save\nG   Watch    R   Last refuge     F8   Toggle lightning flashes     H   Close")
   KEY_I:screen(("Travel pack\n%d copper    ·    %d loaves\n%s\n"+instruction("F   Eat after closing     I   Close","Open More to eat or drink after closing."))%[state.coins,state.bread,"Sealed cloth" if state.stage==2 else "Quarry tools"]+"\n"+("Ferry pass    " if state.fare else "")+(instruction("Healing draught   ·   P","Healing draught") if state.get("draught",false) else "")+story.items())
   KEY_G:society.open()
   KEY_J:story.book.overview()
   KEY_P:
    if state.get("draught",false) and you.hp<100:
     you.hp=100;state.draught=false;say("Sela’s draught   ·   Health restored");write_save()
   KEY_F:
    if state.bread>0 and you.hp<100:state.bread-=1;you.hp=100 if story.blessing()=="Harvest" else min(100,you.hp+48);say("Bread   ·   Health restored")
   KEY_B:climate.solar.open_book()
   KEY_T:story.wait_hours()
   KEY_M:story.map_view()
   KEY_F8:
    state.mute_flash=not state.get("mute_flash",false)
    say("Lightning flashes off" if state.mute_flash else "Lightning flashes on");write_save()
   KEY_F3:
    low=not low
    quality()
    say("Economy lighting" if low else "Full lighting")
   KEY_F5:
    if write_save():say("Journey saved")
   KEY_R:respawn(false)
   KEY_Z:strike()
   KEY_X,KEY_CTRL:roll()
   KEY_SPACE:
    if you.body.is_on_floor() and you.dodge<0:you.body.velocity.y=5.1
 if ev is InputEventMouseButton and ev.pressed and panel=="":
  match ev.button_index:
   MOUSE_BUTTON_LEFT:
    if Input.mouse_mode!=Input.MOUSE_MODE_CAPTURED:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
    else:strike()
   MOUSE_BUTTON_MIDDLE:roll()
   MOUSE_BUTTON_WHEEL_UP:zoom=max(1.35,zoom-.45)
   MOUSE_BUTTON_WHEEL_DOWN:zoom=min(6.7,zoom+.45)
func down(k):return float(Input.is_key_pressed(k))
func movement():
 if touch_move.length_squared()>.001:return touch_move.rotated(Vector3.UP,yaw)
 return Vector3(down(KEY_D)-down(KEY_A),0,down(KEY_S)-down(KEY_W)).normalized().rotated(Vector3.UP,yaw)
func roll_cost():
 return 12 if story.blessing()=="Feather" else 22
func roll():
 var cost=roll_cost()
 if you.dodge>=0 or you.energy<cost or you.attack>=0 or not you.body.is_on_floor():return
 buffered_strike=0.
 you.dodge=0.;you.energy-=cost;roll_dir=movement().normalized()
 if roll_dir==Vector3.ZERO:roll_dir=you.body.basis.z
 you.body.rotation.y=atan2(roll_dir.x,roll_dir.z)
func strike():
 if you.attack>=.79 or you.dodge>=.82:
  buffered_strike=.155
  return
 if you.attack>=0 or you.dodge>=0 or you.energy<15:return
 buffered_strike=0.
 you.energy-=15;you.attack=0.
 var dir=Vector3.FORWARD.rotated(Vector3.UP,yaw)
 var defender=""
 var nearest=3.05
 for f in cast:
  if story.hostile(f) and f.hp>0:
   var delta=f.body.position-you.body.position
   if delta.length()<nearest:
    nearest=delta.length();dir=delta;defender=f.title if f.has("ward") else ""
 var resident=society.aim()
 if resident:dir=resident.body.position-you.body.position
 else:society.selected=defender
 you.body.rotation.y=atan2(dir.x,dir.z);sound("scrape-2",-19)
func respawn(heal=true):
 society.school.stop("Practice ended")
 you.body.position=state.get("camp",START);story.recover(heal);you.body.velocity=Vector3.ZERO;yaw=0.;tilt=-.017
 you.attack=-1.;you.dodge=-1.;buffered_strike=0.;you.pose.reset_motion()
 mantle.reset()
 if you.has("plate"):you.plate.reset()
 society.armed=false;society.selected=""
 if heal:you.hp=100;you.energy=100;say("You wake at the last refuge.")
func can_hit(a,b):
 var d=b.body.position-a.body.position
 if d.length()>2.17 or d.normalized().dot(a.body.basis.z)<.16:return false
 return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a.body.position+Vector3.UP,b.body.position+Vector3.UP,1)).is_empty()
func guard_cost():
 return 6 if story.blessing()=="Watch" else 9 if state.get("settlement","")=="crown" else 13
func contact(f):
 if f==you:
  for other in cast:
   # A resident can only be the direct target. A witness becoming
   # hostile during this loop must never be struck by the same blow.
   if other.has("ward") and other.title!=society.selected:continue
   if (story.hostile(other) or other.title==society.selected) and other.hp>0 and can_hit(f,other):
    if other.title==society.school.rival:
     other.hurt=.68;hit_confirm=.19;sound("bfh1_metal_hit_02")
     society.school.score("Strike")
     continue
    if other.has("ward") and other.angry:
     if other.dodge>=0:
      say(other.title+"   ·   Evaded")
      continue
     if other.guard and other.body.basis.z.dot(other.body.position.direction_to(you.body.position))>.3:
      other.guard=false;other.wait=.51
      sound("bfh1_metal_hit_02");hit_confirm=.2
      say(other.title+"   ·   Shield deflected the blow")
      continue
    other.hp-=story.power();other.hurt=1.
    other.pose.impact(other.body.to_local(f.body.position).x,false)
    hit_confirm=.19
    if other.role!="Queen" and other.title!=story.compact.WARDEN and other.title not in [story.brine.GALE,story.brine.TITHE,story.reign.NAME,story.muster.CHAMPION]:
     other.attack=-1.;other.wait=.47
    sound("bfh1_metal_hit_04")
    if other.has("ward"):
     society.incident(other)
     continue
    if other.hp<=0:
     if other.role=="Queen":story.subdue();return
     other.attack=-1.
     other.body.collision_layer=0;other.body.collision_mask=1;state.dead.append(other.title)
     state.coins+=4;say(other.title+" defeated   ·   4 copper");write_save()
 elif f.title==society.school.rival:
  if you.dodge>=0 and f.body.position.distance_to(you.body.position)<4.4:
   society.school.score("Roll")
  elif can_hit(f,you):
   var parry=you.guard and you.energy>=8
   if parry:you.energy-=8
   you.pose.impact(you.body.to_local(f.body.position).x,parry)
   sound("bfh1_metal_hit_02");hit_confirm=.15
   society.school.score("Block" if parry else "Touch")
 elif story.hostile(f) and (f.rig.crosses(you) if f.has("duelist") else can_hit(f,you)) and you.dodge<0:
  var cost=guard_cost()
  var blocked=you.guard and you.energy>=cost
  you.pose.impact(you.body.to_local(f.body.position).x,blocked)
  if blocked:
   you.energy-=cost;sound("bfh1_metal_hit_02");f.wait=1.8;hit_confirm=.24
   if f.has("duelist"):f.rig.stagger(f,true)
  else:
   you.hp-=32 if f.role=="Queen" or f.title==story.compact.WARDEN else 24;you.hurt=1.;sound("bfh1_wood_hit_01")
   if you.hp<=0:respawn()


func motion(f,dt):
 var body=f.body
 var dir=Vector3.ZERO
 var speed=0.
 if f!=you:
  var distance=body.position.distance_squared_to(you.body.position)
  var visible_here=distance<1024
  if f.rig.visible!=visible_here:f.rig.visible=visible_here
  if distance>1600:return
  # Dormant residents have no active contact or scheduled travel. They
  # wake on approach, a threat, a shift change or displacement.
  if distance>100 and f.has("ward") and not f.angry and f.fear<=0. and f.hp>0 and body.is_on_floor() and body.velocity.length_squared()<.0001 and f.attack<0 and f.wait<=0 and f.hurt<=0 and f.dodge<0 and f.start==f.end and body.position.distance_squared_to(f.to)<.15 and not f.has("lantern"):
   if Engine.get_physics_frames()%4:return
   dt*=4.
 f.wait=max(0.,f.wait-dt);f.hurt=max(0.,f.hurt-3*dt)
 if f==you:
  f.guard=(touch_guard or down(KEY_Q)>0 or (Input.mouse_mode==Input.MOUSE_MODE_CAPTURED and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT))) and f.dodge<0 and f.attack<0
  if buffered_strike>0:
   buffered_strike=maxf(0.,buffered_strike-dt)
   if f.attack<0 and f.dodge<0 and not f.guard:strike()
  dir=movement()
  var run=(touch_run or down(KEY_SHIFT)>0) and f.energy>2 and dir.length()>.2 and not f.guard
  speed=(8. if story.blessing()=="Wings" and not story.combat_near else 6.55) if run else (2.22 if f.guard else 3.83)
  if f.dodge>=0:
   dir=roll_dir;speed=3.4+5.2*sin(PI*f.dodge);f.dodge+=dt/.63
   if f.dodge>=1:f.dodge=-1.
  elif f.attack>=0:speed=.72+1.94*sin(PI*minf(1.,f.attack/.67))
  else:
   f.energy=clamp(f.energy+dt*(-5 if run and story.combat_near else (8 if f.guard else 23)),0,100)
   if f.guard:body.rotation.y=lerp_angle(body.rotation.y,yaw+PI,1-exp(-20*dt))
   elif dir.length()>.2:body.rotation.y=lerp_angle(body.rotation.y,atan2(dir.x,dir.z),1-exp(-16*dt))
 elif f.hp>0:
  if story.hostile(f):
   var dist=body.position.distance_to(you.body.position)
   if f.has("ward"):society.defend(f,dist,dt)
   if f.dodge>=0:
    dir=-body.basis.z;speed=2.44*sin(PI*f.dodge)
   elif f.guard:dir=body.position.direction_to(you.body.position)
   elif dist<(20 if f.has("ward") else 17 if f.role=="Queen" or f.has("brine") else 8) and f.wait<=0:
    dir=body.position.direction_to(you.body.position);dir.y=0
    speed=(4.3 if f.has("ward") else 3.55 if f.role=="Queen" or f.has("brine") else 2.35) if dist>1.54 and f.attack<0 else 0.
    if dist<1.77 and f.attack<0:f.attack=0.;sound("scrape-2",-15)
   elif body.position.distance_to(f.home)>.42 and f.attack<0 and f.wait<=0:
    dir=body.position.direction_to(f.home);speed=1.55
  elif f.has("ward") and (f.fear>0 or f.has("route") or f.start==f.end):
   var path=society.direction(f)
   speed=path.length();dir=path.normalized()
   if speed==0 and body.position.distance_to(you.body.position)<2.8:dir=body.position.direction_to(you.body.position)
  elif f.start!=f.end and f.wait<=0:
   if body.position.distance_to(f.to)<.47:
    f.to=f.end if f.to==f.start else f.start;f.wait=1.4
   dir=body.position.direction_to(f.to);speed=1.24
  elif body.position.distance_to(you.body.position)<2.8:dir=body.position.direction_to(you.body.position)
  if dir.length()>.1 and f.attack<=0 and f.dodge<0:body.rotation.y=lerp_angle(body.rotation.y,atan2(dir.x,dir.z),1-exp(-11*dt))
 if f.attack>=0:
  var prev=f.attack
  var period=.64 if f==you else 1.35
  if f.title==society.school.rival:
   period=[1.66,1.43,1.18,1.05 if society.school.mark>0 else 1.72][f.ward] if prev==0. else f.swing_time
  if f.title==story.compact.WARDEN:period=1.79 if f.hp>180 else 1.13
  if f.title==story.brine.TITHE:period=1.68 if f.hp>190 else 1.08
  if f.title==story.brine.GALE:period=1.34 if f.hp>300 else 1.02
  # The clip commits to a speed at windup. Damage crossing the enraged
  # threshold changes the next attack only, keeping cue and blade together.
  if f.has("duelist") and prev>0.:period=f.get("swing_time",period)
  f.swing_time=period
  f.attack+=dt/period
  if f.has("duelist"):
   f.rig.swing(f,prev,dt)
   if f.attack>=f.rig.cue and not f.rig.spent:contact(f)
  elif prev<.43 and f.attack>=.43:contact(f)
  if f.attack>=1:f.attack=-1.;f.wait=maxf(f.wait,.52 if f.title==story.compact.WARDEN else .77)
 var vel=body.velocity
 var horizontal=Vector2(vel.x,vel.z)
 var wanted=Vector2(dir.x,dir.z)*speed
 var rate=27. if f==you else 19.
 if horizontal.dot(wanted)<0.:rate=43.
 elif wanted.length_squared()<horizontal.length_squared():rate=36.
 if f.dodge>=0:rate=65.
 elif not body.is_on_floor():rate*=.53
 horizontal=horizontal.move_toward(wanted,dt*rate)
 vel.x=horizontal.x;vel.z=horizontal.y
 vel.y=max(vel.y-15*dt,-19)
 body.velocity=vel;body.move_and_slide()
 f.shadow.visible=body.is_on_floor()
 if f.shadow.visible:
  var normal=body.get_floor_normal()
  f.shadow.global_basis=Basis(Quaternion(Vector3.UP,normal))
  f.shadow.position.y=.046
 var actual=Vector2(body.velocity.x,body.velocity.z).length()
 if not body.is_on_floor():actual=0
 f.stride+=actual*dt*lerpf(3.28,2.64,smoothstep(3.4,6.55,actual))
 if f==you:
  if int(f.stride/PI)!=laststep:
   laststep=int(f.stride/PI)
   sound("0%d-footstep"%(1+laststep%3),-12)
  if body.position.y< -4.:respawn()
 if f!=you and not f.rig.visible:return
 if low and f!=you and dt<.03 and body.position.distance_squared_to(you.body.position)>100:
  if Engine.get_physics_frames()%2:return
  dt*=2.
 if f.has("ward") or f.has("host"):
  if f.rig.visible:
   # A slow display may run several physics ticks per drawn frame.
   # Coalesce only ambient resident poses. Movement, weapon timing,
   # civilians reacting to danger and the current speaker stay live.
   var ambient=low and f.has("ward") and f.hp>0 and not f.angry and f.fear<=0. and f.hurt<=0. and f.attack<0. and f.dodge<0. and not f.guard and target!=f.title
   if ambient and DisplayServer.get_name()!="headless":
    var frame=Engine.get_process_frames()
    if f.get("pose_frame",-1)==frame:
     f.pose_elapsed=minf(.13,f.get("pose_elapsed",0.)+dt)
     return
    f.pose_frame=frame
    dt+=f.get("pose_elapsed",0.)
    f.pose_elapsed=0.
   elif f.has("pose_elapsed"):
    f.pose_elapsed=0.
    f.pose_frame=-1
   f.rig.animate(f,dt,actual,target==f.title)
   if f.has("lantern"):f.lantern.sway(f,dt,time,state.oil_law=="Full measure")
  return
 if f.has("duelist"):
  f.rig.animate(f,dt,actual)
  return
 if f.has("plate") and f.rig==f.plate.model:
  if f.rig.visible:f.plate.update(f,dt,actual)
  if f==you and f.rig.visible:mantle.step(f,dt,time,climate.weather,body.position.x>250)
  return
 if f.pose and f.rig.visible:
  f.pose.drive(body,dt)
  f.pose.apply(f.rig,time,f.stride,actual,f.attack,f.guard,f.dodge,f.hurt,not body.is_on_floor(),f.hp<=0)
 if f==you:mantle.step(f,dt,time,climate.weather,body.position.x>250)

func focus():
 var p=you.body.position
 var near=2.4
 target=null
 for f in cast:
  if f==you or f.has("muster") or f.hp<=0 or p.distance_squared_to(f.body.position)>5.76:continue
  if story.hostile(f) or f.get("fear",0.)>0.:continue
  var d=p.distance_to(f.body.position)
  if d<near:near=d;target=f.title
 if state.witch==1 and p.distance_to(toad.position)<2.15:target="Catch the toad"
 if state.fare and p.distance_to(Vector3(47,0,15))<1.8:target="Olin"
 if p.distance_to(ray.position)<2.8 and not state.sight:target="Read the rays"
 if p.distance_to(Vector3(24,0,-18))<2.6 and not state["pass"]:target="Turn the winch" if state.sight else "Locked"
 if not target:
  for light in city.fires:
   if (light.position-Vector3.UP*1.8).distance_to(p)<2.1:target="Rest at the fire"
 target=story.focus_at(p,target,near)
 prompt="E    "+str(target) if target else "H   Controls    ·    J   Journal    ·    M   Map"
 if target=="Iven • Crimson King" and story.crowned():prompt="E   Iven   ·   King emeritus"
 if target=="Sela" and state.witch==0:prompt="E   Sela   ·   Paid errand"
 if target=="Olin" and state.fare:prompt="E   Use ferry pass"
 if target=="Olin" and story.crossing.ruling(story):prompt="E   Olin   ·   Decide the toll"
 if target=="Bram" and not state.get("paid",false):prompt="E   Sell Bram a loaf   ·   6 copper"
 if target=="Locked":prompt="Sealed   ·   Seek three rays on the western quay"
 if target=="Locked":target=null
 var g=goal()
 var delta=g[1]-p
 var windup=-1.
 var threat_notice=""
 var danger=""
 # Show the soonest damaging blow even if a bystander or recovering
 # opponent was spawned first. Break ties by distance, never by actor ID.
 var warning=""
 var threat=null
 var closest=33.64
 var soonest=INF
 for f in cast:
  if f==you or f.hp<=0:continue
  var range_sq=p.distance_squared_to(f.body.position)
  if range_sq>=33.64 or not story.hostile(f):continue
  var due=INF
  if f.attack>=0.:
   var cue=f.rig.cue if f.has("duelist") else .43
   if f.attack<cue:
    due=(cue-f.attack)*f.get("swing_time",1.35)
   elif f.has("duelist") and f.rig.contact_open():
    due=0.
  if due<soonest or (due==soonest and range_sq<closest):
   threat=f;soonest=due;closest=range_sq
 if threat!=null:
  var f=threat
  var cue=f.rig.cue if f.has("duelist") else .43
  var action="Z   Strike    Q   Guard    X   Roll"
  if soonest<INF:
   windup=minf(1.,f.attack/float(cue))
   action="Evade!"
   if f.has("duelist"):
    warning=f.rig.signature
    action="Guard or roll" if warning=="HookSweep" else "Sidestep or guard"
    if you.dodge>=0:action="Rolling"
    elif you.guard and you.energy>=guard_cost():action="Guard raised"
    elif you.energy<guard_cost():action="Step away"
    elif warning=="HookSweep" and you.energy<roll_cost():action="Guard"
  elif f.guard:action="Shield up"
  elif f.has("duelist") and f.rig.recovery>0.:action="Staggered"
  elif f.attack>=cue or f.wait>.1:action="Recovering"
  danger=("Black Queen" if f.role=="Queen" else f.title)+"   ·   %d   "%int(f.hp)+action
 if society.school.rival!="":danger=society.school.hint()
 if society.armed and danger=="":danger="Residents at risk   ·   "+instruction("G","More → Watch")
 if mobile:
  # Touch draws and hit-tests the same interaction plate.
  if target or prompt.begins_with("H   "):prompt=""
  if danger!="":
   danger=danger.get_slice("Z   ",0)
   if target:threat_notice=danger;danger=""
 var event=climate.solar.title()
 if event!="" and ttl<=0 and not target and danger=="":prompt=event+("   ·   Solar" if mobile else "   ·   B   Almanac")
 if hud:
  var next_hud={"warning":warning,"windup":windup,"impact":hit_confirm,"hp":you.hp,"energy":you.energy,"sign":state.sight or p.distance_to(ray.position)<7 or state.stage>=5,"direction":wrapf(atan2(delta.x,-delta.z)+cam.rotation.y,-PI,PI),"distance":roundi(delta.length()),"goal":g[0],"touch_target":mobile and target!=null,"prompt":danger if danger!="" else prompt,"message":threat_notice if threat_notice!="" else toast if ttl>0 else ("Three rays in the shadow   ·   A sign from Ra" if p.distance_to(ray.position)<6 and not state.sight else ""),"panel":panel,"area":"Year of the Fox" if time<3.25 and not state.has("river_order") else story.area(),"hurt":you.hurt}
  if hud.state!=next_hud:
   hud.state=next_hud
   hud.queue_redraw()
func _physics_process(dt):
 if not story or panel!="":return
 time+=dt;ttl-=dt;hit_confirm=maxf(0.,hit_confirm-dt)
 yaw+=dt*2.4*(down(KEY_LEFT)-down(KEY_RIGHT))
 tilt=clamp(tilt+dt*1.55*(down(KEY_UP)-down(KEY_DOWN)),-.91,.76)
 society.tick(dt)
 for f in cast:motion(f,dt)
 gate.position.y=move_toward(gate.position.y,6.6 if state["pass"] else 2.,dt*2.7)
 ray.position.y=.006*sin(time*3)
 toad.visible=state.witch!=2
 var leap=clampf(fmod(time,3.0)/.65,0.,1.)
 toad.position=Vector3(16.43,.036+.23*sin(PI*leap),7.4+.62*cos((floor(time/3.)+smoothstep(0.,1.,leap))*PI))
 toad.rotation.y=PI if int(time/3)%2==0 else 0.
 var fight=false
 var framing=0.
 for f in cast:
  if fight and not f.has("duelist"):continue
  if f.hp<=0 or f.body.position.distance_squared_to(you.body.position)>=39 or not story.hostile(f):continue
  fight=true
  if f.has("duelist"):
   var offset=f.body.position-you.body.position
   var facing=offset.normalized().dot(Vector3.FORWARD.rotated(Vector3.UP,yaw))
   framing=maxf(framing,smoothstep(.48,.97,facing)*(1.-smoothstep(2.4,5.,offset.length())))
 # Two damped stages ease into an orbit without a sudden turn when
 # a target crosses the edge. Input yaw and the movement basis stay fixed.
 var ease=1.-exp(-10.*dt)
 duel_lead=lerpf(duel_lead,framing,ease)
 duel_view=lerpf(duel_view,duel_lead,ease)
 if duel_view<.0001:duel_view=0.
 shoulder=lerpf(shoulder,1.12 if fight or (target!=null and story.people.has(target)) else .46,1-exp(-7*dt))
 story.combat_near=fight;story.tick(dt);update_cam(dt);focus()
 if int(time/12)>int((time-dt)/12):write_save()

