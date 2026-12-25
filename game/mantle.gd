extends RefCounted
# Two damped sections lag behind the shoulders. Positive local Z is
# forward. A positive turn pulls the trailing edge towards local +X.
var fabric=[]
var pitch=Vector2.ZERO
var hem=Vector2.ZERO
var p_velocity=Vector2.ZERO
var h_velocity=Vector2.ZERO
var facing=0.
var ready=false

func reset():
 pitch=Vector2.ZERO;hem=Vector2.ZERO
 p_velocity=Vector2.ZERO;h_velocity=Vector2.ZERO;ready=false

func fit(cloak):
 fabric.clear()
 for i in cloak.mesh.get_surface_count():
  var source=cloak.get_active_material(i)
  if not source is StandardMaterial3D:continue
  var mat=ShaderMaterial.new()
  mat.shader=preload("res://cape.gdshader")
  mat.set_shader_parameter("dye",source.albedo_color)
  mat.set_shader_parameter("wool",source.albedo_texture)
  mat.set_shader_parameter("grain",source.normal_texture)
  mat.set_shader_parameter("relief",source.normal_scale if source.normal_texture else 0.)
  mat.set_shader_parameter("rough",source.roughness)
  mat.set_shader_parameter("metal",source.metallic)
  cloak.set_surface_override_material(i,mat)
  fabric.append(mat)
 cloak.extra_cull_margin=.85

func step(f,dt,time,weather,indoors):
 var body=f.body
 var yaw=body.rotation.y
 var spin=clampf(angle_difference(facing,yaw)/dt,-7.,7.) if ready else 0.
 ready=true;facing=yaw
 var local=body.basis.transposed()*body.get_real_velocity()
 var speed=Vector2(local.x,local.z).length()
 var gust=(.012 if indoors else .039+.029*weather)*(sin(time*1.67)+.57*sin(time*3.47))
 var target=Vector2(clampf(.043*speed-.017*local.y+.019*sin(f.stride),0.,.36),clampf(.058*spin-.051*local.x+gust*cos(yaw),-.45,.45))
 var tuck=sin(PI*maxf(0.,f.dodge))
 if tuck>.01:target*=1.-tuck
 p_velocity+=((target-pitch)*103.-p_velocity*14.)*dt
 pitch+=p_velocity*dt
 h_velocity+=((pitch-hem)*67.-h_velocity*8.4)*dt
 hem+=h_velocity*dt
 var attenuation=1.-tuck
 if f.has("plate") and f.rig==f.plate.model:
  f.plate.drape(pitch*attenuation,hem*attenuation)
  return
 if fabric.is_empty():fit(f.cloak)
 for mat in fabric:
  mat.set_shader_parameter("shoulder",pitch*attenuation)
  mat.set_shader_parameter("swing",hem*attenuation)
  mat.set_shader_parameter("clock",time)
  mat.set_shader_parameter("flutter",attenuation*(.008+.004*speed+.32*absf(gust)))
 f.cloak.rotation.x=.044
 f.cloak.scale.y=1.-.69*tuck
 f.cloak.scale.z=1.-.42*tuck
