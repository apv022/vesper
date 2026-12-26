extends SceneTree
## Prepare a campaign save using the unchanged standalone entry, then import
## it via Continue. Corrupt and missing fixtures never touch a live profile.
const Slots=preload("res://hall/slots.gd")
func check(ok,label):
 if not ok:
  push_error(label)
  quit(1)
  return false
 print("PASS ",label)
 return true

func _initialize():
 if not OS.get_user_data_dir().contains("/vesper-test-"):
  quit(2)
  return
 for id in 4:
  if FileAccess.file_exists(Slots.path(id)):
   quit(2)
   return
 change_scene_to_file("res://Vesper.tscn")
 for i in 4:await process_frame
 var g=current_scene
 g.state.coins=73
 g.state.mute_flash=true
 if not check(g.write_save(),"standalone write"):return
 var original=FileAccess.get_sha256(Slots.LEGACY)
 var c=Slots.read(0)
 if not check(c!=null,"original recognized"):return
 var s=c.get_value("game","state")
 for pair in [["stage",90],["mirror",[]],["hp_table",{"old":[4]}],["dead",true]]:
  var old=s[pair[0]]
  s[pair[0]]=pair[1]
  if not check(not Slots.valid(c),"rejected malformed "+pair[0]):return
  s[pair[0]]=old
 for key in ["hp","yaw","pos"]:
  var old=c.get_value("game",key)
  c.set_value("game",key,Vector3(INF,0,0) if key=="pos" else NAN)
  if not check(not Slots.valid(c),"rejected nonfinite "+key):return
  c.set_value("game",key,old)
 var f=FileAccess.open(Slots.path(1),FileAccess.WRITE)
 f.store_string("[game]\nstate={")
 f.close()
 change_scene_to_file("res://Hall.tscn")
 for i in 4:await process_frame
 var h=current_scene.get_node("Interface/Menu")
 if not check(h.latest==0,"corrupt slot bypassed"):return
 h.rows[0].pressed.emit()
 for i in 6:await process_frame
 if not check(h.archive.slot==2 and h.game.state.coins==73 and h.game.state.mute_flash,"import to free slot, retain settings"):return
 if not check(FileAccess.get_sha256(Slots.LEGACY)==original,"legacy unchanged"):return
 if not check(FileAccess.get_file_as_string(Slots.path(1))=="[game]\nstate={","malformed file untouched"):return
 f=FileAccess.open(Slots.path(2),FileAccess.WRITE)
 f.store_string("changed")
 f.close()
 if not check(not h.game.write_save() and FileAccess.get_file_as_string(Slots.path(2))=="changed","refuse stale write"):return
 quit()
