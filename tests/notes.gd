extends SceneTree
var g
var failed=0
func check(value,label):
 if value:print("PASS ",label)
 else:
  failed+=1
  push_error(label)
func key(k):
 var ev=InputEventKey.new()
 ev.keycode=k;ev.pressed=true
 g._input(ev)
func frames(n):
 for i in n:await physics_frame
func boot():
 change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
 await process_frame
 await process_frame
 g=current_scene
 await frames(24)
func _initialize():
 if not OS.get_user_data_dir().contains("/vesper-test-"):
  quit(2)
  return
 await boot()
 key(KEY_J);key(KEY_1)
 check("Iven" in g.panel,"early record")
 key(KEY_E)
 for i in 3:
  key(KEY_J);key(KEY_2);key(KEY_1+i);key(KEY_E)
  if i==0:
   g.write_save()
   await boot()
  var c=g.story
  for j in 3:
   var dest=g.goal()[0]
   check(dest in c.book.remaining(i),"marker "+dest)
   c.use(dest);key(KEY_E)
  check(not c.book.tracking() and g.goal()[0]=="Find Vey","auto unpin")
 key(KEY_J);key(KEY_2);key(KEY_1)
 check("unchanged" in g.panel,"completed track")
 quit(1 if failed else 0)
