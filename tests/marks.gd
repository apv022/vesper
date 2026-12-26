extends SceneTree
var ui
var g
var dir=OS.get_environment("XDG_DATA_HOME")
func shot(label):
 for i in 3:await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(dir+"/"+label+".png")
 print("Captured ",label," ",ui.copies.size()," marks, guard ",g.touch_guard," update ",ui.atlas.render_target_update_mode," journal cached ",cached("log"))
func press(id,down):
 for item in ui.buttons:
  if item.id==id:
   var ev=InputEventScreenTouch.new()
   ev.position=item.at
   ev.index=2
   ev.pressed=down
   root.push_input(ev,true)
   return
 push_error("No button "+id)
 quit(1)
func cached(id):
 for mark in ui.copies:
  if mark.id==id:return true
 return false
func _initialize():
 if not dir.contains("/vesper-test-") or DisplayServer.get_name()=="headless" or "--touch" not in OS.get_cmdline_user_args():
  quit(2)
  return
 change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
 for i in 4:await process_frame
 var hall=current_scene.get_node("Interface/Menu")
 if hall.latest!=-1:
  quit(2)
  return
 hall._launch(1,-1)
 for i in 8:await process_frame
 g=hall.game
 ui=g.touch_ui
 g.screen("")
 g.story.shift(Vector3(0,.1,14.5))
 await shot("default")
 var image=ui.atlas.get_texture().get_image()
 var guard=ui.regions.guard.get_center()*1.5
 var ok=cached("guard") and ui.atlas.render_target_update_mode in [SubViewport.UPDATE_ONCE,SubViewport.UPDATE_DISABLED] and image.get_pixelv(Vector2i(guard)).a>.6 and image.get_pixel(1,1).a<.01
 press("guard",true)
 await shot("guard")
 ok=ok and g.touch_guard and not cached("guard") and cached("attack")
 press("guard",false)
 press("log",true)
 press("log",false)
 await shot("journal")
 ok=ok and not g.touch_guard and g.panel!="" and ui.copies.is_empty()
 g.screen("")
 ui._notification(Node.NOTIFICATION_APPLICATION_RESUMED)
 for i in 6:await process_frame
 await shot("restored")
 ok=ok and cached("guard") and cached("log")
 print("Guard, journal and restored marks ",ok)
 quit(0 if ok else 1)
