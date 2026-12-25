extends Node
## Stereo field recordings, isolated to this scene. See Atmos-Credits.md.
var rain: AudioStreamPlayer
var squall: AudioStreamPlayer
var night: AudioStreamPlayer
var clap: AudioStreamPlayer
var room := 0.0
var strikes := 0

func layer(file: String, repeat: bool) -> AudioStreamPlayer:
 var p := AudioStreamPlayer.new()
 var sample := load("res://audio/weather/"+file+".ogg") as AudioStreamOggVorbis
 if sample:
  sample.loop=repeat
  p.stream=sample
 p.volume_db=-80
 p.name=file
 add_child(p)
 return p

func fade(p: AudioStreamPlayer, target: float, k: float) -> void:
 if not p.stream:return
 if target>0.0002 and not p.playing:p.play()
 var gain := lerpf(db_to_linear(p.volume_db),target,k)
 if target<0.0002 and gain<0.0003:
  if p.playing:p.stop()
  p.volume_db=-80
 else:
  p.volume_db=linear_to_db(maxf(.0001,gain))

func audio(hour:float,weather:int,inside:bool,thunder:bool):
 if DisplayServer.get_name()=="headless":return
 if rain==null:
  rain=layer("rain",true)
  squall=layer("squall",true)
  night=layer("crickets",true)
  clap=layer("thunder",false)
  room=1.0 if inside else 0.0
 var dt := clampf(get_process_delta_time(),.001,.12)
 room=lerpf(room,1.0 if inside else 0.0,1.0-exp(-dt*3.8))
 var h := fposmod(hour,24.0)
 var dark := smoothstep(18.0,20.5,h)+1.0-smoothstep(4.75,6.7,h)
 var outside := lerpf(1.,.16,room)
 var k := 1.0-exp(-dt*1.26)
 fade(rain,(.31 if weather==1 else .46 if weather==2 else 0.0)*outside,k)
 fade(squall,(.47 if weather==2 else 0.0)*outside,k)
 fade(night,dark*(.18 if weather==0 else .071 if weather==1 else .022)*outside,1.0-exp(-dt*.75))
 clap.volume_db=lerpf(-5.,-16.,room)
 if thunder and clap.stream:
  strikes+=1
  clap.pitch_scale=[.98,1.04,.92,1.0][strikes%4]
  clap.play()
