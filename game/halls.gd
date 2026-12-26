extends Node3D
# The Red Audience. Hammerbeam trusses and suspended insignia informed by
# https://www.hrp.org.uk/hampton-court-palace/whats-on/great-hall/
# Human-scale rooms shaped by their occupants' trades, a design cue from
# https://news.xbox.com/en-us/2018/02/12/kingdom-come-deliverance-welcome-to-bohemia/
var c
var lamps=[]
var clock=0.0
var last=Vector3.INF
var frame=Transform3D.IDENTITY
var saved_piles={}
var group_name=""
var rng=RandomNumberGenerator.new()

func build(city):
 c=city
 rng.seed=1739
 c.paint("hIvory","e0c39c","rough_plaster_03",3.4)
 c.paint("hSable","4d4050","medieval_blocks_05",3.8)
 c.paint("hStone","a6a3a4","medieval_blocks_05",3.4)
 c.paint("hVelvet","831d34","rough_plaster_03",1.5)
 c.paint("hBlue","244467","rough_plaster_03",2)
 c.paint("hBrass","dfad60","",1,.12)
 c.paint("hDay","86c6f6","",1,1.34)
 c.paint("hRose","f05c39","",1,.86)
 c.paint("hAmber","ffbd68","",1,1.04)
 c.paint("hMint","40d4b0","",1,.75)
 c.paint("hVerdant","335c47","rough_plaster_03")
 saved_piles=c.piles
 batch("court")
 palace()
 for i in 2:
  batch("suite"+str(i))
  chamber(i)
 for i in 3:
  batch("village"+str(i))
  village(i)
 for i in 3:
  batch("march"+str(i))
  assize(i)
 batch("")
 c.piles=saved_piles
 set_process(true)

# Keep each interior's MultiMesh bounds local, even when city shares a renderer.
func batch(key):
 if group_name!="":
  for tag in c.piles:
   saved_piles[tag+"|"+group_name]=c.piles[tag]
 c.piles={}
 group_name=key

func at(x,z,a=0.0,y=0.0):
 frame=Transform3D(Basis(Vector3.UP,a),Vector3(x,y,z))
func pt(x,y,z):
 return frame*Vector3(x,y,z)
func box(x,y,z,w,h,d,m,rot=Vector3.ZERO):
 c.b(pt(x,y,z),Vector3(w,h,d),m,(frame.basis*Basis.from_euler(rot)).get_euler())
func block(x,y,z,w,h,d,m=""):
 return c.solid(pt(x,y,z),(frame.basis*Vector3(w,h,d)).abs(),m)
func col(x,y,z,r,h,m,t=1.0):
 c.post(pt(x,y,z),r,h,m,t,12)
func disk(x,y,z,r,m,d=.05):
 c.post(pt(x,y,z),r,d,m,1.,24,(frame.basis*Basis(Vector3.RIGHT,PI/2)).get_euler())
func beam(a,b,w,d,m):
 var delta=frame.basis*(b-a)
 var up=delta.normalized()
 var ref=Vector3.BACK if abs(up.z)<.99 else Vector3.RIGHT
 var side=up.cross(ref).normalized()
 c.b(frame*((a+b)*.5),Vector3(w,delta.length()+.012,d),m,Basis(side,up,side.cross(up)).get_euler())
func lamp(x,y,z,r,p,tint="ffb463"):
 var light=OmniLight3D.new()
 light.position=pt(x,y,z)
 light.light_color=Color(tint)
 light.omni_range=r
 light.light_energy=p
 light.omni_attenuation=.86
 light.visible=false
 light.shadow_enabled=false
 add_child(light)
 lamps.append(light)
func _process(dt):
 clock+=dt
 var camera=get_viewport().get_camera_3d()
 if camera==null:return
 var p=camera.global_position
 if clock<.23 and p.distance_squared_to(last)<12:return
 clock=0.;last=p
 for l in lamps:
  l.visible=p.distance_squared_to(l.global_position)<pow(l.omni_range+13,2)

func fire(x,y,z,w,h):
 var f=MeshInstance3D.new()
 f.mesh=QuadMesh.new()
 f.mesh.size=Vector2(w,h)
 f.material_override=ShaderMaterial.new()
 f.material_override.shader=preload("res://fire.gdshader")
 f.position=pt(x,y+h*.5,z)
 f.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 f.visibility_range_end=45.
 add_child(f)
func candle(x,y,z,h=.26):
 col(x,y+.025,z,.115,.05,"hBrass")
 col(x,y+h*.5,z,.058,h,"linen")
 col(x,y+h+.06,z,.044,.135,"flame",.05)
func crown_light(x,z,y,r):
 col(x,y+1.64,z,.037,3.32,"iron")
 col(x,y,z,r,.118,"iron")
 col(x,y+.057,z,r+.012,.04,"hBrass")
 col(x,y-.185,z,.28,.38,"gold",1.45)
 col(x,y-.43,z,.096,.18,"lit")
 for j in 10:
  var dx=r*.93*cos(j*TAU/10)
  var dz=r*.93*sin(j*TAU/10)
  candle(x+dx,y+.08,z+dz,.31)
  if j%2==0:beam(Vector3(x+dx,y,z+dz),Vector3(x,y+1.35,z),.036,.036,"gold")
 lamp(x,y-.42,z,10.2,2.35)
func banner(x,y,z,w,h,m):
 box(x,y,z,w,h,.08,m)
 for k in [-1,1]:
  box(x+k*w*.435,y,z+.053,.045,h,.03,"hBrass")
  box(x+k*w*.22,y-h*.51,z,w*.46,h*.18,.07,m,Vector3(0,0,k*.21))
 box(x,y+h*.51,z,w+.35,.085,.105,"gold")
 disk(x,y,z+.07,w*.234,"hBrass")
 disk(x,y,z+.103,w*.164,m)
 box(x,y,z+.142,w*.19,w*.19,.04,"hBrass",Vector3(0,0,PI/4))
 for k in [-1,1]:
  box(x+k*w*.177,y-w*.26,z+.09,w*.42,.053,.03,"hBrass",Vector3(0,0,k*.42))
func lancet(x,y,z,w,h,lit):
 var shoulder=y+h-w*.63
 box(x,y+(h-w*.63)*.5,z,w,h-w*.63,.08,lit)
 c.put("prism",pt(x,shoulder+w*.30,z),Vector3(w,w*.64,.08),lit,frame.basis.get_euler())
 for k in [-1,1]:
  box(x+k*w*.52,(y+shoulder)*.5,z+.04,.105,shoulder-y,.24,"cut")
  beam(Vector3(x+k*w*.52,shoulder,z+.04),Vector3(x,y+h,z+.04),.118,.23,"cut")
  box(x+k*w*.18,(y+shoulder)*.5,z+.068,.044,shoulder-y,.07,"iron")
 for j in range(1,4):box(x,y+(shoulder-y)*.25*j,z+.077,w,.041,.06,"iron")
 disk(x,shoulder,z+.07,w*.22,"hBrass")
 disk(x,shoulder,z+.107,w*.145,"hAmber")
 box(x,y,z+.06,w+.32,.14,.37,"wall")
func rose(y,z,r):
 disk(0,y,z,r+.36,"cut",.3)
 disk(0,y,z+.18,r+.12,"hBrass")
 disk(0,y,z+.23,r,"iron")
 for i in 16:
  var a=TAU*i/16
  var dx=cos(a);var dy=sin(a)
  var rot=Vector3(0,0,a)
  box(dx*r*.573,y+dy*r*.573,z+.28,r*.58,r*.145,.05,"hDay" if i%2==0 else "hRose",rot)
  disk(dx*r*.845,y+dy*r*.845,z+.31,r*.103,"hAmber")
  disk(dx*r*.475,y+dy*r*.475,z+.32,r*.079,"hAmber" if i%2==0 else "hDay")
  box(dx*r*.62,y+dy*r*.62,z+.36,r*.58,.03,.055,"hBrass",rot)
 disk(0,y,z+.37,r*.343,"hBrass")
 disk(0,y,z+.42,r*.307,"hRose")
 disk(0,y,z+.47,r*.235,"hAmber")
 for i in 8:box(0,y,z+.5,r*.59,.043,.04,"gold",Vector3(0,0,PI*i/8))
 disk(0,y,z+.56,r*.115,"lit")
func pier(x,z,h):
 block(x,h*.5,z,1,h,1)
 col(x,h*.5,z,.49,h,"hStone")
 for dx in [-1,1]:
  for dz in [-1,1]:col(x+dx*.32,h*.5,z+dz*.32,.135,h,"cut")
 for y in [.15,.45,h-.47,h-.17]:
  box(x,y,z,1.35,.25,1.35,"cut")
  box(x,y+.146,z,1.22,.055,1.22,"hBrass")
func truss(z):
 for k in [-1,1]:
  pier(7.8*k,z,7.6)
  beam(Vector3(k*7.8,7.44,z),Vector3(k*5.55,10.2,z),.59,.8,"cut")
  beam(Vector3(k*5.55,10.2,z),Vector3(0,12.43,z),.53,.8,"cut")
  beam(Vector3(k*7.75,7.28,z),Vector3(k*5.51,10,z),.108,.84,"hBrass")
  beam(Vector3(k*5.51,10,z),Vector3(0,12.21,z),.108,.84,"hBrass")
  box(k*9.7,7.68,z,4.8,.56,.7,"beam")
  beam(Vector3(k*7.84,6.25,z),Vector3(k*10.35,7.6,z),.26,.46,"beam")
  box(k*8.33,10.63,z,7.42,.42,.38,"beam")
  box(k*7.8,10.08,z,.53,5.2,.53,"beam")
  box(k*5.54,11.47,z,.37,2.62,.36,"beam")
  banner(7.8*k,5.04,z+.63,1.59,3.74,"hVelvet")
func exit_door(x,z,w,h):
 box(x,h*.5,z,w+.47,h+.42,.21,"cut")
 for j in 12:box(x+w*(j-5.5)/12,h*.5,z+.14,w/12-.01,h,.12,"oak")
 for k in [-1,1]:
  for y in [.18,.79]:
   box(x+w*.26*k,y*h,z+.24,w*.46,.114,.067,"iron")
   for j in 3:disk(x+w*(.12+.13*j)*k,y*h,z+.296,.037,"hBrass")
  disk(x+k*.15,h*.46,z+.22,.114,"gold",.123)
 box(x,h+.19,z+.12,w+.72,.18,.36,"hBrass")
func rug(x,z,w,d,m):
 box(x,.012,z,w,.021,d,m)
 for k in [-1,1]:
  for offset in [.12,.23]:box(x+k*(w*.5-offset),.028,z,.037,.009,d-.12,"hBrass")
  box(x,.027,z+k*(d*.5-.16),w-.25,.009,.067,"hBrass")
func throne(x,z,m):
 block(x,1.61,z-.35,1.54,2.23,.36,"beam")
 box(x,1.67,z-.13,1.16,2.03,.16,m)
 block(x,.8,z+.18,1.54,.58,1,"oak")
 box(x,1.11,z+.18,1.41,.17,1,m)
 for k in [-1,1]:
  col(x+k*.758,1.78,z-.3,.094,2.5,"hBrass")
  col(x+k*.758,3.22,z-.3,.14,.47,"gold",.04)
  col(x+k*.72,1.13,z+.61,.09,.71,"gold")
  box(x+k*.72,1.45,z+.16,.19,.12,1.21,"hBrass")
  beam(Vector3(x+k*.72,2.65,z-.31),Vector3(x,3.11,z-.31),.16,.21,"hBrass")
 disk(x,2.32,z-.01,.255,"hBrass")
 disk(x,2.32,z+.04,.16,"lit")
func palace():
 at(300,0)
 block(0,-.24,.5,24.6,.48,45.7,"hStone")
 block(0,13,.5,25,.52,46,"beam")
 for k in [-1,1]:
  block(0,6.5,.5+22.5*k,24.6,13,.51,"hSable")
  block(k*12,6.5,-14.25,.5,13,15.5,"hSable")
  block(k*12,6.5,10.75,.5,13,24.5,"hSable")
  block(k*12,9,-4,.5,8,5,"hSable")
  block(k*7.7,5.05,5,8.6,10.1,.59,"cut")
  block(k*3.53,3.21,5,.56,6.42,1.04,"wall")
  beam(Vector3(k*3.43,5.55,5),Vector3(0,8.55,5),.56,.96,"hBrass")
  banner(k*5.48,4.75,5.44,2.28,5.8,"hVelvet")
  for z in [7,17]:
   col(k*3.75,.76,z,.28,1.52,"iron")
   col(k*3.75,1.6,z,.25,.39,"hBrass",1.75)
   col(k*3.75,1.76,z,.39,.054,"lit")
   for t in 5:
    box(k*3.75,1.81,z,.74,.083,.115,"beam",Vector3(0,t*.67,.15))
   fire(k*3.75,1.78,z,1.12,1.54)
   block(k*3.75,.84,z,.73,1.68,.73)
  for z in range(-19,23,3):
   box(k*6.47,.009,z,.096,.016,2.82,"gold")
   box(k*6.47,.013,z+1.42,.31,.015,.31,"gold",Vector3(0,PI*.25,0))
  for x in [4.75,6.55,9.45]:lancet(x*k,1.55,-21.68,1.38,9.44,"hDay")
  throne(k*1.53,-18.75,"hVelvet" if k<0 else "hBlue")
  for j in range(4):
   col(k*(3.47+j*.17),5.94,-20.6,.21,11.88,"hVelvet")
  for z in [-16,12]:
   table(k*9.7,z,2.3,1.18)
   for i in [-1,0,1]:vessel(k*9.7+i*.54,.94,z,i+1)
   candle(k*9.7,.93,z+.43)
   stool(k*9.7,z+1.44)
  for z in [-9.3,1.3]:
   # Bracketed side benches face the floor of the court.
   block(k*10.76,.264,z,1.11,.528,3.82,"oak")
   box(k*11.29,.941,z,.16,1.42,3.96,"beam")
   box(k*10.76,.573,z,.99,.097,3.65,"hVelvet")
   for j in [-1,1]:
    col(k*10.28,.737,z+1.84*j,.079,.46,"hBrass")
    box(k*10.82,.974,z+1.84*j,1.19,.094,.129,"oak")
  # A rack of ceremonial halberds.
  block(8.86*k,.61,20,4.1,1.22,.66,"beam")
  for j in range(-3,4):
   var x=k*8.86+j*.55
   col(x,1.57,19.93,.045,3.14,"oak")
   col(x,3.24,19.93,.114,.52,"iron",.015)
   box(x-.118,2.94,19.93,.32,.32,.074,"grey",Vector3(0,0,.37))
   col(x,2.8,19.93,.072,.08,"gold")
 block(0,10.64,5,7.32,4.28,.62,"cut")
 # Stone infill above the two carved door ribs.
 for k in [-1,1]:
  for j in 12:
   var rib_h=.246*(j+1)
   box(k*(.143+.284*j),8.55-rib_h*.5,5,.285,rib_h,.48,"cut")
   box(k*(.143+.284*j),8.53-rib_h,5.04,.046,.29,.99,"cut")
  box(k*5.58,8.79,5.36,4.39,.16,.24,"wall")
  lamp(k*3.64,2.36,17,6.8,1.54)
 for z in [-19,-11,-3,5,13,21]:truss(z)
 for x in range(-10,11,2):box(x,12.6,.5,.19,.37,45,"oak")
 for k in [-1,1]:
  for z in [-15,-7,1,9,17]:
   beam(Vector3(k*7.8,7.6,z-4),Vector3(k*7.8,10.1,z),.36,.38,"wall")
   beam(Vector3(k*7.8,10.1,z),Vector3(k*7.8,7.6,z+4),.36,.38,"wall")
 rug(0,4,4.6,36.76,"hVelvet")
 for z in range(-13,22,3):
  box(0,.031,z,.29,.012,.29,"gold",Vector3(0,PI*.25,0))
  for k in [-1,1]:box(k*.42,.031,z,.33,.01,.042,"gold")
 # Three visually stepped courses over a smooth walkable incline.
 block(0,.26,-19.13,11,.52,5.61,"cut")
 var incline=block(0,.173,-15.46,11,.16,1.86)
 incline.rotation.x=atan(.52/1.78)
 for j in 5:
  box(0,.052*(j+1),-14.728-j*.36,11,.104*(j+1),.36,"wall")
  box(0,.104*(j+1),-14.553-j*.36,11,.018,.02,"gold")
 rose(7.39,-21.67,3.48)
 for z in [15,1]:crown_light(0,z,6.33,1.16)
 for k in [-1,1]:
  crown_light(k*5.1,-11,6.04,.91)
  lamp(k*1.5,3.3,-16.67,5.15,1.35,"ffbd76")
 for k in [-1,1]:
  lamp(k*3.65,2.39,7.4,7,1.65)
  lamp(k*5,4.5,-17.1,9,2.5,"97baff")
  for z in [-17,-10,2,10,17]:
   at(300+11.66*k,z,-k*PI/2)
   for j in [-1,1]:lancet(j*1.07,2,0,1.5,6.63,"hDay")
  at(300+11.66*k,-4,-k*PI/2)
  banner(0,7.23,0,3.6,3.03,"hBlue" if k<0 else "hVelvet")
 at(300,22.63,PI)
 exit_door(0,0,4.37,5.07)

func table(x,z,w,d):
 block(x,.45,z,w,.9,d)
 box(x,.84,z,w,.17,d,"oak")
 for k in [-1,1]:
  box(x+k*(w*.5-.26),.41,z,.19,.82,d*.77,"beam")
  box(x+k*(w*.5-.26),.12,z,.31,.2,d*.95,"oak")
 box(x,.34,z,w-.17,.124,.174,"oak")
func stool(x,z):
 block(x,.27,z,.67,.54,.67)
 col(x,.48,z,.36,.115,"oak")
 for i in 3:col(x+.223*cos(i*TAU/3),.221,z+.223*sin(i*TAU/3),.051,.44,"beam")
func vessel(x,y,z,t):
 var m=["sea","hVelvet","gold","leaf","grey","hBlue"][posmod(t,6)]
 var h=.21+.064*posmod(t,4)
 col(x,y+h*.54,z,.128,h,m,.89)
 col(x,y+h+.043,z,.111,.088,m,.48)
 col(x,y+h+.147,z,.053,.144,m)
 col(x,y+h+.21,z,.061,.05,"gold")
func parchment(x,y,z):
 box(x,y+.012,z,.62,.018,.43,"linen")
 for k in [-1,1]:box(x+k*.31,y+.043,z,.062,.062,.47,"hIvory")
 for j in 6:box(x,y+.025,z+.042*j-.102,.39-.038*(j%3),.006,.008,"oak")
 disk(x+.176,y+.03,z+.169,.044,"wine")
func shelf(x,z,w,kind):
 block(x,1.49,z,w,2.98,.54,"beam")
 for k in [-1,1]:box(x+k*(w*.5-.08),1.56,z+.24,.129,3.12,.58,"oak")
 for j in 6:
  var y=.22+j*.553
  box(x,y,z+.226,w,.1,.65,"oak")
  box(x,y+.035,z+.56,w,.026,.02,"gold")
  if j==5:continue
  if kind==1 or (kind==3 and j%2==0):
   for i in int((w-.33)/.39):
    var h=y+.052
    var px=x-w*.5+.33+i*.39
    if kind==1:vessel(px,h,z+.367,i+j*2)
    else:
     box(px,h+.187,z+.393,.36,.36,.30,"oak")
     box(px,h+.176,z+.557,.171,.071,.027,"gold")
  else:
   var cursor=x-w*.5+.163
   while cursor < x+w*.5-.34:
    var thick=rng.randf_range(.1,.19)
    var h=rng.randf_range(.265,.435)
    var m=["hVelvet","sea","beam","hBlue","leaf","oak"][rng.randi_range(0,5)]
    box(cursor+thick*.5,y+.05+h*.5,z+.39,thick-.007,h,.304,m)
    box(cursor+thick*.5,y+.136,z+.547,thick-.006,.024,.021,"gold")
    cursor+=thick
func hearth(x,z):
 block(x,1.81,z,3.72,3.62,1.12,"cut")
 box(x,1.1,z+.58,2.48,2.2,.08,"black")
 for k in [-1,1]:
  block(x+k*1.52,1.11,z+.51,.62,2.22,1.07,"wall")
  candle(x+1.47*k,2.445,z+.72,.36)
 block(x,.115,z+1.12,3.91,.23,1.39,"wall")
 box(x,2.315,z+.37,4.19,.26,1.66,"oak")
 box(x,4.43,z,2.61,3,1.05,"cut")
 for j in 9:
  box(x,.369+j*.036,z+.97,2,.163,.156,"beam",Vector3(0,j*.17-.64,.06*sin(j)))
  if j%2==1:fire(x+(j-4)*.212,.37,z+1.121,1.13,1.17+.43*abs(sin(j*8.5)))
 lamp(x,1.23,z+1.75,6.8,2.81,"ff782e")
func chest(x,z):
 block(x,.49,z,1.76,.98,.91,"oak")
 for k in [-1,1]:box(x+k*.59,.51,z,.116,1.026,.953,"iron")
 box(x,.74,z,1.8,.06,.961,"iron")
 box(x,.711,z+.517,.19,.21,.09,"gold")
func chamber(i):
 var s=2*i-1
 var x=300+s*19
 at(x,0)
 block(0,-.2,-4,14,.4,16,"oak")
 block(0,6,-4,14.5,.4,16.5,"beam")
 block(s*7,3,-4,.5,6,16,"plaster")
 for k in [-1,1]:
  block(0,3,-4+8*k,14,6,.46,"hStone")
  lancet(k*4.83,1,-11.69,1.72,4.1,"hDay")
  for j in range(-6,7,2):box(j,5.69,-4,.24,.28,16.2,"oak")
 for j in [-10,-6,-2,2]:
  box(0,5.46,j,14,.32,.33,"beam")
  box(s*6.62,2.77,j,.33,5.55,.33,"beam")
 rug(0,-3.55,6.2,10.03,"hBlue" if i==0 else "hVelvet")
 table(0,-6,4.37,1.28)
 if i==0:
  # Socket for the removable stone mounted by the campaign.
  col(0,1.025,-6,.385,.21,"iron",.82)
  col(0,1.2,-6,.21,.19,"hBrass",1.89)
  col(0,1.31,-6,.345,.047,"lit")
  for j in 6:
   col(.337*cos(j*PI/3),1.351,-6+.337*sin(j*PI/3),.033,.31,"gold",.11)
  parchment(.93,.929,-5.81)
 else:
  box(0,1.01,-6,1.17,.157,.766,"beam")
  box(0,1.08,-6,1.12,.095,.712,"linen")
  box(0,1.145,-6,1.185,.049,.771,"hVelvet")
  box(0,1.182,-6,.08,.031,.791,"gold")
  col(0,1.209,-6,.132,.045,"berry")
  col(0,1.239,-6,.057,.018,"hBrass",.85)
 candle(-1.73,.933,-5.69,.49)
 candle(1.85,.933,-6.29,.32)
 crown_light(0,-3.91,3.86,.88)
 for k in [-1,1]:shelf(k*2.05,-11.39,3.86,1 if i==0 else 0)
 if i==0:
  for j in range(6):
   vessel(-1.42+.51*j,.927,-6.41,j)
  # Distilling furnace and tapered copper still.
  block(-4.69,.615,-6,2.26,1.23,2.02,"cut")
  box(-4.69,.56,-4.972,1.13,.75,.04,"iron")
  box(-4.69,.56,-4.94,.91,.53,.044,"lit")
  for j in range(-3,4):box(-4.69+j*.13,.56,-4.89,.051,.57,.061,"iron")
  col(-4.69,1.69,-6,.75,.97,"gold",.74)
  col(-4.69,2.43,-6,.57,.59,"hBrass",.24)
  col(-4.69,3.05,-6,.138,.69,"gold")
  beam(Vector3(-4.69,3.39,-6),Vector3(-3.22,3.39,-6),.21,.21,"gold")
  beam(Vector3(-3.22,3.39,-6),Vector3(-2.64,1.03,-6),.15,.15,"gold")
  col(-2.61,.46,-6,.31,.92,"iron")
  col(-2.61,.93,-6,.25,.038,"hMint")
  lamp(-3.3,1.56,-5,4.56,1.34,"77ffe7")
  table(-4.5,.86,3,.99)
  for j in range(6):vessel(-5.71+j*.46,.93,.89,j)
  stool(-4.27,-.15)
 else:
  chest(4,-1)
  # Ochre playbill tucked under the brass hasp.
  box(4,1.019,-1,.61,.024,.742,"hAmber")
  box(4,1.041,-1.167,.27,.021,.193,"hVelvet",Vector3(0,.7,0))
  for j in 4:box(4,1.045,-.96+j*.057,.42-j*.046,.021,.021,"oak")
  block(4.42,.38,-6,3.25,.76,2.53,"oak")
  box(4.42,.86,-6,3.32,.25,2.51,"linen")
  box(4.13,1.013,-6,2.53,.17,2.56,"hVelvet")
  for z in [-7.22,-4.78]:
   for j in [2.81,6.04]:col(j,1.84,z,.091,3.68,"gold")
   box(4.41,3.22,z,3.24,.42,.13,"hVelvet")
  box(4.41,3.52,-6,3.57,.24,2.81,"hVelvet")
  for k in [-1,1]:
   box(5.71,1.083,-6+k*.56,.49,.223,.83,"hIvory")
  vessel(1.39,.94,-6,1)
  stool(.49,-7.54)
  lamp(4,2.42,-6,5.21,1.48)
 at(x+s*6.64,-4,-s*PI/2)
 for j in [-5.87,-1.92,1.92,5.87]:
  lancet(j,1.72,0,1.48,3,"hDay")
 at(x,3.65,PI)
 banner(0,3.34,0,2.51,3.09,"hBlue" if i==0 else "hVelvet")
# The ibis appears again above the writing table, aligned with the entry.
func mural(x,y,z,w,lintel=false):
 var face=MeshInstance3D.new()
 face.mesh=QuadMesh.new()
 face.mesh.size=Vector2(w,w*.2 if lintel else w)
 face.material_override=c.mats.ibis
 if lintel:
  face.material_override=c.mats.ibis.duplicate()
  face.material_override.set_shader_parameter("paint",preload("res://thoth/lintel.svg"))
 face.transform=frame*Transform3D(Basis.IDENTITY,Vector3(x,y,z))
 face.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 face.visibility_range_end=55.
 add_child(face)

func archive():
 var pigment=ShaderMaterial.new()
 pigment.shader=preload("res://thoth/fresco.gdshader")
 pigment.set_shader_parameter("paint",preload("res://thoth/ibis.svg"))
 pigment.set_shader_parameter("lime",preload("res://rose/lime.jpg"))
 pigment.set_shader_parameter("relief",preload("res://rose/lime_nr.jpg"))
 c.mats.ibis=pigment
 c.shapes.papyrus=preload("res://thoth/column.gd").turn()
 c.paint("faience","ffffff","rough_plaster_03",2.1)
 c.mats.faience.vertex_color_use_as_albedo=true
 c.paint("reedLight","98d5ed","",1,.45)
 box(0,2.65,-6.50,4.36,4.28,.31,"hBlue")
 mural(0,2.65,-6.327,4.12)
 for k in [-1,1]:
  box(0,2.64+k*2.13,-6.32,4.82,.15,.27,"hBrass")
  c.put("papyrus",pt(k*2.34,0,-6.49),Vector3(1,5,1),"faience")
  box(k*2.34,5,-6.49,.77,.29,.77,"hIvory")
  for z in [-4.5,-1.5,1.5,4.5]:
   # Recessed stone screens, high enough for the clerks to work below.
   box(k*6.61,2.87,z,.12,2.48,1.82,"hBlue")
   for j in range(-2,3):
    box(k*6.52,2.87,z+j*.334,.08,2.17,.226,"reedLight")
   for y in [1.65,4.08]:
    box(k*6.48,y,z,.34,.19,1.99,"hIvory")
    box(k*6.285,y,z,.065,.076,2.02,"hBrass")
  for z in [-3,0,3]:
   c.put("papyrus",pt(k*6.56,0,z),Vector3(1,5,1),"faience")
  for z in [-1.89,-6.26]:
   var x=k*(4.73 if z>-3 else 4.63)
   var w=3.20 if z>-3 else 4.03
   box(x,3.12,z+.23,w,.21,.67,"sea")
   box(x,3.26,z+.23,w+.13,.09,.78,"hBrass")
  # Catalogued bundles of rolled records at the scribe's station.
  for j in 5:
   c.post(pt(4.64*k+.86,.996+.102*(j/3),3.4+.114*(j%3-1)+.054*(j/3)),.056,.56,"hIvory",1.,12,Vector3(0,0,PI/2))
 # Painted spread wings above the return door.
 box(0,3.57,6.48,5.24,1.13,.25,"sea")
 for k in [-1,1]:
  box(0,3.57+k*.55,6.33,5.47,.11,.31,"hBrass")
  box(k*1.21,1.52,6.617,.28,3.04,.285,"hIvory")
  box(k*1.21,1.52,6.46,.091,3.04,.052,"sea")
 frame.basis=Basis(Vector3.UP,PI)
 mural(0,3.57,-6.337,5.19,true)
 frame.basis=Basis.IDENTITY
 # Use the same two light slots as the old chandelier and rose window.
 lamp(-1.28,2.11,-1.7,8.8,3.5,"ffae59")
 lamp(2.78,3.24,-3.42,7.1,3.85,"75caff")

func archive_porch():
 at(-120,130,PI)
 # Sheath the two existing canopy posts, retaining their collision.
 for k in [-1,1]:
  c.put("papyrus",pt(k*1.82,0,1.72),Vector3(.63,3.1,.63),"faience")
  box(k*1.82,3.05,1.72,.56,.16,.52,"hBrass")
 box(0,5.43,.36,2.09,2.1,.83,"hBlue")
 mural(0,5.43,.788,2.)
 for y in [4.37,6.49]:box(0,y,.69,2.31,.12,.35,"hBrass")

func village(i):
 var x=400+50*i
 at(x,0)
 var wall=["plaster","hStone","grey"][i]
 var cloth=["hVerdant","hBlue","hVelvet"][i]
 block(0,-.19,0,14.5,.38,14.5,"oak" if i!=1 else "hStone")
 block(0,5.44,0,14.6,.34,14.6,"beam")
 for k in [-1,1]:
  block(k*7,2.69,0,.44,5.38,14.45,wall)
  block(0,2.69,k*7,14.4,5.38,.44,wall)
  for y in [.34,1.16,4.17]:
   box(k*6.74,y,0,.19,.146,14,"beam")
   box(0,y,k*6.74,14,.146,.19,"beam")
  for z in range(-6,7,3):
   if i!=1 or absi(z)==6:box(k*6.56,2.61,z,.33,5.22,.32,"beam")
   beam(Vector3(k*6.55,3.46,z),Vector3(k*4.76,5.06,z),.22,.28,"beam")
 for z in range(-6,7,3):box(0,5.11,z,13.9,.27,.33,"oak")
 for j in range(-6,7,2):box(j,5.04,0,.135,.13,13.8,"beam")
 # Keep the archive door planks beyond the wall-retracted camera near plane.
 at(x,6.85 if i==1 else 6.67,PI)
 exit_door(0,0,1.97,2.64)
 for k in [-1,1]:
  at(x+k*6.62,0,-k*PI/2)
  for z in [-4.5,-1.5,1.5,4.5]:
   if i!=1:lancet(z,1.22,0,1.54,2.56,"hAmber")
 at(x,0)
 rug(0,1.48,3.55,8.45,cloth)
 table(0,-2,4.72,1.08)
 candle(-2,.93,-1.8,.39)
 if i!=1:crown_light(0,.65,3.48,.79)
 if i==0:
  hearth(0,-6.14)
  for k in [-1,1]:
   shelf(4.44*k,-6.26,3.57,1)
   banner(k*4.42,4,-6.45,1.66,1.44,cloth)
   table(k*4.24,1.43,2.4,1.72)
   for dz in [-1,1]:
    stool(k*4.18,1.43+dz*1.46)
    col(4.4*k,.968,1.43+dz*.5,.29,.053,"linen")
    col(4.4*k,1.034,1.43+dz*.5,.193,.15,"gold",.42)
   vessel(4*k,.929,1.41,3)
   candle(4.92*k,.93,1.53)
   for j in range(3):
    var px=k*(3.47+j*.94)
    block(px,.54,5.83,.84,1.08,.84)
    col(px,.54,5.83,.44,1.08,"oak")
    for h in [.16,.85]:col(px,h,5.83,.46,.086,"iron")
  for j in 5:
   col(-1.39+j*.54,1.055,-2,.11,.254,"oak")
   col(-1.39+j*.54,1.177,-2,.119,.043,"gold")
  vessel(1.78,.934,-1.86,2)
 elif i==1:
  for k in [-1,1]:
   shelf(k*4.63,-6.26,3.93,0)
   shelf(k*4.73,-1.89,3.11,0)
   table(4.64*k,3.41,2.91,1.22)
   stool(4.66*k,4.62)
   parchment(4.64*k,.931,3.4)
   candle(4.02*k,.94,3.14)
   for j in [-1,1]:
    box(4.6*k,.4,3.4+j*.2,2.5,.066,.094,"gold")
  archive()
  parchment(0,.94,-1.86)
  for j in range(6):box(1.41,.968+j*.104,-1.95,.64,.09,.42,cloth if j%2 else "oak",Vector3(0,j*.24,0))
  batch("porch")
  archive_porch()
 else:
  shelf(-4.63,-6.29,3.86,3)
  hearth(4.46,-6.12)
  table(0,-5.94,4.51,.99)
  for j in range(5):
   box(-1.71+.85*j,2.05,-6.51,.083,1.53,.119,"oak")
   box(-1.71+.85*j,2.68,-6.42,.52,.34,.16,"iron")
  for k in [-1,1]:
   table(k*4.61,.89,2.8,1.26)
   chest(k*4.83,4.85)
   for j in range(3):
    box(k*4.59,.97+j*.14,.86,2.54,.133,.34,"oak",Vector3(0,j*.07,0))
  # Press screw and cider vat.
  for k in [-1,1]:col(-4.6+k*.84,2.01,.87,.123,2.35,"beam")
  box(-4.6,3.14,.87,2,.23,.34,"beam")
  col(-4.6,2.53,.87,.129,2.26,"iron")
  for j in 13:col(-4.6,2.1+j*.113,.87,.174,.034,"gold")
  box(-4.6,3.59,.87,1.57,.103,.16,"oak")
  col(-4.6,1.94,.87,.644,.19,"beam")
  col(-4.6,1.59,.87,.663,.42,"oak")
  col(-4.6,1.6,.87,.676,.106,"iron")
  # Glassblower's polishing stand, bench and blowpipes.
  # https://allaboutglass.cmog.org/definition/blowing
  box(0,.99,-2,1.81,.13,.87,"iron")
  for k in [-1,1]:
   col(k*.56,1.36,-2,.054,.73,"gold")
   col(k*.56,1.768,-2,.085,.113,"hBrass",.42)
  disk(0,1.53,-2,.545,"hBrass",.125)
  disk(0,1.53,-1.926,.471,"hMint")
  disk(0,1.53,-1.89,.42,"sea")
  box(-.127,1.61,-1.858,.091,.51,.023,"hDay",Vector3(0,0,-.63))
  box(.021,1.508,-1.854,.032,.47,.025,"hDay",Vector3(0,0,-.63))
  for j in 3:
   beam(Vector3(3.45,1.418,.62+j*.23),Vector3(5.48,1.418,.62+j*.23),.043,.043,"iron")
   col(5.55,1.421,.62+j*.23,.115,.18,"hMint" if j%2 else "hAmber")
  for j in range(4):vessel(3.68+j*.56,1.327,.65,j)
  lamp(-3.92,2.7,2.62,5.83,1.53)

func assize(i):
 var x=550+i*50
 var hue=["hVerdant","hBlue","hVelvet"][i]
 var stone=["sandstone","hSable","lime"][i]
 at(x,0)
 block(0,-.21,0,16,.42,14,"hStone")
 block(0,7,0,16,.34,14,"beam")
 for k in [-1,1]:
  block(k*8,3.5,0,.44,7,14,stone)
  block(0,3.5,k*7,16,7,.44,stone)
  for z in [-5,0,5]:
   block(5*k,3.2,z,.84,6.4,.84)
   col(5*k,3.2,z,.51,6.4,"hIvory",.76)
   for y in [.3,5.96,6.27]:col(5*k,y,z,.65,.24,"hBrass")
   beam(Vector3(5*k,4.73,z),Vector3(2*k,6.67,z),.29,.28,"oak")
   box(0,6.61,z,15.9,.37,.42,"oak")
  lancet(k*3,1.1,-6.67,1.72,4.57,["hAmber","hDay","hRose"][i])
  shelf(6*k,-6.3,3,i)
  lamp(3*k,3,-4,7,1.6,["ffc37e","a7ddff","ff795a"][i])
 rug(0,.4,4,10,hue)
 crown_light(0,1,4.5,1.3)
 banner(0,5.6,-6.58,2.5,3,hue)
 table(0,-3,4.3,1.33)
 candle(-1.65,.93,-3)
 candle(1.65,.93,-3)
 match i:
  0:
   for j in 6:vessel(-1+j*.4,.93,-3,j)
   for j in 4:c.barrel(pt(-7,.46,1+j))
  1:
   for j in 3:parchment(j-1,.93,-3)
   for j in 5:
    col(-2+j,1.6,-5.6,.12,3.-absf(2-j)*.6,"hBrass")
  2:
   for j in 9:col(0,1+j*.12,-3,1.-j*.09,.13,"hBrass" if j%2 else "hSable")
   for k in [-1,1]:throne(3.5*k,-5,hue)
 at(x,6.68,PI)
 exit_door(0,0,2.4,3)
