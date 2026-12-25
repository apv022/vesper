extends Node3D

# Sky studies: https://www.guerrilla-games.com/read/the-real-time-volumetric-cloudscapes-of-horizon-zero-dawn
# https://docs.godotengine.org/en/stable/tutorials/shaders/shader_reference/sky_shader.html
# The compatibility renderer uses a projected noise field with a cheap cubemap path.
# Time belongs to this campaign. Only elapsed gameplay advances it.
var solar = preload("res://solar.gd").new()
var hour := 16.15
var weather := 0
var _game
var _sky := ShaderMaterial.new()
var _rain := CPUParticles3D.new()
var _streak := ShaderMaterial.new()
var _rng := RandomNumberGenerator.new()
var _wind := 0.0
var _cover := 0.0
var _damp := 0.0
var _flash := 0.0
var _strike := 0.0
var _seconds := 0.0
var _last_draw := 0.0
var _indoors := false
var _low := false
var _road: StandardMaterial3D
var _dry: Color

func setup(game) -> void:
 _game=game
 solar.setup(game,self)
 _rng.randomize()
 _sky.shader=preload("res://climate_sky.gdshader")
 var dome := Sky.new()
 dome.radiance_size=Sky.RADIANCE_SIZE_256 if OS.has_feature("android") else Sky.RADIANCE_SIZE_32
 dome.process_mode=Sky.PROCESS_MODE_REALTIME
 dome.sky_material=_sky
 game.env.sky=dome
 game.env.background_mode=Environment.BG_SKY
 _road=game.city.mats.get("road") as StandardMaterial3D
 if _road: _dry=_road.albedo_color
 _streak.shader=preload("res://climate_rain.gdshader")
 var quad := QuadMesh.new()
 quad.size=Vector2(.032,.48)
 quad.material=_streak
 _rain.mesh=quad
 _rain.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 _rain.local_coords=false
 _rain.direction=Vector3(.2,-1,.094)
 _rain.spread=1.8
 _rain.initial_velocity_min=14.
 _rain.initial_velocity_max=19.
 _rain.gravity=Vector3(0,-1.4,0)
 _rain.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
 _rain.emission_box_extents=Vector3(11.,.9,11.)
 _rain.lifetime=.89
 _rain.preprocess=.7
 _rain.emitting=false
 add_child(_rain)
 _quality()
 var left := float(game.state.get("weather_left",-1.))
 set_conditions(float(game.state.get("hour",hour)),int(game.state.get("weather",weather)),solar.day)
 if left>0.: _seconds=clampf(left,1.,120.)
 _save()

func _quality() -> void:
 _low=_game.low
 _sky.set_shader_parameter("economy",_low)
 _rain.amount=520 if _low else 1450
 _rain.emission_box_extents=Vector3(8.,.6,8.) if _low else Vector3(11.,.9,11.)

func _save() -> void:
 _game.state["hour"]=hour
 _game.state["weather"]=weather
 _game.state["weather_left"]=_seconds

func set_conditions(h: float, w: int, calendar_day: int=-1) -> void:
 if calendar_day>0:solar.advance(calendar_day-solar.day)
 elif h>=24.:solar.advance(floori(h/24.))
 elif h<hour:solar.advance(1)
 hour=fposmod(h,24.)
 weather=clampi(w,0,2)
 _cover=weather*.5
 _damp=1. if weather>0 else 0.
 _seconds=_rng.randf_range(73.,119.)
 _flash=0.
 _strike=_rng.randf_range(4.,11.)
 _indoors=_game.you.body.global_position.x>250.
 _save()
 _paint()
 _drops()
 _sound(false)

func _sound(thunder: bool) -> void:
 if _game.get("atmos")!=null:
  _game.atmos.audio(hour,weather,_indoors,thunder)

func _drops() -> void:
 var show_rain := not _indoors and _cover>.014
 var target: Vector3=_game.you.body.global_position+Vector3(-1.7,10.,-.83)
 _rain.global_position=target
 _rain.visible=show_rain
 if _rain.emitting!=show_rain:
  _rain.emitting=show_rain
  if show_rain:_rain.restart()
 _streak.set_shader_parameter("opacity",minf(.6,_cover*.77)+.14*_flash)

func _process(dt: float) -> void:
 if _game==null:return
 if _game.panel!="":
  _rain.speed_scale=0.0
  return
 if _rain.speed_scale==0.0:_rain.speed_scale=1.0
 hour+=dt/30.
 if hour>=24.:
  solar.advance(floori(hour/24.))
  hour=fposmod(hour,24.)
 _seconds-=dt
 _wind+=dt
 _last_draw+=dt
 var was_inside := _indoors
 _indoors=_game.you.body.global_position.x>250.
 var refresh: bool= _indoors!=was_inside or _game.low!=_low
 if _game.low!=_low:_quality()
 if _seconds<=0.:
  if weather==0:weather=1
  elif weather==1:weather=2 if _rng.randf()<.46 else 0
  else:weather=0
  _seconds=_rng.randf_range(69.,119.)
  _strike=_rng.randf_range(7.,13.)
 _cover=move_toward(_cover,.5*weather,dt*.098)
 _damp=move_toward(_damp,1. if weather>0 else 0.,dt*(.125 if weather>0 else .048))
 var thunder := false
 if _flash>0.:
  _flash=maxf(0.,_flash-dt*3.8)
  refresh=true
 if weather==2 and not _indoors:
  _strike-=dt
  if _strike<=0.:
   _strike=_rng.randf_range(10.,24.)
   thunder=true
   _flash=0. if _game.state.get("mute_flash",false) else .9
   refresh=true
 if _indoors:_flash=0.
 _save()
 _drops()
 _sound(thunder)
 if refresh or _last_draw>=(.22 if _low else .088):
  _paint()
  _last_draw=0.

func sun_vector() -> Vector3:
 # Lengthen the solstice at both ends, with no jump at midnight.
 var extra:=sin(hour*TAU/24.)*1.035 if solar.kind()==solar.SOLSTICE else 0.
 var angle := (hour+extra-6.)*TAU/24.
 return Vector3(.85*cos(angle),.805*sin(angle),.527*cos(angle)-.593*sin(angle)).normalized()

func _paint() -> void:
 var ray:=sun_vector()
 var phase:float=hour-solar.PEAK if solar.kind()==solar.ECLIPSE else 3.
 var transit:=1.-smoothstep(.60,1.,absf(phase))
 var shade:=1.-smoothstep(.16,.66,absf(phase))
 var midsummer:=smoothstep(-.06,.18,ray.y) if solar.kind()==solar.SOLSTICE else 0.
 var day := smoothstep(-.135,.21,ray.y)*(1.-.96*shade)
 var dusk := (1.-smoothstep(.0,.46,absf(ray.y)))*smoothstep(-.24,.0,ray.y)
 _sky.set_shader_parameter("transit",transit)
 _sky.set_shader_parameter("phase_hour",phase)
 _sky.set_shader_parameter("shade",shade)
 _sky.set_shader_parameter("midsummer",midsummer)
 var wet := _cover
 var ambient := Color("768ab5").lerp(Color("c1cbd5"),day).lerp(Color("bea6ac"),dusk*.55)
 var horizon := Color("404862").lerp(Color("d1dbe1"),day).lerp(Color("fb9772"),dusk)
 var blue := Color("0e152e").lerp(Color("466e9a"),day).lerp(Color("383954"),dusk)
 var storm := Color("242d43").lerp(Color("566278"),day)
 horizon=horizon.lerp(Color("ffc177"),midsummer*.64).lerp(Color("ec805e"),.67*shade)
 blue=blue.lerp(Color("176299"),midsummer*.44).lerp(Color("090e24"),shade)
 ambient=ambient.lerp(Color("ffdcb2"),midsummer*.31).lerp(Color("778fc2"),shade)
 _sky.set_shader_parameter("solar",ray)
 _sky.set_shader_parameter("wind",_wind)
 _sky.set_shader_parameter("stars",1.-day)
 _sky.set_shader_parameter("overcast",wet)
 _sky.set_shader_parameter("lightning",_flash)
 _sky.set_shader_parameter("zenith",blue.lerp(storm,wet))
 _sky.set_shader_parameter("horizon",horizon.lerp(storm,wet*.84))
 _sky.set_shader_parameter("aureole",Color("ffe7a5").lerp(Color("ff603a"),dusk))
 _sky.set_shader_parameter("cloud_lit",Color("465475").lerp(Color("f7eddb"),day).lerp(Color("ffa664"),dusk).lerp(storm,wet*.81))
 _sky.set_shader_parameter("cloud_shade",Color("1e263a").lerp(Color("8693a6"),day).lerp(storm,wet))
 var env: Environment=_game.env
 var sun: DirectionalLight3D=_game.sun_key
 var direction := ray if ray.y>=0. else -ray
 sun.look_at(sun.global_position-direction,Vector3.UP)
 var tint := Color("a2befb") if ray.y<0. else Color("ffefcb").lerp(Color("ffad64"),dusk)
 tint=tint.lerp(Color("ffd083"),midsummer*.55)
 sun.light_color=tint.lerp(Color("c4dcff"),_flash)
 var minimum := .38 if ray.y<0. else 1.07
 sun.light_energy=minimum*smoothstep(0.,.33,absf(ray.y))*(1.-wet*.72)*(1.-shade*.967)+_flash*1.48
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color=ambient.lerp(Color("b7c8dc"),wet*.45)
 env.ambient_light_energy=.49+day*.08+_flash*.55
 env.fog_light_color=Color("34405a").lerp(Color("929ba8"),day).lerp(Color("b97f73"),dusk*.7).lerp(storm,wet*.78)
 env.fog_light_color=env.fog_light_color.lerp(Color("e3a573"),midsummer*.47).lerp(Color("49506d"),shade)
 env.fog_sky_affect=.13+wet*.22
 env.fog_density=.007+.013*wet
 _game.city.mats.pane.emission_energy_multiplier=lerpf(1.26,.13,day)
 if _indoors:
  sun.light_energy=.18
  sun.light_color=Color("ffdbb2")
  env.ambient_light_color=Color("c4a88d")
  env.ambient_light_energy=.56
  env.fog_density=.003
 _game.kingdom.ground.set_shader_parameter("wetness",_damp)
 if _road:
  _road.albedo_color=_dry.lerp(_dry*Color(.68,.73,.8),_damp)
  _road.roughness=lerpf(.88,.26,_damp)
  _road.metallic_specular=lerpf(.16,.67,_damp)
