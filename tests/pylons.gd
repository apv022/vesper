extends SceneTree
# Real menu in front of the same staged 3-D view for each sample.
func accept():
 for down in [true,false]:
  var e=InputEventKey.new()
  e.keycode=KEY_ENTER
  e.pressed=down
  root.push_input(e,true)
func _initialize():
 var dir=OS.get_environment("XDG_DATA_HOME")
 if not OS.get_user_data_dir().contains("/vesper-test-") or DisplayServer.get_name()=="headless":
  quit(2)
  return
 seed(137)
 change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
 for i in 4:await process_frame
 var hall=current_scene.get_node("Interface/Menu")
 if hall.latest!=-1 or hall.page!="title":
  quit(2)
  return
 accept()
 await process_frame
 var start=Time.get_ticks_usec()
 accept()
 for i in 12:
  await process_frame
  if hall.page=="play":break
 if hall.page!="play" or hall.archive.slot!=1:
  quit(1)
  return
 var g=hall.game
 print("Load ms ",(Time.get_ticks_usec()-start)/1000.)
 g.climate.set_conditions(16.,0)
 g.time=8
 var rows=[]
 for ob in g.city.get_children():
  if ob is StaticBody3D:rows.append([ob.position,ob.get_child(0).shape.size])
 print("collision ",rows.size()," ",str(rows).sha256_text())
 for view in [["market",0,14.5,0.,-.15],["bridge",16,18,-PI/2,.04],["gate",0,-3,0.,.2],["quay",27,18,.63,.09],["night",0,14.5,0.,.08]]:
  if view[0]=="night":g.climate.set_conditions(19.,0)
  g.story.shift(Vector3(view[1],.1,view[2]),view[3])
  g.tilt=view[4]
  for i in 8:await process_frame
  var t=[]
  for i in (16 if view[0]=="market" else 3):
   var ts=Time.get_ticks_usec()
   await process_frame
   t.append((Time.get_ticks_usec()-ts)*.001)
  t.sort()
  print(view[0]," ms ", t[t.size()/2]," calls ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," prim ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
  root.get_texture().get_image().save_png(dir+"/"+view[0]+".png")
 quit()
