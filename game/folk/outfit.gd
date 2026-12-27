extends MeshInstance3D
# Every recipe uses the live Marketfolk animation player and rest transforms.
const STUDIES=["Sela","Tavi","Bram","Isla"]
const SIGNATURE={"Ilan":2,"Nefra":3,"Teren":1,"Sela":0,"Tavi":1,"Bram":2,"Olin":1,"Isla":3,"Ada":3,"Ors":2,"Giles":2,"Mera":0,"Fara":3,"Leda":0,"Enid":3}
const DYES=["384458","972e2c","456459","87522e","503c5a","7e6330","2d505a","54342e"]
const PIGMENTS=["2e1e17","563a26","342623","5b4432","703524","825941","251915","534246"]
const LIVERY=["Slate","Madder","Sage","Russet","Damson","Ochre","Teal","Walnut"]
static var stock={}
var near_mesh:Mesh
var far_mesh:Mesh
var near_skin:Skin
var far_skin:Skin
var knot:MeshInstance3D
var dyes:Dictionary
var study:String
var build:SkeletonModifier3D
var identity:String
var dialogue_time:=0.
var line_time:=0.
var last_line:=""
var actor:CharacterBody3D
var controller:Node3D
var world:Node
var phase:=0.
var tied:=0.
var last_tick:=-1.
var heading:=0.
var wave:=0.
var rate:=0.
var speech:=0.

func piece(model:String):
 if not stock.has(model):
  var scene=load("res://folk/"+model+".glb").instantiate()
  var part=scene.find_children("*","MeshInstance3D",true,false)[0]
  stock[model]=[part.mesh,part.skin]
  scene.free()
 return stock[model]

func equip(f):
 identity=f.title
 actor=f.body
 controller=f.rig
 world=actor.get_parent()
 phase=float(absi(f.title.hash())%1067)*.01
 # Bind longer hair out of the way near flames, cargo and tools.
 tied=1. if f.job in [0,1,5] or f.title in ["Miller","Pilot","Porter","Teren • glassblower"] else 0.
 var rig=f.rig.rig
 var key=f.title.split(" • ")[0]
 var index=SIGNATURE.get(key,absi(key.hash())%4)
 var model="Watch" if f.job==3 else STUDIES[index]
 study=model
 var detailed=piece(model)
 var distant=piece(model+"Far")
 near_mesh=detailed[0]
 near_skin=detailed[1]
 far_mesh=distant[0]
 far_skin=distant[1]
 for i in near_mesh.get_surface_count():
  var mat=near_mesh.surface_get_material(i)
  dyes[mat.resource_name]=mat
 for i in far_mesh.get_surface_count():
  var mat=far_mesh.surface_get_material(i)
  if dyes.has(mat.resource_name):far_mesh.surface_set_material(i,dyes[mat.resource_name])
 # Label the visible garment by its actual cloth dye, independent of identity.
 var livery=""
 if key!=model:
  for slot in ["Doublet","Shawl","Locks"]:
   var dye=dyes[slot].duplicate()
   var tint=absi((key+slot).hash())%DYES.size()
   if model=="Watch":tint=1 if slot=="Shawl" else 0
   if slot=="Doublet":livery=LIVERY[tint]
   dye.albedo_color=Color(PIGMENTS[tint] if slot=="Locks" else DYES[tint])
   dyes[slot]=dye
 if "--classic-build" not in OS.get_cmdline_user_args():
  build=preload("res://folk/build.gd").new()
  dyes.Complexion=build.fit(rig,key,dyes.Complexion)
 for part in rig.get_children():
  if part is MeshInstance3D and part.name!="Crate":part.free()
 name="Face"+model+livery
 skeleton=NodePath("..")
 change(false)
 rig.add_child(self)
 if model=="Watch" or key in ["Olin","Yali","Fara","Erin","Enid","Nefra","Mera"]:
  var accessory=preload("res://folk/locks.gd").new()
  accessory.fit(rig,model=="Watch",dyes.Brass if model=="Watch" else dyes.Locks)
  if model!="Watch":knot=accessory.get_child(0)

func change(close):
 last_tick=-1.
 if knot:knot.set_blend_shape_value(0,0.)
 mesh=near_mesh if close else far_mesh
 skin=near_skin if close else far_skin
 for i in mesh.get_surface_count():
  var mat=mesh.surface_get_material(i)
  set_surface_override_material(i,dyes[mat.resource_name])

func _process(_dt):
 if not is_visible_in_tree():return
 var cam=get_viewport().get_camera_3d()
 if not cam:return
 var limit=3.9 if mesh==near_mesh else 3.35
 # The chase camera is normally behind the street cutoff even at arm's
 # length. Promote only the current speaker during dialogue.
 if world.speaker==identity:limit=6.7
 else:last_line=""
 var close=cam.global_position.distance_squared_to(global_position+Vector3.UP*1.35)<limit*limit
 if close!=(mesh==near_mesh):change(close)

 if not close:return
 # A dialogue panel suspends gameplay. Only the speaker continues to
 # speak and blink, and only for as long as the Hall itself is unpaused.
 if world.panel!="":
  if world.speaker!=identity or get_tree().paused:return
  if last_line!=world.panel:
   last_line=world.panel
   line_time=0.
  line_time+=_dt
  dialogue_time+=_dt
 animate(world.time+dialogue_time)

func animate(t:float):
 # Preserve exactly the same pose when a paused frame is drawn twice.
 if t==last_tick:return
 var yaw:float=actor.rotation.y+controller.facing_lag+controller.glance
 var dt:=t-last_tick
 if last_tick<0. or dt<=0. or dt>.25:
  heading=yaw
  wave=0.
  rate=0.
  speech=0.
  dt=0.
 last_tick=t
 var rest:bool=controller.state=="Knockdown"
 var clock:=fposmod(t+phase,10.67)
 var blink:=0.
 for at in [.85,4.64,8.05]:
  blink=maxf(blink,smoothstep(at,at+.066,clock)*(1.-smoothstep(at+.096,at+.207,clock)))
 var talking:bool=controller.state=="Talk" and (last_line=="" or line_time<clampf(last_line.length()*.032,1.5,6.))
 var syllable:=.45+.25*sin(17.*clock)+.21*sin(11.*clock)
 var voice:=syllable*smoothstep(-.8,-.1,sin(3.6*clock)) if talking else 0.
 speech=lerpf(speech,voice,1.-exp(-18.*dt))

 # Lag behind turns, then settle. Substeps bound the response on slow frames.
 var rotation_rate:=clampf(angle_difference(heading,yaw)/maxf(.001,dt),-6.,6.)
 heading=yaw
 var speed:=minf(actor.velocity.length(),3.)
 var breeze:=sin(1.65*(phase+t))*.107+sin(3.9*(t+phase))*.056
 var target:=clampf(-rotation_rate*.14+breeze+.091*speed*sin(t*8.4+phase),-.9,.9)
 if rest:target=0.
 var steps:=maxi(1,ceili(dt*90.))
 var step:=dt/steps
 for i in steps:
  rate+=((target-wave)*143.-rate*15.)*step
  wave=clampf(wave+rate*step,-1.,1.)
 set_blend_shape_value(0,1. if rest else blink)
 set_blend_shape_value(1,0. if rest else speech*.72)
 if knot:knot.set_blend_shape_value(0,wave)
 set_blend_shape_value(2,wave*(1.-.52*tied))
 set_blend_shape_value(3,tied)
