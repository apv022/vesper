extends SceneTree
# Use the actual Hall and coronation dialogue, then examine the same poses
# with a closer inspection camera. Fixed 24 Hz playback in a disposable save.
func _initialize():
 if not OS.get_user_data_dir().contains("/vesper-test-"):
  quit(2)
  return
 change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
 for i in 3:await process_frame
 var menu=current_scene.get_node("Interface/Menu")
 menu._launch(1,-1)
 for i in 5:await process_frame
 var g=menu.game
 g.screen("")
 g.state.stage=13
 g.state.charter=8
 g.story.use(g.story.compact.IVEN)
 assert(g.menu=="coronation")
 g.story.choice(KEY_E)
 g.story.choice(KEY_E)
 g.story.choice(KEY_1)
 g.screen("")
 for i in 2:await process_frame
 assert(menu.page=="ending")
 menu._resume()
 g.story.shift(Vector3(300.,.07,-5.),0.)
 g.story.until=0.
 g.time=10.
 g.climate.set_conditions(15.,0)
 g.zoom=1.35
 g.tilt=.02
 g.yaw=2.77
 g.update_cam()
 var king=g.you.plate.model.get_node("Regalia")
 var gallery={4:["crown",0.],6:["scarf",-.64],9:["left",.72],15:["run",-.36],20:["turn",2.82],24:["profile",1.19],30:["guard",-.48],36:["strike",.52],40:["follow",-.91],49:["street",0.]}
 for i in 50:
  match i:
   10:g.touch_move=Vector3.BACK;g.touch_run=true
   17:g.touch_move=Vector3.RIGHT
   22:g.touch_move=Vector3.LEFT
   26:g.touch_move=Vector3.ZERO;g.touch_run=false;g.touch_guard=true
   32:g.touch_guard=false;g.strike()
   44:g.zoom=3.92;g.yaw=g.you.body.rotation.y+PI;g.tilt=-.21
  await process_frame
  if not gallery.has(i):continue
  var view=gallery[i]
  if view[1]!=0.:
   var at=king.rig.global_transform*king.rig.get_bone_global_pose(king.ids.Head).origin
   g.cam.global_position=at+Vector3(0,.116,.555).rotated(Vector3.UP,g.you.body.rotation.y+view[1])
   g.cam.look_at(at)
  await RenderingServer.frame_post_draw
  print(view[0]," ",g.you.plate.clip," near ",king.display.mesh==king.close," swing ",king.angles[2])
  var file=OS.get_environment("XDG_DATA_HOME")+"/"+view[0]+".png"
  if root.get_texture().get_image().save_png(file)!=OK:
   quit(1)
   return
 quit()
