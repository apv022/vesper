extends RefCounted
# Vesper's four-day calendar is fictional. The moving shadow, streamers and
# warm horizon draw on https://science.nasa.gov/feature/solar-eclipse-guide/
# Solar barque study: https://www.metmuseum.org/art/collection/search/553813
const ECLIPSE := 2
const SOLSTICE := 4
const PEAK := 9.5
const EDGE_COST := 4
var _g
var _clock
var day := 1
var _s: Dictionary:
 get: return _g.state

func setup(game, climate) -> void:
 _g=game
 _clock=climate
 day=maxi(1,int(_s.get("sun_day",1)))
 _s["sun_day"]=day

func advance(days: int) -> void:
 day+=days
 _s["sun_day"]=day

func kind() -> int:
 return 1+posmod(day-1,4)

func title() -> String:
 if kind()==ECLIPSE and absf(_clock.hour-PEAK)<1.0:
  return "Totality" if absf(_clock.hour-PEAK)<.19 else "Solar eclipse"
 if kind()==SOLSTICE and _clock.hour>=5. and _clock.hour<19.:
  return "Solstice"
 return ""

func bonus() -> int:
 return 9 if _g!=null and _s.get("sun_edge",false) else 0

func _next(event: int,h: float) -> int:
 var d:=posmod(event-kind(),4)
 return day+d+(4 if d==0 and _clock.hour>=h else 0)

func open_book(note: String="") -> void:
 var eclipse_day:=_next(ECLIPSE,9.4)
 var bright_day:=_next(SOLSTICE,8.4)
 var text:="Ra’s almanac   ·   Day %d   ·   %02d:%02d"%[day,int(_clock.hour),int(fmod(_clock.hour,1.)*60.)]
 if not title().is_empty():text+="   ·   "+title()
 text+="\nThe sky repeats every four days. Waiting is optional."
 text+="\n1    Wait for the eclipse     ·    Day %d, 09:24"%eclipse_day
 text+="\n2    Wait for the solstice    ·    Day %d, 08:24"%bright_day
 text+="\n\n"+("Ra’s tincture is in your pack. One drop always remains." if _s.get("sky",false) else "Awaken Ra’s mirrors and draw the sun to learn both recipes.")
 text+="\n3    Eclipse   ·   Black glass   ·   "+("Forged, +9 attack" if bonus()>0 else "4 copper for +9 attack forever")
 text+="\n4    Solstice   ·   Sun cordial   ·   1 loaf for a healing draught"
 text+="\n%d copper    ·    %d %s    ·    "%[int(_s.get("coins",0)),int(_s.get("bread",0)),"loaf" if _s.get("bread",0)==1 else "loaves"]
 text+=("Full flask   ·   "+_g.instruction("P to drink when hurt","More → Draught to heal") if _s.get("draught",false) else "Empty flask")
 if note!="":text+="\n\n"+note
 text+="\n"+_g.instruction("B or E    Close","Tap Close")
 _g.screen(text)
 _g.menu="solar"

func _wait(event: int) -> void:
 var h:=9.4 if event==ECLIPSE else 8.4
 var next_day:=_next(event,h)
 _g.screen("")
 _clock.set_conditions(h,0,next_day)
 if _g.you.body.global_position.x<=250.:
  var ray: Vector3=_clock.sun_vector()
  _g.yaw=atan2(-ray.x,-ray.z)
  _g.tilt=clampf(asin(ray.y)-.14,-.5,.69)
  _g.update_cam()
 _g.write_save()
 _g.say(("The sky darkens around Ra’s barque." if event==ECLIPSE else "A long day begins in the east.")+"   "+_g.instruction("B   Recipes","Solar   ·   Recipes"))

func choice(key: int) -> bool:
 if _g.menu!="solar":return false
 if key in [KEY_B,KEY_E,KEY_ESCAPE,KEY_ENTER]:
  _g.screen("")
  return true
 if key not in [KEY_1,KEY_2,KEY_3,KEY_4]:return false
 if _g.story.combat_near or _s.get("duel",false):
  open_book("Leave combat before waiting or crafting.")
  return true
 if key==KEY_1 or key==KEY_2:
  _wait(ECLIPSE if key==KEY_1 else SOLSTICE)
  return true
 if not _s.get("sky",false):
  open_book("Find Ra’s tincture at the sanctuary on the northern road.")
  return true
 if key==KEY_3:
  if bonus()>0:open_book("The black glass already holds its edge.")
  elif kind()!=ECLIPSE or title()=="":open_book("Forge during an eclipse, 08:30–10:30. "+_g.instruction("Press 1 to wait.","Tap 1 to wait."))
  elif _s.coins<EDGE_COST:open_book("Four copper pieces are needed for the hilt.")
  else:
   _s.coins-=EDGE_COST
   _s["sun_edge"]=true
   _g.write_save()
   open_book("The blade catches a sliver of shadow.   +9 attack")
 else:
  if _s.get("draught",false):open_book("Your flask is already full.")
  elif kind()!=SOLSTICE or title()=="":open_book("Brew on the solstice, 05:00–19:00. "+_g.instruction("Press 2 to wait.","Tap 2 to wait."))
  elif _s.bread<1:open_book("Bring a loaf from Rose Market.")
  else:
   _s.bread-=1
   _s["draught"]=true
   _g.write_save()
   open_book("Warm bread dissolves in the tincture.   "+_g.instruction("P to heal when hurt","More → Draught to heal")+".")
 return true
