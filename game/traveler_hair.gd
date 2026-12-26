extends RefCounted
# Metres relative to Traveler/Head. The ear roots, brow and collar need
# separate clearance. Each row gives elevation, half-width and rear depth.
const SKULL=[
 Vector3(0,.054,.055),Vector3(.023,.060,.064),Vector3(.045,.065,.075),
 Vector3(.07,.069,.086),Vector3(.10,.073,.095),Vector3(.13,.074,.098),
 Vector3(.16,.074,.097),Vector3(.18,.071,.089),Vector3(.19,.067,.084),
 Vector3(.21,.055,.068),Vector3(.22,.039,.048),Vector3(.226,.012,.018)]
const SIDES=120
const ROWS=19

func radius(y):
 for i in range(1,SKULL.size()):
  if y<=SKULL[i].x:
   return SKULL[i-1].lerp(SKULL[i],inverse_lerp(SKULL[i-1].x,SKULL[i].x,y))
 return SKULL[-1]

func hairline(a):
 var c=cos(a)
 var rim=.038+.086*smoothstep(-.96,-.15,c)+.042*smoothstep(.28,.69,c)
 # Narrow sideburns just forward of the ear.
 rim-=.026*exp(-pow((c-.36)/.118,2.))
 return rim+.005*sin(11*a+.71)+.004*sin(24*a+1.35)+.002*sin(37*a)

func build(traveler):
 if "--classic-traveler" not in OS.get_cmdline_user_args():
  load("res://pathfinder/wayfarer.gd").new().attach(traveler)
  return
 var head=traveler.rig.find_child("Head",true,false)
 var shell=MeshInstance3D.new()
 shell.name="Swept locks"
 var mesh=SurfaceTool.new()
 mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
 for row in ROWS+1:
  var t=float(row)/ROWS
  for i in SIDES:
   var angle=TAU*i/SIDES
   var a=angle+.21*sin(t*PI)+.15*t+.031*sin(14*t+angle*6)
   var y=lerpf(hairline(angle),.226,t)
   var profile=radius(y)
   var ridge=sin(28*angle+sin(5.*angle+t*4.)+.85*sin(t*14.))
   var wave=.5+.5*cos(8*angle+2.*sin(t*4.))
   var end=smoothstep(0.,.17,t)
   var curl=sin(14.*angle+t*4.5)*cos(t*27.+angle*5.)
   var depth=.0053*end+.0013*ridge+.002*wave+.0026*curl
   var crown=.006*smoothstep(.115,.163,y)
   var thick=(.002+maxf(.001,depth)+crown)*(1.-smoothstep(.187,.222,y))
   var vertex=Vector3(sin(a)*(profile.y+thick),y,cos(a)*(profile.z+thick))
   if row==ROWS:vertex=Vector3(0,.23,0)
   var glint=.47+.16*ridge+.19*wave+.09*sin(51*angle+t*4.)+.07*sin(12*t+angle)
   mesh.set_color(Color("09080d").lerp(Color("241b1b"),glint))
   mesh.add_vertex(vertex)
 for row in ROWS:
  for i in SIDES:
   var a=row*SIDES+i
   var b=row*SIDES+(i+1)%SIDES
   for idx in [a,a+SIDES,b]:mesh.add_index(idx)
   if row<ROWS-1:
    for idx in [b,a+SIDES,b+SIDES]:mesh.add_index(idx)
 mesh.generate_normals()
 shell.mesh=mesh.commit()
 var finish=StandardMaterial3D.new()
 finish.vertex_color_use_as_albedo=true
 finish.roughness=.60
 finish.metallic_specular=.32
 shell.material_override=finish
 head.add_child(shell)
