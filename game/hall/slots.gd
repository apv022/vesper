extends RefCounted
## Slot zero is the original campaign file. Never write through it.
const LEGACY = "user://court1.cfg"
const LIMIT = 4 * 1024 * 1024
var slot := 0
var initial: ConfigFile
var expected := ""
var last_error := ""

static func path(id: int) -> String:
 return LEGACY if id == 0 else "user://vesper-%d.cfg" % id

static func number(v) -> bool:
 return (v is int or v is float) and is_finite(v)

static func valid(c: ConfigFile) -> bool:
 for key in ["state", "pos", "hp", "yaw"]:
  if not c.has_section_key("game", key):return false
 var pos = c.get_value("game","pos")
 var hp = c.get_value("game","hp")
 if not pos is Vector3 or not pos.is_finite() or pos.y < -1.5 or pos.length() > 5000:return false
 if not number(hp) or hp <= 0 or hp > 100 or not number(c.get_value("game","yaw")):return false
 var s = c.get_value("game","state")
 if not s is Dictionary:return false
 if s.get("cubit",0) not in [0,1,3,5,7,15] or not s.get("cubit",0) is int:return false
 if s.has("beacon") and (not s.has("river_order") or not s.beacon is int or s.beacon<1 or s.beacon>4):return false
 if s.has("pilot") and (s.get("beacon")!=4 or s.pilot not in ["crown","guild"]):return false
 if s.has("river_order") and (s.river_order not in ["cutters","crossing"] or s.get("cubit",0)!=15):return false
 if s.has("porter_case"):
  if not s.has("pilot") or s.porter_case not in ["heard","wage","rotate" if s.pilot=="guild" else "seal"]:return false
 for key in ["stage","coins","witch","bread"]:
  if not s.get(key) is int:return false
 for key in ["pass","sight","fare"]:
  if not s.get(key) is bool:return false
 if not s.get("dead") is Array or not s.get("mirror") is Array or s.mirror.size() != 3:return false
 for name in s.dead:
  if not name is String:return false
 for m in s.mirror:
  if not m is int or m < 0 or m > 3:return false
 if not s.get("camp") is Vector3 or not s.camp.is_finite():return false
 for pair in [["stage",13],["charter",9],["ritual",4],["weather",2],["witch",3]]:
  var n = s.get(pair[0],0)
  if not n is int or n < 0 or n > pair[1]:return false
 for key in ["hp_table","routines","standing","charges","beds"]:
  if not s.get(key,{}) is Dictionary:return false
 for t in s.get("hp_table",{}).values():
  if not t is Array or t.size() != 4 or not number(t[0]) or not t[1] is Vector3 or not t[1].is_finite() or not t[2] is Vector3 or not t[2].is_finite() or not number(t[3]):return false
 for t in s.get("routines",{}).values():
  if not t is Array or t.size() != 3 or not number(t[0]) or not number(t[1]) or not number(t[2]):return false
 return true

static func read(id: int) -> ConfigFile:
 var file = FileAccess.open(path(id),FileAccess.READ)
 if not file or file.get_length() > LIMIT:return null
 var text = file.get_as_text()
 if id != 0:
  var line = text.get_slice("\n",0)
  text = text.substr(line.length()+1)
  if line != "; vesper-v1 " + text.sha256_text():return null
 if text.contains("Object(") or text.contains("Resource("):return null
 var c = ConfigFile.new()
 if c.parse(text) != OK or not valid(c):return null
 return c

static func newest() -> int:
 var best := -1
 var latest := -1.
 for id in [1,2,3,0]:
  var c = read(id)
  if not c:continue
  var date = c.get_value("hall","saved",0.) if id else 0.
  if number(date) and date > latest:
   latest = date
   best = id
 return best

func prepare(id:int, source:int) -> bool:
 slot = id
 initial = null
 expected = ""
 last_error = ""
 if id < 1 or id > 3:return false
 if FileAccess.file_exists(path(id)):
  if not read(id):return false
  expected = FileAccess.get_sha256(path(id))
  if expected.is_empty():return false
 if source >= 0:
  initial = read(source)
  if not initial:return false
 return true

func commit(c: ConfigFile) -> bool:
 last_error = "Save failed. The last good save was kept."
 if slot < 1 or slot > 3 or not valid(c):return false
 var target = path(slot)
 var temp = target + ".tmp"
 c.set_value("hall","saved",Time.get_unix_time_from_system())
 var body = c.encode_to_text()
 var data = "; vesper-v1 " + body.sha256_text() + "\n" + body
 if data.to_utf8_buffer().size() > LIMIT:return false
 var file = FileAccess.open(temp,FileAccess.WRITE)
 if not file:return false
 file.store_string(data)
 file.flush()
 var ok = file.get_error() == OK
 file.close()
 var digest = data.sha256_text()
 if not ok or FileAccess.get_sha256(temp) != digest:return false
 if FileAccess.file_exists(target) != (expected != "") or (expected != "" and FileAccess.get_sha256(target) != expected):
  last_error = "Save changed on disk. Nothing was replaced."
  return false
 if DirAccess.rename_absolute(ProjectSettings.globalize_path(temp),ProjectSettings.globalize_path(target)) != OK:return false
 expected = digest
 last_error = ""
 return true
